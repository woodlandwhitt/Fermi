"""The Rafter, the Uprights and the turkeys."""
from mhlib import *
G='/home/claude/fermi/game/assets/creatures/';C_='/home/claude/art/cre/';kk=lambda x:np.clip(x,0,1)[:,None]
def reset(): bpy.ops.wm.read_factory_settings(use_empty=True);bpy.context.scene.world=bpy.data.worlds.new('w');bpy.context.scene.render.fps=30
def tubes(paths,seg=5):
    V=[];F=[]
    for P,r0,r1 in paths:
        b=len(V);n=len(P)
        for i,p in enumerate(P):
            r=r0+(r1-r0)*i/(n-1);d=np.array(P[min(i+1,n-1)])-np.array(P[max(i-1,0)]);d=d/(np.linalg.norm(d)+1e-9);u=np.cross(d,[.3,.9,.1]);u/=np.linalg.norm(u)+1e-9;w=np.cross(d,u)
            V+=[np.array(p)+r*(math.cos(a)*u+math.sin(a)*w) for a in np.linspace(0,2*np.pi,seg,endpoint=False)]
        F+=[[b+i*seg+j,b+i*seg+(j+1)%seg,b+(i+1)*seg+(j+1)%seg,b+(i+1)*seg+j] for i in range(n-1) for j in range(seg)]
    return np.array(V),F
def lowpoly(b,name,tris):
    low=b.copy();low.data=b.data.copy();low.name=name;bpy.context.collection.objects.link(low);mod(low,'DECIMATE',ratio=min(1,tris/len(low.data.polygons)/2));low.data.color_attributes.remove(low.data.color_attributes[0])
    bpy.context.view_layer.objects.active=low;bpy.ops.object.select_all(action='DESELECT');low.select_set(True);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(66),island_margin=.004);bpy.ops.object.mode_set(mode='OBJECT');low.data.shade_smooth();return low
def sculptbase(h,V,F,vox=.0046):
    b=mkmesh('body',V,F);seal(b);mod(b,'SUBSURF',levels=1,render_levels=1);mod(b,'REMESH',mode='VOXEL',voxel_size=vox);biggest(b);mod(b,'SMOOTH',factor=.4,iterations=1);mod(b,'SUBSURF',levels=1,render_levels=1);return b
def fing(s,c): return {f'finger{i}-{j}.{s}':(-c*(.6+.12*i),0,0) for i in range(2,6) for j in(1,2)}
def rafter():
    reset();h=Human({'macrodetails/caucasian-male-old':1.3,'macrodetails/universal-male-old-minmuscle-minweight':1.35,'macrodetails/height/male-old-minmuscle-minweight-maxheight':.6,'head/head-age-incr':1})
    def st(b):
        q=b.split('.')[0]
        if q[:8] in('upperarm','lowerarm'):return 1.85,.66,(0,0,0)
        if q.startswith('finger'):return 2.2,.8,(0,0,0)
        if q.startswith('metacarpal') or q=='wrist':return 1.5,.8,(0,0,0)
        if q[:8] in('upperleg','lowerleg'):return 1.45,.64,(0,0,0)
        if q.startswith('spine'):return .92,.8,(0,0,0)
        if q.startswith('neck'):return 2.1,.62,(0,0,0)
        if q=='foot' or q.startswith('toe'):return 1.7,.75,(0,0,0)
        return 1.0,1.0,(0,0,0)
    h.stretch(st);h.merge(CORE+FING);s=.9;h.V*=s;[d.__setitem__(k,v*s) for d in(h.head,h.tail) for k,v in list(d.items())];W=h.wmat();V=B2(h.V);z0=V[[v for f in h.group(['body']) for v in h.F[f]],2].min()
    VV,F,_,u=sub(h.V,h.F,h.FT,h.T,h.group(['body']));VV=B2(VV);E,EF,_,eu=sub(h.V,h.F,h.FT,h.T,h.group(['helper-l-eye','helper-r-eye']));E=B2(E);ec=[E[E[:,0]>0].mean(0),E[E[:,0]<0].mean(0)]
    b=sculptbase(h,VV,F);v=getv(b);n=getn(b);print('rafter hi',len(v));wh=nearw(VV,W[u],v,3);ix={k:i for i,k in enumerate(h.order)};hw=wh[:,ix['head']]+wh[:,ix['jaw']]
    er=.0285;es=np.zeros(len(v));nv=v.copy()   # swollen blind eyes push through the lids
    for c in ec:
        c=c+np.array([0,.004,0]);d=v-c;L=np.linalg.norm(d,axis=1);m=(L<er*1.25)&(d[:,1]<.012);t=sm(er*1.25,er*.8,L)*m;nv+=((c+d/np.maximum(L,1e-6)[:,None]*er)-v)*t[:,None];es=np.maximum(es,sm(er*.98,er*.8,np.hypot(d[:,0],d[:,2]))*m*(d[:,1]<0))
    v=nv;mc=B2(h.V[h.J['oris05____head' if 'oris05____head' in h.J else list(h.J)[0]]].mean(0)[None])[0]
    md=v-mc;mouth=np.exp(-(md[:,2]/.007)**2)*sm(.05,.035,np.abs(md[:,0]))*(hw>.5)*(n[:,1]<.2);stitch=np.exp(-(md[:,2]/.016)**2)*sm(.05,.04,np.abs(md[:,0]))*(np.abs(np.sin(md[:,0]*np.pi/.0095))**8<.35)*(hw>.5)*(n[:,1]<.2)
    wr=ridge(v*np.array([26,26,70]),3);cr=np.clip(ridge(v*22+9,2)-.95,0,1);tend=np.sin(fbm(v*np.array([30,30,3]),2)*9);tor=wh[:,[ix[k] for k in('spine04','spine03','spine02','spine01')]].sum(1);rib=np.sin((v[:,2]+np.abs(v[:,0])*.5)*2*np.pi/.05)
    d=(.0032*(wr-.8)-.006*cr+.0022*tend*(1-hw)+.0055*rib*tor)*(1-es)+.005*fbm(v*8,3)*(1-es)-.007*mouth+.004*stitch;setv(b,v+n*d[:,None])
    m=fbm(v*6,4);col=np.array([.17,.105,.065])*(1+.7*m[:,None]);col=col+(np.array([.05,.032,.022])-col)*kk(cr*3+.6*(wr<.45));col=col+(np.array([.34,.25,.16])-col)*kk(.5*sm(.1,.6,fbm(v*11+7,3))+.25*(rib>.5)*tor)
    col=col+(np.array([.45,.41,.33])*(1+.3*noise(v*140)[:,None])-col)*kk(es*1.2);col=col+(np.array([.02,.012,.01])-col)*kk(mouth*1.2);col=col+(np.array([.42,.36,.25])-col)*kk(stitch*.8);hand=wh[:,[i for k,i in ix.items() if 'finger' in k]].sum(1);col=col+(np.array([.035,.025,.02])-col)*kk(.8*hand);paint(b,col)
    low=lowpoly(b,'Rafter',30000);bake(b,low,C_+'rafter');arm=armature(h,'Rig');skin(low,arm,h.order,nearw(VV,W[u],getv(low),4));bpy.data.objects.remove(b)
    r=np.random.default_rng(5);hc=B2(h.head['head'])+np.array([0,-.01,.13]);Ps=[]
    for i in range(110):
        a=r.uniform(0,2*np.pi);e=r.uniform(.15,1.25);p=hc+np.array([math.sin(a)*math.cos(e)*.075,math.cos(a)*math.cos(e)*.095,math.sin(e)*.10]);q=[p];dr=(p-hc)*1.2;L=r.uniform(.22,.55)
        for k in range(7): dr=dr*.62+np.array([r.normal()*.012,r.normal()*.012,-.045]);q.append(q[-1]+dr*L*1.7)
        Ps.append((q,.0016,.0004))
    HV,HF=tubes(Ps,3);hr=mkmesh('Hair',HV,HF,mat=bpy.data.materials.new('strands'));w=np.zeros((len(HV),len(h.order)));w[:,ix['head']]=1;skin(hr,arm,h.order,w);hr['keepmat']=1;arm.location.z=-z0
    A=Anim(arm)
    fold=add({'spine05':(26,0,0),'spine04':(24,0,0),'spine03':(24,0,0),'spine02':(22,0,0),'spine01':(20,0,0),'neck01':(16,0,0),'neck02':(18,0,0),'neck03':(14,0,0),'head':(10,0,20),'upperleg01.L':(-128,0,-10),'upperleg01.R':(-122,0,10),'lowerleg01.L':(138,0,0),'lowerleg01.R':(134,0,0),'upperarm01.L':(-40,58,30),'upperarm01.R':(-30,-58,-30),'lowerarm01.L':(-118,0,0),'lowerarm01.R':(-126,0,0)},fing('L',40),fing('R',44))
    spider={'root':(62,0,0),'spine05':(8,0,0),'spine03':(6,0,0),'neck01':(-26,0,0),'neck02':(-34,0,0),'neck03':(-34,0,0),'head':(-34,0,0),'upperleg01.L':(-86,-38,-18),'upperleg01.R':(-86,38,18),'lowerleg01.L':(96,0,0),'lowerleg01.R':(96,0,0),'foot.L':(-30,0,0),'foot.R':(-30,0,0),'upperarm01.L':(-64,-26,0),'upperarm01.R':(-64,26,0),'lowerarm01.L':(-52,0,0),'lowerarm01.R':(-52,0,0),'wrist.L':(70,0,0),'wrist.R':(70,0,0)}
    A.start('fold')
    for f in range(0,121,15): t=f/120*2*math.pi;A.key(f+1,add(fold,{'spine02':(1.4*math.sin(t),0,0),'head':(3*math.sin(t+1),0,5*math.sin(t))}))
    A.start('unfold');hang=add(fold,{k:(-v[0]*.75,0,0) for k,v in fold.items() if k.startswith(('spine','upperleg','lowerleg','lowerarm'))})
    A.key(1,fold);A.key(8,add(fold,{'head':(0,0,-70)}));A.key(38,add(fold,{'head':(-30,0,-20)}));A.key(80,hang);A.key(110,add(hang,{'head':(-26,0,10)}))
    A.start('crawl')
    for k in range(9):
        t=k/8*2*math.pi;p={}
        for s,g,ph in(('L',1,0),('R',-1,math.pi)):
            q=t+ph;p=add(p,{f'upperarm01.{s}':(-24*math.cos(q),-10*g*max(0,math.sin(q)),0),f'lowerarm01.{s}':(-30*max(0,math.sin(q)),0,0),f'upperleg01.{s}':(22*math.cos(q),0,0),f'lowerleg01.{s}':(24*max(0,-math.sin(q)),0,0)})
        A.key(1+k*2.5,add(spider,p,{'head':(0,10*math.sin(t*2),14*math.sin(t)),'spine03':(0,0,10*math.sin(t))}),(0,0,-.42+.03*math.cos(2*t)))
    A.start('grab');A.key(1,spider,(0,0,-.42));hit=add(spider,{'root':(-52,0,0),'upperarm01.L':(-20,20,-30),'upperarm01.R':(-20,-20,30),'lowerarm01.L':(30,0,0),'lowerarm01.R':(30,0,0),'neck02':(24,0,0),'neck03':(20,0,0),'head':(20,0,0)},fing('L',-20),fing('R',-20));A.key(6,hit,(0,-.4,-.1))
    for i in range(7): A.key(9+i*4,add(hit,{'head':(6*(-1)**i,14*(-1)**(i//2),8*(-1)**i)}),(0,-.42,-.1))
    bpy.ops.wm.save_as_mainfile(filepath=C_+'rafter.blend');export(G+'rafter.glb',[arm,low,hr])
def upright():
    reset();h=Human({'macrodetails/caucasian-male-old':1,'macrodetails/universal-male-old-minmuscle-minweight':1.1,'macrodetails/height/male-old-minmuscle-minweight-maxheight':.7})
    def st(b):
        q=b.split('.')[0]
        if q[:8]=='upperarm':return 1.0,.8,(0,0,0)
        if q[:8]=='lowerarm':return 1.35,.62,(0,0,0)
        if q.startswith('finger'):return 1.1,1.25,(0,0,0)
        if q.startswith('upperleg'):return 1.0,1.0,(0,0,0)
        if q.startswith('lowerleg'):return 1.3,.6,(0,0,0)
        if q.startswith('spine'):return 1.06,1.12,(0,0,0)
        if q.startswith('neck'):return 2.0,1.05,(0,0,0)
        if q=='foot' or q.startswith('toe'):return .6,.8,(0,0,0)
        return 1,1,(0,0,0)
    h.stretch(st);h.merge(CORE);W=h.wmat();hi,jw=h.order.index('head'),h.order.index('jaw');drop=[i for i in range(len(h.V)) if W[i,hi]+W[i,jw]>.6]
    VV,F,_,u=sub(h.V,h.F,h.FT,h.T,h.group(['body'],drop));VV=B2(VV);z0=VV[:,2].min();b=sculptbase(h,VV,F,.0055);v=getv(b);n=getn(b);print('upright hi',len(v));wh=nearw(VV,W[u],v,3);ix={k:i for i,k in enumerate(h.order)}
    hd=B2(h.head['head']);sh=wh[:,[ix[k] for k in('spine01','spine02','neck01','neck02','neck03','clavicle.L','clavicle.R','shoulder01.L','shoulder01.R')]].sum(1)
    fur=np.abs(noise(v*np.array([85,85,13])+fbm(v*9,2)[:,None]*2.5));clump=np.abs(noise(v*np.array([26,26,5])+4));d=-.006*fur+.016*clump*(.5+sh)+.02*sh*np.clip(fbm(v*9,2),0,1);setv(b,v+n*d[:,None])
    m=fbm(v*4,4);col=np.array([.15,.105,.07])*(1+.6*m[:,None]);col=col+(np.array([.045,.032,.024])-col)*kk(.9*(1-clump*3));col=col+(np.array([.33,.27,.2])-col)*kk(.7*sm(.18,.5,fur)*(.4+.6*(n[:,1]<-.4)));ext=wh[:,[i for k,i in ix.items() if k.startswith(('wrist','foot'))]].sum(1);col=col+(np.array([.018,.014,.012])-col)*kk(ext*1.2)
    col=col+(np.array([.12,.03,.022])-col)*kk(sm(hd[2]-.13,hd[2]-.02,v[:,2])*1.1);paint(b,col);low=lowpoly(b,'Upright',22000);bake(b,low,C_+'upright');arm=armature(h,'Rig');skin(low,arm,h.order,nearw(VV,W[u],getv(low),4));bpy.data.objects.remove(b)
    old=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath='/home/claude/art/obj/deerskull.glb');new=[o for o in bpy.data.objects if o not in old];ms=[o for o in new if o.type=='MESH'];bpy.context.view_layer.update()
    for o in ms: M_=o.matrix_world.copy();o.data.transform(M_);o.parent=None;o.matrix_world=Matrix()
    bpy.ops.object.select_all(action='DESELECT');[o.select_set(True) for o in ms];bpy.context.view_layer.objects.active=ms[0];(len(ms)>1 and bpy.ops.object.join());sk=bpy.context.view_layer.objects.active;[bpy.data.objects.remove(o) for o in list(bpy.data.objects) if o not in old and o!=sk];print('skull parts',len(ms),'hi',len(sk.data.polygons),tuple(sk.dimensions))
    im=[x for x in bpy.data.images if x.name.startswith('Image')][0];px=np.empty(im.size[0]*im.size[1]*4,np.float32);im.pixels.foreach_get(px);px=px.reshape(im.size[1],im.size[0],4)[...,:3]
    me=sk.data;n_=len(me.loops);uv=np.empty(n_*2,np.float32);me.uv_layers[0].data.foreach_get('uv',uv);uv=uv.reshape(-1,2);li=np.empty(n_,np.int32);me.loops.foreach_get('vertex_index',li);lc=px[np.clip((uv[:,1]*im.size[1]).astype(int),0,im.size[1]-1),np.clip((uv[:,0]*im.size[0]).astype(int),0,im.size[0]-1)]
    vc=np.zeros((len(me.vertices),3));vc[li]=lc
    if len(me.color_attributes):
        ca=me.color_attributes[0];cc=np.empty(len(ca.data)*4,np.float32);ca.data.foreach_get('color',cc);cc=cc.reshape(-1,4)[:,:3];print('vertex colour',ca.domain,cc.mean(0));t_=np.ones_like(vc)
        if ca.domain=='POINT': t_=cc
        else: t_[li]=cc
        vc=vc*t_
    while len(me.color_attributes): me.color_attributes.remove(me.color_attributes[0])
    q=getv(sk);setv(sk,(q-(q.max(0)+q.min(0))/2)*(.78/(q.max(0)-q.min(0))[2]));print('bone colour',vc.mean(0));hi_=sk;paint(hi_,vc)
    mod(hi_,'WELD',merge_threshold=2e-5);sk=lowpoly(hi_,'Skull',15000);bake(hi_,sk,C_+'skull',1024);bpy.data.objects.remove(hi_)
    q=getv(sk)
    # snout currently hangs down and forward; lift the face to look straight ahead, seated on the neck
    a=math.radians(-38);R=np.array(Matrix.Rotation(a,3,'X'));q=q@R.T;q+=hd+np.array([0,-.075,.135]);setv(sk,q);sk.name='Skull';sk.data.materials.clear();sk.data.materials.append(bpy.data.materials.new('skull'));sk['keepmat']=1
    w=np.zeros((len(q),len(h.order)));w[:,ix['head']]=1;skin(sk,arm,h.order,w);arm.location.z=-z0;A=Anim(arm)
    d=add({'upperarm01.L':(-34,40,0),'upperarm01.R':(-34,-40,0),'lowerarm01.L':(-62,8,0),'lowerarm01.R':(-68,-8,0),'wrist.L':(96,0,0),'wrist.R':(98,0,0),'spine05':(10,0,0),'spine03':(12,0,0),'neck01':(6,0,0),'neck03':(-14,0,0),'head':(-10,0,0),'upperleg01.L':(-26,5,0),'upperleg01.R':(-26,-5,0),'lowerleg01.L':(52,0,0),'lowerleg01.R':(52,0,0),'foot.L':(-16,0,0),'foot.R':(-16,0,0)})
    A.start('stand')
    for f in range(0,151,15): t=f/150*2*math.pi;A.key(f+1,add(d,{'root':(0,2*math.sin(t),0),'spine03':(1.5*math.sin(2*t),0,0),'head':(2*math.sin(t*2),4*math.sin(t),6*math.sin(t+1))}),ground=0)
    A.start('tilt');A.key(1,d,ground=0);A.key(9,add(d,{'neck02':(0,20,0),'head':(0,34,0)}),ground=0);A.key(70,add(d,{'neck02':(0,21,0),'head':(0,36,0)}),ground=0)
    A.start('walk')
    for k in range(13):
        t=k/12*2*math.pi;p={}
        for s,ph in(('L',0),('R',math.pi)): q_=t+ph;l=max(0,-math.sin(q_));p=add(p,{f'upperleg01.{s}':(-22*math.cos(q_)-12*l,0,0),f'lowerleg01.{s}':(30*l,0,0),f'foot.{s}':(10*math.cos(q_),0,0)})
        A.key(1+k*3.5,add(d,p,{'root':(0,5*math.sin(t),0),'neck02':(4*math.cos(2*t),0,0),'head':(0,-6*math.sin(t),0)}),ground=0)
    bpy.ops.wm.save_as_mainfile(filepath=C_+'upright.blend');export(G+'upright.glb',[arm,low,sk])
def turkey():
    reset();bpy.ops.import_scene.gltf(filepath='/home/claude/art/obj/turkey.glb');o=[x for x in bpy.data.objects if x.type=='MESH'][0];bpy.context.view_layer.update();o.data.transform(o.matrix_world);o.parent=None;o.matrix_world=Matrix();[bpy.data.objects.remove(x) for x in list(bpy.data.objects) if x!=o]
    mod(o,'DECIMATE',ratio=7000/len(o.data.polygons));im=[x for x in bpy.data.images if x.size[0]>256][0];im.scale(1024,1024);im.filepath_raw=C_+'tkskin_d.png';im.file_format='PNG';im.save()
    v=getv(o);c=(v.max(0)+v.min(0))/2;v=(v-c)*(1.0/(v.max(0)-v.min(0))[0]);v=np.stack([v[:,1],v[:,0],v[:,2]],1);v[:,0]*=-1  # head toward -Y
    y=v[:,1];np.savez(C_+'tk.npz',y=y)
    def bend(v,y0,y1,ang):   # curl everything ahead of y0 upward
        t=sm(y0,y1,v[:,1]);a=ang*t;cy,cz=y0,0.;dy,dz=v[:,1]-cy,v[:,2]-cz;r=v.copy();r[:,1]=cy+dy*np.cos(a)+dz*np.sin(a);r[:,2]=cz-dy*np.sin(a)+dz*np.cos(a);return r
    w0=sm(-.14,-.30,y);v[:,0]*=1-.35*w0;v=bend(v,-.13,-.30,math.radians(78));hv=y<-.40;pv=v[hv].mean(0) if hv.any() else v.mean(0);a=math.radians(-70);t=sm(-.37,-.42,y);d=v-pv;rot=np.stack([d[:,0],d[:,1]*math.cos(a)+d[:,2]*math.sin(a),-d[:,1]*math.sin(a)+d[:,2]*math.cos(a)],1);v=v*(1-t[:,None])+(pv+rot)*t[:,None]
    a=math.radians(-14);v=np.stack([v[:,0]*1.25,v[:,1]*math.cos(a)-v[:,2]*math.sin(a),v[:,1]*math.sin(a)*1+v[:,2]*math.cos(a)*1.15],1);v[:,2]+=.42;setv(o,v);o.name='Body';o.data.materials.clear();o.data.materials.append(bpy.data.materials.new('turkey'))
    P=[]
    for s in(-1,1):
        x=.055*s;P+=[([(x,.03,.40),(x*1.1,.05,.24),(x*1.1,.0,.02)],.02,.008)]+[([(x*1.1,.0,.02),(x*1.1+.05*math.sin(q),-.08*math.cos(q),.004)],.007,.003) for q in(-.6,0,.6,math.pi)]
    LV,LF=tubes(P,5);lg=mkmesh('Legs',LV,LF,mat=bpy.data.materials.new('legs'))
    class H_:pass
    q=H_();q.order=['root','neck','head','leg.L','leg.R'];q.par={'root':None,'neck':'root','head':'neck','leg.L':'root','leg.R':'root'};inv=lambda p:np.array([p[0],p[2],-p[1]])*10
    top=v[v[:,1]<-.05];hz=v[:,2].max();q.head={'root':inv((0,.1,.42)),'neck':inv((0,-.14,.46)),'head':inv((0,pv[1],hz-.06)),'leg.L':inv((.055,.03,.40)),'leg.R':inv((-.055,.03,.40))};q.tail={'root':inv((0,-.1,.44)),'neck':inv((0,-.18,.62)),'head':inv((0,pv[1]-.08,hz-.05)),'leg.L':inv((.055,0,.02)),'leg.R':inv((-.055,0,.02))}
    arm=armature(q,'Rig');W=np.zeros((len(v),5));nk=sm(-.12,-.26,y);hh=sm(-.36,-.42,y);W[:,0]=1-nk;W[:,1]=nk*(1-hh);W[:,2]=nk*hh;skin(o,arm,q.order,W);w=np.zeros((len(LV),5));w[:,3]=LV[:,0]>0;w[:,4]=LV[:,0]<=0;skin(lg,arm,q.order,w);A=Anim(arm)
    A.start('idle');[A.key(f,p) for f,p in((1,{}),(12,{'head':(0,0,30)}),(40,{'head':(0,0,34),'neck':(4,0,0)}),(46,{'head':(0,0,-24)}),(80,{'head':(4,0,-26)}),(90,{}))]
    A.start('peck');[A.key(f,p) for f,p in((1,{}),(10,{'neck':(96,0,0),'root':(16,0,0),'head':(-20,0,0)}),(14,{'neck':(106,0,0),'root':(20,0,0)}),(18,{'neck':(92,0,0),'root':(16,0,0),'head':(-14,0,0)}),(22,{'neck':(106,0,0),'root':(20,0,0)}),(36,{}))]
    A.start('stare');A.key(1,{'neck':(-10,0,0)});A.key(2,{'neck':(-10,0,0)})
    A.start('walk')
    for k in range(9): t=k/8*2*math.pi;A.key(1+k*2.5,{'leg.L':(-28*math.cos(t),0,0),'leg.R':(28*math.cos(t),0,0),'neck':(9*math.sin(2*t),0,0),'root':(0,3*math.sin(t),0)})
    bpy.ops.wm.save_as_mainfile(filepath=C_+'turkey.blend');export(G+'turkey.glb',[arm,o,lg])
for f in sys.argv[1:]: globals()[f]()
