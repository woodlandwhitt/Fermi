"""Terrain from laser-measured ground, trees, corn, hedges and the scatter layout. Units are metres. The game frame is square to the house: x right, z toward the front."""
from kit import *
import json,os
from PIL import Image,ImageDraw,ImageFilter
OUT='/home/claude/fermi/game/assets/world/';TX='/home/claude/fermi/game/assets/tex/';os.makedirs(TX,exist_ok=True);rng=np.random.default_rng(8)
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
# ---- the map frame is metres east and south, read off the satellite picture; the game frame is turned to sit square to the house
TH=math.radians(48);CT,ST=math.cos(TH),math.sin(TH);OX=1.7;BASE=169.55
fwd=lambda x,z:(x*CT-z*ST+OX,x*ST+z*CT)
inv=lambda x,z:((x-OX)*CT+z*ST,-(x-OX)*ST+z*CT)
SV=np.array(Image.open('/home/claude/ref/survey/dem.tif')).astype(float)   # laser-measured bare ground, half a metre a cell
SV=(SV*2+np.roll(SV,1,0)+np.roll(SV,-1,0)+np.roll(SV,1,1)+np.roll(SV,-1,1))/6
def dem(x,z):
    x=np.asarray(x,float);z=np.asarray(z,float);E,S=inv(x,z);u=np.clip((E-.8+230)/.5,2,796.9);v=np.clip((S-2.+240)/.5,2,796.9);i=np.floor(u).astype(int);j=np.floor(v).astype(int);a=u-i;b=v-j
    return (SV[j,i]*(1-a)+SV[j,i+1]*a)*(1-b)+(SV[j+1,i]*(1-a)+SV[j+1,i+1]*a)*b-BASE
def segd(x,z,P):
    d=np.full(np.shape(x),1e9)
    for (ax,az),(bx,bz) in zip(P[:-1],P[1:]): t=np.clip(((x-ax)*(bx-ax)+(z-az)*(bz-az))/((bx-ax)**2+(bz-az)**2),0,1);d=np.minimum(d,np.hypot(x-ax-t*(bx-ax),z-az-t*(bz-az)))
    return d
def inside(x,z,P):
    c=np.zeros(np.shape(x),bool);n=len(P)
    for i in range(n):
        (ax,az),(bx,bz)=P[i],P[(i+1)%n];k=((az>z)!=(bz>z))&(x<(bx-ax)*(z-az)/((bz-az) or 1e-9)+ax);c^=k
    return c
def spline(P,st=1.5):   # smooth a list of points
    P=[np.array(p,float) for p in P];P=[2*P[0]-P[1]]+P+[2*P[-1]-P[-2]];o=[]
    for a,b,c,d in zip(P[:-3],P[1:-2],P[2:-1],P[3:]):
        n=max(2,int(np.linalg.norm(c-b)/st))
        for k in range(n): t=k/n;o.append(tuple(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3)))
    return o+[tuple(P[-2])]
def sdist(x,z,P):   # signed distance to a line: negative on the house side
    x=np.asarray(x,float);z=np.asarray(z,float);best=np.full(x.shape,1e9);sg=np.ones(x.shape)
    for (ax,az),(bx,bz) in zip(P[:-1],P[1:]):
        t=np.clip(((x-ax)*(bx-ax)+(z-az)*(bz-az))/((bx-ax)**2+(bz-az)**2),0,1);d=np.hypot(x-ax-t*(bx-ax),z-az-t*(bz-az));k=d<best;best=np.where(k,d,best);sg=np.where(k,np.sign((bx-ax)*(z-az)-(bz-az)*(x-ax)),sg)
    return best*sg
# ---- where everything stands, all of it measured
LANE=spline([(-20.6,-20.5),(-20.5,-12),(-20.4,-6),(-20.2,-1),(-19.7,4),(-19.0,9),(-18.3,13),(-17.6,17.5),(-16.6,22),(-15.6,26),(-14.7,30),(-13.7,40),(-12.3,50),(-11.2,60),(-9.9,70),(-8.8,80),(-7.2,90),(-5.8,100),(-4.2,110),(-2.6,120),(-.9,130),(.2,140),(1.5,150),(5,172),(12,210)],3.)
PAD=[(-27.0,15.4),(-20.5,14.6),(-16.9,15.4),(-15.0,20),(-13.0,26),(-11.4,30.5),(-11.6,33.5),(-15.6,33),(-18.2,27.5),(-20.3,23.6),(-23,21.2),(-27.4,20.2)]   # the turning space between the barn and the yard
BARN=dict(x=-38.55,y=-1.0,z=8.75,yaw=0.);SHED=dict(x=-8.6,z=16.5,yaw=-163.5);WAGON=dict(x=24.75,z=22.45,yaw=-83.);COT=dict(x=-28.66,z=-25.88,yaw=13.5);SMOKE=dict(x=23.35,z=3.2,yaw=-6.)
SHELT=dict(x=13.25,z=-6.75,yaw=0.,y=-.62);DOGH=dict(x=24.9,z=13.4,yaw=-118.);FLOOR={}
TREE=(10.7,10.9);DISH=[(6.3,16.4),(8.1,15.7)];SPRUCE=(-16.9,1.6);HOUSEC=(.35,.9);THOUSE=dict(x=-12.0,z=-10.6,yaw=-14.)
BANK=(-44.0,-34.5,-13.6,1.75);BK=([-13.6,-10.6,-7.6,-4.6,-1.6,1.75],[-.26,.28,.58,.97,1.40,1.73])   # the earth ramp to the loft, and how high it is along its length
PITX=(4.1,6.3,5.5,6.62)   # the steps down under the porch
PATIO=(-8.3,3.2,-9.5,-3.85)
CORN=[fwd(*q) for q in((-54,58),(-27,91),(20,48.5),(7,36.5),(-2,40.5),(-12,51),(-21,60),(-36,51))];CORN2=[(-6.2,32.2),(38,31.6),(41,46),(-4.2,47)]
WOODL=[(133,-68),(100,-61),(85,-58),(70,-53.5),(60,-49.5),(50,-43),(40,-40),(30,-39),(20,-36.8),(14,-35.6),(8,-34.8),(0,-33.2),(-10,-31.5),(-16,-31.5),(-21,-34.5),(-35,-36.5),(-41,-31.5),(-46,-26.0),(-54.5,-20.5),(-65.8,-14.2),(-84,-2.5),(-99,3.1),(-150,40)]
TRAIL=spline([(133,-91),(117,-86),(106,-80),(90,-75),(72,-71),(52,-71),(35,-69),(18,-65.5),(3,-60.5),(-12,-57),(-25,-54),(-43,-49),(-61,-37),(-78,-25.5),(-96,-20),(-114,-16)]);PIT=(1.7,-29.6);FOOT=spline([(1.2,-32.4),(-1.6,-36.0),(-4.6,-40.5),(-4.0,-46.0),(-6.6,-51.0),(-8.4,-57.6)],1.)
POOL=(-4.,-21.5)   # a round pool stood here once
def wood(x,z): d=segd(x,z,WOODL);P=WOODL+[(-400,40),(-400,-400),(400,-400),(400,-68)];return np.where(inside(x,z,P),d,-d)   # signed distance into the woods
def height(x,z):
    x=np.asarray(x,float);z=np.asarray(z,float);y=np.clip(dem(x,z),-7,14)
    t=np.abs(sdist(x,z,TRAIL));y=y-.14*np.exp(-((t-3.9)/.9)**2)+.05*np.exp(-(t/1.1)**2)-.05*np.exp(-((t-.8)/.3)**2);y=y-.05*np.exp(-(sdist(x,z,FOOT)/.45)**2)-.10*np.exp(-(np.hypot(x-PIT[0],z-PIT[1])/2.3)**4)
    n=.05*np.sin(x*.61+1.3*np.sin(z*.37))*np.cos(z*.53);hx=np.maximum(np.abs(x-.35)-7.5,0);hz=np.maximum(np.abs(z-.5)-8,0);y=y+n*sm(2,14,np.hypot(hx,hz))
    # the steps under the porch and what the laser saw of them are built by hand
    k=sm(2.6,3.6,x)*sm(8.3,7.2,x)*sm(8.2,7.0,z)*(z>4.2);y=y*(1-k)+k*(-.87-.03*(x-5.2));k=(x>PITX[0]-.01)&(x<PITX[1]+.01)&(z<PITX[3]+.01)&(z>4.9);y=np.where(k,-1.62,y)
    # patio: flat and level with the grass
    dx=np.maximum(np.maximum(PATIO[0]-x,x-PATIO[1]),0);dz=np.maximum(np.maximum(PATIO[2]-z,z-PATIO[3]),0);w=sm(1.6,.15,np.hypot(dx,dz));y=y*(1-w)+w*.055
    # round the barn: level in front, the natural slope behind
    k=sm(-54,-51,x)*sm(-25.0,-27.2,x)*sm(14.0,15.6,z)*sm(21.5,18.7,z);y=y*(1-k)+k*(-1.05)
    a,b,c,d=BANK;r=np.interp(z,*BK);m=(x>a+.2)&(x<b-.2)&(z>c)&(z<d+.15);cr=.05*np.cos((x-(a+b)/2)/(b-a)*math.pi);rt=np.maximum(r+cr,y);q=sm(c-2.6,c,z);toe=(x>a-.2)&(x<b+.2)&(z<=c)&(z>c-2.6);y=np.where((x>-49.95)&(x<-27.15)&(z>d+.12)&(z<15.05),-1.05,y);y=np.where(m,rt,np.where(toe,y*(1-q)+np.maximum(y,BK[1][0]-.02)*q,y))
    for S,(X_,Z_,f) in FLOOR.items():   # the ground never comes up through a floor
        q=PLACED[S];cs,sn=math.cos(math.radians(q['yaw'])),math.sin(math.radians(q['yaw']));u=(x-q['x'])*cs-(z-q['z'])*sn;v=(x-q['x'])*sn+(z-q['z'])*cs;e=np.hypot(np.maximum(np.abs(u)-X_,0),np.maximum(np.abs(v)-Z_,0));w=sm(1.1,.12,e);y=y*(1-w)+w*np.minimum(y,f-.08)
    d=np.hypot(x-TREE[0],z-TREE[1]);y=y+.34*np.exp(-(d/2.6)**2);l=segd(x,z,LANE);y=y-.07*sm(2.4,1.2,l)+.05*np.exp(-(l/.5)**2)-.10*np.exp(-(np.hypot(x-POOL[0],z-POOL[1])/2.9)**8)
    return y
PLACED=dict(wagon=WAGON,cottage=COT,smoke=SMOKE,shed=SHED)
WAGON['y']=-1.85;COT['y']=.10;SMOKE['y']=-1.42;SHED['y']=-1.12   # each building's own floor level, read off the slope it stands on
FLOOR.update(wagon=(4.7,3.5,-1.85),smoke=(2.15,2.1,-1.36),shed=(3.7,2.4,-1.04),cottage=(8.8,2.4,-.15));DOGH['y']=round(float(height(DOGH['x'],DOGH['z'])),3)
def masks(x,z):
    gx=x=np.asarray(x,float);gz=z=np.asarray(z,float);l=segd(x,z,LANE);w=np.sin(x*1.7+z*.9)*.25+np.sin(x*.45-z*1.3)*.3;lane=sm(2.25,1.45,l+w*.4)
    lane=np.maximum(lane,.95*sm(-53,-51.0,x)*sm(-26.0,-28,x)*sm(14,15.5,z)*sm(20.6,18.6,z+w*.8));pd=segd(x,z,PAD+PAD[:1]);pd=np.where(inside(x,z,PAD),pd,-pd);lane=np.maximum(lane,sm(-.9,.5,pd+w))
    corn=np.where(inside(x,z,CORN)|inside(x,z,CORN2),1.,0.);wd=sm(-3.5,3,wood(x,z)+w*3);tr=np.exp(-(np.hypot(x-TREE[0],z-TREE[1])/5.)**2);lit=np.maximum(wd,tr*.9)
    hd=np.hypot(np.maximum(np.abs(x-6)-15,0),np.maximum(np.abs(z-6)-16,0));cd=np.hypot(x-COT['x']-1,z-COT['z']-6);lawn=np.maximum(sm(17,5,hd+w*2),sm(17,10,cd+w))*(1-wd);lawn=np.maximum(lawn,.24*(1-corn)*(1-wd));lawn=np.where((z>31)&(x>-14),np.minimum(lawn,.22),lawn);lawn=np.where((x<-22)&(z>21.5),np.minimum(lawn,.34),lawn)
    tr=np.abs(sdist(gx,gz,TRAIL));lit=lit*(1-.42*sm(2.2,1.0,tr));fp=np.abs(sdist(gx,gz,FOOT));lit=lit*(1-.35*sm(.9,.35,fp));pit=np.hypot(gx-PIT[0],gz-PIT[1]);lit=np.maximum(lit,.62*sm(6.5,3.2,pit))*(1-.9*sm(2.4,1.5,pit));corn=np.maximum(corn,.46*sm(2.5,1.6,pit))
    pale=sm(-20.5,-23.5,gz+w*3)*sm(-8,-3.5,gx+w*2)*sm(23,19,gx+w*2)*(1-wd);lawn=lawn*(1-.93*pale)   # the dead pale grass in front of the trees
    pl=np.hypot(gx-POOL[0],gz-POOL[1]);k=sm(3.05,2.75,pl+w*.12);lawn=lawn*(1-k);lit=lit*(1-k);corn=np.maximum(corn,.60*k)   # nothing has grown where the pool stood
    a,b,c,d=BANK;k=(x>a)&(x<b)&(z>c)&(z<d);lawn=np.where(k,.62,lawn);lit=np.where(k,np.maximum(lit*.0,.34*sm(-7,1.5,z)),lit);lane=np.where(k,.30*np.exp(-((np.abs(x-(a+b)/2-.3)-1.0)/.42)**2),lane)   # two worn tracks up to the doors
    return lane,corn,lit,lawn
XL=[-49.9,-44.02,-43.60,-34.90,-34.48,-27.2,-6.0,4.1,6.3,6.7];ZL=[-3.75,1.85,5.5,6.62,15.0]
HOLES=[(-6.0,6.7,-3.75,5.5),(4.1,6.3,5.5,6.62),(-49.9,-27.2,1.85,15.0)]   # the cellar, the steps down to it, and the floor of the barn
def terrain():
    clear();o=[];cut=lambda a,b:any(a[0]>=h[0]-1e-6 and b[0]<=h[1]+1e-6 and a[1]>=h[2]-1e-6 and b[1]<=h[3]+1e-6 for h in HOLES);S=24;tiles=set()
    FI=(-3,-2,-1,0);FJ=(-1,0)
    def grid(n,xs,zs,hole,edge=()):
        X,Z=np.meshgrid(xs,zs);Y=height(X,Z)
        for sd,st_ in edge:   # match the coarser neighbour exactly, so there is no crack to see the sky through
            if sd in 'we': i=0 if sd=='w' else -1;q=np.arange(zs[0],zs[-1]+.01,st_);Y[:,i]=np.interp(zs,q,height(np.full_like(q,xs[i]),q))
            else: j=0 if sd=='n' else -1;q=np.arange(xs[0],xs[-1]+.01,st_);Y[j]=np.interp(xs,q,height(q,np.full_like(q,zs[j])))
        L,C,W,A=masks(X,Z);nx,nz=len(xs),len(zs);F=[]
        for j in range(nz-1):
            for i in range(nx-1):
                if hole((xs[i],zs[j]),(xs[i+1],zs[j+1])): continue
                a=j*nx+i;F.append((a,a+nx,a+nx+1,a+1))
        if not F: return
        me=bpy.data.meshes.new(n);me.from_pydata([(x,-z,y) for x,y,z in zip(X.ravel(),Y.ravel(),Z.ravel())],[],F);me.materials.append(bpy.data.materials.new('terrain'));me.shade_smooth()
        ca=me.color_attributes.new('Color','FLOAT_COLOR','POINT');ca.data.foreach_set('color',np.stack([L,C,W,A],-1).reshape(-1,4).astype(np.float32).ravel());uv=me.uv_layers.new(name='UVMap');li=np.empty(len(me.loops),np.int32);me.loops.foreach_get('vertex_index',li);uv.data.foreach_set('uv',np.stack([X.ravel(),Z.ravel()],1)[li].astype(np.float32).ravel())
        ob=bpy.data.objects.new(n,me);bpy.context.collection.objects.link(ob);o.append(ob);print(n,len(F))
    for i in range(-7,7):
        for j in range(-6,8):
            mx,mz=inv(i*S+S/2,j*S+S/2)
            if -74<mx<92 and -62<mz<108 or abs(float(sdist(np.array(i*S+S/2.),np.array(j*S+S/2.),[q for q in TRAIL if -84<q[0]<86])))<38: tiles.add((i,j))
    for i,j in sorted(tiles):
        near=i in FI and j in FJ;st=.5 if near else 1.;X_=np.arange(i*S,i*S+S+.01,st);Z_=np.arange(j*S,j*S+S+.01,st)
        if near:
            ex=[e for e in XL if i*S<e<i*S+S];ez=[e for e in ZL if j*S<e<j*S+S]
            X_=np.unique(np.concatenate([[v for v in X_ if v%24==0 or all(abs(v-e)>.14 for e in ex)],ex]));Z_=np.unique(np.concatenate([[v for v in Z_ if v%24==0 or all(abs(v-e)>.14 for e in ez)],ez]))
        nb=lambda a,b:a in FI and b in FJ;E=[(sd,6. if q not in tiles else 1.) for sd,q in(('w',(i-1,j)),('e',(i+1,j)),('n',(i,j-1)),('s',(i,j+1))) if q not in tiles or near and not nb(*q)];grid(f'T_{i+9}_{j+9}',X_,Z_,cut,E)
    grid('TFar',np.arange(-240,240.1,6.),np.arange(-240,300.1,6.),lambda a,b:(int(np.floor((a[0]+.1)/S)),int(np.floor((a[1]+.1)/S))) in tiles)
    export(OUT+'terrain.glb',o)
    xs=np.linspace(-160,160,641);X,Z=np.meshgrid(xs,np.linspace(-140,180,641));height(X,Z).astype('<f4').tofile(OUT+'heights.bin');L,C,W,A=masks(X,Z);m=np.stack([L,C,W,A],-1);(np.clip(m,0,1)*255).astype(np.uint8).tofile(OUT+'mask.bin')
    X,Z=np.meshgrid(np.linspace(-160,160,321),np.linspace(-140,180,321));np.stack([np.clip(sdist(X,Z,TRAIL),-9,9),np.clip(sdist(X,Z,FOOT),-9,9)],-1).astype('<f2').tofile(OUT+'paths.bin')
def layout():
    T=[];P=[];gy=lambda x,z:float(height(x,z))
    def putg(X,Z,k,s=1.,tilt=0.,j=.13): P.append((X,Z));T.append([round(float(X),2),round(float(height(X,Z))-.08,2),round(float(Z),2),k,round(float(s*rng.uniform(1-j,1+j)),2),round(float(rng.uniform(0,6.28)),2),round(float(tilt),3)])
    G=[];near=lambda X,Z,d:any((X-a)**2+(Z-b)**2<d*d for a,b in G);SKIP=[(PIT[0],PIT[1],4.4),(-25.,-13.,4.),(-33.,-10.,4.),(OVER[0],OVER[1],3.6),(STAND[0],STAND[1],3.4)]
    T.append([STAND[0],round(float(height(*STAND))-.08,2),STAND[1],'wood_b',1.05,.6,0.]);P.append(STAND);G.append(STAND);cx,cz=COT['x'],COT['z']
    for i in range(26000):   # the woods: tall trunks by the trail, thinner and cheaper the further off they are
        X,Z=rng.uniform(-128,128),rng.uniform(-128,18);w=float(wood(X,Z))
        if w<.8: continue
        t=float(sdist(X,Z,TRAIL));f=abs(float(sdist(X,Z,FOOT)))
        if abs(t)<2.9 or f<1.35 or np.hypot((X-cx)/1.25,Z-cz)<9.5 or any(np.hypot(X-a,Z-b)<r for a,b,r in SKIP): continue
        if X<-26 and Z>-19 and X>-56: continue   # nothing by the barn
        inner=-84<X<86 and t<24 and (t>-44);d=(2.9 if i<14000 else 2.1) if inner else 5.2
        if t>52 or near(X,Z,d): continue
        G.append((X,Z));q=rng.random()
        if not inner: putg(X,Z,('wood_a_lo','wood_b_lo','wood_c_lo')[int(q*3)],1.05);continue
        if d<2.5: putg(X,Z,'beech' if q<.62 else 'cedar' if q<.70 else 'pole',1. if q<.62 else .5 if q<.70 else 1.,0 if q<.62 else rng.normal()*.10);continue
        k='stub_a' if q<.022 else 'stub_b' if q<.040 else 'wood_a' if q<.30 else 'wood_b' if q<.58 else 'wood_c' if q<.80 else 'oak_a' if q<.86 else 'cedar' if q<.90 else 'dead' if q<.96 else 'oak_c'
        if w<4 and q<.5: k=('oak_a','oak_b','oak_c')[int(q*6)]   # the edge keeps its low branches
        putg(X,Z,k,1.,rng.normal()*.03 if k!='dead' else rng.normal()*.10)
    n=len(T);HT=dict(cedar=7.5,oak_a=13.,oak_b=11.5,oak_c=12.)
    # every tree the laser saw in the yard, where it stands and as tall as it is
    for x,z,k,h in((-14.8,-24.6,'cedar',13),(-12.1,-25.6,'cedar',12),(-17.3,-27.8,'cedar',10.5),(-11.6,-29.3,'cedar',11),(-14.1,-17.4,'cedar',7.4),(-17.5,-16.9,'cedar',9.5),(-17.4,-22.3,'cedar',8.2),(-30.8,-18.4,'oak_c',7.6),
        (17.6,-9.0,'oak_a',13),(15.2,-13.6,'oak_b',12),(20.7,-11.8,'oak_c',9),(10.6,-12.4,'oak_c',11.5),(19.6,-26.5,'oak_b',6.2),(22.6,-24.6,'cedar',9),(25.6,-2.6,'oak_c',7),(30.2,-1.0,'oak_a',16),(33.4,-1.3,'oak_b',17),(40.1,-5.8,'oak_a',18),(42.,-1.6,'oak_c',20),(34.4,6.2,'oak_b',14),(29.9,11.4,'oak_c',14),(31.9,15.4,'oak_a',15),(30.4,19.6,'oak_b',15),
        (41.,25.3,'oak_c',10),(37.,30.6,'oak_a',15),(40.2,33.9,'oak_b',14),(17.9,26.6,'cedar',8),(-2.6,54.,'oak_c',9),(-17.6,43.0,'oak_b',5.5),(-55.,83.,'oak_a',9),(48,40,'oak_b',12),(56,12,'oak_a',14),(62,28,'oak_c',13),(54,-12,'oak_b',15),(66,-4,'oak_a',15),(74,16,'oak_c',14),(80,46,'oak_b',12),(-60,-6,'oak_a',12),(-66,4,'oak_c',11),(-74,18,'oak_b',12),(30,92,'oak_a',13),(44,78,'oak_c',12),(-34,98,'oak_b',12),(12,118,'oak_a',12)): putg(x,z,k,h/HT[k],0.,.04)
    for a,b,n_,s in((2.0,20.6,11,.52),(-5.4,-1.2,3,.42)):   # the evergreen row at the front edge of the yard, with a gap in it
        for i in range(n_): x=a+(b-a)*(i+.5)/n_+rng.normal()*.2;z=29.2-(x-2)*.1 if a>0 else 29.9-(x+5.4)*.28;putg(x,z+rng.normal()*.15,'cedar',s,0.,.16)
    UG=[]
    def grow(k,n,d,ok,s0=.8,s1=1.25):
        Q=[];i=0
        while len(Q)<n and i<n*60:
            i+=1;X,Z=rng.uniform(-84,86),rng.uniform(-100,-14)
            w=float(wood(X,Z))
            if w<-9 or w>62 or X<-26 and Z>-19 and X>-56: continue
            t=float(sdist(X,Z,TRAIL))
            if t>19 or not ok(X,Z,w,abs(t),abs(float(sdist(X,Z,FOOT)))) or np.hypot(X-PIT[0],Z-PIT[1])<3.6 or any((X-a)**2+(Z-b)**2<d*d for a,b in Q): continue
            if np.hypot((X-cx)/1.25,Z-cz)<8.5: continue
            Q.append((X,Z));UG.append([k,round(float(X),2),round(float(height(X,Z)),2),round(float(Z),2),round(float(rng.uniform(s0,s1)),2),round(float(rng.uniform(0,6.28)),2)])
    grow('bramble',330,1.5,lambda X,Z,w,t,f:-2.2<w<3.2 and f>1.3 and rng.random()<.9 or w>=3.2 and t>2.6 and f>1.3 and rng.random()<.16);grow('fern',420,.8,lambda X,Z,w,t,f:w>1 and 1.9<t and f>.7 and rng.random()<(.85 if t<5 else .25));grow('sapling',380,1.5,lambda X,Z,w,t,f:w>-.5 and t>2.2 and f>1.0)
    grow('stick',150,2.4,lambda X,Z,w,t,f:w>1 and t>1.3);grow('rock',90,2.5,lambda X,Z,w,t,f:w>2 and t>2.3 and f>1.);grow('vine',70,5.,lambda X,Z,w,t,f:w>5 and 2.5<t<20 and f>1.4,.85,1.2)
    for L_ in LEDGE:   # limestone breaking the surface in rows
        for i in range(len(L_)-1):
            a,b=np.array(L_[i]),np.array(L_[i+1]);m=int(np.linalg.norm(b-a)/1.15)
            for j in range(m):
                if rng.random()<.30: continue
                X,Z=a+(b-a)*(j+rng.uniform(-.3,.3))/m+rng.normal(size=2)*.35
                if abs(float(sdist(X,Z,TRAIL)))<2.2 or abs(float(sdist(X,Z,FOOT)))<1.2: continue
                UG.append(['ledge' if rng.random()<.6 else 'rock',round(float(X),2),round(float(height(X,Z))-.10,2),round(float(Z),2),round(float(rng.uniform(.7,1.35)),2),round(math.atan2(-(b-a)[1],(b-a)[0])+float(rng.normal()*.2),2)])
    C=[];a=math.radians(41);pa=[fwd(*q) for q in PATH]
    for i in range(-90,90):
        for j in range(-220,220):
            u,v=i*.92,j*.42;x=-18+u*math.cos(a)-v*math.sin(a)+rng.normal()*.05;z=62+u*math.sin(a)+v*math.cos(a)+rng.normal()*.07;X,Z=fwd(x,z)
            if inside(np.array(X),np.array(Z),CORN) and rng.random()>.16:
                if float(segd(np.array(X),np.array(Z),pa))<1.25+.35*math.sin(x*.8): continue
                C.append([round(float(X),2),round(gy(X,Z),2),round(float(Z),2),round(rng.uniform(.8,1.12),2),round(rng.uniform(0,6.28),2)])
    for i in range(17):   # the field in front of the house, beyond the evergreens
        for j in range(120):
            X=-6.+j*.43+rng.normal()*.06;Z=32.6+i*.92+rng.normal()*.05
            if inside(np.array(X),np.array(Z),CORN2) and rng.random()>.22: C.append([round(X,2),round(gy(X,Z),2),round(Z,2),round(rng.uniform(.72,1.02),2),round(rng.uniform(0,6.28),2)])
    R=lambda L:[[round(float(a),2),round(float(b),2)] for a,b in L];pb=lambda S:dict(x=S['x'],z=S['z'],y=S['y'],yaw=S['yaw'],lo=S.get('lo',S['y']),hi=S.get('hi',S['y']))
    rail=[[(-31.2,18.9),(-28.9,21.1),(-24.6,22.5),(-20.9,24.2)],[(-19.5,26.0),(-18.6,28.8),(-17.8,31.0),(-16.9,34.9)],[(-9.4,31.2),(-9.1,38.6),(-7.4,46.8)]]
    wire=[[(-15.9,40.2),(-15.1,47.4),(-13.9,57),(-12.6,68),(-11.3,80),(-9.7,92),(-8.1,104),(-6.4,116),(-4.5,128)],[(-15.1,47.4),(-40,46.6),(-84,41.6)],[(-7.4,46.8),(-5.,58),(-1.6,78),(1.4,98),(4.4,118)],[(-9.4,31.2),(8,31.0),(24.4,30.5),(33,30.8),(46,30)],[(28.2,26.9),(29.4,30.5)],[(28.4,17.6),(28.9,8),(27.2,-1),(24.9,-8),(23.4,-15),(22.6,-22),(22.2,-30)],spline([(82,-91),(66,-89.5),(50,-88),(33,-85.5),(15,-81),(0,-76.5),(-16,-72.5),(-30,-69),(-48,-62),(-66,-50),(-82,-40)],9.)]
    at=lambda p:[round(float(p[0]),2),round(gy(*p),2),round(float(p[1]),2)];TP=[at(q) for q in TRAIL if -86<q[0]<88]
    json.dump(dict(trees=T,corn=C,under=UG,trail=TP,foot=[at(q) for q in FOOT],pit=at(PIT),over=at(OVER),stand=at(STAND),lane=R(LANE),path=R(pa),corn_poly=R(CORN),barn=pb(BARN),shed=pb(SHED),wagon=pb(WAGON),cottage=pb(COT),smoke=pb(SMOKE),shelter=pb(SHELT),doghouse=pb(DOGH),thouse=dict(x=THOUSE['x'],z=THOUSE['z'],y=round(gy(THOUSE['x'],THOUSE['z']),3),yaw=THOUSE['yaw']),cottonwood=[TREE[0],round(gy(*TREE)-.4,2),TREE[1]],dishes=[at(q) for q in DISH],bank=[*BANK],bank_y=BK,pool=at(POOL),patio=[*PATIO],
      rail=[R(f) for f in rail],wire=[R(f) for f in wire],spruce=at(SPRUCE),snag=at((-33.,-10.)) if 0 else at((-37.5,-19.2)),leaner=at((-1.9,22.6)),hedges=[[-4.6,20.55,2.4,20.75],[7.0,20.7,12.4,20.1]]),open(OUT+'layout.json','w'));print('trees',len(T),'woods',n,'corn',len(C))
OVER=(3.9,-34.0);STAND=(22.5,-60.8);LEDGE=[[(58,-62),(47,-60),(36,-57.5),(26,-52)],[(14,-49),(4,-45.5),(-9,-43.5),(-18,-43)],[(62,-82),(44,-80.5),(28,-78)],[(-24,-63),(-40,-58.5),(-52,-51)]]   # the overhanging tree, the deer stand, the rock that breaks the surface
PATH=[(18.5,37),(13,45),(4,49),(-2,57),(-12,60),(-17,68),(-26,66),(-27,56),(-22,50),(-15,46)]
# ---- plants
class Mesh:
    def __init__(s): s.V=[];s.F=[];s.U=[];s.M=[];s.C=[]
    def tube(s,pts,rad,sides,m=0,vu=1.,sway=(0,0)):
        b=len(s.V);n=len(pts);L=0
        for i,p in enumerate(pts):
            d=np.array(pts[min(i+1,n-1)])-np.array(pts[max(i-1,0)]);d=d/(np.linalg.norm(d)+1e-9);u=np.cross(d,[.13,.2,.97] if abs(d[1])>.8 else [0,1,0]);u/=np.linalg.norm(u)+1e-9;w=np.cross(d,u);L+=np.linalg.norm(np.array(p)-np.array(pts[i-1])) if i else 0
            for k in range(sides+1): a=2*math.pi*k/sides;q=np.array(p)+rad[i]*(math.cos(a)*u+math.sin(a)*w);s.V.append(q);s.U.append((k/sides*max(1,round(rad[0]*6.28/vu)),L/vu));t=sway[0]+(sway[1]-sway[0])*i/(n-1);s.C.append((t,1,1,1))
        for i in range(n-1):
            for k in range(sides): q=b+i*(sides+1)+k;s.F.append((q,q+1,q+sides+2,q+sides+1));s.M.append(m)
    def card(s,p,up,side,w,h,m,sway=1.,uv=(0,0,1,1),bend=0.):
        p,up,side=map(np.array,(p,up,side));b=len(s.V);n=np.cross(side,up)
        for j in range(3):
            for i in(-.5,.5): t=j/2;s.V.append(p+side*w*i+up*h*t+n*bend*t*t*h);s.U.append((uv[0]+(uv[2]-uv[0])*(i+.5),uv[1]+(uv[3]-uv[1])*t));s.C.append((sway*(.6+.4*t),1,1,1))
        for j in range(2): a=b+j*2;s.F.append((a,a+1,a+3,a+2));s.M.append(m)
    def obj(s,n,mats):
        me=bpy.data.meshes.new(n);me.from_pydata([(v[0],-v[2],v[1]) for v in s.V],[],s.F);[me.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m)) for m in mats];me.polygons.foreach_set('material_index',s.M);me.shade_smooth()
        uv=me.uv_layers.new(name='UVMap');li=np.empty(len(me.loops),np.int32);me.loops.foreach_get('vertex_index',li);uv.data.foreach_set('uv',np.array(s.U,np.float32)[li].ravel());ca=me.color_attributes.new('Color','FLOAT_COLOR','POINT');ca.data.foreach_set('color',np.array(s.C,np.float32).ravel())
        o=bpy.data.objects.new(n,me);bpy.context.collection.objects.link(o);print(n,'faces',len(s.F));return o
def tree(n,seed,h,r,mats,depth=4,spread=.62,twig=1.1,crown=.32,leafy=0,low=0.,sides=9,nb=(9,5,4,0),tw=3,curve=.16,uvs=1.2):
    g=np.random.default_rng(seed);m=Mesh()
    def branch(p,d,L,r0,lv,sw):
        k=[9,6,5,4][min(lv,3)];pts=[p];rad=[r0*(1.55 if lv==0 else 1)];q=np.array(p,float);v=np.array(d,float)
        for i in range(k):
            v=v+g.normal(size=3)*curve*(1 if lv else .28);v[1]+=.09*(lv>0)-(.02 if lv>1 else 0);v/=np.linalg.norm(v);q=q+v*L/k;pts.append(q.copy());rad.append(max(r0*(1-(i+1)/k*(.62 if lv==0 else .8)),.004))
        if lv==0: rad[1]=r0*1.08
        tip=[q+v*L/k*.45,q+v*L/k*1.0+np.array([.03*L/k,0,-.04*L/k]),q+v*L/k*1.55] if lv<2 else []   # nobody has sawn the top off
        sw2=min(1,sw+.22);m.tube(pts+tip,rad+[rad[-1]*f_ for f_ in(.62,.30,.04)][:len(tip)],[sides,6,4,3][min(lv,3)],0,uvs,(sw,sw2))
        if lv<depth-1:
            c=nb[lv]
            for i in range(c):
                t=(crown if lv==0 else .25)+(1-(crown if lv==0 else .25))*(i+g.uniform(.2,.9))/c;j=min(int(t*k),k-1);f=t*k-j;b=pts[j]*(1-f)+pts[j+1]*f;dd=pts[j+1]-pts[j];dd/=np.linalg.norm(dd);a=g.uniform(0,6.28)+i*2.4;s=np.cross(dd,[math.cos(a),.2,math.sin(a)]);s/=np.linalg.norm(s);ang=spread*g.uniform(.75,1.35);nd=dd*math.cos(ang)+s*math.sin(ang);branch(b,nd,L*g.uniform(.42,.66)*(1.18-t*.55 if lv==0 else 1),max(rad[j]*g.uniform(.42,.62),.006),lv+1,sw2)
        if lv>=depth-2:
            for i in range(tw):
                j=g.integers(max(1,k-3),k+1);up=v*.7+g.normal(size=3)*.55;up/=np.linalg.norm(up);sd=np.cross(up,g.normal(size=3));sd/=np.linalg.norm(sd);s=twig*g.uniform(.7,1.3);m.card(pts[j],up,sd,s,s,1,1.);
                if leafy and g.random()<leafy: m.card(pts[j],-up*.4+np.array([0,-.5,0]),sd,s*.9,s*.9,2,1.,bend=.2)
    branch(np.array([0,-.3,0]),(g.normal()*.03,1,g.normal()*.03),h,r,0,low);return m.obj(n,mats),m
def cedar():
    g=np.random.default_rng(5);m=Mesh();h=7.5;m.tube([(0,-.2,0),(.05,3,0),(0,h,.05)],[.16,.1,.015],7,0,1.2,(0,.5))
    for i in range(150): t=(i/150)**.85;y=.25+t*(h-.5);a=i*2.399;R=(1-t)**.75*1.55+.12;d=np.array([math.cos(a),.42+t*.6,math.sin(a)]);d/=np.linalg.norm(d);s=np.cross(d,[0,1,0]);s/=np.linalg.norm(s);tilt=g.uniform(-.7,.7);s=s*math.cos(tilt)+np.cross(d,s)*math.sin(tilt);m.card((0,y,0),d,s,R*1.05,R*1.25,1,.5+.4*t)
    return m.obj('cedar',['bark_cedar','needles'])
def cotton():
    o,m=tree('cottonwood',21,23,1.02,['bark_big','twigs','leaf_yellow'],depth=5,spread=.72,twig=1.5,crown=.2,leafy=.5,sides=16,nb=(9,6,4,2),tw=1,curve=.2,uvs=2.2);g=np.random.default_rng(2);r=Mesh()
    for i in range(9):   # buttress roots
        a=i/9*6.28+g.normal()*.15;d=np.array([math.cos(a),0,math.sin(a)]);p=[d*.55+np.array([0,1.7,0]),d*1.0+np.array([0,.95,0]),d*1.55+np.array([0,.5,0])];q=d*1.55
        for k in range(4): d=d+g.normal(size=3)*np.array([.3,0,.3]);d/=np.linalg.norm(d);q=q+d*.75;p.append(q+np.array([0,.42-.13*k,0]))
        r.tube(p,[.42,.38,.3,.22,.16,.1,.04],8,0,2.2)
    return [o,r.obj('cotton_roots',['bark_big'])]
def spruce(shy=lambda p:False):
    """The tall blue spruce at the edge of the drive: it leans, it is bare to well over your head, and only the top is still thick."""
    g=np.random.default_rng(14);m=Mesh();H_=15.5;ax=lambda t:np.array([5.4*t+.25*math.sin(t*3.1),H_*t,.22*math.sin(t*3)]);ts=np.linspace(0,1,14);m.tube([ax(t) if t else np.array([0,-.3,0]) for t in ts],[.30*(1-t)**.8+.02 for t in ts],10,0,1.1,(0,.45))
    for i in range(140):
        t=.23+.76*(i/140)**.9;p=ax(t);a=i*2.399+g.normal()*.2;L=(3.3*(1-t)**.5+.55)*g.uniform(.75,1.1);dn=(-.42 if t<.45 else -.18 if t<.7 else .15)+g.normal()*.08;pts=[p];d=np.array([math.cos(a),dn*.4,math.sin(a)]);q=p.copy()
        for k in range(5):
            d=d+np.array([0,(dn*.35 if k<3 else .16),0])+g.normal(size=3)*.06;d/=np.linalg.norm(d);e=q+d*L/5
            if e[1]<2.6 or shy(e): break   # it gives way to its neighbour
            q=e;pts.append(q.copy())
        if len(pts)<2: continue
        m.tube(pts,[.045*(1-t*.6)*(1-j/6) for j in range(len(pts))],4,0,.8,(.2+.3*t,.75))
        dens=np.clip((t-.36)/.30,0,1)
        for j in range(1,len(pts)):
            for s in(1,-1):
                sd=np.cross(d,[0,1,0]);sd/=np.linalg.norm(sd)+1e-9
                if g.random()<dens*1.0+.10:
                    for q_ in(0,.5): up=d*g.uniform(.5,.9)+sd*s*g.uniform(.45,.8)+np.array([0,g.uniform(-.38,-.02),0]);up/=np.linalg.norm(up);w_=np.cross(up,[.1,1,.1]);w_=w_/np.linalg.norm(w_)+np.array([0,g.uniform(-.6,.6),0]);m.card(pts[j]*(1-q_)+pts[j-1]*q_,up,w_/np.linalg.norm(w_),.34,.62+.25*(1-t),1,.7)
                elif g.random()<.75: up=d*.4+sd*s*.8+np.array([0,-.55,0]);up/=np.linalg.norm(up);m.card(pts[j],up,np.cross(up,g.normal(size=3))/np.linalg.norm(np.cross(up,g.normal(size=3)))*1.,.7,.7,2,.7)
    return m.obj('spruce',['bark','needles_blue','twigs'])
PERCH=[]
def snag():
    """The dead tree the vultures use."""
    g=np.random.default_rng(23);m=Mesh();P=[np.array(p,float) for p in((0,-.4,0),(.05,2.5,.1),(.3,5.2,.0),(.35,7.6,-.15),(.9,9.6,-.1),(1.15,11.4,.1),(1.9,12.9,.2))];m.tube(P,[.36,.29,.25,.21,.17,.13,.09],10,0,1.3,(0,.12))
    def limb(p,d,L,r,lv):
        q=np.array(p,float);v=np.array(d,float);pts=[q.copy()];n=6
        for i in range(n): v=v+g.normal(size=3)*.30+np.array([0,.10,0]);v/=np.linalg.norm(v);q=q+v*L/n;pts.append(q.copy())
        m.tube(pts,[r*(1-i/(n+.6)) for i in range(n+1)],5 if lv else 7,0,1.,(.15,.35))
        if lv==0: PERCH.append([round(float(c),2) for c in pts[4]+np.array([0,r*.35,0])])
        if lv<2:
            for i in range(4 if lv==0 else 2): j=g.integers(2,n+1);w=v*.5+g.normal(size=3)*.8;limb(pts[j],w/np.linalg.norm(w),L*.5,r*.45,lv+1)
        else:
            for i in range(2): up=v+g.normal(size=3)*.4;up/=np.linalg.norm(up);sd=np.cross(up,g.normal(size=3));m.card(pts[-1-i],up,sd/np.linalg.norm(sd),.9,.9,1,.6)
    for j,d,L,r in((3,(-.9,.5,.3),2.6,.10),(4,(.9,.25,-.4),3.1,.12),(4,(-.5,.6,-.8),2.3,.09),(5,(-.9,.35,.2),2.4,.09),(6,(.8,.5,.1),2.0,.07),(6,(-.3,.9,.4),1.7,.06)): limb(P[j],d,L,r,0)
    m.tube([P[2],P[2]+[-.5,.5,.1],P[2]+[-.7,1.1,.1]],[.13,.10,.05],6,0,1.,(0,.1));return m.obj('snag',['bark','twigs'])
def cornm():
    o=[]
    for s in range(3):
        g=np.random.default_rng(40+s);m=Mesh();h=2.15+g.uniform(-.15,.2);lean=g.normal(size=2)*.12;P=[(lean[0]*t*t,h*t,lean[1]*t*t) for t in np.linspace(0,1,6)];m.tube(P,[.017,.016,.014,.012,.009,.004],5,0,.4,(0,.7))
        for i in range(9):
            t=.12+i*.092;a=i*3.14+g.normal()*.5;b=np.array([lean[0]*t*t,h*t,lean[1]*t*t]);d=np.array([math.cos(a),0,math.sin(a)]);sd=np.array([-d[2],0,d[0]]);L=g.uniform(.5,.85);v0=len(m.V);dr=g.uniform(.9,1.7);tw_=g.uniform(-1.2,1.2)
            for k in range(6):
                u=k/5;q=b+d*L*(u*(1-.32*u*dr*.6))+np.array([0,.32*u*L-dr*.72*u*u*L,0]);w=.042*(1-u**2.4)*(.65+.8*min(u*4,1));ss=sd*math.cos(tw_*u)+np.array([0,math.sin(tw_*u),0]);
                for e_ in(-1,1): m.V.append(q+ss*w*e_);m.U.append(((e_+1)/2,u));m.C.append((t*.7+u*.4,1,1,1))
            for k in range(5): q=v0+k*2;m.F.append((q,q+1,q+3,q+2));m.M.append(1)
        if g.random()<.8: b=np.array([lean[0]*.25,h*.47,lean[1]*.25]);m.tube([b,b+[.06,.02,.02],b+[.1,-.12,.03],b+[.11,-.24,.03]],[.012,.03,.027,.004],6,1,.3,(.3,.4))
        for k in range(6): a=k*1.05;m.tube([(lean[0],h-.05,lean[1]),(lean[0]+.09*math.cos(a),h+.13,lean[1]+.09*math.sin(a)),(lean[0]+.17*math.cos(a),h+.12,lean[1]+.17*math.sin(a))],[.003,.003,.002],3,1,.3,(.8,1))
        o.append(m.obj(f'corn_{s}',['corn_stalk','corn_leaf']))
    return o
def grassm():
    o=[]
    for n,(c,h,w,sp,dr) in {'grass_short':(26,.13,.006,.22,.5),'grass_tall':(30,.72,.007,.3,.55),'weed':(16,1.05,.006,.22,.35)}.items():
        g=np.random.default_rng(len(n));m=Mesh()
        for i in range(c):
            a=g.uniform(0,6.28);r=sp*math.sqrt(g.random());b=np.array([r*math.cos(a),-.01,r*math.sin(a)]);f=g.uniform(0,6.28);d=np.array([math.cos(f),0,math.sin(f)]);s=np.array([-d[2],0,d[0]]);H_=h*g.uniform(.55,1.25);v=len(m.V);bd=dr*g.uniform(.3,1.4);tn=g.uniform(0,1)
            for k in range(3): u=k/2.;q=b+d*H_*bd*u*u*.8+np.array([0,H_*u*(1-.25*bd*u),0]);[ (m.V.append(q+s*w*(1-u*.55)*e_),m.U.append(((e_+1)/2,u)),m.C.append((u,tn,1,1))) for e_ in(-1,1)]
            q=b+d*H_*bd*1.35+np.array([0,H_*(1.18-.45*bd),0]);m.V.append(q);m.U.append((.5,1));m.C.append((1,tn,1,1))
            m.F+=[(v,v+1,v+3,v+2),(v+2,v+3,v+5,v+4),(v+4,v+5,v+6)];m.M+=[0]*3
        o.append(m.obj(n,['grass']))
    m=Mesh();g=np.random.default_rng(3)
    for i in range(9): a=g.uniform(0,6.28);r=.5*math.sqrt(g.random());y=g.uniform(.008,.035);d=np.array([math.cos(a*3),g.normal()*.2,math.sin(a*3)]);s=np.cross(d,[0,1,0]);m.card((r*math.cos(a),y,r*math.sin(a)),d,s,.085,.085,0,0,uv=(.0,.0,.5,.5) if i%2 else (.5,.0,1.,.5),bend=.3)
    o.append(m.obj('leaf_litter',['leaf_ground']));return o
def hedge(n='hedge',cnt=420,sz=.3):
    g=np.random.default_rng(9);m=Mesh();q=[]
    for i in range(cnt):
        a=g.uniform(0,6.28);u=g.uniform(0,1);y=u*1.0;rx=.5*(1-.35*max(0,u-.55)/.45);p=np.array([math.cos(a)*rx,y,math.sin(a)*rx]) if u<.9 else np.array([g.uniform(-.36,.36),1.,g.uniform(-.36,.36)]);nn=np.array([math.cos(a),.35 if u<.9 else 2.2,math.sin(a)]);nn/=np.linalg.norm(nn);s=np.cross(nn,g.normal(size=3));s/=np.linalg.norm(s);m.card(p-nn*.12*sz/.3,nn,s,sz,sz,0,.25)
    m.tube([(0,0,0),(0,.5,0),(0,.93,0)],[.44,.44,.28],10,1);return m.obj(n,['hedge_leaf','hedge_core'])
def textures():
    S=2048;g=np.random.default_rng(6)
    def fin(im,n,s=1024): im=im.resize((s,s),Image.LANCZOS);a=np.asarray(im).astype(float);al=a[...,3:]/255;b=np.asarray(im.filter(ImageFilter.GaussianBlur(9))).astype(float);bl=b[...,:3]/np.maximum(b[...,3:]/255,.02);rgb=np.where(al>.02,a[...,:3],np.clip(bl,0,255));Image.fromarray(np.concatenate([rgb,a[...,3:]],-1).astype('uint8')).save(TX+n+'.png')
    def twig(d,x,y,a,L,w,lv,tips,c):
        n=7
        for i in range(n):
            a+=g.normal()*.11;x2,y2=x+math.cos(a)*L/n,y-math.sin(a)*L/n;v=int(g.integers(-9,9));d.line((x,y,x2,y2),fill=(c[0]+v,c[1]+v,c[2]+v,255),width=max(2,int(w)));x,y=x2,y2;w*=.9
            if lv<3 and i>0 and g.random()<.85: twig(d,x,y,a+g.choice([-1,1])*g.uniform(.4,.85),L*g.uniform(.38,.6),w*.6,lv+1,tips,c)
        tips.append((x,y,a))
    im=Image.new('RGBA',(S,S),(0,0,0,0));d=ImageDraw.Draw(im);t=[];twig(d,S/2,S-4,math.pi/2,S*.86,17,0,t,(74,64,55));fin(im,'twigs')
    def leaf(d,x,y,a,s,c,kind):
        if kind=='delta': P=[(0,-.05),(.42,-.02),(.5,.16),(.3,.5),(.08,.86),(0,1.05),(-.08,.86),(-.3,.5),(-.5,.16),(-.42,-.02)]
        elif kind=='maple': P=[(0,0),(.2,.1),(.52,.02),(.42,.22),(.72,.42),(.46,.46),(.5,.62),(.24,.56),(.16,.78),(0,1.08),(-.16,.78),(-.24,.56),(-.5,.62),(-.46,.46),(-.72,.42),(-.42,.22),(-.52,.02),(-.2,.1)]
        elif kind=='box': P=[(0,0),(.3,.25),(.36,.55),(.2,.9),(0,1),(-.2,.9),(-.36,.55),(-.3,.25)]
        ca,sa=math.cos(a),math.sin(a);fl=g.uniform(.45,1);Q=[(x+s*(px*fl*sa+py*ca),y-s*(-px*fl*ca+py*sa)) for px,py in P];d.polygon(Q,fill=(*c,255));e=(x+s*.98*ca,y-s*.98*sa);dk=tuple(int(q*.68) for q in c);d.line((x,y,*e),fill=(*dk,255),width=max(2,int(s*.035)))
        for f in(.25,.45,.65):
            for sg in(1,-1): bx,by_=x+s*f*ca,y-s*f*sa;d.line((bx,by_,bx+s*.26*math.cos(a+sg*.8),by_-s*.26*math.sin(a+sg*.8)),fill=(*dk,255),width=max(1,int(s*.02)))
    def foliage(n,kind,cols,cnt,s0,bare=False):
        im=Image.new('RGBA',(S,S),(0,0,0,0));d=ImageDraw.Draw(im);t=[];twig(d,S/2,S-4,math.pi/2,S*.8,14,0,t,(66,56,44));g.shuffle(t)
        for x,y,a in t[:cnt]:
            for _ in range(int(g.integers(1,4))): c=np.array(cols[g.integers(len(cols))])*g.uniform(.72,1.15);leaf(d,x+g.normal()*18,y+g.normal()*18,a+g.normal()*.9,s0*g.uniform(.7,1.25),tuple(int(min(255,q)) for q in c),kind)
        fin(im,n)
    foliage('leaf_yellow','delta',[(150,128,38),(118,118,48),(92,104,46),(134,96,34)],60,150);foliage('leaf_red','maple',[(150,22,16),(178,34,18),(122,14,16),(160,58,22)],150,150);foliage('hedge_leaf','box',[(38,58,30),(30,48,26),(48,70,34),(24,40,24)],300,92)
    im=Image.new('RGBA',(S,S),(0,0,0,0));d=ImageDraw.Draw(im)
    def nd(x,y,a,L,w,lv):
        for i in range(16):
            a+=g.normal()*.05;x2,y2=x+math.cos(a)*L/16,y-math.sin(a)*L/16;d.line((x,y,x2,y2),fill=(58,46,32,255),width=max(2,int(w)));x,y=x2,y2;w*=.93
            for sg in(1,-1):
                if lv<2 and g.random()<.62: nd(x,y,a+sg*g.uniform(.5,.8),L*(.42 if lv==0 else .34)*(1-i/22),w*.5,lv+1)
                for _ in range(2): q=a+sg*g.uniform(.3,.9);l=g.uniform(26,50);k=g.uniform(.7,1.2);d.line((x,y,x+math.cos(q)*l,y-math.sin(q)*l),fill=(int(40*k),int(54*k),int(34*k),255),width=7)
    nd(S/2,S-4,math.pi/2,S*.88,16,0);fin(im,'needles')
    im=Image.new('RGBA',(S,S),(0,0,0,0));d=ImageDraw.Draw(im)
    for i,(k,c) in enumerate((('delta',(146,112,44)),('delta',(112,78,40)),('maple',(120,50,26)),('delta',(156,136,64)))): leaf(d,(i%2+.5)*S/2,(i//2+.96)*S/2,math.pi/2,S*.40,c,k)
    fin(im,'leaf_ground',512)
    foliage('leaf_tan','delta',[(186,150,108),(170,132,92),(200,168,128),(152,118,84)],90,118)
    im=Image.new('RGBA',(S//2,S),(0,0,0,0));d=ImageDraw.Draw(im);c_=S//4;d.line((c_,S-4,c_,24),fill=(66,58,34,255),width=12)
    for i in range(44):   # one frond of Christmas fern, green all winter
        y=S-60-i*44;l=(c_-26)*min(1,.35+i*.09)*(1-max(0,i-9)/36.)**.8
        for sg in(1,-1): k=g.uniform(.8,1.12);x1=c_+sg*l;d.polygon([(c_,y+17),(c_+sg*l*.3,y+15),(c_+sg*l*.75,y+2),(x1,y-16),(c_+sg*l*.7,y-20),(c_+sg*l*.2,y-15),(c_,y-12)],fill=(int(44*k),int(66*k),int(34*k),255));d.line((c_,y+2,c_+sg*l*.9,y-11),fill=(30,46,24,255),width=3)
    fin(im,'frond',512)
def wtree(n,seed,h,r,lo=False,crown=.44,nb=11,dead=False):
    """A woodland tree: a tall clean trunk flared and fluted at the foot, a few snapped limbs, and a crown a long way up."""
    g=np.random.default_rng(seed);m=Mesh();S_=6 if lo else 12;ys=[-.35,.0,.28,.75,1.6,3.2,5.6,8.6,12.,15.5,19.,24.] if not lo else [-.35,.4,3.5,8.,13.,24.];ys=[y for y in ys if y<h*.86]+[h*.90,h*.96,h];bx,bz=g.normal(size=2)*.5;ph=g.uniform(0,6.28);fl=int(g.integers(4,7));ax=lambda y:np.array([bx*math.sin(y/h*2.6)*.9+.10*math.sin(y*.7+ph),y,bz*math.sin(y/h*2.2)*.9+.10*math.cos(y*.6+ph)])
    R=lambda y:r*((1-max(y,0)/h)**.72*.80+.20*(1-sm(.62,1.,max(y,0)/h)**1.5)+.006)*(1+.62*math.exp(-max(y,0)/.42));b=len(m.V);rep=max(1,round(r*6.28/.95))
    for j,y in enumerate(ys):
        c=ax(y) if y>0 else ax(0)+np.array([0,y,0]);f=(0 if lo else .30*math.exp(-max(y,0)/.5)+.045*math.exp(-max(y,0)/5))
        for k in range(S_+1): a=2*math.pi*k/S_;q=R(y)*(1+f*math.cos(fl*a+ph)+.5*f*math.cos((fl+2)*a+ph*2));m.V.append(c+np.array([math.cos(a)*q,0,math.sin(a)*q]));m.U.append((k/S_*rep,y/.95));m.C.append((min(1,max(0,y/h-.35)*.5),1,1,1))
    for j in range(len(ys)-1):
        for k in range(S_): q=b+j*(S_+1)+k;m.F.append((q,q+S_+1,q+S_+2,q+1));m.M.append(0)
    def limb(p,d,L,r0,lv,sw):
        k=4 if lv==0 else 3;pts=[np.array(p)];rad=[r0];q=np.array(p,float);v=np.array(d,float)
        for i in range(k): v=v+g.normal(size=3)*(.17 if not dead else .26);v[1]+=.10 if not dead else .02;v/=np.linalg.norm(v);q=q+v*L/k;pts.append(q.copy());rad.append(max(r0*(1-(i+1)/k*.78),.006))
        m.tube(pts,rad,(3 if lo else 5) if lv==0 else 3,0,1.,(sw,sw+.25))
        if lv==0 and not lo:
            for i in range(3 if not dead else 2): j=int(g.integers(1,k+1));a=g.normal(size=3);a[1]=abs(a[1])*.7;w=v*.75+a*.62;limb(pts[j],w/np.linalg.norm(w),L*g.uniform(.38,.6),max(rad[j]*.55,.008),1,sw+.2)
        if not dead and (lv==1 or lo or g.random()<.6):
            for i in range(2 if lo else 1): up=v*.8+g.normal(size=3)*.45;up/=np.linalg.norm(up);sd=np.cross(up,g.normal(size=3));z=(4.6 if lo else 2.5)*g.uniform(.8,1.25);m.card(pts[-1-i],up,sd/np.linalg.norm(sd),z,z,1,.9)
    for i in range((7 if lo else nb) if not dead else 5):
        t=crown+(1-crown)*((i+g.uniform(.1,.9))/(7 if lo else nb))**.85;y=t*h*.97;a=i*2.399+g.normal()*.3;up=.35+t*.75;d=np.array([math.cos(a),up,math.sin(a)]);limb(ax(y),d/np.linalg.norm(d),h*(.30-.17*t)*g.uniform(.8,1.25),R(y)*g.uniform(.42,.6),0,.3+.3*t)
    if not lo:
        for i in range(4):   # limbs that broke off years ago
            y=g.uniform(2.4,h*.42);a=g.uniform(0,6.28);d=np.array([math.cos(a),g.uniform(-.15,.5),math.sin(a)]);d/=np.linalg.norm(d);p=ax(y)+d*R(y)*.7;L=g.uniform(.25,1.1);m.tube([p,p+d*L*.6,p+d*L+np.array([0,g.normal()*.08,0])],[R(y)*.24,R(y)*.17,R(y)*.07],5,0,.7,(.02,.04))
    return m.obj(n,['bark','twigs'])
def stub(n,seed,h,r):
    """A trunk snapped off about as high as a person, with a splintered top. In fog it is a person."""
    g=np.random.default_rng(seed);m=Mesh();S_=11;ph=g.uniform(0,6.28);ys=[-.3,0,.3,.8,h*.55,h*.82,h];b=len(m.V);sx,sz=g.normal(size=2)*.10
    for j,y in enumerate(ys):
        t=max(y,0)/h;w=r*(1+.5*math.exp(-max(y,0)/.35))*(1.-.12*math.sin(t*3.0)-.34*sm(.74,.86,t)+.16*sm(.86,1.,t))
        for k in range(S_+1): a=2*math.pi*k/S_;q=w*(1+.16*math.cos(3*a+ph+y)+.07*math.cos(5*a+ph));top=(g.uniform(-.02,.34) if j==len(ys)-1 and k<S_ else 0);m.V.append(np.array([math.cos(a)*q+sx*y,y+top,math.sin(a)*q+sz*y]));m.U.append((k/S_*3,y/.9));m.C.append((0,1,1,1))
        if j==len(ys)-1: m.V[-1]=m.V[-1-S_].copy()
    for j in range(len(ys)-1):
        for k in range(S_): q=b+j*(S_+1)+k;m.F.append((q,q+S_+1,q+S_+2,q+1));m.M.append(0)
    c=len(m.V);m.V.append(np.array([sx*h,h-.16,sz*h]));m.U.append((.5,.5));m.C.append((0,1,1,1));e=b+(len(ys)-1)*(S_+1)
    for k in range(S_): m.F.append((e+k,c,e+k+1));m.M.append(0)
    for i in range(2): a=ph+i*3.0+g.normal()*.3;y=h*.70;d=np.array([math.cos(a),-.75,math.sin(a)]);p=np.array([sx*y,y,sz*y])+d*r*.6;m.tube([p,p+d*.34,p+d*.62+np.array([0,-.12,0])],[.055,.042,.018],5,0,.7,(0,0))
    return m.obj(n,['bark'])
def beech():
    """A young beech. It keeps its leaves all winter, pale as paper, and they rattle."""
    g=np.random.default_rng(61);m=Mesh();h=4.6;P=[np.array([.10*math.sin(t*3),h*t,.08*math.cos(t*4)]) for t in np.linspace(0,1,7)];P[0][1]=-.15;m.tube(P,[.036,.032,.028,.022,.016,.010,.004],6,0,.8,(0,.5))
    for i in range(15):
        t=.20+.78*i/15;p=np.array([.10*math.sin(t*3),h*t,.08*math.cos(t*4)]);a=i*2.399+g.normal()*.25;L=(1.45*(1-t)+.35)*g.uniform(.8,1.15);d=np.array([math.cos(a),.16+t*.5,math.sin(a)]);d/=np.linalg.norm(d);q=p+d*L*.55+[0,.02,0];e=p+d*L+[0,-.03,0];m.tube([p,q,e],[.012*(1.3-t),.008,.003],3,0,.6,(.3,.7));sd=np.cross(d,[0,1,0]);sd/=np.linalg.norm(sd)
        for k in range(4):
            c=p+d*L*(.24+.25*k);q_=g.uniform(-1.25,1.25);w=sd*math.cos(q_)+np.array([0,math.sin(q_),0]);u=d*.8+g.normal(size=3)*.35+np.array([0,-.22,0]);u/=np.linalg.norm(u);w=w-u*np.dot(w,u);w/=np.linalg.norm(w);z_=g.uniform(.40,.58)*(1.25-t*.5);m.card(c,u,w,z_,z_,1,.9,bend=-.15)
    return m.obj('beech',['bark_grey','leaf_tan'])
def pole():
    g=np.random.default_rng(71);m=Mesh();h=9.;P=[np.array([.22*math.sin(t*2.4),h*t,.16*math.sin(t*3.3)]) for t in np.linspace(0,1,7)];P[0][1]=-.2;m.tube(P,[.066,.060,.052,.044,.034,.022,.006],6,0,.8,(0,.6))
    for i in range(7): t=.45+.5*i/7;p=np.array([.22*math.sin(t*2.4),h*t,.16*math.sin(t*3.3)]);a=i*2.4;d=np.array([math.cos(a),.8,math.sin(a)]);d/=np.linalg.norm(d);m.tube([p,p+d*.7],[.014,.004],3,0,.6,(.5,.8));m.card(p+d*.5,d,np.cross(d,[.3,1,.2])/np.linalg.norm(np.cross(d,[.3,1,.2])),1.1,1.1,1,.9)
    return m.obj('pole',['bark_grey','twigs'])
def under():
    """What grows, hangs and lies between the trunks."""
    o=[];g=np.random.default_rng(81)
    for v in range(2):
        m=Mesh()
        for i in range(3):
            a=g.uniform(0,6.28);h=g.uniform(1.2,2.5);p=np.array([g.normal()*.18,-.05,g.normal()*.18]);l=np.array([math.cos(a),0,math.sin(a)])*g.uniform(.1,.5);P=[p,p+l*.25+[0,h*.4,0],p+l*.6+[0,h*.75,0],p+l+[0,h,0]];m.tube(P,[.011,.009,.006,.003],3,0,.5,(0,.6))
            for k in range(3): d=np.array([math.cos(a+k*2.1),.9,math.sin(a+k*2.1)]);d/=np.linalg.norm(d);sd=np.cross(d,g.normal(size=3));m.card(P[1+k%3],d,sd/np.linalg.norm(sd),.85,.85,1,.8)
        o.append(m.obj(f'sapling_{v}',['bark_grey','twigs']))
    for v in range(2):
        m=Mesh()
        for i in range(9):
            a=g.uniform(0,6.28);L=g.uniform(.7,1.7);H_=g.uniform(.5,1.15);p=np.array([g.normal()*.3,-.03,g.normal()*.3]);d=np.array([math.cos(a),0,math.sin(a)]);m.tube([p+d*L*t+np.array([0,H_*4*t*(1-t)*(1-.25*t)+.02,0]) for t in(0,.2,.45,.7,1.)],[.009,.008,.007,.005,.003],3,0,.4,(0,.5))
            for k in range(2): t=g.uniform(.25,.9);q=p+d*L*t+np.array([0,H_*4*t*(1-t)*(1-.25*t),0]);u=g.normal(size=3);u/=np.linalg.norm(u);sd=np.cross(u,g.normal(size=3));m.card(q,u,sd/np.linalg.norm(sd),.26,.26,1,.6)
        o.append(m.obj(f'bramble_{v}',['cane','leaf_brown']))
    m=Mesh()
    for i in range(11):
        a=i/11*6.28+g.normal()*.2;L=g.uniform(.42,.66);d=np.array([math.cos(a),0,math.sin(a)]);sd=np.array([-d[2],0,d[0]]);b=len(m.V)
        for j in range(4): t=j/3;q=d*L*(.10+.90*t)+np.array([0,.06+L*(.95*t-.98*t*t),0]);[(m.V.append(q+sd*.085*e_),m.U.append(((e_+1)/2,t)),m.C.append((t*.5,1,1,1))) for e_ in(-1,1)]
        for j in range(3): q=b+j*2;m.F.append((q,q+1,q+3,q+2));m.M.append(0)
    o.append(m.obj('fern',['frond']))
    for v in range(2):   # fallen limbs
        m=Mesh();L=g.uniform(1.8,3.0);P=[np.array([L*(t-.5),.05+.05*math.sin(t*5+v),.22*math.sin(t*3.5+v)]) for t in np.linspace(0,1,6)];m.tube(P,[.060,.054,.046,.036,.024,.010],6,0,.7,(0,0))
        for i in range(4): t=.25+i*.18;p=P[int(t*5)];a=(1 if i%2 else -1)*g.uniform(.5,1.1);d=np.array([math.cos(a),g.uniform(.05,.45),math.sin(a)]);l=g.uniform(.4,.95);m.tube([p,p+d*l*.5,p+d*l+[0,-.10,0]],[.024,.016,.005],4,0,.7,(0,.02))
        o.append(m.obj(f'stick_{v}',['bark']))
    for v in range(2):   # wild grape, as thick as a wrist, from the ground to the crowns
        m=Mesh();h=13.+v*3;ph=g.uniform(0,6);P=[]
        for t in np.linspace(0,1,17): P.append(np.array([.55*math.sin(t*7+ph)*(1-t*.3)+1.3*t,-.1+h*t-(1.1*math.exp(-((t-.16)/.07)**2) if v else 0),.45*math.cos(t*5+ph)*(1-t*.4)]))
        m.tube(P,[.045-.022*i/16 for i in range(17)],5,0,.5,(0,.25));Q=[p+np.array([.10*math.sin(i*1.1),0,.10*math.cos(i*1.1)]) for i,p in enumerate(P[:12])];m.tube(Q,[.020]*12,4,0,.5,(0,.2));o.append(m.obj(f'vine_{v}',['cane']))
    return o
def overhang():
    """The tree over the fire pit: one heavy low limb reaching out toward the house."""
    g=np.random.default_rng(91);m=Mesh();h=17.;ax=lambda y:np.array([-.05*y-.25*math.sin(y*.25),y,.055*y+.12*math.sin(y*.5)]);ys=[-.4,0,.3,.8,1.6,2.8,4.2,6.2,8.6,11.2,14.,h];S_=14;r=.46;b=len(m.V);R=lambda y:r*((1-max(y,0)/h)**.7*.82+.18)*(1+.75*math.exp(-max(y,0)/.5))
    for y in ys:
        c=ax(max(y,0))+np.array([0,min(y,0),0]);f=.30*math.exp(-max(y,0)/.6)+.06
        for k in range(S_+1): a=2*math.pi*k/S_;q=R(y)*(1+f*math.cos(5*a+1.)+.4*f*math.cos(7*a));m.V.append(c+np.array([math.cos(a)*q,0,math.sin(a)*q]));m.U.append((k/S_*3,y/.95));m.C.append((max(0,y/h-.4)*.4,1,1,1))
    for j in range(len(ys)-1):
        for k in range(S_): q=b+j*(S_+1)+k;m.F.append((q,q+S_+1,q+S_+2,q+1));m.M.append(0)
    def limb(p,d,L,r0,lv,sw,lift=.10,wob=.16):
        k=[9,5,4,3][lv];pts=[np.array(p,float)];rad=[r0];q=pts[0].copy();v=np.array(d,float)
        for i in range(k): v=v+g.normal(size=3)*wob*(.6 if lv==0 else 1);v[1]+=lift*(1 if i>k*.55 else -.25) if lv==0 else .05;v/=np.linalg.norm(v);q=q+v*L/k;pts.append(q.copy());rad.append(max(r0*(1-(i+1)/k*.80),.007))
        m.tube(pts,rad,[9,6,4,3][lv],0,1.,(sw,min(1,sw+.25)))
        if lv<3:
            for i in range([8,4,2][lv]):
                j=int(g.integers(max(1,k//4),k+1));a=g.normal(size=3);a[1]=a[1]*.5+(.1 if lv else -.05);w=v*.55+a*.75;limb(pts[j],w/np.linalg.norm(w),L*g.uniform(.28,.5),max(rad[j]*.55,.008),lv+1,sw+.2)
        if lv>=2:
            for i in range(2): up=v*.7+g.normal(size=3)*.5+np.array([0,-.15,0]);up/=np.linalg.norm(up);sd=np.cross(up,g.normal(size=3));z=g.uniform(.9,1.5);m.card(pts[-1-i],up,sd/np.linalg.norm(sd),z,z,1,.9)
            if g.random()<.5: up=np.array([g.normal()*.4,-1.,g.normal()*.4]);up/=np.linalg.norm(up);sd=np.cross(up,g.normal(size=3));m.card(pts[-1],up,sd/np.linalg.norm(sd),.8,.8,2,1.,bend=.2)
    limb(ax(3.3)+np.array([-.1,0,.25]),(-.42,.16,.90),8.2,.235,0,.02,.13,.07);limb(ax(5.2),(.85,.5,.2),6.,.17,0,.1)
    for i in range(8): y=6.5+i*1.25;a=i*2.399+.6;d=np.array([math.cos(a),.75+i*.05,math.sin(a)]);limb(ax(y),d/np.linalg.norm(d),5.4-.35*i,R(y)*.55,1,.25)
    for i in range(8):
        a=i/8*6.28+g.normal()*.2;d=np.array([math.cos(a),0,math.sin(a)]);p=[d*.34+[0,.75,0],d*.62+[0,.32,0]];q=d*.62
        for k in range(4): d=d+g.normal(size=3)*np.array([.35,0,.35]);d/=np.linalg.norm(d);q=q+d*.48;p.append(q+np.array([0,.17-.075*k,0]))
        m.tube(p,[.20,.17,.13,.09,.06,.025],6,0,.95)
    return m.obj('overhang',['bark','twigs','leaf_brown'])
def scanrock(n,src,size,tris,flat=False):
    """A scanned stone, thinned out and scaled; its surface comes from our own limestone."""
    old=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=src);ms=[o for o in bpy.data.objects if o not in old and o.type=='MESH'];bpy.context.view_layer.update();o=ms[0];M=o.matrix_world.copy();o.parent=None;o.data.transform(M);o.matrix_world=bpy.data.objects[0].matrix_world.__class__()
    [bpy.data.objects.remove(q) for q in list(bpy.data.objects) if q not in old and q!=o];bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o;f=sum(len(p.vertices)-2 for p in o.data.polygons)
    for t,kw in(('WELD',dict(merge_threshold=1e-4)),('DECIMATE',dict(ratio=min(1,tris/f)))): m=o.modifiers.new('m',t);[setattr(m,a,b) for a,b in kw.items()];bpy.ops.object.modifier_apply(modifier=m.name)
    v=np.array([q.co for q in o.data.vertices]);d=v.max(0)-v.min(0);a=np.argsort(-d) if flat else np.array([0,1,2]);v=v[:,a];d=d[a];v=(v-(v.max(0)+v.min(0))/2)/d*np.array(size);v[:,2]+=size[2]*.32;o.data.vertices.foreach_set('co',v.ravel());o.data.materials.clear();o.data.materials.append(bpy.data.materials.get('rock') or bpy.data.materials.new('rock'));o.data.shade_smooth();o.name=n;o.data.name=n
    bm=__import__('bmesh').new();bm.from_mesh(o.data);__import__('bmesh').ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(o.data);bm.free();print(n,len(o.data.polygons));return o
def fallen():
    """A tree that came down across the track, held up by its own root plate. Runs along x; you can get under it if you get down."""
    g=np.random.default_rng(97);m=Mesh();P=[np.array([x,1.50+.06*math.sin(x*.9)-.05*max(0,x),.10*math.sin(x*.6)]) for x in np.linspace(-4.2,8.6,12)];m.tube(P,[.36,.31,.29,.28,.27,.25,.23,.20,.17,.13,.09,.05],12,0,.95)
    c=P[0]
    for i in range(20):   # the root plate, standing on edge, taller than you are
        a=i*2.399+g.normal()*.2;L=g.uniform(.7,1.75)*(1.15 if math.sin(a)<0 else 1);d=np.array([-.28,math.sin(a),math.cos(a)]);d/=np.linalg.norm(d);q=c+np.array([.1,0,0]);p=[q+d*.12];v=d.copy()
        for k in range(5): v=v+g.normal(size=3)*.30;v/=np.linalg.norm(v);p.append(p[-1]+v*L/5)
        p=[np.array([w[0],max(w[1],-.1),w[2]]) for w in p];m.tube(p,[.17,.12,.085,.055,.03,.008],6,0,.9)
    for i in range(7):
        x=1.8+i*.95;j=min(int((x+4.2)/12.8*11),10);p=P[j];a=g.uniform(-.6,3.7);d=np.array([.55,math.sin(a),math.cos(a)]);d/=np.linalg.norm(d);L=g.uniform(.5,1.9);m.tube([p,p+d*L*.5,p+d*L+[0,-.1,0]],[.075,.05,.012],5,0,.8);m.card(p+d*L*.7,d,np.cross(d,[.2,1,.1])/np.linalg.norm(np.cross(d,[.2,1,.1])),1.2,1.2,1,.1)
    return m.obj('fallen',['bark','twigs'])
def hungcoat():
    """A work coat on a hook: collar, slumped shoulders, flat front, two empty sleeves."""
    g=np.random.default_rng(77);m=Mesh();A=18;R=[(-.02,.045,.035),(-.07,.075,.050),(-.13,.165,.058),(-.20,.205,.070),(-.38,.195,.085),(-.60,.200,.085),(-.80,.222,.090),(-.98,.240,.098)]
    for j,(y,rx,rz) in enumerate(R):
        t=j/(len(R)-1)
        for k in range(A+1): a=2*math.pi*k/A;f=1+t*(.11*math.cos(a*5+1.2)+.07*math.cos(a*9+.4))+.03*math.cos(a*3+j);m.V.append(np.array([math.sin(a)*rx*f,y-.03*t*math.cos(a*2+1),math.cos(a)*rz*f]));m.U.append((k/A*1.4,y*1.2));m.C.append((t*.25,1,1,1))
    for j in range(len(R)-1):
        for k in range(A): q=j*(A+1)+k;m.F.append((q,q+A+1,q+A+2,q+1));m.M.append(0)
    for s in(1,-1): m.tube([(s*.15,-.14,0),(s*.225,-.24,.01),(s*.255,-.45,.03),(s*.25,-.66,.05),(s*.245,-.80,.06)],[.070,.066,.058,.054,.056],9,0,.6,(0,.3))
    return m.obj('hung_coat',['cloth'])
def standing():   # every tree with a top to it
    o=[]
    for n,s,h,r,k in(('oak_a',3,13,.27,{}),('oak_b',12,15,.3,dict(spread=.55)),('oak_c',33,11,.22,dict(spread=.75,curve=.24))): o.append(tree(n,s,h,r,['bark','twigs','leaf_brown'],depth=4,leafy=.10,nb=(8,4,2,0),tw=2,twig=1.7,sides=7,**k)[0])
    for n,sd,h,r,k in(('oak_a_lo',3,13,.27,{}),('oak_b_lo',12,15,.3,dict(spread=.55)),('oak_c_lo',33,11,.22,dict(spread=.75,curve=.24))): o.append(tree(n,sd,h,r,['bark','twigs','leaf_brown'],depth=3,leafy=0,nb=(8,3,0,0),tw=1,twig=3.4,sides=5,**k)[0])
    o.append(tree('maple',7,6.8,.17,['bark','twigs','leaf_red'],depth=4,leafy=1.,nb=(13,6,3,0),tw=3,twig=.95,crown=.24,spread=.55)[0]);
    for n_,sd_,h_,r_,c_ in(('wood_a',101,21.,.27,.45),('wood_b',102,23.5,.36,.50),('wood_c',103,18.5,.20,.40)): o+=[wtree(n_,sd_,h_,r_,False,c_),wtree(n_+'_lo',sd_,h_,r_,True,c_)]
    return o
def plants():
    textures();clear();o=standing()
    o+=[wtree('dead',104,11.,.24,False,.5,dead=True),stub('stub_a',105,1.84,.19),stub('stub_b',106,1.66,.17),beech(),pole(),overhang(),fallen(),hungcoat(),scanrock('rock','/home/claude/art/ph_mod/namaqualand_boulder_04/namaqualand_boulder_04.gltf',(.62,.50,.44),260),scanrock('ledge','/home/claude/art/ph_mod/rock_09/rock_09.gltf',(1.75,.85,.50),300,True)]+under();o+=cotton()+[cedar(),spruce(),snag()]+cornm()+grassm()+[hedge(),hedge('hedge_lo',90,.46)];json.dump(PERCH,open(OUT+'perch.json','w'));export(OUT+'plants.glb',o)
if __name__=='__main__':
    for f in(sys.argv[1:] or['terrain','layout','plants']): globals()[f]()
