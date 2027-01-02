"""Everybody: the people it has quieted. Clothed figures with empty eyes and jaws that hang too far."""
from mhlib import *
import shutil
G='/home/claude/fermi/game/assets/creatures/';TX=G+'tex/';os.makedirs(TX,exist_ok=True)
CA='macrodetails/caucasian-';UN='macrodetails/universal-'
def T(sex,age,w='averageweight',m='averagemuscle',**k):
    d={f'{CA}{sex}-{age}':1,f'{UN}{sex}-{age}-{m}-{w}':1};d.update(k.get('x',{}));return d
P={'ruth':(T('female','young','minweight'),['female_elegantsuit01'],'long01','middleage_caucasian_female'),
 'dale':(T('male','old'),['male_casualsuit04','shoes05'],'short04','old_caucasian_male'),
 'hunter':(T('male','young','averageweight','maxmuscle'),['male_worksuit01','shoes03'],'short02','middleage_caucasian_male'),
 'farmer':(T('male','old','minweight'),['male_casualsuit02','shoes05','fedora01'],None,'old_caucasian_male'),
 'meter':(T('female','old'),['female_casualsuit01','shoes02'],'bob01','old_caucasian_female'),
 'boy':(T('male','young','minweight','minmuscle'),['male_casualsuit05','shoes04'],'short01','middleage_caucasian_male'),
 'walt':(T('male','old','minweight','minmuscle'),['male_casualsuit06','shoes05'],'short03','old_caucasian_male'),
 'nell':(T('female','young'),['male_casualsuit05','shoes04'],'ponytail01','young_caucasian_female'),
 'nellold':(T('female','old','minweight'),['male_casualsuit05','shoes04'],'ponytail01','old_caucasian_female')}
def tex(src,n,sz):
    from PIL import Image,ImageFilter
    if 'casualsuit' in n and n.endswith('_d'):   # plain worn cloth: folds from the shading map, no prints
        f=TX+n+'.jpg';col=dict(zip(['male_casualsuit02','male_casualsuit04','male_casualsuit05','male_casualsuit06','female_casualsuit01','female_casualsuit02'],[(92,84,70),(120,74,58),(70,78,92),(134,128,112),(104,92,84),(66,72,60)]))[n[6:-2]]
        a=np.asarray(Image.open(src.replace('diffuse','ao')).convert('L').resize((sz,sz))).astype(float)/255;r=np.random.default_rng(len(n)).normal(size=(sz,sz));g=np.asarray(Image.fromarray((np.clip(.5+r*.2,0,1)*255).astype('uint8')).filter(ImageFilter.GaussianBlur(1.2))).astype(float)/255
        Image.fromarray(np.clip((a**1.5)[...,None]*np.array(col)*(.75+.5*g[...,None]),0,255).astype('uint8')).save(f,quality=90);return
    f=TX+n+'.jpg'
    if not os.path.exists(f): im=Image.open(src).convert('RGB');im.thumbnail((sz,sz));im.save(f,quality=90)
def build(n):
    bpy.ops.wm.read_factory_settings(use_empty=True);bpy.context.scene.render.fps=30
    tg,cl,hair,sk=P[n];h=Human(tg)
    def st(b):
        q=b.split('.')[0]
        if q.startswith('neck'):return 1.45,.88,(0,0,0)
        if q.startswith('lowerarm') or q.startswith('upperarm'):return 1.12,.92,(0,0,0)
        if q.startswith('finger'):return 1.35,.9,(0,0,0)
        return 1,1,(0,0,0)
    h.stretch(st);h.merge(CORE+[f for f in FING if '-1' in f]);W=h.wmat();dele=set();obs=[];mats={}
    def M(k):
        if k not in mats: mats[k]=bpy.data.materials.new(k)
        return mats[k]
    for c in cl:
        pth=f'{SYS}clothes/{c}/{c}.mhclo';V,F,uv,w,dv=clothes(h,pth);dele|=dv;o=mkmesh(c,B2(V),F,uv,M('cloth_'+c));skin(o,None,h.order,w);obs.append(o)
        for f in os.listdir(f'{SYS}clothes/{c}'):
            if 'diffuse' in f: tex(f'{SYS}clothes/{c}/{f}','cloth_'+c+'_d',1024)
            if 'normal' in f: tex(f'{SYS}clothes/{c}/{f}','cloth_'+c+'_n',1024)
    if hair:
        V,F,uv,w,_=clothes(h,f'{SYS}hair/{hair}/{hair}.mhclo');o=mkmesh(hair,B2(V),F,uv,M('hair_'+hair));skin(o,None,h.order,w);obs.append(o)
        from PIL import Image
        for f in os.listdir(f'{SYS}hair/{hair}'):
            if 'diffuse' in f and not os.path.exists(TX+f'hair_{hair}_d.png'): im=Image.open(f'{SYS}hair/{hair}/{f}').convert('RGBA');im.thumbnail((1024,1024));im.save(TX+f'hair_{hair}_d.png')
    I=h.group(['body'],dele);V,F,uv,u=sub(h.V,h.F,h.FT,h.T,I);o=mkmesh('body',B2(V),F,uv,M('skin_'+sk));skin(o,None,h.order,W[u]);obs.append(o)
    fs=[f for f in os.listdir(f'{SYS}skins/{sk}') if 'diffuse' in f or f.endswith('.png')];tex(f'{SYS}skins/{sk}/{fs[0]}','skin_'+sk+'_d',2048)
    I=h.group(['helper-l-eye','helper-r-eye']);V,F,uv,u=sub(h.V,h.F,h.FT,h.T,I);c=np.array([V[V[:,0]>0].mean(0),V[V[:,0]<0].mean(0)]);V=np.array([(x-c[int(x[0]<0)])*.93+c[int(x[0]<0)]+[0,0,-.09] for x in V]);w=np.zeros((len(V),len(h.order)));w[:,h.order.index('head')]=1
    o=mkmesh('eyes',B2(V),F,uv,M('void'));skin(o,None,h.order,w);obs.append(o)
    bpy.ops.object.select_all(action='DESELECT');[x.select_set(True) for x in obs];bpy.context.view_layer.objects.active=obs[-2];bpy.ops.object.join();ob=bpy.context.view_layer.objects.active;ob.name='Body'
    arm=armature(h,'Rig');[ob.modifiers.remove(m) for m in list(ob.modifiers)];ob.parent=arm;ob.modifiers.new('arm','ARMATURE').object=arm
    f_=sum(len(p.vertices)-2 for p in ob.data.polygons);m_=ob.modifiers.new('d','DECIMATE');m_.ratio=11000/f_;ob.modifiers.move(1,0);bpy.context.view_layer.objects.active=ob;bpy.ops.object.modifier_apply(modifier='d')
    z=min(v.co.z for v in ob.data.vertices);arm.location.z=-z
    print(n,'tris',sum(len(p.vertices)-2 for p in ob.data.polygons),'h',max(v.co.z for v in ob.data.vertices)-z)
    A=Anim(arm);curl={f'finger{i}-1.{s}':(-24-6*i,0,0) for s in 'LR' for i in range(2,6)}
    d=add({'upperarm01.L':(0,40,0),'upperarm01.R':(0,-40,0),'lowerarm01.L':(-9,6,0),'lowerarm01.R':(-9,-6,0),'upperleg01.L':(0,7,0),'upperleg01.R':(0,-7,0)},curl)
    jaw={'jaw':(34,0,0)}
    S={'stand':add(d,{'neck02':(8,0,0),'head':(10,0,0)}),'stand_b':add(d,{'neck02':(6,14,0),'head':(4,16,6),'spine03':(0,-4,0)}),'stand_c':add(d,{'spine05':(8,0,0),'spine03':(10,0,0),'neck02':(24,0,0),'head':(22,0,0)}),
     'twist':add(d,jaw,{'neck01':(0,0,34),'neck02':(0,0,42),'neck03':(0,0,40),'head':(-10,0,44)}),
     'stare':add(d,jaw,{'neck02':(-6,16,0),'head':(-8,22,0)}),
     'lean':add(d,jaw,{'spine05':(12,0,0),'spine03':(16,0,0),'neck02':(-14,-10,0),'head':(-22,-14,0),'upperleg01.L':(-14,0,0),'lowerleg01.L':(18,0,0),'upperarm01.L':(-24,0,0),'upperarm01.R':(-32,0,0)}),
     'reach':add(d,jaw,{'spine05':(10,0,0),'spine03':(8,0,0),'neck02':(-10,8,0),'head':(-14,12,0),'upperarm01.L':(-86,0,-6),'upperarm01.R':(-72,0,6),'lowerarm01.L':(-10,0,0),'lowerarm01.R':(-20,0,0),'wrist.L':(20,0,0),'wrist.R':(26,0,0),'upperleg01.R':(-20,0,0),'lowerleg01.R':(16,0,0),'upperleg01.L':(14,0,0)})}
    for k,p in S.items(): A.start(k);A.key(1,p,ground=0);A.key(2,p,ground=0)
    A.start('walk');N=12
    for k in range(N+1):
        t=k/N*2*math.pi;p={}
        for s,ph in(('L',0),('R',math.pi)):
            q=t+ph;sw=math.cos(q);l=max(0,-math.sin(q));p=add(p,{f'upperleg01.{s}':(-17*sw-l*8,0,0),f'lowerleg01.{s}':(26*l+3,0,0),f'foot.{s}':(9*sw,0,0)})
        A.key(1+k*5,add(S['stand_b'],jaw,p,{'root':(0,3*math.sin(t),0),'spine03':(3,-5*math.sin(t),0),'head':(3*math.cos(2*t),8*math.sin(t+1),0),'upperarm01.L':(4*math.cos(t+math.pi),0,0)}),ground=0)
    bpy.ops.wm.save_as_mainfile(filepath=f'/home/claude/art/cre/p_{n}.blend');export(G+f'p_{n}.glb',[arm,ob])
for n in (sys.argv[1:] or P): build(n)
