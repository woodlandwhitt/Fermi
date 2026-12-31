"""The Hush: a blind thing with an ear where its face should be."""
from mhlib import *
bpy.ops.wm.read_factory_settings(use_empty=True);bpy.context.scene.world=bpy.data.worlds.new('w')
O='/home/claude/art/cre/hush'
h=Human({'macrodetails/caucasian-male-old':1,'macrodetails/universal-male-old-minmuscle-minweight':1.25,'macrodetails/height/male-old-minmuscle-minweight-maxheight':1})
def st(b):
    b0=b.split('.')[0]
    if b0 in('upperarm01','upperarm02'):return 1.5,.74,(0,0,0)
    if b0 in('lowerarm01','lowerarm02'):return 1.62,.7,(0,0,0)
    if b0.startswith('finger'):return 2.7,.9,(0,0,0)
    if b0.startswith('metacarpal') or b0=='wrist':return 1.35,.85,(0,0,0)
    if b0.startswith('upperleg'):return 1.28,.74,(0,0,0)
    if b0.startswith('lowerleg'):return 1.42,.72,(0,0,0)
    if b0.startswith('spine'):return 1.1,.86,(0,0,0)
    if b0.startswith('neck'):return 1.9,.74,(0,0,0)
    if b0=='foot' or b0.startswith('toe'):return 1.25,.85,(0,0,0)
    return 1,.95,(0,0,0)
h.stretch(st);h.merge(CORE+FING);h.V*=.85;[d.__setitem__(k,v*.85) for d in(h.head,h.tail) for k,v in list(d.items())]
W=h.wmat();hi=h.order.index('head');jw=h.order.index('jaw')
drop=[i for i in range(len(h.V)) if W[i,hi]+W[i,jw]>.6]
I=h.group(['body'],drop);V,F,uv,used=sub(h.V,h.F,h.FT,h.T,I);V=B2(V);z0=V[:,2].min();print('height body',V[:,2].max()-z0)
hd=B2(h.head['head']);ht=B2(h.tail['head']);c=hd+np.array([0,-.035,.095])
# ---- the head
n=260;t=np.linspace(0,np.pi,n);p=np.linspace(0,2*np.pi,n,endpoint=False);T,P=np.meshgrid(t,p,indexing='ij');D=np.stack([np.sin(T)*np.sin(P),-np.sin(T)*np.cos(P),np.cos(T)],-1).reshape(-1,3)
R=np.array([.092,.118,.19]);H=D*R;H[:,0]*=1-.25*sm(.2,-1,D[:,2]);X=D[:,0]/.80;Z=(D[:,2]+.03)/.86;r=np.hypot(X,Z);a=np.arctan2(Z,X);r=r+.10*fbm(H*8,3)*sm(1.05,.6,r);a=a+.7*noise(H*6+4);fr=sm(.05,-.35,D[:,1])
q=noise(H*22)*.06;fold=np.sin(2*np.pi*(2.55*r+a/(2*np.pi)+q));fold=np.sign(fold)*np.abs(fold)**.7
dy=fr*(.017*fold*sm(.97,.8,r)*sm(.12,.3,r)-.115*sm(.36,.02,r)+.026*np.exp(-((r-.98)/.1)**2)-.02*sm(.95,.4,r))
H=H+np.array([0,-1,0])*dy[:,None]+D*(.006*fbm(H*14,3))[:,None]
cav=fr*np.clip(sm(.42,.06,r)*1.1+.55*(fold<0)*sm(.97,.85,r)*sm(.1,.25,r),0,1)
HF=[[i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j] for i in range(n-1) for j in range(n)]
nk=np.array([hd+[0,.012,-.05],c+[0,.035,-.06],c+[0,.03,.02]]);NV=[];NF=[]   # throat and tendons that tie the head on
for q_,(dx,dy,ra) in enumerate([(0,0,.047),(.032,-.03,.012),(-.034,-.026,.013),(.012,.03,.016)]):
    b_=len(NV)
    for i_ in range(17):
        t_=i_/16*2;k_=min(int(t_),1);p_=nk[k_]+(nk[k_+1]-nk[k_])*(t_-k_)+np.array([dx,dy,0])*(1.25-.25*abs(t_-1))
        NV+=[p_+ra*np.array([math.cos(x_),math.sin(x_),0]) for x_ in np.linspace(0,2*np.pi,14,endpoint=False)]
    NF+=[[b_+i_*14+j_,b_+i_*14+(j_+1)%14,b_+i_*14+14+(j_+1)%14,b_+i_*14+14+j_] for i_ in range(16) for j_ in range(14)]
nm=mkmesh('neck',NV,NF);seal(nm);hm=mkmesh('head',H+c,HF);b=mkmesh('body',V,F);seal(b);seal(hm);mod(b,'SUBSURF',levels=1,render_levels=1)
bpy.ops.object.select_all(action='DESELECT');hm.select_set(True);nm.select_set(True);b.select_set(True);bpy.context.view_layer.objects.active=b;bpy.ops.object.join()
mod(b,'REMESH',mode='VOXEL',voxel_size=.005);biggest(b);mod(b,'SMOOTH',factor=.5,iterations=2);mod(b,'SUBSURF',levels=1,render_levels=1);v=getv(b);nn=getn(b);print('high verts',len(v))
# ---- sculpt
wh=nearw(B2(h.V)[used],W[used],v,3);ix={k:i for i,k in enumerate(h.order)}
head=sm(c[2]-.23,c[2]-.17,v[:,2]);tor=wh[:,[ix[k] for k in('spine05','spine04','spine03','spine02','spine01')]].sum(1)*(1-head)
s1=B2(h.head['spine01'])[2];rib=np.sin((v[:,2]*1+np.abs(v[:,0])*.55)*2*np.pi/.052);ribm=tor*sm(s1-.42,s1-.33,v[:,2])*sm(s1+.12,s1+.0,v[:,2])*sm(.02,.07,np.abs(v[:,0]))
sp=tor*np.exp(-(v[:,0]/.022)**2)*(nn[:,1]>.3)*(.5+.5*np.sin(v[:,2]*2*np.pi/.055))
belly=tor*sm(s1-.36,s1-.5,v[:,2])*sm(s1-.85,s1-.6,v[:,2])*(nn[:,1]<-.1)
vein=np.clip(ridge(v*np.array([9,9,5])+3,2)-.86,0,1);crack=np.clip(ridge(v*17+50,2)-1.02,0,1);lump=fbm(v*7,3);pore=noise(v*95);sag=ridge(v*np.array([14,14,40]),2)
limb=1-tor-head
d=.0055*rib*ribm+.013*sp-.045*belly+.007*vein*(1-head)-.010*crack*(1-head*.8)+.006*lump*(1-head*.6)+.0011*pore+.0022*(sag-.7)*(.4+.6*limb)*(1-head)
for k in('lowerarm01','lowerleg01','upperleg01','upperarm01','wrist'):   # bony joints and long tendons
    for s_ in('.L','.R'):
        j=B2(h.head[k+s_]);e=np.exp(-(((v-j)**2).sum(1))/(.055**2));d+=.011*e*(.7+.6*noise(v*30))
v2=v+nn*d[:,None];kd=KDTree(len(H));[kd.insert(x,i) for i,x in enumerate(H+c)];kd.balance()
cv=np.zeros(len(v))
for i in np.where(head>0)[0]: cv[i]=cav[kd.find(v[i])[1]]*head[i]
setv(b,v2);mott=fbm(v*5+9,4);st_=np.clip(fbm(v*np.array([16,16,2.2])+30,3),-1,1)
base=np.array([.60,.575,.53]);clay=np.array([.27,.225,.18]);cold=np.array([.36,.38,.42]);wet=np.array([.17,.045,.04])
k=lambda x:np.clip(x,0,1)[:,None]
C=base*(1+.22*mott[:,None]);C=C+(cold-C)*k(.55*sm(-.1,.6,lump));C=C+(clay-C)*k(.95*crack*3+.5*sm(.05,.55,st_)+.55*sm(.9,0,v[:,2]-z0)*.8);C=C+(np.array([.33,.2,.22])-C)*k(vein*1.6*(1-head))
C=C+(clay*.6-C)*k(.6*ribm*(rib<-.2));C=C+(wet*(1+.5*mott[:,None])-C)*k(cv*1.15)
hand=wh[:,[i for k_,i in ix.items() if 'finger' in k_ or 'wrist' in k_]].sum(1);C=C+(np.array([.09,.075,.065])-C)*k(.85*sm(.3,1.,hand)*(.6+.5*mott));paint(b,C)
# ---- game mesh
low=b.copy();low.data=b.data.copy();low.name='Hush';bpy.context.collection.objects.link(low);mod(low,'DECIMATE',ratio=min(1,36000/len(low.data.polygons)/2))
low.data.color_attributes.remove(low.data.color_attributes[0]);bpy.context.view_layer.objects.active=low;bpy.ops.object.select_all(action='DESELECT');low.select_set(True)
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(66),island_margin=.004);bpy.ops.object.mode_set(mode='OBJECT');low.data.shade_smooth()
print('low tris',sum(len(p.vertices)-2 for p in low.data.polygons));bake(b,low,O)
lv=getv(low);arm=armature(h,'HushRig');skin(low,arm,h.order,nearw(B2(h.V)[used],W[used],lv,4))
if z0: arm.location.z=-z0
bpy.data.objects.remove(b);np.savez(O+'_meta.npz',z0=z0);bpy.ops.wm.save_as_mainfile(filepath=O+'.blend')
