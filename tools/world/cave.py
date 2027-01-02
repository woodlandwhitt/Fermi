"""The cave under the cottonwood. One distance field for all of it (passages, rooms, bedding planes, columns, a flooded shaft and a chimney),
turned into a mesh, thinned, lit by its own shape, and cut into pieces. Writes cave.glb, cave_floor.bin and cave.json.   python3 cave.py [voxel]"""
import sys,json,struct,math,numpy as np,bpy
from numba import njit,prange
from skimage.measure import marching_cubes
A='/home/claude/fermi/game/assets/world/';VOX=float(sys.argv[1]) if len(sys.argv)>1 else .13
# x, floor, z, half width, height
TUBES=[[(0,0,1.6,.75,2.6),(0,-.2,-1,.75,3.2),(.2,-2.0,-6.6,.85,4.0),(.1,-2.45,-8.6,1.3,3.8)],
 [(0,-2.6,-15.6,1.2,2.9),(-1.6,-3.1,-18.6,.95,2.5),(-2.6,-3.5,-20.4,.9,2.0),(-2.7,-3.7,-21.6,.85,1.32),(-2.3,-4.0,-24.0,.85,1.32),(-1.8,-4.2,-25.4,1.0,2.3),(-1.3,-4.35,-27,1.4,2.8)],
 [(-.6,-4.5,-30.2,1.2,2.8),(.2,-5.0,-33.8,1.3,3.1)],[(10.8,-5.55,-54.2,1.5,3.2),(12.2,-5.8,-57.4,.8,2.8),(12.0,-6.0,-59.4,.50,2.6),(12.9,-6.2,-61.6,.48,2.6),(12.4,-6.4,-63.6,.48,2.6),(13.0,-6.6,-65.6,.56,2.7),(13.0,-6.85,-68.4,1.2,3.2)],
 [(12.9,-6.2,-61.6,.48,2.7),(15.2,-6.1,-61.2,.85,3.2)]]
ROOMS=[(0,-2.6,-12,3.2,4.7,5.2),(-1,-4.4,-28.3,3.1,3.0,3.7),(-.5,-5.2,-38,6.2,5.6,5.4),(6.5,-5.3,-41.5,6.5,6,6.4),(.5,-5.3,-48,6.1,5.6,5.0),(8.5,-5.5,-50.5,6,5.5,5.8),(13,-7,-78,9.9,10.3,11),(13,-6.95,-87.4,3.1,2.6,3.7)]
PIPES=[[(0,-3.6,-11.0,2.9),(0,-3.6,-13.2,2.9)],[(.1,-4.2,-12,2.9),(.3,-8,-12.3,2.3),(-.2,-15,-11.6,2.4),(0,-21,-12,1.6)],[(13,-6.6,-78,4.1),(13,-15,-78,3.6)],[(20.0,-4.6,-80.4,1.7),(20.7,-1.2,-81.4,1.35),(20.2,2.4,-81.0,1.25),(20.5,5.8,-81.7,1.2),(20.4,8.6,-81.6,1.3)]]
COLS=[(-2.5,-36.5,.50),(1.8,-39.4,.62),(-3.9,-41,.42),(4.3,-38.6,.45),(7.7,-39.2,.60),(10.0,-43,.55),(4.6,-43.8,.70),(-.8,-45.6,.55),(2.9,-50.0,.5),(5.2,-48.9,.55),(10.8,-49.2,.45),(8.0,-53.2,.4),(-3.3,-49,.55),(5.3,-73.4,.55),(5.6,-83.4,.65),(18.9,-70.6,.55)]
# curtains of flowstone that run from the floor to the roof: x, z, x, z, how thick
WALLS=[(3.0,-41.0,.9,-44.0,.30),(7.0,-44.2,10.2,-46.2,.32),(-3.2,-44.9,-7.0,-43.6,.3),(5.0,-35.6,6.2,-37.6,.3),(-1.2,-50.2,-.4,-53.8,.28)]
# the stream across the big room: the only way on is through it
STREAM=[(-8.,-43.2),(-3.5,-42.9),(0.,-45.2),(3.4,-46.0),(6.6,-46.9),(10.,-47.6),(15.,-47.)]
B0=np.array([-8.,-23.,-92.]);B1=np.array([25.,10.5,3.5])
segs=[]
for t in TUBES:
    for a,b in zip(t,t[1:]): segs.append(a+b)
SEG=np.array(segs,float);ROOM=np.array(ROOMS,float);PIPE=np.array([a+b for p in PIPES for a,b in zip(p,p[1:])],float);PID=np.array([i for i,p in enumerate(PIPES) for _ in p[1:]]);COL=np.array(COLS,float);WAL=np.array(WALLS,float);STR=np.array([a+b for a,b in zip(STREAM,STREAM[1:])],float)
rng=np.random.default_rng(11);PERM=np.concatenate([rng.permutation(256)]*2).astype(np.int64);GR=rng.normal(size=(256,3));GR/=np.linalg.norm(GR,axis=1)[:,None]
@njit(fastmath=True)
def noise(x,y,z):
    xi=math.floor(x);yi=math.floor(y);zi=math.floor(z);fx=x-xi;fy=y-yi;fz=z-zi;X=int(xi)&255;Y=int(yi)&255;Z=int(zi)&255
    u=fx*fx*fx*(fx*(fx*6-15)+10);v=fy*fy*fy*(fy*(fy*6-15)+10);w=fz*fz*fz*(fz*(fz*6-15)+10);r=0.
    for i in range(2):
        for j in range(2):
            for k in range(2):
                g=GR[PERM[PERM[PERM[(X+i)&255]+((Y+j)&255)]+((Z+k)&255)]];d=g[0]*(fx-i)+g[1]*(fy-j)+g[2]*(fz-k)
                r+=d*(u if i else 1-u)*(v if j else 1-v)*(w if k else 1-w)
    return r*1.5
@njit(fastmath=True)
def smin(a,b,k):
    h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25
@njit(fastmath=True)
def base(x,y,z):
    """air (negative inside), floor height, width of the place"""
    d=1e3;wf=0.;f=0.;wd=0.
    for s in range(SEG.shape[0]):
        q=SEG[s];ax=q[5]-q[0];az=q[7]-q[2];L=ax*ax+az*az;t=min(1.,max(0.,((x-q[0])*ax+(z-q[2])*az)/L));fy=q[1]+(q[6]-q[1])*t;hw=q[3]+(q[8]-q[3])*t;hh=q[4]+(q[9]-q[4])*t
        r=math.hypot(x-q[0]-ax*t,z-q[2]-az*t);cy=fy+hh*.46;b=hh*.56;e=(y-cy)/b;k=((r/hw)**2.6+abs(e)**2.6)**(1/2.6);dd=(k-1)*min(hw,b);d=smin(d,dd,.55)
        w=math.exp(-4.*max(r-hw,0.))*(1.-.55*min(1.,r/hw));w*=w;wf+=w;f+=w*fy;wd+=w*hw
    for s in range(ROOM.shape[0]):
        q=ROOM[s];b=q[5]*.62;cy=q[1]+q[5]*.38;r=math.sqrt(((x-q[0])/q[3])**2+((z-q[2])/q[4])**2);k=math.sqrt(r*r+((y-cy)/b)**2);dd=(k-1)*min(q[3],q[4],b);d=smin(d,dd,1.1)
        w=math.exp(-4.*max((r-1)*min(q[3],q[4]),0.))*(1.-.55*min(1.,r));w*=w;wf+=w;f+=w*q[1];wd+=w*1.9
    if wf<1e-9: return d,-1e3,1.
    return d,f/wf,wd/wf
@njit(fastmath=True)
def bed(x,z):   # how far down the stream has cut
    m=9.
    for s in range(STR.shape[0]): q=STR[s];ax=q[2]-q[0];az=q[3]-q[1];t=min(1.,max(0.,((x-q[0])*ax+(z-q[1])*az)/(ax*ax+az*az)));m=min(m,math.hypot(x-q[0]-ax*t,z-q[1]-az*t))
    m+=.25*noise(x*.7,8.,z*.7);return .46*math.exp(-(m/.95)**4)
@njit(fastmath=True)
def sdf(x,y,z,fine):
    d,fl,wd=base(x,y,z);am=min(.55,.27*wd);near=1.
    if fl>-500: near=min(1.,max(.0,(y-fl-.1)/1.4))
    wx=x+.5*noise(x*.31,y*.31,z*.31+9);n=noise(wx*.42,y*.5,z*.42)*1.5+.55*noise(x*1.15,y*1.35+5,z*1.15)
    # beds of limestone, a hand or two thick. The soft ones have gone back further
    v=y*1.55+.55*noise(x*.16,3.3,z*.16);i=math.floor(v);fr=v-i;hd=noise(i*.73+.37,.5,.5)*1.6;led=hd*(1-max(0.,abs(fr-.5)*2-.72)/.28*.9)
    w=d+near*(am*n*.8+min(.24,am*.62)*led)+(.035+.03*near)*noise(x*3.1,y*3.6,z*3.1)
    if fl>-500:
        g=fl-bed(x,z)+.13*noise(x*.55,1.7,z*.55)*min(1.,wd)+.05*noise(x*1.9,4.4,z*1.9)-y;k=.32;h=max(k-abs(w-g),0.)/k;w=max(w,g)+h*h*k*.25
    for s in range(PIPE.shape[0]):
        q=PIPE[s];ax=q[4]-q[0];ay=q[5]-q[1];az=q[6]-q[2];t=min(1.,max(0.,((x-q[0])*ax+(y-q[1])*ay+(z-q[2])*az)/(ax*ax+ay*ay+az*az)));r=q[3]+(q[7]-q[3])*t;dd=math.sqrt((x-q[0]-ax*t)**2+(y-q[1]-ay*t)**2+(z-q[2]-az*t)**2)-r+.28*n*.8+.12*led;w=smin(w,dd,.25)
    for s in range(COL.shape[0]):
        q=COL[s];r=math.hypot(x-q[0],z-q[1])
        if r>3.2 or fl<-500: continue
        H=5.6 if q[1]>-60 else 9.5;t=min(1.,max(0.,(y-fl)/H));a=math.atan2(z-q[1],x-q[0]);R=q[2]*(.62+1.25*abs(2*t-1)**2.4)+.035*math.sin(a*11+3*noise(x*.8,y*.25,z*.8))+.10*noise(a*.9+q[0],y*1.5,q[1]);c=R-r;k=.35;h=max(k-abs(w-c),0.)/k;w=max(w,c)+h*h*k*.25
    for s in range(WAL.shape[0]):
        q=WAL[s];ax=q[2]-q[0];az=q[3]-q[1];L=ax*ax+az*az;t=min(1.,max(0.,((x-q[0])*ax+(z-q[1])*az)/L));dx=x-q[0]-ax*t;dz=z-q[1]-az*t;r=math.hypot(dx,dz)
        if r>2.6 or fl<-500: continue
        u=t*math.sqrt(L);h0=min(1.,max(0.,(y-fl)/5.2));R=q[4]*(.55+1.6*abs(2*h0-1)**3)+.10*math.sin(u*5.5+2.*noise(x*.6,y*.3,z*.6))*(.4+.6*h0)+.10*noise(x*1.3,y*.7,z*1.3);c=R-r;k=.3;h=max(k-abs(w-c),0.)/k;w=max(w,c)+h*h*k*.25
    if fine: w+=.011*noise(x*9.,y*9.5,z*9.)+.005*noise(x*21.,y*21.,z*21.)
    return w
@njit(parallel=True,fastmath=True)
def fill(nx,ny,nz,o,v,B):
    out=np.empty((nx,ny,nz),np.float32)
    for bi in prange((nx+B-1)//B):
        for bj in range((ny+B-1)//B):
            for bk in range((nz+B-1)//B):
                c=sdf(o[0]+(bi*B+B/2)*v,o[1]+(bj*B+B/2)*v,o[2]+(bk*B+B/2)*v,False);far=abs(c)>B*v*.87*2.0+.35
                for i in range(bi*B,min(nx,bi*B+B)):
                    for j in range(bj*B,min(ny,bj*B+B)):
                        for k in range(bk*B,min(nz,bk*B+B)): out[i,j,k]=c if far else sdf(o[0]+i*v,o[1]+j*v,o[2]+k*v,False)
    return out
@njit(parallel=True,fastmath=True)
def shade(P):
    n=P.shape[0];N=np.empty((n,3),np.float32);O=np.empty(n,np.float32);e=.045
    for i in prange(n):
        x,y,z=P[i];gx=sdf(x+e,y,z,True)-sdf(x-e,y,z,True);gy=sdf(x,y+e,z,True)-sdf(x,y-e,z,True);gz=sdf(x,y,z+e,True)-sdf(x,y,z-e,True);l=math.sqrt(gx*gx+gy*gy+gz*gz)+1e-9;gx/=-l;gy/=-l;gz/=-l;N[i]=(gx,gy,gz);a=0.;w=0.
        for s in (.12,.3,.7,1.5): q=max(0.,min(1.,-sdf(x+gx*s,y+gy*s,z+gz*s,False)/s));a+=q/s**.35;w+=1/s**.35
        O[i]=a/w
    return N,O
@njit(parallel=True,fastmath=True)
def floors(x0,z0,res,nx,nz):
    """Where you would stand, and how much room there is over your head."""
    F=np.full((nz,nx),-99.,np.float32);H=np.zeros((nz,nx),np.float32)
    for j in prange(nz):
        for i in range(nx):
            x=x0+i*res;z=z0+j*res;d,fl,wd=base(x,-500.,z)
            if fl<-90: continue
            y=fl+.95
            if sdf(x,y,z,False)>-.02: continue
            a=y
            while a>fl-1.2 and sdf(x,a,z,False)<0: a-=.02
            F[j,i]=a+.02 if a>fl-1.2 else -50.
            a=y
            while a<fl+14 and sdf(x,a,z,False)<0: a+=.04
            H[j,i]=a-F[j,i] if F[j,i]>-40 else 0
    return F,H
def glb(path,meshes):
    """meshes: name -> dict(P,N,C,UV,I)"""
    buf=b'';V=[];AC=[];M=[];ND=[]
    def add(a,t,ty,tgt,mm=False):
        nonlocal buf
        buf+=b'\0'*(-len(buf)%4);V.append({'buffer':0,'byteOffset':len(buf),'byteLength':a.nbytes,'target':tgt});buf+=a.tobytes();d={'bufferView':len(V)-1,'componentType':t,'count':len(a),'type':ty}
        if mm: d['min']=a.min(0).tolist();d['max']=a.max(0).tolist()
        if t==5121: d['normalized']=True
        AC.append(d);return len(AC)-1
    mats=sorted({m.get('mat','rock') for m in meshes.values()})
    for n,m in meshes.items():
        at={'POSITION':add(m['P'].astype('<f4'),5126,'VEC3',34962,True),'NORMAL':add(m['N'].astype('<f4'),5126,'VEC3',34962)}
        if 'C' in m: at['COLOR_0']=add((np.clip(m['C'],0,1)*255).astype('u1'),5121,'VEC4',34962)
        if 'UV' in m: at['TEXCOORD_0']=add(m['UV'].astype('<f4'),5126,'VEC2',34962)
        M.append({'name':n,'primitives':[{'attributes':at,'indices':add(m['I'].astype('<u4').ravel(),5125,'SCALAR',34963),'material':mats.index(m.get('mat','rock'))}]});ND.append({'name':n,'mesh':len(M)-1})
    buf+=b'\0'*(-len(buf)%4);j=json.dumps({'asset':{'version':'2.0'},'scene':0,'scenes':[{'nodes':list(range(len(ND)))}],'nodes':ND,'meshes':M,'accessors':AC,'bufferViews':V,'buffers':[{'byteLength':len(buf)}],'materials':[{'name':k} for k in mats]}).encode();j+=b' '*(-len(j)%4)
    open(path,'wb').write(struct.pack('<III',0x46546C67,2,12+8+len(j)+8+len(buf))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(buf),0x004E4942)+buf)
def thin(P,I,ratio):
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    me=bpy.data.meshes.new('c');me.from_pydata(P.tolist(),[],I.tolist());ob=bpy.data.objects.new('c',me);bpy.context.scene.collection.objects.link(ob);m=ob.modifiers.new('d','DECIMATE');m.ratio=ratio;dg=bpy.context.evaluated_depsgraph_get();e=ob.evaluated_get(dg).to_mesh();e.calc_loop_triangles()
    Q=np.empty(len(e.vertices)*3,np.float32);e.vertices.foreach_get('co',Q);J=np.empty(len(e.loop_triangles)*3,np.int32);e.loop_triangles.foreach_get('vertices',J);return Q.reshape(-1,3),J.reshape(-1,3)
def parts(P,I):   # throw away bubbles: closed pockets nobody can get into
    from scipy.sparse import coo_matrix;from scipy.sparse.csgraph import connected_components as cc
    n,l=cc(coo_matrix((np.ones(len(I)*2),(np.r_[I[:,0],I[:,1]],np.r_[I[:,1],I[:,2]])),shape=(len(P),)*2),directed=False);k=np.bincount(l[I[:,0]]).argmax();I=I[l[I[:,0]]==k];u,inv=np.unique(I,return_inverse=True);return P[u],inv.reshape(-1,3)
if __name__=='__main__':
    n=np.ceil((B1-B0)/VOX).astype(int)+1;print('grid',n,flush=True);S=fill(*n,B0,VOX,8);print('air',(S<0).mean(),flush=True)
    P,I,_,_=marching_cubes(S,0.,spacing=(VOX,)*3);P=(P+B0).astype(np.float64);print('tris',len(I));P,I=parts(P,I);print('kept',len(I),flush=True)
    c=P[I].mean(1);fn=np.cross(P[I[:,1]]-P[I[:,0]],P[I[:,2]]-P[I[:,0]]);o=np.array([sdf(*q,False) for q in (c[::997]+fn[::997]/np.linalg.norm(fn[::997],axis=1)[:,None]*.05)])
    if np.median(o)>0: I=I[:,::-1];print('flipped')
    Q,J=thin(P,I,float(sys.argv[2]) if len(sys.argv)>2 else .24);N,O=shade(Q.astype(np.float64));print('thinned',len(J),len(Q),flush=True)
    C=np.c_[O,np.zeros(len(Q)),np.zeros(len(Q)),np.ones(len(Q))];M={};ce=Q[J].mean(1);key=np.floor(ce[:,2]/11.).astype(int)*100+np.floor((ce[:,0]+4)/14.).astype(int)
    for k in np.unique(key): t=J[key==k];u,inv=np.unique(t,return_inverse=True);M[f'rock_{len(M)}']={'P':Q[u],'N':N[u],'C':C[u],'I':inv.reshape(-1,3)}
    K,L=thin(Q,J,.30);Nk,_=shade(K.astype(np.float64));M['solid']={'P':K,'N':Nk,'I':L};ce=K[L].mean(1);key=np.floor(ce[:,2]/8.).astype(int)*100+np.floor((ce[:,0]+4)/8.).astype(int)   # and again in pieces, only ever used for shadows
    for k in np.unique(key): t=L[key==k];u,inv=np.unique(t,return_inverse=True);M[f'shade_{len(M)}']={'P':K[u],'N':Nk[u],'I':inv.reshape(-1,3)}
    print('solid',len(L),'pieces',len(M)-1);glb(A+'cave.glb',M)
    x0,z0,res=-8.,-92.,.2;nx,nz=int(33/res)+1,int(95/res)+1;F,H=floors(x0,z0,res,nx,nz);open(A+'cave_floor.bin','wb').write(struct.pack('<fffii',x0,z0,res,nx,nz)+F.astype('<f4').tobytes());np.savez('/home/claude/art/cave/out/floor.npz',F=F,H=H,x0=x0,z0=z0,res=res)
    import os;print('glb',os.path.getsize(A+'cave.glb')/1e6)
