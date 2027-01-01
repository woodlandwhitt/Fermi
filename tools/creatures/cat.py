"""The house cat: a tortie-point, cream with a black mask, black tail and white toes. Base mesh by guillaume.bolis (CC BY); coat repainted, rig rebuilt."""
import bpy,sys,math,pickle,numpy as np
from mathutils import Matrix,Vector,Quaternion
from PIL import Image,ImageFilter
OUT='/home/claude/fermi/game/assets/creatures/';o=pickle.load(open('/tmp/cat.pkl','rb'));P,_,UV,I=o['SHD_frip'];nm,pr,Bj,Jn,W=o['rig'];g=np.random.default_rng(4)
F=I.reshape(-1,3);S=.0665;V=P*np.array([-1,-1,1])/100.;cen=lambda j,Q:(Q*(W*(Jn==j)).sum(1)[:,None]).sum(0)/(W*(Jn==j)).sum()
if np.abs(cen(5,V)-Bj[5]).max()>np.abs(cen(5,V*[1,1,-1])-Bj[5]).max(): V=V*[1,1,-1]
print('head',cen(5,V).round(2),Bj[5].round(2),'tail',cen(22,V).round(2),Bj[22].round(2))
flip=np.linalg.det(np.diag([-1,-1,1]))*1
E_=o['SHD_eye'];hd=Bj[5]-Bj[1];hd[1]=0;hd/=np.linalg.norm(hd);a=math.atan2(hd[0],hd[2]);c,s=math.cos(-a),math.sin(-a);RY=np.array([[c,0,s],[0,1,0],[-s,0,c]])
base=Bj[1]*[1,0,1];tf=lambda q:(q-base)@RY.T*S      # game axes: faces +z, y up
V=tf(V);B=tf(Bj);EY=tf(E_[0]);V[:,1]-=V[:,1].min() if abs(V[:,1].min())<.05 else 0
ends=[i for i,n in enumerate(nm) if '_end_' in n];keep=[i for i in range(1,len(nm)) if i not in ends]
print('size',(V.max(0)-V.min(0)).round(3),'eye',EY.mean(0).round(3),'headj',B[5].round(3))
# ---- coat, painted from where each texel sits on the animal
T=1024;pos=np.zeros((T,T,3));wt=np.zeros((T,T,len(nm)));mask=np.zeros((T,T),bool);WV=np.zeros((len(V),len(nm)))
for k in range(4): np.add.at(WV,(np.arange(len(V)),Jn[:,k]),W[:,k])
for t in F:
    uv=UV[t]*T-.5;x0,y0=np.floor(uv.min(0)).astype(int)-1;x1,y1=np.ceil(uv.max(0)).astype(int)+2;X,Y=np.meshgrid(np.arange(x0,x1),np.arange(y0,y1));d=(uv[1]-uv[0])[0]*(uv[2]-uv[0])[1]-(uv[2]-uv[0])[0]*(uv[1]-uv[0])[1]
    if abs(d)<1e-9: continue
    b=((X-uv[0,0])*(uv[2]-uv[0])[1]-(uv[2]-uv[0])[0]*(Y-uv[0,1]))/d;c_=((uv[1]-uv[0])[0]*(Y-uv[0,1])-(X-uv[0,0])*(uv[1]-uv[0])[1])/d;a_=1-b-c_;m=(a_>-.08)&(b>-.08)&(c_>-.08);X,Y=X[m]%T,Y[m]%T;L=np.stack([a_[m],b[m],c_[m]],1);pos[Y,X]=L@V[t];wt[Y,X]=L@WV[t];mask[Y,X]=True
def nz(f,seed,st=(1,1,1)):
    r=np.random.default_rng(seed);tot=0
    for o_ in range(4): D=r.normal(size=(3,3));D/=np.linalg.norm(D,axis=1)[:,None];tot=tot+sum(np.sin((pos*np.array(st))@d*f*2**o_*6.28+r.uniform(0,6.28)) for d in D)*.6**o_
    return tot/2.2
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
SO=np.array([[np.median(pos[v-6:v+7,u-6:u+7][mask[v-6:v+7,u-6:u+7]],0)] for u,v in((170,558),(172,597))])[:,0];print('sockets',SO.round(4).tolist(),[pos[v,u].round(3).tolist() for u,v in((170,558),(172,597),(905,422),(828,780))])
sg_=EY[:,0]>EY[:,0].mean();sz=np.ptp(EY[sg_],0)
for q,m_ in((SO[np.argmax(SO[:,0])],sg_),(SO[np.argmin(SO[:,0])],~sg_)): EY[m_]=(EY[m_]-EY[m_].mean(0))*.0165/sz.max()+q+np.array([-np.sign(q[0])*.0022,0,-.0018])
x,y,z=pos[...,0],pos[...,1],pos[...,2];eye=EY.mean(0);n1=nz(9,1);n2=nz(28,2);fur=np.random.default_rng(1).normal(size=(T,T));fur=np.asarray(Image.fromarray(((fur*40+128).clip(0,255)).astype('uint8')).filter(ImageFilter.GaussianBlur(.8))).astype(float)/255-.5
cream=np.array([214,192,154.]);grey=np.array([120,101,82.]);black=np.array([30,25,23.]);tan=np.array([150,108,66.]);white=np.array([232,226,214.])
back=sm(.60,.98,y/V[:,1].max()*1.25)*(1-wt[...,5]);C=cream*(1-.55*back[...,None])+grey*.55*back[...,None];C=C*(1-.3*sm(.2,1.2,n1)[...,None]*back[...,None])
leg=wt[...,[8,9,10,13,14,15,25,26,27,30,31,32]].sum(-1);lk=sm(.14,.07,y)*leg;C=C*(1-lk[...,None])+(black*1.5+tan*.12)*lk[...,None];C=C*(1-sm(.26,.13,y)[...,None]*.45*leg[...,None]);toe=sm(.020,.012,y)*wt[...,[10,15,27,32]].sum(-1);C=C*(1-toe[...,None])+white*toe[...,None]
tail=wt[...,[18,19,20,21,22]].sum(-1)+.55*wt[...,17]*sm(-.13,-.17,z);tail=np.clip(tail,0,1);C=C*(1-tail[...,None])+black*tail[...,None]
fr=(z-B[5][2]);hm=wt[...,5]*sm(-.012,.022,fr+.35*(eye[1]-y)*0+.010*n1);ears=wt[...,5]*sm(eye[1]+.020,eye[1]+.038,y);hm=np.maximum(hm,ears);mot=sm(.35,1.1,n2+.4*n1)*.75;face=black*(1-mot[...,None])+tan*mot[...,None];C=C*(1-hm[...,None])+face*hm[...,None]
bl=np.exp(-((x-.0022-.0025*np.sin(y*190))/.0019)**2)*wt[...,5]*sm(eye[1]-.012,eye[1]+.004,y)*sm(-.01,.01,fr);C=C*(1-.85*bl[...,None])+np.array([222,190,142.])*.85*bl[...,None]
ch=sm(.02,-.01,y-eye[1]+.052)*wt[...,[4,5]].sum(-1)*sm(.0,.03,z-B[4][2]);C=C*(1-.5*ch[...,None])+np.array([226,208,174.])*.5*ch[...,None]
C*=(1+.34*fur)[...,None];C[~mask]=0;im=Image.fromarray(C.clip(0,255).astype('uint8'));bg=im.filter(ImageFilter.GaussianBlur(6));mk=Image.fromarray((mask*255).astype('uint8'));mb=np.asarray(mk.filter(ImageFilter.GaussianBlur(6))).astype(float)[...,None]/255;fill=np.asarray(bg)/np.maximum(mb,.02);Image.fromarray(np.where(mask[...,None],C,fill).clip(0,255).astype('uint8')).save(OUT+'tex/cat_d.jpg',quality=93)
ex=np.linspace(-1,1,256);xx,yy=np.meshgrid(ex,ex)
# ---- the other cat: taupe grey, with a white muzzle, a ragged white bib and white feet
def put(C,n):
    C=C*(1+.30*fur)[...,None];C[~mask]=0;im=Image.fromarray(C.clip(0,255).astype('uint8'));bg=im.filter(ImageFilter.GaussianBlur(6));mk=Image.fromarray((mask*255).astype('uint8'));mb=np.asarray(mk.filter(ImageFilter.GaussianBlur(6))).astype(float)[...,None]/255;fill=np.asarray(bg)/np.maximum(mb,.02);Image.fromarray(np.where(mask[...,None],C,fill).clip(0,255).astype('uint8')).save(OUT+'tex/'+n,quality=93)
taupe=np.array([112,102,97.]);chalk=np.array([236,232,224.]);G_=taupe*(1-.16*back[...,None])*(1+.05*n1)[...,None]*(1-.10*wt[...,5])[...,None]*(1-.18*tail)[...,None]
over=lambda C,c,m:C*(1-m[...,None])+c*m[...,None]
zn=pos[...,2][wt[...,5]>.8].max();ey=eye[1];ax=np.abs(x+.0015);hd_=sm(.45,.7,wt[...,5])
muz=hd_*sm(zn-.034,zn-.022,z)*sm(ey-.004,ey-.012,y)*sm(.021,.015,ax+.002*n2)                       # both sides of the nose
blz=hd_*sm(.0042,.0022,np.abs(x-.001-.0012*np.sin(y*260)))*sm(ey+.008,ey-.002,y)*sm(zn-.045,zn-.030,z)   # a thin line up between the eyes
chin=sm(.35,.6,wt[...,4]+wt[...,5])*sm(ey-.022,ey-.032,y)*sm(.021,.013,ax+.003*n2)*sm(B[4][2]+.020,B[4][2]+.038,z)
fw=sm(.3,.6,wt[...,[3,4,5]].sum(-1)+.6*wt[...,[7,12]].sum(-1));bib=fw*sm(B[3][2]+.016,B[3][2]+.034,z)*sm(.105,.135,y)*sm(ey-.016,ey-.030,y)*sm(.027,.016,ax*(1.25-.45*np.clip((y-.12)/.12,0,1))+.0055*n2)
fo=wt[...,[8,9,10,13,14,15]].sum(-1);hi=wt[...,[25,26,27,30,31,32]].sum(-1);sox=np.maximum(fo*sm(.046,.036,y+.004*n2+.012*(x>0)),hi*sm(.060,.046,y+.005*n2))
tw_=.005+.017*np.clip((z-.09)/.14,0,1);brk=sm(.15,.35,wt[...,[2,3,4,7,12]].sum(-1)+.5*wt[...,[8,13]].sum(-1))*sm(.185,.160,y)*sm(.075,.120,z)*np.clip((tw_+.003-ax-.0045*n2)/.005,0,1)      # and on down between the front legs
wm=np.clip(np.maximum.reduce([muz,blz,chin,bib,sox,brk]),0,1);G_=over(G_,chalk,wm);nose=hd_*sm(zn-.008,zn-.003,z)*sm(.0060,.0026,ax+.25*np.clip(ey-.014-y,0,1))*sm(ey-.026,ey-.019,y)*sm(ey-.008,ey-.013,y);G_=over(G_,np.array([188,142,130.]),nose*.8)
ern=sm(ey+.022,ey+.040,y)*wt[...,5]*sm(.0,.02,fr);G_=over(G_,np.array([150,122,114.]),ern*.35);put(G_,'cat_grey_d.jpg')
# ---- rig
bpy.ops.wm.read_factory_settings(use_empty=True);G=lambda p:Vector((p[0],-p[2],p[1]))
ad=bpy.data.armatures.new('CatRig');A=bpy.data.objects.new('CatRig',ad);bpy.context.collection.objects.link(A);bpy.context.view_layer.objects.active=A;bpy.ops.object.mode_set(mode='EDIT');short={i:f'b{i}' for i in keep};short.update({1:'pelvis',4:'neck',5:'head',22:'tail_tip'})
for i in keep:
    e=ad.edit_bones.new(short[i]);e.head=G(B[i]);ch_=[j for j in keep if pr[j]==i];t=B[ch_[0]] if ch_ else B[i]+(B[i]-B[pr[i]])*.6
    if i==5: t=B[i]+np.array([0,.02,.05])
    if np.linalg.norm(t-B[i])<.008: t=B[i]+np.array([0,.02,0])
    e.tail=G(t);e.parent=ad.edit_bones.get(short.get(pr[i],''))
bpy.ops.object.mode_set(mode='OBJECT')
def mesh(n,Q,Fc,uv,mat):
    me=bpy.data.meshes.new(n);me.from_pydata([G(q) for q in Q],[],Fc.tolist());u=me.uv_layers.new(name='UVMap');li=np.empty(len(me.loops),np.int32);me.loops.foreach_get('vertex_index',li);q=uv.copy();q[:,1]=1-q[:,1];u.data.foreach_set('uv',q[li].astype(np.float32).ravel());me.shade_smooth();me.materials.append(bpy.data.materials.new(mat));ob=bpy.data.objects.new(n,me);bpy.context.collection.objects.link(ob);md=ob.modifiers.new('a','ARMATURE');md.object=A;ob.parent=A;return ob
nrm=lambda Q,Fc:np.sign((np.cross(Q[Fc[:,1]]-Q[Fc[:,0]],Q[Fc[:,2]]-Q[Fc[:,0]])*(Q[Fc].mean(1)-Q.mean(0))).sum(1).sum())
if nrm(V,F)<0: F=F[:,::-1]
body=mesh('Cat',V,F,UV,'cat_coat')
for i in keep:
    vg=body.vertex_groups.new(name=short[i])
    for v in np.where(WV[:,i]>.004)[0]: vg.add([int(v)],float(WV[v,i]),'REPLACE')
Fe=E_[3].reshape(-1,3);Fe=Fe[:,::-1] if nrm(EY,Fe)<0 else Fe;uve=np.stack([(EY[:,0]-np.where(EY[:,0]>eye[0],EY[EY[:,0]>eye[0],0].mean(),EY[EY[:,0]<=eye[0],0].mean()))/.0165+.5,(EY[:,1]-eye[1])/.0165+.5],1);eo=mesh('CatEyes',EY,Fe,uve,'cat_eye');eo.vertex_groups.new(name='head').add(list(range(len(EY))),1.,'REPLACE')
# whiskers
wv=[];wf=[]
for sd in(1,-1):
    for k in range(6):
        p=np.array([sd*.011,eye[1]-.024-.0035*(k//2),eye[2]+.017-.003*(k%2)]);d=np.array([sd*1.,.16-.09*k*.6,-.25+.12*(k%3)]);d/=np.linalg.norm(d);L=.048+.01*(k%3);b=len(wv)
        for t in range(5): q=p+d*L*t/4+np.array([0,-.012*(t/4)**2,0]);w_=.00028*(1-t/5);wv+=[q+[0,w_,0],q-[0,w_,0]]
        wf+=[(b+2*t,b+2*t+1,b+2*t+3,b+2*t+2) for t in range(4)]
wh=mesh('CatWhiskers',np.array(wv),np.array(wf),np.zeros((len(wv),2)),'cat_whisker');wh.vertex_groups.new(name='head').add(list(range(len(wv))),1.,'REPLACE')
# ---- poses. Angles are absolute pitch (front up) and yaw per bone, so a leg can be told where to point
FL,HL=[(7,8,9,10),(12,13,14,15)],[(24,25,26,27),(29,30,31,32)];rx=lambda d:Quaternion((1,0,0),math.radians(-d));ry=lambda d:Quaternion((0,0,1),math.radians(d));A.rotation_mode='QUATERNION'
def pose(ang,drop,fr):
    """ang: bone -> (pitch,yaw,roll). Blender axes here are x, -z, y, so pitch about x."""
    R={};H={}
    for i in keep:
        p_,y_,r_=ang.get(i,(None,0,0)) if i in ang else (None,0,0);q=(ry(y_)@rx(p_)@Quaternion((0,1,0),math.radians(r_))) if p_ is not None else R.get(pr[i],Quaternion())
        R[i]=q;H[i]=(H[pr[i]]+R[pr[i]]@(G(B[i])-G(B[pr[i]]))) if pr[i] in H else G(B[i])+Vector((0,0,-drop))
        pb=A.pose.bones[short[i]];M=q.to_matrix().to_4x4()@pb.bone.matrix_local.to_3x3().to_4x4();M.translation=H[i];pb.matrix=M;bpy.context.view_layer.update();pb.keyframe_insert('location',frame=fr);pb.rotation_mode='QUATERNION';pb.keyframe_insert('rotation_quaternion',frame=fr)
TL=[17,18,19,20,21,22];TW=WV[:,17:23].sum(1)>.5
def fk(ang):
    R={};H={}
    for i in keep:
        p_,y_,r_=ang.get(i) or (None,0,0);R[i]=(ry(y_)@rx(p_)@Quaternion((0,1,0),math.radians(r_))) if p_ is not None else R.get(pr[i],Quaternion())
        H[i]=(H[pr[i]]+R[pr[i]]@(G(B[i])-G(B[pr[i]]))) if pr[i] in H else G(B[i])
    return H
# how far each tail bone is above the underside of its own skin once that bone is level
TD={i:((B[TL[k+1]]-B[i]) if k<5 else (B[22]-B[21])*1.9) for k,i in enumerate(TL)};TA={i:math.degrees(math.atan2(-d[1],-d[2])) for i,d in TD.items()};TC={i:-min((rx(-TA[i])@(G(v)-G(B[i]))).z for v in V[WV[:,i]>.45]) for i in TL}
def lay(a,drop,fall=52):
    """Let the tail down onto the floor and then along it, whatever the rest of her is doing."""
    z=fk(a)[17].z-drop;pp=None
    for k,i in enumerate(TL):
        o=G(TD[i])-G((0,0,0));y_=a[i][1];want=TC[TL[min(5,k+1)]]+.001
        best=min(range(-130,90),key=lambda p:abs(z+(ry(y_)@rx(p)@o).z-want)+(0 if p+TA[i]<=fall else 9)+(0 if pp is None or abs(p+TA[i]-pp)<46 else .5)+1e-5*abs(p))
        a[i]=(best,y_,0);z+=(ry(y_)@rx(best)@o).z;pp=best+TA[i]
    return a
def low():
    dg=bpy.context.evaluated_depsgraph_get();e=body.evaluated_get(dg).to_mesh();return min(v.co.z for v,tl in zip(e.vertices,TW) if not tl)   # the tail does not count: it used to hold her up in the air
def sit(t=0.,hy=0.,hp=0.):
    b=1.2*math.sin(t*6.28);a={1:(38,0,0),2:(43+b*.4,0,0),3:(48+b*.6,0,0),4:(24,hy*.4,0),5:(-4+hp,hy,0)}
    for l in FL: a[l[0]]=(6,0,0);a[l[1]]=(2,0,0);a[l[2]]=(2,0,0);a[l[3]]=(0,0,0)
    for k,l in enumerate(HL): sg=1 if B[l[0]][0]>0 else -1;a[l[0]]=(92,sg*9,0);a[l[1]]=(-22,sg*9,0);a[l[2]]=(88,sg*9,0);a[l[3]]=(0,sg*9,0)
    for k,i in enumerate((17,18,19,20,21,22)): a[i]=((24,20,6,0,0,0)[k],(8,30,62,98,128,150+9*math.sin(t*12.56))[k],0)
    return a
def crouch(t=0.,hy=0.,hp=0.):
    b=.8*math.sin(t*6.28);a={1:(-3,0,0),2:(2+b*.3,0,0),3:(-5+b*.5,0,0),4:(16,hy*.4,0),5:(-5+hp,hy,0)}
    for l in FL: a[l[0]]=(-14,0,0);a[l[1]]=(82,0,0);a[l[2]]=(80,0,0);a[l[3]]=(-26,0,0)
    for l in HL: sg=1 if B[l[0]][0]>0 else -1;a[l[0]]=(52,sg*7,0);a[l[1]]=(-18,sg*7,0);a[l[2]]=(84,sg*7,0);a[l[3]]=(0,sg*7,0)
    for k,i in enumerate((17,18,19,20,21,22)): a[i]=((14,12,4,0,-2,-6)[k],(8,26,50,76,100,120+12*math.sin(t*12.56))[k],0)
    return a
def walk(t=0.,amp=1.):
    # a brisk walk, tail straight up, the way she comes back with something in her mouth
    b=1.6*math.sin(t*12.566);a={1:(b*.5,0,0),2:(0,2.5*math.sin(t*6.283),0),3:(-b*.4,0,0),4:(10,0,0),5:(-6+b*.4,0,0)}
    for ls,ph,fr in((FL,(.25,.75),1),(HL,(.0,.5),0)):
        for l,p0 in zip(ls,ph):
            f=(t+p0)*6.283;up=22*amp*math.sin(f);li=max(0,math.cos(f))*amp
            for bn,v in zip(l,(up+8*li,up+22*li,up-46*li,up-30*li) if fr else (up+15*li,up-28*li,up+24*li,up-12*li)): a[bn]=(v,0,0)
    for k,i in enumerate((17,18,19,20,21,22)): a[i]=((-48,-70,-80,-84,-80,-66)[k],(0,2,4,6,9,14+8*math.sin(t*6.283))[k],0)
    return a
stand=lambda t=0.:walk(.125,.12)
def idle(t=0.):
    b=.7*math.sin(t*6.283);a=walk(.125,.10);a.update({1:(0,0,0),2:(b*.3,0,0),3:(-b*.3,0,0),4:(16+b,0,0),5:(-4,0,0)})
    for k,i in enumerate((17,18,19,20,21,22)): a[i]=((-10,-34,-52,-60,-52,-30)[k],(0,4,8,13,18,24+12*math.sin(t*12.566))[k],0)
    return a
def paw(t=0.):
    """Up on her back legs against the glass, one foot and then the other."""
    f=math.sin(t*6.283*2);g_=math.cos(t*6.283*2);a={1:(66,0,0),2:(71,0,0),3:(74,0,0),4:(52,0,0),5:(14+2*f,3*f,0)}
    for l,s_ in zip(FL,(1,-1)): u=max(0,f*s_);a[l[0]]=(96+16*u,-s_*3,0);a[l[1]]=(108+24*u,0,0);a[l[2]]=(150-40*u,0,0);a[l[3]]=(160-46*u,0,0)
    for l in HL: sg=1 if B[l[0]][0]>0 else -1;a[l[0]]=(18,sg*5,0);a[l[1]]=(-12,sg*5,0);a[l[2]]=(8,sg*5,0);a[l[3]]=(0,sg*5,0)   # back legs straight: she is stretching
    for k,i in enumerate((17,18,19,20,21,22)): a[i]=((34,26,14,6,2,0)[k],(4,10,18,26,34,44+10*g_)[k],0)
    return a
FLAT=('sit','crouch','paw');put_=lambda n,fn,t=0.:lay(fn(t),dr[n]) if n in FLAT else fn(t)
bpy.context.scene.render.fps=24;dr={}
for n,fn in(('sit',sit),('crouch',crouch),('walk',lambda t=0.:walk(.125,.12)),('idle',idle),('paw',paw)):
    pose(fn(),0,1);dr[n]=low();pose(put_(n,fn),dr[n],1);dr[n]+=low();print(n,'drop',round(dr[n],3),'now',round(low(),4))
    A.animation_data_clear()
if len(sys.argv)>1 and sys.argv[1]=='look':
    sys.path.insert(0,'/home/claude/art');from prev import shot
    s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=24;s.view_settings.view_transform='Standard';w=bpy.data.worlds.new('w');s.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.5,.5,.52,1)
    m=bpy.data.materials['cat_coat'];m.use_nodes=True;t=m.node_tree.nodes.new('ShaderNodeTexImage');t.image=bpy.data.images.load(OUT+'tex/'+(sys.argv[2] if len(sys.argv)>2 else 'cat_d.jpg'));m.node_tree.links.new(t.outputs[0],m.node_tree.nodes['Principled BSDF'].inputs['Base Color']);m.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=.8;me_=bpy.data.materials['cat_eye'];me_.use_nodes=True;me_.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.05,.08,.12,1);ims=[]
    bpy.ops.mesh.primitive_plane_add(size=.62);SH=dict(sit=sit,crouch=crouch,walk=walk,idle=idle,paw=paw);names=(sys.argv[3] if len(sys.argv)>3 else 'sit,crouch').split(',')
    for n in names:
        pose(put_(n,SH[n]),dr[n],1)
        for an in(-15,75,150): shot('/tmp/p.png',ang=an,el=12,res=(460,460),samples=24);ims.append(Image.open('/tmp/p.png').convert('RGB'))
    Q=Image.new('RGB',(1380,460*len(names)));[Q.paste(i,(k%3*460,k//3*460)) for k,i in enumerate(ims)];Q.save('/tmp/cat.png');sys.exit()
for n,fn,N,stp in(('sit',sit,96,8),('crouch',crouch,96,8),('walk',walk,16,2),('idle',idle,96,8),('paw',paw,48,3)):
    ac=bpy.data.actions.new(n);A.animation_data_create();A.animation_data.action=ac
    for f in range(0,N+1,stp): t=f/N;pose(put_(n,fn,t),dr[n],f+1)
    tr=A.animation_data.nla_tracks.new();tr.name=n;st=tr.strips.new(n,1,ac);tr.mute=False;A.animation_data.action=None
bpy.ops.object.select_all(action='SELECT');bpy.ops.export_scene.gltf(filepath=OUT+'cat.glb',export_format='GLB',use_selection=True,export_yup=True,export_animations=True,export_animation_mode='NLA_TRACKS',export_materials='EXPORT',export_def_bones=False);print('done')
