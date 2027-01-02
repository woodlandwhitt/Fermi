"""Nell's right hand and sleeve, closed around the flashlight."""
from mhlib import *
bpy.ops.wm.read_factory_settings(use_empty=True);h=Human({'macrodetails/caucasian-female-young':1,'macrodetails/universal-female-young-averagemuscle-averageweight':1});h.merge(CORE+[f'finger{i}-{j}.{s}' for s in 'LR' for i in range(1,6) for j in(1,2,3)]);W=h.wmat();ix={k:i for i,k in enumerate(h.order)}
sel=[ix[k] for k in h.order if k.endswith('.R') and (k.startswith('finger') or k.startswith('wrist') or k.startswith('lowerarm'))];keep=W[:,sel].sum(1)>.55;V,F,uv,u=sub(h.V,h.F,h.FT,h.T,h.group(['body'],[i for i in range(len(h.V)) if not keep[i]]))
o=mkmesh('hand',B2(V),F,uv,bpy.data.materials.new('arm_skin'));skin(o,None,h.order,W[u]);arm=armature(h);[o.modifiers.remove(m) for m in list(o.modifiers)];o.parent=arm;m=o.modifiers.new('a','ARMATURE');m.object=arm
wr=B2(h.head['wrist.R']);el=B2(h.head['lowerarm01.R']);f3=B2(h.head['finger3-1.R']);ax=Vector(f3-wr).normalized();side=Vector(B2(h.head['finger2-1.R'])-B2(h.head['finger5-1.R'])).normalized();nrm_=ax.cross(side).normalized();print('palm normal',nrm_)
from mathutils import Matrix as Mx
bpy.context.view_layer.objects.active=arm;P=arm.pose.bones
def rot(b,axis,deg):
    p=P[b];r=p.bone.matrix_local.to_3x3();q=(r.inverted()@Mx.Rotation(math.radians(deg),3,axis)@r).to_quaternion();p.rotation_mode='QUATERNION';p.rotation_quaternion=q@p.rotation_quaternion
sg=float(sys.argv[1]) if len(sys.argv)>1 else 1
for i in(2,3,4,5):
    for j,d in((1,62),(2,74),(3,48)): rot(f'finger{i}-{j}.R',side,sg*d)
for j,d in((1,24),(2,30),(3,26)): rot(f'finger1-{j}.R',side,sg*d*.6);rot(f'finger1-{j}.R',ax,-sg*d*.7)
bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get();e=o.evaluated_get(dg);me=bpy.data.meshes.new_from_object(e);n=bpy.data.objects.new('Hand',me);bpy.context.collection.objects.link(n)
# frame: forearm points back and down, palm around a barrel that points at -Z in the game (blender +Y)
c=Vector(f3)*.55+Vector(wr)*.45;R=Mx((side,(ax*.0+nrm_*0+ax.cross(side)*0)+Vector((0,0,0)),Vector((0,0,0)))) if 0 else None
M=Mx((side.cross(ax)*1.0,side,ax)).to_4x4()   # rows: x=palm normal, y=along knuckles (barrel), z=fingers
v=np.array([ (M.to_3x3()@(Vector(x.co)-c)) for x in me.vertices]);print('bounds',v.min(0),v.max(0));sl=np.array([M.to_3x3()@(Vector(q)-c) for q in(wr,el)])
pal=.5*(v[(v[:,2]>-.03)&(v[:,2]<.05)].mean(0));np.save('/tmp/hv.npy',v);me.vertices.foreach_set('co',v.ravel());me.update()
d=sl[1]-sl[0];Ls=np.linalg.norm(d);d/=Ls;a=np.cross(d,[0,1,0]);a/=np.linalg.norm(a);b=np.cross(d,a);SV=[];SF=[];ns=14
for i,(t,r) in enumerate(((.10,.030),(.12,.037),(.3,.041),(.6,.047),(1.0,.054),(1.6,.062))): SV+=[sl[0]+d*Ls*t+r*(1+.05*math.sin(k*3+i*2))*(math.cos(k/ns*6.283)*a+math.sin(k/ns*6.283)*b) for k in range(ns)]
SF=[[i*ns+k,i*ns+(k+1)%ns,(i+1)*ns+(k+1)%ns,(i+1)*ns+k] for i in range(5) for k in range(ns)];s=mkmesh('Sleeve',SV,SF,[(q,p) for i in range(5) for k in range(ns) for p,q in((i*.3,k/ns*2),(i*.3,(k+1)/ns*2),(i*.3+.3,(k+1)/ns*2),(i*.3+.3,k/ns*2))],bpy.data.materials.new('sleeve'))
# bend the wrist so the forearm falls back toward the shoulder
zw=sl[0][2]
def bend(p):
    p=np.array(p,float);t=np.clip((zw+.045-p[2])/.09,0,1);t=t*t*(3-2*t);an=math.radians(52)*t;y,z=p[1]-sl[0][1],p[2]-zw;return np.array([p[0],sl[0][1]+y*math.cos(an)+z*math.sin(an),zw-y*math.sin(an)+z*math.cos(an)])
for ob in(n,s):
    q=np.array([bend(x.co) for x in ob.data.vertices]);ob.data.vertices.foreach_set('co',q.ravel());ob.data.update()
# a steel tube flashlight, long enough for two D cells
def lathe(name,prof,mats,seg=28):
    V_=[];F_=[];U_=[];M_=[]
    for y,r,_ in prof: V_+=[(r*math.cos(k/seg*6.2832),y,r*math.sin(k/seg*6.2832)) for k in range(seg)]
    for i in range(len(prof)-1):
        for k in range(seg): F_.append(((i+1)*seg+k,(i+1)*seg+(k+1)%seg,i*seg+(k+1)%seg,i*seg+k));M_.append(prof[i][2]);U_+=[(k/seg*3,i*.2+.2),((k+1)/seg*3,i*.2+.2),((k+1)/seg*3,i*.2),(k/seg*3,i*.2)]   # facing outwards
    ob=mkmesh(name,V_,F_,U_);[ob.data.materials.append(bpy.data.materials.new(m)) for m in mats];ob.data.polygons.foreach_set('material_index',M_);return ob
P_=[(-.115,.0,0),(-.115,.017,0),(-.108,.0205,0),(-.09,.0205,0),(-.088,.019,0)]
for i in range(9): y=-.082+i*.0125;P_+=[(y,.0193,1),(y+.004,.0203,1),(y+.009,.0203,1),(y+.0115,.0193,1)]
P_+=[(.036,.019,0),(.055,.0195,0),(.078,.030,0),(.082,.0325,0),(.118,.0335,0),(.121,.0325,0),(.121,.0295,0),(.112,.028,2),(.1121,.0,2)]
t=lathe('Torch',P_,['torch_steel','torch_grip','torch_lens']);sw=lathe('Switch',[(-.006,.0,0),(-.006,.006,0),(.006,.006,0),(.006,.0,0)],['torch_red'],12);q=getv(sw);q=np.stack([q[:,0],q[:,2]+.045,q[:,1]*.5+.021],1);setv(sw,q)
off=np.array([float(sys.argv[2]) if len(sys.argv)>2 else .03,.0,float(sys.argv[3]) if len(sys.argv)>3 else .012])
for ob in(t,sw): setv(ob,getv(ob)+off)
from PIL import Image
Image.open(SYS+'skins/young_caucasian_female/'+[f for f in os.listdir(SYS+'skins/young_caucasian_female') if f.endswith('.png')][0]).convert('RGB').resize((1024,1024)).save('/home/claude/fermi/game/assets/creatures/tex/arm_skin_d.jpg',quality=90)
bpy.data.objects.remove(o);bpy.data.objects.remove(arm);bpy.ops.wm.save_as_mainfile(filepath='/home/claude/art/cre/arm.blend')

export('/home/claude/fermi/game/assets/creatures/arm.glb',[x for x in bpy.data.objects if x.type=='MESH'])
for ob in(t,sw): setv(ob,(getv(ob)-off)+np.array([0,0,.0335]))
export('/home/claude/fermi/game/assets/props/flashlight.glb',[t,sw])
D=json.load(open('/home/claude/fermi/game/assets/props/dims.json'));D['flashlight']=[.067,.067,.236,900];json.dump(D,open('/home/claude/fermi/game/assets/props/dims.json','w'),indent=0)
