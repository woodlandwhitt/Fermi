"""Builds deformable human anatomy from the CC0 MakeHuman base mesh, plus sculpt, bake, rig and export helpers."""
import json,re,os,sys,math,numpy as np,bpy
from mathutils import Matrix,Vector,Quaternion,Euler
from mathutils.kdtree import KDTree
MH='/home/claude/tools/mh/makehuman-master/makehuman/data/';SYS='/home/claude/tools/mh/sys/'
def load_obj(p):
    V=[];T=[];F=[];FT=[];G=[];g=''
    for l in open(p,errors='ignore'):
        s=l.split()
        if not s: continue
        if s[0]=='v':V.append([float(x) for x in s[1:4]])
        elif s[0]=='vt':T.append([float(x) for x in s[1:3]])
        elif s[0]=='g':g=s[1] if len(s)>1 else ''
        elif s[0]=='f':
            a=[x.split('/') for x in s[1:]];F.append([int(x[0])-1 for x in a]);FT.append([int(x[1])-1 if len(x)>1 and x[1] else 0 for x in a]);G.append(g)
    return np.array(V),np.array(T) if T else np.zeros((1,2)),F,FT,G
def target(V,name,w):
    for l in open(MH+'targets/'+name+'.target',errors='ignore'):
        s=l.split()
        if len(s)==4 and s[0].isdigit(): V[int(s[0])]+=w*np.array([float(x) for x in s[1:]])
class Human:
    def __init__(s,targets):
        s.V,s.T,s.F,s.FT,s.G=load_obj(MH+'3dobjs/base.obj')
        for n,w in targets.items(): target(s.V,n,w)
        sk=json.load(open(MH+'rigs/default.mhskel'));s.J=sk['joints'];B=sk['bones'];W=json.load(open(MH+'rigs/default_weights.mhw'))['weights']
        s.par={b:B[b]['parent'] for b in B};s.head={b:s.V[s.J[B[b]['head']]].mean(0) for b in B};s.tail={b:s.V[s.J[B[b]['tail']]].mean(0) for b in B}
        s.W={b:W.get(b,[]) for b in B};s.order=[];done=set()
        while len(s.order)<len(B):
            for b in B:
                if b not in done and (s.par[b] is None or s.par[b] in done): s.order.append(b);done.add(b)
    def stretch(s,fn):
        """fn(bone)->(along,across,offset). Lengthens and thins limbs along their own bones."""
        nh={};n=len(s.V);acc=np.zeros((n,3));tw=np.zeros(n);M={}
        for b in s.order:
            al,ac,off=fn(b);d=s.tail[b]-s.head[b];d=d/(np.linalg.norm(d)+1e-9);S=np.eye(3)*ac+np.outer(d,d)*(al-ac);p=s.par[b]
            nh[b]=(s.head[b] if p is None else nh[p]+M[p]@(s.head[b]-s.head[p]))+np.array(off);M[b]=S
            for i,w in s.W[b]: acc[i]+=w*(nh[b]+S@(s.V[i]-s.head[b]));tw[i]+=w
        nt={b:nh[b]+M[b]@(s.tail[b]-s.head[b]) for b in s.order}
        m=tw>.01;NV=s.V.copy();NV[m]=acc[m]/tw[m][:,None]
        if (~m).any():   # helpers follow the nearest weighted vertex
            kd=KDTree(m.sum());ix=np.where(m)[0]
            for k,i in enumerate(ix): kd.insert(s.V[i],k)
            kd.balance()
            for i in np.where(~m)[0]:
                _,k,_=kd.find(s.V[i]);j=ix[k];NV[i]=NV[j]+(s.V[i]-s.V[j])
        s.V=NV;s.head=nh;s.tail=nt
    def merge(s,keep):
        """Keeps only these bones and folds the rest into their nearest kept ancestor."""
        def up(b):
            while b is not None and b not in keep: b=s.par[b]
            return b or keep[0]
        W={b:{} for b in keep}
        for b in s.order:
            t=up(b)
            for i,w in s.W[b]: W[t][i]=W[t].get(i,0)+w
        s.par={b:(up(s.par[b]) if s.par[b] else None) for b in keep};s.par[keep[0]]=None;s.W={b:list(W[b].items()) for b in keep};s.order=[b for b in s.order if b in keep]
    def wmat(s):
        A=np.zeros((len(s.V),len(s.order)))
        for k,b in enumerate(s.order):
            for i,w in s.W[b]: A[i,k]=w
        return A
    def group(s,names,drop=()):
        dr=set(drop);I=[k for k,g in enumerate(s.G) if g in names and not any(v in dr for v in s.F[k])];return I
B2=lambda P:np.stack([P[...,0],-P[...,2],P[...,1]],-1)*.1   # MakeHuman (dm, y-up) to Blender (m, z-up)
def mkmesh(name,V,F,uv=None,mat=None):
    me=bpy.data.meshes.new(name);me.from_pydata([tuple(v) for v in V],[],[tuple(f) for f in F]);me.validate()
    if uv is not None:
        l=me.uv_layers.new(name='UVMap');l.data.foreach_set('uv',np.array(uv,np.float32).ravel())
    ob=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(ob)
    if mat: me.materials.append(mat)
    me.shade_smooth();return ob
def sub(V,F,FT,T,I):
    used=sorted({v for k in I for v in F[k]});m={v:i for i,v in enumerate(used)}
    return V[used],[[m[v] for v in F[k]] for k in I],[T[t] for k in I for t in FT[k]],used
def clothes(h,path):
    """Fits a .mhclo garment to a deformed body. Returns vertices, faces, uv, weights and the body vertices it hides."""
    txt=open(path,errors='ignore').read().splitlines();d=os.path.dirname(path)+'/';sc=[1,1,1];rows=[];mode=None;dele=set();obj=None
    for l in txt:
        s=l.split()
        if not s or s[0].startswith('#'): continue
        if s[0]=='obj_file': obj=s[1]
        elif s[0] in('x_scale','y_scale','z_scale'):
            i='xyz'.index(s[0][0]);sc[i]=abs(h.V[int(s[1])][i]-h.V[int(s[2])][i])/float(s[3])
        elif s[0]=='verts': mode='v'
        elif s[0]=='delete_verts': mode='d'
        elif mode=='v':
            try: q=[float(x) for x in s]
            except ValueError: continue
            rows.append(q)
        elif mode=='d':
            t=l.replace('-',' - ').split();i=0
            while i<len(t):
                if i+2<len(t) and t[i+1]=='-': dele|=set(range(int(t[i]),int(t[i+2])+1));i+=3
                else: dele.add(int(t[i]));i+=1
    A=h.wmat();V=[];W=[]
    for q in rows:
        if len(q)==1: i=int(q[0]);V.append(h.V[i]);W.append(A[i])
        else:
            a,b,c=map(int,q[:3]);V.append(q[3]*h.V[a]+q[4]*h.V[b]+q[5]*h.V[c]+np.array(q[6:9])*sc if len(q)>=9 else q[3]*h.V[a]+q[4]*h.V[b]+q[5]*h.V[c]);W.append(q[3]*A[a]+q[4]*A[b]+q[5]*A[c])
    _,T,F,FT,_=load_obj(d+obj);return np.array(V),F,[T[t] for f in FT for t in f],np.clip(np.array(W),0,None),dele
def armature(h,name='rig'):
    ar=bpy.data.armatures.new(name);o=bpy.data.objects.new(name,ar);bpy.context.collection.objects.link(o);bpy.context.view_layer.objects.active=o;o.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT');E={}
    for b in h.order:
        e=ar.edit_bones.new(b);e.head=B2(h.head[b]);t=B2(h.tail[b])
        ch=[c for c in h.order if h.par[c]==b]
        if len(ch)==1 and np.linalg.norm(h.head[ch[0]]-h.head[b])>.05: t=B2(h.head[ch[0]])
        if np.linalg.norm(np.array(e.head)-t)<.004: t=np.array(e.head)+np.array([0,0,.03])
        e.tail=t;e.roll=0;E[b]=e
        if h.par[b]: e.parent=E[h.par[b]]
    bpy.ops.object.mode_set(mode='OBJECT');return o
def skin(ob,arm,names,W):
    W=np.asarray(W);t=np.argsort(-W,1)[:,:4]
    for k,b in enumerate(names): ob.vertex_groups.new(name=b)
    for i in range(len(W)):
        s=W[i,t[i]].sum() or 1
        for k in t[i]:
            if W[i,k]>.004: ob.vertex_groups[int(k)].add([i],float(W[i,k]/s),'REPLACE')
    if arm: ob.parent=arm;m=ob.modifiers.new('arm','ARMATURE');m.object=arm
# ---- noise
_r=np.random.default_rng(3);_P=_r.permutation(512).astype(np.int64);_G=_r.normal(size=(512,3));_G/=np.linalg.norm(_G,axis=1)[:,None]
def noise(p):
    i=np.floor(p).astype(np.int64);f=p-i;u=f*f*f*(f*(f*6-15)+10);r=0
    for a in(0,1):
        for b in(0,1):
            for c in(0,1):
                h=_P[(_P[(_P[(i[:,0]+a)%512]+i[:,1]+b)%512]+i[:,2]+c)%512];w=(u[:,0] if a else 1-u[:,0])*(u[:,1] if b else 1-u[:,1])*(u[:,2] if c else 1-u[:,2])
                r=r+w*((f-[a,b,c])*_G[h]).sum(1)
    return r*1.6
def fbm(p,o=4): return sum(noise(p*2.03**k+k*17)*.5**k for k in range(o))
def ridge(p,o=3): return sum((1-np.abs(noise(p*2.1**k+k*9))*2)*.5**k for k in range(o))
def sm(a,b,x): t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def getv(o): a=np.empty(len(o.data.vertices)*3);o.data.vertices.foreach_get('co',a);return a.reshape(-1,3)
def getn(o): a=np.empty(len(o.data.vertices)*3);o.data.vertices.foreach_get('normal',a);return a.reshape(-1,3)
def setv(o,v): o.data.vertices.foreach_set('co',v.ravel());o.data.update()
def mod(o,t,**k):
    m=o.modifiers.new('m',t)
    for a,b in k.items(): setattr(m,a,b)
    bpy.context.view_layer.objects.active=o;bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.ops.object.modifier_apply(modifier=m.name)
def nearw(src,W,dst,k=4):
    kd=KDTree(len(src))
    for i,v in enumerate(src): kd.insert(v,i)
    kd.balance();o=np.zeros((len(dst),W.shape[1]))
    for i,v in enumerate(dst):
        t=0
        for _,j,d in kd.find_n(v,k): w=1/(d*d+1e-7);o[i]+=w*W[j];t+=w
        o[i]/=t
    return o
def bake(high,low,out,size=2048,color=True):
    """High to low: normal, ambient occlusion and painted colour."""
    s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.device='CPU';s.cycles.samples=8;s.render.bake.use_selected_to_active=True;s.render.bake.cage_extrusion=.02;s.render.bake.max_ray_distance=.06;s.render.bake.margin=8
    m=bpy.data.materials.new('bk');m.use_nodes=True;low.data.materials.clear();low.data.materials.append(m);nt=m.node_tree;hm=bpy.data.materials.new('hi');hm.use_nodes=True;high.data.materials.clear();high.data.materials.append(hm);hn=hm.node_tree
    a=hn.nodes.new('ShaderNodeVertexColor');a.layer_name='Col';e=hn.nodes.new('ShaderNodeEmission');hn.links.new(a.outputs[0],e.inputs[0]);om=[x for x in hn.nodes if x.type=='OUTPUT_MATERIAL'][0];bs=om.inputs[0].links[0].from_socket
    for kind,suf,cs in (('NORMAL','n','Non-Color'),('AO','ao','Non-Color'),('EMIT','d','sRGB')):
        im=bpy.data.images.new(suf,size,size,alpha=False);im.colorspace_settings.name=cs;t=nt.nodes.new('ShaderNodeTexImage');t.image=im;nt.nodes.active=t
        hn.links.new((e.outputs[0] if kind=='EMIT' else bs),om.inputs[0]);s.cycles.samples=16 if kind=='AO' else 1
        bpy.ops.object.select_all(action='DESELECT');high.select_set(True);low.select_set(True);bpy.context.view_layer.objects.active=low;bpy.ops.object.bake(type=kind)
        im.filepath_raw=f'{out}_{suf}.png';im.file_format='PNG';im.save()
def paint(o,rgb):
    c=o.data.color_attributes.new('Col','FLOAT_COLOR','POINT');c.data.foreach_set('color',np.concatenate([np.clip(rgb,0,1),np.ones((len(rgb),1))],1).astype(np.float32).ravel())
# ---- animation in world axes, so poses read naturally
class Anim:
    def __init__(s,arm): s.a=arm;s.rest={b.name:b.matrix_local.to_3x3() for b in arm.data.bones};arm.animation_data_create();s.feet=[b.name for b in arm.data.bones if b.name.startswith('foot')];s.floor=min(min(arm.data.bones[b].head_local.z,arm.data.bones[b].tail_local.z) for b in s.feet) if s.feet else 0
    def start(s,name): s.act=bpy.data.actions.new(name);s.act.use_fake_user=True;s.a.animation_data.action=s.act;[setattr(p,'rotation_mode','QUATERNION') for p in s.a.pose.bones]
    def key(s,f,pose,loc=None,ground=None):
        """pose: {bone:(rx,ry,rz) degrees about world x (side), y (depth), z (up)}"""
        for p in s.a.pose.bones:
            e=pose.get(p.name,(0,0,0));R=Euler([math.radians(x) for x in e],'XYZ').to_matrix();r=s.rest[p.name];p.rotation_quaternion=(r.inverted()@R@r).to_quaternion();p.keyframe_insert('rotation_quaternion',frame=f)
        r=s.a.pose.bones[0];l=Vector(loc or (0,0,0))
        if ground is not None:
            r.location=(0,0,0);bpy.context.view_layer.update();m=min(min(s.a.pose.bones[b].head.z,s.a.pose.bones[b].tail.z) for b in s.feet);l.z+=s.floor-m+ground;r.location=s.rest[r.name].inverted()@l;r.keyframe_insert('location',frame=f)
def add(*ds):
    o={}
    for d in ds:
        for k,v in d.items(): o[k]=tuple(a+b for a,b in zip(o.get(k,(0,0,0)),v))
    return o
def mir(d): return {(k[:-1]+('R' if k.endswith('L') else 'L') if k[-2:] in('.L','.R') else k):(v[0],-v[1],-v[2]) for k,v in d.items()}
def export(p,obs):
    bpy.ops.object.select_all(action='DESELECT');[o.select_set(True) for o in obs]
    bpy.ops.export_scene.gltf(filepath=p,export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='ACTIONS',export_force_sampling=True,export_frame_step=2,export_materials='EXPORT',export_yup=True,export_optimize_animation_size=True)
CORE=['root','spine05','spine04','spine03','spine02','spine01','neck01','neck02','neck03','head','jaw']+[f'{b}.{s}' for s in 'LR' for b in ('clavicle','shoulder01','upperarm01','lowerarm01','wrist','upperleg01','lowerleg01','foot')]
FING=[f'finger{i}-{j}.{s}' for s in 'LR' for i in range(1,6) for j in(1,2)]
def seal(o):
    """Closes every hole so the voxel sculpt sees a solid."""
    import bmesh
    bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5)
    bmesh.ops.holes_fill(bm,edges=[e for e in bm.edges if e.is_boundary],sides=0);bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(o.data);bm.free()
def biggest(o):
    import bmesh
    bm=bmesh.new();bm.from_mesh(o.data);bm.verts.ensure_lookup_table();seen=[False]*len(bm.verts);best=[]
    for v in bm.verts:
        if seen[v.index]: continue
        st=[v];seen[v.index]=True;c=[]
        while st:
            x=st.pop();c.append(x)
            for e in x.link_edges:
                y=e.other_vert(x)
                if not seen[y.index]: seen[y.index]=True;st.append(y)
        if len(c)>len(best): best=c
    S=set(best);bmesh.ops.delete(bm,geom=[v for v in bm.verts if v not in S],context='VERTS');bm.to_mesh(o.data);bm.free()
