"""Small architecture kit. Works in game axes: x east, y up, z south. Bakes ambient occlusion into vertex colour."""
import bpy,math,numpy as np,sys
from mathutils import Vector
from mathutils.bvhtree import BVHTree
LAID={'chimney','brick_wall','brick_floor','ext_brick','stone_wall','white_stone','dry_stone','red_brick','spring_brick','concrete','patio','flag'}   # courses always run level, whatever shape the block is
class Kit:
    def __init__(s): s.q=[];s.col=[]
    def quad(s,m,a,b,c,d,n=None,uv=None,col=True,cut=.55):
        P=[np.array(p,float) for p in(a,b,c,d)];nn=np.cross(P[1]-P[0],P[3]-P[0])
        if np.linalg.norm(nn)<1e-9: nn=np.cross(P[2]-P[1],P[3]-P[2])
        if n is not None and np.dot(nn,n)<0: P=[P[0],P[3],P[2],P[1]];uv=[uv[0],uv[3],uv[2],uv[1]] if uv else None;nn=-nn
        nn=nn/(np.linalg.norm(nn)+1e-12)
        if uv is None:
            k=int(np.argmax(np.abs(nn)));uv=[(p[2],p[1]) if k==0 else (p[0],p[2]) if k==1 else (p[0],p[1]) for p in P]
        s.q.append((m,P,nn,uv,cut))
        if col: s.col.append(P)
    def box(s,m,x0,y0,z0,x1,y1,z1,skip='',col=True,cut=.8,along=None):
        x0,x1=min(x0,x1),max(x0,x1);y0,y1=min(y0,y1),max(y0,y1);z0,z1=min(z0,z1),max(z0,z1);X=((x0,y0,z0),(x1,y0,z0),(x1,y0,z1),(x0,y0,z1),(x0,y1,z0),(x1,y1,z0),(x1,y1,z1),(x0,y1,z1))
        L=along or 'xyz'[int(np.argmax([x1-x0,y1-y0,z1-z0]))]
        for k,(i,n) in {'b':((0,1,2,3),(0,-1,0)),'t':((4,5,6,7),(0,1,0)),'n':((0,1,5,4),(0,0,-1)),'s':((3,2,6,7),(0,0,1)),'w':((0,3,7,4),(-1,0,0)),'e':((1,2,6,5),(1,0,0))}.items():
            if k in skip: continue
            P=[X[j] for j in i]
            if m in LAID: s.quad(m,*P,n=n,uv=None,col=False,cut=cut);continue
            ax='xyz'.index(L);o=[a for a in(0,1,2) if a!=ax and n[a]==0]
            uv=[((p[ax] if n[ax]==0 else p[o[0]]),(p[o[0]] if n[ax]==0 else p[[a for a in(0,1,2) if a not in(o[0],) and n[a]==0][-1]])) for p in P] if L!='y' or n[1]!=0 else [(p[1],p[o[0]]) for p in P]
            s.quad(m,*P,n=n,uv=uv,col=False,cut=cut)
        if col:
            for i in((0,1,2,3),(4,5,6,7),(0,1,5,4),(3,2,6,7),(0,3,7,4),(1,2,6,5)): s.col.append([np.array(X[j],float) for j in i])
    def beam(s,m,a,b,w,h,col=False):
        a,b=np.array(a,float),np.array(b,float);d=b-a;L=np.linalg.norm(d);d/=L;u=np.cross([0,1,0],d);u=np.array([1,0,0.]) if np.linalg.norm(u)<1e-4 else u/np.linalg.norm(u);v=np.cross(d,u);c=[-u*w/2-v*h/2,u*w/2-v*h/2,u*w/2+v*h/2,-u*w/2+v*h/2]
        for i in range(4):
            j=(i+1)%4;n=(c[i]+c[j]);e=np.linalg.norm(c[j]-c[i]);s.quad(m,a+c[i],b+c[i],b+c[j],a+c[j],n=n,uv=[(0,0),(L,0),(L,e),(0,e)],col=col,cut=1.2)
        for p,q in((a,-d),(b,d)): s.quad(m,p+c[0],p+c[1],p+c[2],p+c[3],n=q,uv=[(0,0),(w,0),(w,h),(0,h)],col=False)
    def wall(s,ax,at,t,a0,a1,y0,y1,op=(),mp='plaster',mn='plaster',reveal='trim',col=True,ends=True):
        """ax='x': runs along x at z=at. mp faces +side, mn faces -side. op: (a0,a1,y0,y1)"""
        A=sorted({a0,a1,*[o[0] for o in op],*[o[1] for o in op]});Y=sorted({y0,y1,*[o[2] for o in op],*[o[3] for o in op]});A=[a for a in A if a0<=a<=a1];Y=[y for y in Y if y0<=y<=y1];pt=(lambda a,y,o:(a,y,at+o)) if ax=='x' else (lambda a,y,o:(at+o,y,a));N=(lambda k:(0,0,k)) if ax=='x' else (lambda k:(k,0,0))
        for i in range(len(A)-1):
            for j in range(len(Y)-1):
                ca,cy=(A[i]+A[i+1])/2,(Y[j]+Y[j+1])/2
                if any(o[0]<ca<o[1] and o[2]<cy<o[3] for o in op): continue
                for sg,m in((1,mp),(-1,mn)):
                    if m: s.quad(m,pt(A[i],Y[j],sg*t/2),pt(A[i+1],Y[j],sg*t/2),pt(A[i+1],Y[j+1],sg*t/2),pt(A[i],Y[j+1],sg*t/2),n=N(sg),col=col)
        for o in op:
            E=[((o[0],o[2]),(o[0],o[3]),1,0),((o[1],o[2]),(o[1],o[3]),-1,0),((o[0],o[3]),(o[1],o[3]),0,-1)]+([((o[0],o[2]),(o[1],o[2]),0,1)] if o[2]>y0+.02 else [])
            for p,q,da,dy in E: s.quad(reveal,pt(*p,-t/2),pt(*q,-t/2),pt(*q,t/2),pt(*p,t/2),n=((da,dy,0) if ax=='x' else (0,dy,da)),col=col)
        for a,sg in((a0,-1),(a1,1)) if ends else (): s.quad(mp or mn,pt(a,y0,-t/2),pt(a,y1,-t/2),pt(a,y1,t/2),pt(a,y0,t/2),n=((sg,0,0) if ax=='x' else (0,0,sg)),col=col)
    def tb(s,ax,m,a0,a1,y0,y1,d0,d1,col=False): (s.box(m,a0,y0,d0,a1,y1,d1,col=col) if ax=='x' else s.box(m,d0,y0,a0,d1,y1,a1,col=col))
    def window(s,ax,at,t,c,w,y0,y1,out=1,bars=(2,3),shut=None,sill='trim'):
        a0,a1=c-w/2,c+w/2;f=.05;g=at+out*(t/2-.10)
        one=len(bars)>2;nb=bars[1] if one else bars[1]*2
        for q in((a0,a0+f,y0,y1),(a1-f,a1,y0,y1),(a0,a1,y0,y0+f),(a0,a1,y1-f,y1))+(() if one else ((a0,a1,(y0+y1)/2-.022,(y0+y1)/2+.022),)): s.tb(ax,'trim',*q,g-.03,g+.03)
        for i in range(1,bars[0]): x=a0+(a1-a0)*i/bars[0];s.tb(ax,'trim',x-.011,x+.011,y0,y1,g-.014,g+.014)
        for j in range(1,nb):
            if one or j!=bars[1]: y=y0+(y1-y0)*j/nb;s.tb(ax,'trim',a0,a1,y-.011,y+.011,g-.014,g+.014)
        s.tb(ax,sill,a0-.1,a1+.1,y0-.06,y0,*sorted((at+out*(t/2-.03),at+out*(t/2+.08))))
        i=at-out*t/2
        for q in((a0-.09,a0,y0-.09,y1+.09),(a1,a1+.09,y0-.09,y1+.09),(a0-.09,a1+.09,y1,y1+.11),(a0-.12,a1+.12,y0-.12,y0)): s.tb(ax,'trim',*q,*sorted((i,i-out*.025)))
        P=(lambda a,y:(a,y,g)) if ax=='x' else (lambda a,y:(g,y,a));s.quad('glass',P(a0,y0),P(a1,y0),P(a1,y1),P(a0,y1),n=(0,0,out) if ax=='x' else (out,0,0),cut=9)
    def casing(s,ax,at,t,c,w,y0,h,m='trim',plain=False):
        for sg in(1,-1):
            d=lambda e:sorted((at+sg*t/2,at+sg*(t/2+e)))
            for q in((c-w/2-.115,c-w/2,y0,y0+h),(c+w/2,c+w/2+.115,y0,y0+h),(c-w/2,c+w/2,y0+h,y0+h+.115)): s.tb(ax,m,*q,*d(.020))
            if plain: continue
            for a0 in(c-w/2-.115,c+w/2):
                for i in(.016,.048,.080): s.tb(ax,m,a0+i,a0+i+.019,y0+.17,y0+h-.02,*d(.028))
                s.tb(ax,m,a0-.006,a0+.121,y0,y0+.15,*d(.032));s.tb(ax,m,a0-.008,a0+.123,y0+h-.004,y0+h+.127,*d(.034));s.tb(ax,m,a0+.028,a0+.087,y0+h+.032,y0+h+.091,*d(.044));s.tb(ax,m,a0+.044,a0+.071,y0+h+.048,y0+h+.075,*d(.050))
            for i in(.016,.048,.080): s.tb(ax,m,c-w/2+.012,c+w/2-.012,y0+h+i,y0+h+i+.019,*d(.028))
    def base(s,ax,at,a0,a1,y,side,gaps=(),h=.13,m='trim'):
        A=[a0]+[g for q in sorted(gaps) for g in q]+[a1]
        for i in range(0,len(A)-1,2):
            if A[i+1]-A[i]>.03: s.tb(ax,m,A[i],A[i+1],y,y+h,*sorted((at,at+side*.02)))
    def bake(s,name,out,rays=26,dist=2.2,extra=None,ao=True,floor=.18,cells=None,tag=None):
        V=[];F=[];U=[];M=[];ms=[];rng=np.random.default_rng(1)
        BV=[];BF=[]
        for m,P,n,uv,cut in s.q:
            if m in('glass','slit'): continue
            b=len(BV);BV+=[Vector(p) for p in P];BF.append((b,b+1,b+2,b+3))
        T=BVHTree.FromPolygons(BV,BF)
        for m,P,n,uv,cut in s.q:
            if m not in ms: ms.append(m)
            nu=max(1,int(math.ceil(max(np.linalg.norm(P[1]-P[0]),np.linalg.norm(P[2]-P[3]))/cut)));nv=max(1,int(math.ceil(max(np.linalg.norm(P[3]-P[0]),np.linalg.norm(P[2]-P[1]))/cut)));b=len(V);uv=np.array(uv,float)
            for j in range(nv+1):
                for i in range(nu+1): a,c=i/nu,j/nv;w=np.array([(1-a)*(1-c),a*(1-c),a*c,(1-a)*c]);V.append((w@np.array(P),n));U.append(w@uv)
            for j in range(nv):
                for i in range(nu): F.append((b+j*(nu+1)+i,b+j*(nu+1)+i+1,b+(j+1)*(nu+1)+i+1,b+(j+1)*(nu+1)+i));M.append(ms.index(m))
        r=rng.normal(size=(rays,3));r/=np.linalg.norm(r,axis=1)[:,None];C=np.ones(len(V))
        if ao:
            for k,(p,n) in enumerate(V):
                o=p+n*.012;h=0;tot=0
                for d in r:
                    q=d+n*1.02;L=np.linalg.norm(q)
                    if L<1e-3: continue
                    q/=L;c=T.ray_cast(Vector(o),Vector(q),dist);tot+=1
                    if c[0] is not None: h+=1-(c[3]/dist)**.6
                C[k]=max(floor,1-1.05*h/max(tot,1))
        g=lambda p:(p[0],-p[2],p[1])
        if cells:   # one mesh per room-sized block, so each stays under the phone renderer's light limit
            fc=np.array([np.mean([V[i][0] for i in f],0) for f in F]);key=[tuple(int(np.searchsorted(cells[a],c[a])) for a in range(3))+((tag(c,ms[M[i]]) if tag else ''),) for i,c in enumerate(fc)];obs=[]
            for kq in sorted(set(key)):
                I=[i for i,q in enumerate(key) if q==kq];us=sorted({v for i in I for v in F[i]});mp={v:i for i,v in enumerate(us)};mm=sorted({M[i] for i in I});nm=name+'_%d%d%d%s'%kq;me=bpy.data.meshes.new(nm);me.from_pydata([g(V[v][0]) for v in us],[],[[mp[v] for v in F[i]] for i in I])
                for q in mm: me.materials.append(bpy.data.materials.get(ms[q]) or bpy.data.materials.new(ms[q]))
                me.polygons.foreach_set('material_index',[mm.index(M[i]) for i in I]);l=me.uv_layers.new(name='UVMap');li=np.empty(len(me.loops),np.int32);me.loops.foreach_get('vertex_index',li);l.data.foreach_set('uv',np.array(U,np.float32)[us][li].ravel());ca=me.color_attributes.new('Color','FLOAT_COLOR','POINT');cc=C[us];ca.data.foreach_set('color',np.stack([cc,cc,cc,np.ones_like(cc)],1).astype(np.float32).ravel());me.color_attributes.active_color=ca;o=bpy.data.objects.new(nm,me);bpy.context.collection.objects.link(o);obs.append(o)
            if s.col:
                cv=[];cf=[]
                for P in s.col: b=len(cv);cv+=[g(p) for p in P];cf+=[(b,b+1,b+2),(b,b+2,b+3)]
                cm=bpy.data.meshes.new(name+'-colonly');cm.from_pydata(cv,[],cf);co=bpy.data.objects.new(name+'-colonly',cm);bpy.context.collection.objects.link(co);obs.append(co)
            print(name,'verts',len(V),'cells',len(obs)-1,flush=True);return obs
        me=bpy.data.meshes.new(name);me.from_pydata([g(p) for p,_ in V],[],F)
        for m in ms: me.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m))
        me.polygons.foreach_set('material_index',M);l=me.uv_layers.new(name='UVMap');li=np.empty(len(me.loops),np.int32);me.loops.foreach_get('vertex_index',li);l.data.foreach_set('uv',np.array(U,np.float32)[li].ravel())
        ca=me.color_attributes.new('Color','FLOAT_COLOR','POINT');c4=np.stack([C,C,C,np.ones_like(C)],1).astype(np.float32);ca.data.foreach_set('color',c4.ravel());me.color_attributes.active_color=ca
        o=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(o);obs=[o]
        if s.col:
            cv=[];cf=[]
            for P in s.col: b=len(cv);cv+=[g(p) for p in P];cf+=[(b,b+1,b+2),(b,b+2,b+3)]
            cm=bpy.data.meshes.new(name+'-colonly');cm.from_pydata(cv,[],cf);co=bpy.data.objects.new(name+'-colonly',cm);bpy.context.collection.objects.link(co);obs.append(co)
        print(name,'verts',len(V),'faces',len(F),'col',len(s.col)*2,flush=True);return obs
def clear(): bpy.ops.wm.read_factory_settings(use_empty=True)
def export(p,obs):
    bpy.ops.object.select_all(action='DESELECT');[o.select_set(True) for o in obs]
    bpy.ops.export_scene.gltf(filepath=p,export_format='GLB',use_selection=True,export_materials='EXPORT',export_yup=True,export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_active_vertex_color_when_no_material=True,export_animations=False)
