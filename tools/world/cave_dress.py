"""What grows in the cave: the cottonwood's roots, the ears on them, stalactites, and the places it can walk. Run after cave.py."""
from cave import *
from scipy import ndimage as nd
import glob
R=np.random.default_rng(6);f=lambda p:sdf(p[0],p[1],p[2],False)
def grad(p,e=.06): g=np.array([f(p+d)-f(p-d) for d in np.eye(3)*e]);return g/(np.linalg.norm(g)+1e-9)
def up(x,y,z,s=.05):
    while f(np.array([x,y,z]))<0 and y<12: y+=s
    return y
def down(x,y,z,s=.03):
    while f(np.array([x,y,z]))<0 and y>-24: y-=s
    return y
def unit(v): return v/(np.linalg.norm(v)+1e-9)
# ---------------------------------------------------------------- roots
PP=[];NN=[];UU=[];II=[];nv=0
def tube(pts,r0,r1,k):
    global nv
    pts=np.array(pts);n=len(pts)
    if n<3: return
    t=np.gradient(pts,axis=0);t/=np.linalg.norm(t,axis=1)[:,None]+1e-9;u=unit(np.cross(t[0],[.3,.2,.9]));L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(pts,axis=0),axis=1))];V=[];N=[];U=[]
    for i in range(n):
        u=unit(u-t[i]*u.dot(t[i]));w=np.cross(t[i],u);q=i/(n-1);r=(r0+(r1-r0)*q**.8)*(1+.16*math.sin(L[i]*9+r0*90)+.10*math.sin(L[i]*23))
        for j in range(k+1): a=2*math.pi*j/k;d=u*math.cos(a)+w*math.sin(a);V.append(pts[i]+d*r);N.append(d);U.append((j/k*max(1,round(r0*14)),L[i]*1.6))
    I=[(nv+i*(k+1)+j+a,nv+i*(k+1)+j+b,nv+i*(k+1)+j+c) for i in range(n-1) for j in range(k) for a,b,c in((0,1,k+1),(1,k+2,k+1))];PP.extend(V);NN.extend(N);UU.extend(U);II.extend(I);nv+=len(V)
def hang(x,z,r,ends=None,step=.15):
    """one root, out of the roof and down through the air"""
    y=up(x,base(x,-500.,z)[1]+1.2,z)+.15;fl=y-9 if ends is None else ends;p=np.array([x,y,z]);d=np.array([0,-1.,0]);P=[p.copy()];s=R.uniform(0,99)
    while p[1]>fl and len(P)<90:
        d=unit(d*.72+np.array([0,-.42,0])+.55*np.array([noise(p[1]*.9+s,s,.3),0,noise(s,p[1]*.9+s,7.7)]));p=p+d*step;v=f(p)
        if v>-.06 and len(P)>4: p=p-grad(p)*(v+.06)
        P.append(p.copy())
    tube(P,r,r*.22,7 if r>.04 else 5)
    for i in range(3,len(P)-2):
        if R.random()<.20:
            q=P[i].copy();e=unit(np.r_[R.normal(size=1),-.5,R.normal(size=1)]);W=[q.copy()]
            for _ in range(int(R.integers(3,9))): e=unit(e+R.normal(size=3)*.35+[0,-.22,0]);q=q+e*.085;W.append(q.copy())
            tube(W,r*.34,.0025,4)
    return P
def creep(p,d,r,n,g=(0,-.25,0),step=.17,twist=.5):
    """one root, flat against the rock"""
    p=np.array(p,float);d=unit(np.array(d,float));s=R.uniform(0,99);P=[]
    for i in range(n):
        for _ in range(4): p=p-grad(p)*(f(p)+r*.45)*.8
        P.append(p.copy());m=grad(p);d=unit(d+np.array(g)*.35+twist*.4*np.array([noise(i*.16+s,1,1),noise(2,i*.16+s,1),noise(3,1,i*.16+s)]));d=unit(d-m*d.dot(m));p=p+d*step
    tube(P,r,r*.3,8 if r>.07 else 6);return P
EARS=[];PATCH=[]
def ear(p,out,s,k):   # out: the way it faces
    out=unit(out);y=unit(np.array([0,1.,0])+R.normal(size=3)*.45);y=unit(y-out*y.dot(out));x=np.cross(y,out);EARS.append([round(float(v),3) for v in (*p,*x,*y,*out,s)]+[k])
def curtain(x,z,r,n,low,ears):
    k=len(PATCH);fl=base(x,-500.,z)[1];PATCH.append([x,round(float(down(x,fl+1,z)),2),z,r]);Q=[]
    for i in range(n): a=R.uniform(0,6.28);q=r*.8*math.sqrt(R.random());Q.append((hang(x+math.cos(a)*q,z+math.sin(a)*q,R.choice([.022,.03,.045,.065]),fl+R.uniform(*low))))
    for i in range(ears):
        P=Q[i%len(Q)];c=[p for p in P if fl+.5<p[1]<fl+2.5]
        if not c: continue
        p=c[R.integers(len(c))];o=np.array([R.normal(),R.normal()*.25,R.normal()]);o=unit(o);ear(p+o*.02,o,R.uniform(1.25,2.6),k)
curtain(.9,-28.9,.9,13,(.2,1.6),26);curtain(1.9,-37.6,1.15,15,(.3,1.7),24);curtain(.2,-41.6,1.2,15,(.3,1.7),24);curtain(6.6,-41.9,1.1,13,(.3,1.7),20);curtain(7.4,-50.4,1.25,16,(.3,1.7),26);curtain(3.2,-52.3,1.0,11,(.3,1.7),16)
for z in np.linspace(-58.5,-65,9): P=hang(12.4+R.uniform(-.25,.5),z,.02,base(12.4,-500.,z)[1]+2.1)
# under the tree itself
T=np.array([20.4,-81.5])
for i in range(9):   # the ones you climb
    a=i*.7+R.uniform(-.2,.2);r=R.uniform(.055,.12);p=[T[0]+math.cos(a)*.7,8.2,T[1]+math.sin(a)*.7];creep(p,(0,-1,0),r,int(R.integers(84,100)),g=(0,-1.1,0),twist=.55)
for i in range(22):   # and the ones that have gone looking, all over the roof
    a=R.uniform(0,6.28);q=R.uniform(.5,3.5);x,z=13+math.cos(a)*q,-78+math.sin(a)*q;creep([x,up(x,-4.,z)-.1,z],(math.cos(a),-.2,math.sin(a)),R.uniform(.04,.13),int(R.integers(45,85)),g=(0,-.5,0),twist=.8)
for i in range(16): a=R.uniform(0,6.28);q=R.uniform(.3,3.6);hang(13+math.cos(a)*q,-78+math.sin(a)*q,R.choice([.03,.05,.08]),R.uniform(-5.5,-1.),.2)
for i in range(190):   # the walls round him are nothing but
    a=R.uniform(0,6.28) if i<110 else -math.pi/2+R.normal()*.35;y=-7+R.uniform(.25,3.4)
    d=np.array([math.cos(a),0,math.sin(a)]);p=np.array([13,y,-78])+d*6.
    while f(p)<0 and np.linalg.norm(p[[0,2]]-[13,-78])<14: p=p+d*.08
    n=-grad(p);c=p
    for _ in range(int(R.integers(1,4))):
        q=c+np.cross(n,R.normal(size=3))*.10;q=q-grad(q)*f(q);m=-grad(q);ear(q-m*.01,unit(m+R.normal(size=3)*.2),R.uniform(1.2,3.1),-1)
# ---------------------------------------------------------------- stalactites: x, y, z, length, girth, variant, turn
ST=[];SG=[]
for x,z,rx,rz,n in [(0,-12,3,4.5,60),(-1,-28.3,2.8,2.8,50),(-.5,-38,6,5.5,150),(6.5,-41.5,6.3,6,150),(.5,-48,6,5.5,140),(8.5,-50.5,6,5.5,140),(13,-78,9,9.5,230),(13,-87,2.8,2.3,26),(0,-4,.5,4,16),(.3,-32,.9,3,24)]:
    for _ in range(n):
        a=R.uniform(0,6.28);q=math.sqrt(R.random());X,Z=x+math.cos(a)*rx*q,z+math.sin(a)*rz*q;fl=base(X,-500.,Z)[1]
        if fl<-90 or f(np.array([X,fl+1.2,Z]))>-.1: continue
        for _ in range(int(R.integers(1,5))):
            xx,zz=X+R.normal()*.16,Z+R.normal()*.16;y=up(xx,fl+1.2,zz)
            if f(np.array([xx,y-.1,zz]))>0 or -grad(np.array([xx,y,zz]))[1]>-.55: continue
            room=y-fl-2.05
            if room<.12: continue
            big=R.random();L=min(room,(.10+.5*R.random()**2) if big<.7 else .5+1.5*R.random()**1.6);ST.append([round(float(v),3) for v in (xx,y+.04,zz,L,(.014+.085*L**.8)*R.uniform(.7,1.3) if big>.25 else .012)]+[int(R.integers(4)),round(R.uniform(0,6.28),2)])
            if L>.45 and R.random()<.6 and room>.9:
                g=down(xx,fl+1,zz)
                if f(np.array([xx,g+.6,zz]))<-.0: SG.append([round(float(v),3) for v in (xx,g-.05,zz,R.uniform(.12,.55),.05+.09*R.random())]+[int(R.integers(4)),0.])
print('roots',len(II),'ears',len(EARS),'stalactites',len(ST),len(SG))
import re   # nothing to walk through on the way he went
LAY=np.array(json.loads(re.search(r'const LAY := (\[\[.*\]\])',open('/home/claude/fermi/game/scripts/cave.gd').read()).group(1)));WAY=np.concatenate([a+(b-a)*np.linspace(0,1,14)[:,None] for a,b in zip(LAY,LAY[1:])]);SG=[q for q in SG if np.hypot(*(WAY-[q[0],q[2]]).T).min()>.75 and not(-18<q[2]<-6 and abs(q[0])<1.9) and math.hypot(q[0]-20.3,q[2]+79.9)>1.6];print('stubs',len(SG))
# ---------------------------------------------------------------- where it can go
d=np.load('/home/claude/art/cave/out/floor.npz');F,H=d['F'],d['H'];x0,z0,res=(float(d[k]) for k in('x0','z0','res'));far=nd.distance_transform_edt((H>2.9)&(F>-40))*res;ix=lambda x,z:(int(round((z-z0)/res)),int(round((x-x0)/res)));PT={};ED=[]
def clear(a,b,w=.42): return all(far[ix(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t)]>w for t in np.linspace(0,1,14))
g=2.3
for i in range(-4,7):
    for j in range(-25,-13):
        best=None
        for ox,oz in ((0,0),(.6,0),(-.6,0),(0,.6),(0,-.6)):
            x,z=i*g+ox,j*g+oz
            if not(-8<x<14.5 and -57.5<z<-31): continue
            v=far[ix(x,z)]
            if v>.5 and (best is None or v>best[0]+.15): best=(v,x,z)
        if best: PT[i,j]=best[1:]
for k in PT:
    for q in((1,0),(0,1),(1,1),(1,-1)):
        o=(k[0]+q[0],k[1]+q[1])
        if o in PT and clear(PT[k],PT[o]): ED+=[f'c{k[0]+9}_{-k[1]}x',f'c{o[0]+9}_{-o[1]}x']
net={f'c{k[0]+9}_{-k[1]}x':[round(p[0],2),round(float(F[ix(*p)]),2),round(p[1],2)] for k,p in PT.items()};adj={}
for a,b in zip(ED[::2],ED[1::2]): adj.setdefault(a,set()).add(b);adj.setdefault(b,set()).add(a)
seen=set();st=[max(adj,key=lambda k:len(adj[k]))]
while st: k=st.pop();st+=[q for q in adj[k] if q not in seen and not seen.add(q)]
net={k:v for k,v in net.items() if k in seen};ED=[q for a,b in zip(ED[::2],ED[1::2]) if a in net for q in(a,b)];print('net',len(net),len(ED)//2)
FALL=[[x,round(float(up(x,base(x,-500.,z)[1]+1.2,z)),2),z,round(float(down(x,base(x,-500.,z)[1]+1,z)),2)] for x,z in((-2.7,-29.2),(-3.9,-38.9),(3.7,-46.2),(11.6,-51.4))]
P=np.array(PP);N=np.array(NN);C=np.ones((len(P),4));C[:,0]=[min(1,max(.15,1.15-.5*max(0,1+f(q)/.10)*0.9)) for q in P]
I=np.array(II);UU=np.array(UU);ce=P[I].mean(1);key=np.floor((ce[:,2]+2)/7.).astype(int)*1000+np.floor((ce[:,0]+4)/8.).astype(int)*10+np.floor((ce[:,1]+20)/9).astype(int);M={}
for k in np.unique(key): t=I[key==k];u,inv=np.unique(t,return_inverse=True);M[f'root_{len(M)}']={'P':P[u],'N':N[u],'UV':UU[u],'C':C[u],'I':inv.reshape(-1,3),'mat':'root'}
glb(A+'cave_roots.glb',M)
# ---------------------------------------------------------------- an ear, off a person
from importlib import import_module
sys.path.insert(0,'/home/claude/fermi/tools/creatures');mh=import_module('mhlib');V,TT,FF,FT,G=mh.load_obj(mh.MH+'3dobjs/base.obj');hit=set()
for t in glob.glob(mh.MH+'targets/ears/l-ear-*.target'):
    for l in open(t,errors='ignore'):
        s=l.split()
        if len(s)==4 and s[0].isdigit() and max(abs(float(x)) for x in s[1:])>.19: hit.add(int(s[0]))
fs=[q for q,gr in zip(FF,G) if all(v in hit for v in q) and gr=='body'];vs=sorted({v for q in fs for v in q});mp={v:i for i,v in enumerate(vs)};Q=V[vs];c=Q.mean(0);print('ear',len(fs),Q.min(0),Q.max(0))
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
me=bpy.data.meshes.new('ear');sg=np.sign(c[0]);h=Q[:,1].max()-Q[:,1].min();W=np.c_[(Q[:,2]-c[2])*-sg,Q[:,1]-c[1],(Q[:,0]-Q[:,0].min() if sg>0 else Q[:,0].max()-Q[:,0])]*(.066/h);me.from_pydata(W.tolist(),[],[[mp[v] for v in q] for q in fs]);ob=bpy.data.objects.new('ear',me);bpy.context.scene.collection.objects.link(ob);e=ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles();P=np.array([v.co[:] for v in e.vertices]);N=np.array([v.normal[:] for v in e.vertices]);I=np.array([t.vertices[:] for t in e.loop_triangles])
if np.median(N[:,2])<0: I=I[:,::-1];N=-N
z=P[:,2];Cc=np.ones((len(P),4));Cc[:,0]=np.clip((z-z.min())/(z.max()-z.min()+1e-9)*1.25+.12,0,1)
glb(A+'cave_ear.glb',{'ear':{'P':P,'N':N,'C':Cc,'I':I,'mat':'ear'}});print('ear tris',len(I))
json.dump({'patches':PATCH,'ears':EARS,'up':ST,'stub':SG,'net':net,'edges':' '.join(ED),'falls':FALL},open(A+'cave.json','w'),separators=(',',':'));import os;print(os.path.getsize(A+'cave.json')/1e3,'kB',os.path.getsize(A+'cave_roots.glb')/1e6)
