"""Things from the brick shed and the back room that no library had: the riding mower, the bin of bags, the black cabinet, the feather toy, iron porch bracket, black twig wreath."""
import bpy,math,json,sys,numpy as np
from mathutils import Vector,Matrix
O='/home/claude/fermi/game/assets/props/';dims={};R=np.random.default_rng(3)
def reset(): bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(n,c,r=.5,m=0.):
    q=bpy.data.materials.get(n)
    if q: return q
    q=bpy.data.materials.new(n);q.use_nodes=True;b=q.node_tree.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=(*[(v/255)**2.2 for v in c],1);b.inputs['Roughness'].default_value=r;b.inputs['Metallic'].default_value=m;return q
def fin(o,mt,smooth=True,bev=0.):
    o.data.materials.clear();o.data.materials.append(mt)
    if bev: b=o.modifiers.new('b','BEVEL');b.width=bev;b.segments=2;b.limit_method='ANGLE'
    if smooth: o.data.shade_smooth()
    if bev: w=o.modifiers.new('w','WEIGHTED_NORMAL')
    return o
def box(mt,c,s,rot=(0,0,0),bev=.01,taper=None):   # x right, y back, z up; front is -y
    bpy.ops.mesh.primitive_cube_add(size=1,location=c,rotation=rot);o=bpy.context.object;o.scale=s;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if taper:
        for v in o.data.vertices:
            if v.co.z>0: v.co.x*=taper[0];v.co.y=v.co.y*taper[1]+taper[2]
    return fin(o,mt,True,bev)
def cyl(mt,c,r,h,ax='x',n=28,bev=0.,r2=None):
    bpy.ops.mesh.primitive_cone_add(vertices=n,radius1=r,radius2=r if r2 is None else r2,depth=h,location=c,rotation={'x':(0,math.pi/2,0),'y':(math.pi/2,0,0),'z':(0,0,0)}[ax]);return fin(bpy.context.object,mt,True,bev or min(.004,h*.2))
def torus(mt,c,R_,r,rot=(0,math.pi/2,0),n=36,m=10): bpy.ops.mesh.primitive_torus_add(major_radius=R_,minor_radius=r,major_segments=n,minor_segments=m,location=c,rotation=rot);return fin(bpy.context.object,mt)
def tube(mt,P,r):
    cu=bpy.data.curves.new('t','CURVE');cu.dimensions='3D';cu.bevel_depth=r;cu.bevel_resolution=0 if r<.0075 else 2;cu.resolution_u=2 if r<.0075 else 6;sp=cu.splines.new('NURBS' if len(P)>3 else 'POLY');sp.points.add(len(P)-1)
    for p,q in zip(sp.points,P): p.co=(*q,1)
    if len(P)>3: sp.use_endpoint_u=True;sp.order_u=3
    o=bpy.data.objects.new('t',cu);bpy.context.collection.objects.link(o);bpy.context.view_layer.objects.active=o;bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.ops.object.convert(target='MESH');return fin(bpy.context.object,mt)
def out(n,turn=0.):
    ms=[o for o in bpy.data.objects if o.type=='MESH'];bpy.context.view_layer.update()
    for o in ms:
        bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
        for m in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=m.name)
    bpy.ops.object.select_all(action='DESELECT');[o.select_set(True) for o in ms];bpy.context.view_layer.objects.active=ms[0]
    if len(ms)>1: bpy.ops.object.join()
    o=bpy.context.object;bpy.ops.object.transform_apply(location=True,rotation=True,scale=True);o.data.transform(Matrix.Rotation(turn,4,'Z'));v=np.array([x.co for x in o.data.vertices]);lo,hi=v.min(0),v.max(0);o.data.transform(Matrix.Translation((-(lo[0]+hi[0])/2,-(lo[1]+hi[1])/2,-lo[2])));o.name=n;d=hi-lo;f=sum(len(p.vertices)-2 for p in o.data.polygons);dims[n]=[round(float(d[0]),2),round(float(d[2]),2),round(float(d[1]),2),f]
    bpy.ops.export_scene.gltf(filepath=O+n+'.glb',export_format='GLB',use_selection=True,export_yup=True,export_animations=False);print(n,dims[n])
def mower():
    reset();red=mat('mow_red',(196,58,24),.42);dk=mat('mow_black',(28,28,29),.6);rub=mat('mow_tyre',(24,23,22),.95);st=mat('mow_steel',(96,92,86),.5,.7);seat=mat('mow_seat',(34,33,33),.55);lens=mat('mow_lens',(205,200,182),.2);dust=mat('mow_deck',(150,52,28),.7)
    box(red,(0,-.52,.60),(.46,.66,.36),bev=.05,taper=(.86,.92,.02));box(red,(0,-.86,.56),(.40,.06,.30),bev=.03);box(dk,(0,-.893,.58),(.32,.012,.20),bev=.003)
    for i in range(5): box(st,(0,-.90,.50+i*.04),(.30,.008,.008),bev=.001)
    for s in(1,-1): cyl(lens,(s*.12,-.89,.655),.038,.03,'y');box(dk,(s*.236,-.5,.60),(.006,.30,.12),bev=.002)
    box(dk,(0,-.17,.80),(.42,.10,.14),(math.radians(-24),0,0),bev=.02);tube(dk,[(0,-.17,.80),(0,-.02,.98)],.018);torus(dk,(0,.0,.995),.165,.013,(math.radians(-42),0,0),36,8)
    for a in(90,210,330): r_=math.radians(a);tube(dk,[(0,.0,.995),(.16*math.cos(r_),.16*math.sin(r_)*math.cos(math.radians(42)),.995-.16*math.sin(r_)*math.sin(math.radians(42)))],.009)
    box(red,(0,.55,.52),(.86,.62,.10),bev=.045);box(red,(0,.58,.40),(.42,.60,.20),bev=.02)
    for s in(1,-1): box(red,(s*.36,.55,.48),(.20,.66,.12),bev=.05);box(dk,(s*.32,.0,.29),(.26,.52,.03),bev=.008);box(red,(s*.36,.86,.42),(.18,.05,.20),bev=.02)
    box(seat,(0,.50,.66),(.44,.42,.11),bev=.045);box(seat,(0,.74,.86),(.42,.10,.40),(math.radians(-12),0,0),bev=.05);box(st,(0,.55,.59),(.20,.30,.05),bev=.004);tube(st,[(.30,.38,.55),(.34,.30,.78)],.009);cyl(dk,(.345,.29,.80),.02,.05,'z')
    cyl(dust,(0,.0,.17),.43,.13,'z',40,.02);box(dust,(-.44,.02,.17),(.26,.34,.10),bev=.02);box(dk,(0,-.4,.36),(.30,.9,.08),bev=.01);box(st,(0,-.62,.22),(.70,.05,.05),bev=.006);box(st,(0,.60,.26),(.62,.07,.07),bev=.006)
    for s in(1,-1):
        for y,r,w in((-.62,.19,.14),(.60,.27,.21)):
            x=s*(.40 if y<0 else .42);torus(rub,(x,y,r),r*.72,r*.28+.012,n=40,m=12);cyl(rub,(x,y,r),r*.86,w*.84,n=40,bev=.02);cyl(mat('mow_rim',(198,190,170),.5,.1),(x+s*w*.18,y,r),r*.52,w*.62,n=30);cyl(st,(x+s*w*.5,y,r),r*.14,.03)
            for k in range(22): a=k/22*6.283;box(rub,(x,y+math.cos(a)*(r+.004),r+math.sin(a)*(r+.004)),(w*.74,.02,.018),(a-math.pi/2,0,.35*s),bev=0)
    out('mower',math.pi)
def binbags():
    reset();b=mat('bin_black',(22,23,24),.45);w=mat('bag_white',(176,177,174),.38);box(b,(0,0,.42),(.56,.56,.84),bev=.03,taper=(1.12,1.12,0));box(b,(0,0,.86),(.70,.70,.05),bev=.02)
    for s in(1,-1): cyl(b,(s*.24,.27,.10),.10,.05)
    for c,r in(((-.03,-.02,1.02),.30),((.16,.10,1.14),.20),((.52,-.20,.21),.27),((.55,.22,.19),.23)):
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=4,radius=r,location=c);o=bpy.context.object;q=R.normal(size=(9,3))
        for v in o.data.vertices: d=v.co.normalized();k=sum(math.sin(d.dot(Vector(a))*5+i)*.030 for i,a in enumerate(q));k+=.10*max(0,d.z)**6*2.2;v.co=v.co*(1+k);v.co.z=max(v.co.z*.86,-r*.66)
        fin(o,w);tube(w,[(c[0],c[1],c[2]+r*.86),(c[0]+.02,c[1],c[2]+r*1.10),(c[0]+.07,c[1]+.02,c[2]+r*1.06)],.012)
    out('bin_bags')
def cabinet():
    reset();b=mat('cab_black',(26,28,31),.42,.35);e=mat('cab_edge',(44,47,50),.4,.5);l=mat('cab_label',(206,204,196),.7);k=mat('cab_ink',(40,38,36),.8);ch=mat('cab_chrome',(150,150,148),.25,.9);box(b,(0,0,.93),(.76,.44,1.80),bev=.006);box(e,(0,0,.02),(.74,.42,.04),bev=.002)
    for s in(1,-1):
        box(b,(s*.187,-.226,.93),(.366,.018,1.74),bev=.005)
        for z in(.22,1.62):
            for i in range(4): box(e,(s*.187,-.238,z+i*.032),(.20,.010,.010),(math.radians(35),0,0),bev=.002)
        box(l,(s*.29,-.2365,1.12 if s>0 else .72),(.055,.002,.145),bev=0)
        for i in range(7): box(k,(s*.29,-.238,(1.12 if s>0 else .72)-.05+i*.014),(.036,.001,.003 if i%3 else .006),bev=0)
    box(ch,(.03,-.245,1.0),(.02,.03,.13),bev=.004);out('black_cabinet',math.pi)
def toy():
    reset();c=mat('toy_cloth',(214,200,160),.95);f=mat('toy_feather',(18,140,176),.85);tube(c,[(-.10,0,.018),(-.03,.012,.03),(.05,0,.026),(.12,-.015,.018),(.17,-.02,.014)],.016)
    for i in range(5): a=R.uniform(0,6.28);tube(c,[(-.02+i*.012,0,.04),(-.02+i*.012+.03*math.cos(a),.03*math.sin(a),.055),(-.02+i*.012+.05*math.cos(a),.05*math.sin(a),.012)],.004)
    V=[];F=[]
    for cx in(-.095,.075):
        for i in range(150):
            d=R.normal(size=3);d[2]=abs(d[2])*.6;d/=np.linalg.norm(d);s=np.cross(d,R.normal(size=3));s/=np.linalg.norm(s);L=R.uniform(.03,.06);b=len(V);p=np.array([cx,0,.018]);V+=[p+s*.0022,p-s*.0022,p+d*L*.6+s*.0016+[0,0,.004],p+d*L*.6-s*.0016+[0,0,.004],p+d*L+R.normal(size=3)*.005];F+=[(b,b+1,b+3,b+2),(b+2,b+3,b+4)]
    me=bpy.data.meshes.new('f');me.from_pydata([tuple(v) for v in V],[],F);o=bpy.data.objects.new('f',me);bpy.context.collection.objects.link(o);f.use_backface_culling=False;fin(o,f);out('cat_toy')
def wreath():
    reset();b=mat('twig_black',(30,25,21),.95)
    for i in range(40):
        a0=R.uniform(0,6.28);n=9;sp=R.uniform(.9,1.9);r0=.215+R.normal()*.022;z=R.normal()*.022;tube(b,[((r0+.018*math.sin(k*1.3+i)+(.05 if k==n-1 and i%4==0 else 0))*math.cos(a0+sp*k/(n-1)),z+.014*math.cos(k*1.7+i),(r0+.018*math.sin(k*1.3+i)+(.05 if k==n-1 and i%4==0 else 0))*math.sin(a0+sp*k/(n-1))) for k in range(n)],R.uniform(.0035,.0065))
    out('twig_wreath')
for f in(sys.argv[1:] or['mower','binbags','cabinet','toy','wreath']): globals()[f]()
D=json.load(open(O+'dims.json'));D.update(dims);json.dump(D,open(O+'dims.json','w'),indent=0)
