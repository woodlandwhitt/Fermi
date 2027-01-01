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
def poly(mt,P,F,smooth=True): me=bpy.data.meshes.new('p');me.from_pydata([tuple(p) for p in P],[],F);o=bpy.data.objects.new('p',me);bpy.context.collection.objects.link(o);return fin(o,mt,smooth)
def shell(mt,secs,smooth=True,bev=0.,cap=True):
    """Lofts a skin through a list of closed cross-sections with equal point counts."""
    n=len(secs[0]);V=[p for q in secs for p in q];F=[(a*n+b,a*n+(b+1)%n,(a+1)*n+(b+1)%n,(a+1)*n+b) for a in range(len(secs)-1) for b in range(n)]
    if cap: F+=[tuple(range(n))[::-1],tuple((len(secs)-1)*n+b for b in range(n))]
    o=poly(mt,V,F,smooth);bpy.context.view_layer.objects.active=o;bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.normals_make_consistent(inside=False);bpy.ops.object.mode_set(mode='OBJECT')
    if bev: b=o.modifiers.new('b','BEVEL');b.width=bev;b.segments=2;b.limit_method='ANGLE';b.angle_limit=.5;o.modifiers.new('w','WEIGHTED_NORMAL')
    return o
def cut(o,c,r,h):
    bpy.ops.mesh.primitive_cylinder_add(vertices=36,radius=r,depth=h,location=c,rotation=(0,math.pi/2,0));q=bpy.context.object;m=o.modifiers.new('c','BOOLEAN');m.object=q;m.operation='DIFFERENCE';m.solver='EXACT';bpy.context.view_layer.objects.active=o;bpy.ops.object.select_all(action='DESELECT');o.select_set(True)
    o.modifiers.move(len(o.modifiers)-1,0);bpy.ops.object.modifier_apply(modifier=m.name);bpy.data.objects.remove(q)
def pickup():
    """A plain white crew-cab. No badge, no make. Front is -y."""
    reset();w=mat('pk_white',(214,214,210),.32,.1);g=mat('pk_glass',(16,19,21),.08,.1);b=mat('pk_black',(20,20,21),.6);c=mat('pk_chrome',(170,172,174),.22,.9);t=mat('pk_tyre',(22,21,21),.95);rl=mat('pk_red',(120,12,10),.25);hl=mat('pk_lamp',(210,214,216),.12);mud=mat('pk_mud',(74,62,48),.95)
    def sec(y,hw,z0,z1,tuck=.05,r=.10): return [(-hw+tuck,y,z0),(-hw,y,z0+.18),(-hw,y,z1-.20),(-hw+.03,y,z1-r),(-hw+r+.02,y,z1),(hw-r-.02,y,z1),(hw-.03,y,z1-r),(hw,y,z1-.20),(hw,y,z0+.18),(hw-tuck,y,z0)]
    hood=shell(w,[sec(-2.86,.84,.46,1.02),sec(-2.78,.95,.42,1.13),sec(-2.2,.99,.42,1.20),sec(-1.42,1.0,.42,1.25),sec(-1.3,1.0,.42,1.25)],bev=.012);cabl=shell(w,[sec(-1.3,1.0,.42,1.24),sec(.92,1.0,.42,1.24)],bev=.012);bed=shell(w,[sec(.95,1.0,.42,1.30),sec(2.78,1.0,.44,1.30),sec(2.84,.97,.48,1.28)],bev=.012)
    for o,y in((hood,-1.95),(bed,1.78)): cut(o,(0,y,.42),.50,3.)
    box(b,(0,1.88,1.10),(1.62,1.66,.44),bev=.01);box(mud,(0,1.88,.92),(1.60,1.64,.02),bev=0)
    bed_in=mat('pk_bed',(44,43,42),.9);box(bed_in,(0,1.86,1.30),(1.64,1.62,.02),bev=0)
    def gs(y,hw,z): return [(-hw,y,z),(hw,y,z)]
    shell(g,[[(-.93,-1.32,1.22),(.93,-1.32,1.22),(.93,.88,1.24),(-.93,.88,1.24)],[(-.76,-.58,1.84),(.76,-.58,1.84),(.78,.62,1.86),(-.78,.62,1.86)]],smooth=False,bev=.02)
    shell(w,[[(-.775,-.62,1.845),(.775,-.62,1.845),(.795,.66,1.865),(-.795,.66,1.865)],[(-.70,-.50,1.925),(.70,-.50,1.925),(.72,.54,1.935),(-.72,.54,1.935)]],bev=.03)
    for s in(1,-1):
        for a,q,wd in(((s*.945,-1.30,1.23),(s*.775,-.58,1.86),.05),((s*.945,-.22,1.23),(s*.79,-.06,1.87),.06),((s*.945,.86,1.23),(s*.795,.62,1.87),.09)):
            a,q=Vector(a),Vector(q);o=box(w,(a+q)/2,(.05,wd,(q-a).length),bev=.008);o.rotation_mode='QUATERNION';o.rotation_quaternion=Vector((0,0,1)).rotation_difference(q-a)
        box(b,(s*1.10,-.98,1.30),(.20,.09,.17),bev=.03);box(b,(s*1.01,-.25,.80),(.012,2.2,.012),bev=0)
        for y in(-.30,.88): box(b,(s*1.004,y,.86),(.006,.010,.74),bev=0)
        for y in(-.48,.62): box(w,(s*1.015,y,1.06),(.022,.17,.035),bev=.008)
        box(b,(s*.98,-.2,.40),(.10,2.3,.05),bev=.01)
        for y in(-1.95,1.78):
            torus(t,(s*.90,y,.39),.275,.105,n=36,m=12);cyl(t,(s*.90,y,.39),.36,.22,n=36,bev=.02);cyl(c,(s*.985,y,.39),.225,.05,n=30);cyl(b,(s*1.005,y,.39),.20,.03,n=30)
            for k in range(5): a=k*math.tau/5;box(c,(s*1.02,y+math.cos(a)*.11,.39+math.sin(a)*.11),(.02,.20,.055),(a,0,0),bev=.006)
            cyl(c,(s*1.03,y,.39),.05,.03)
        box(rl,(s*.90,2.80,1.05),(.16,.10,.36),bev=.015);box(hl,(s*.80,-2.80,.93),(.30,.10,.20),bev=.02);box(hl,(s*.72,-2.88,.62),(.12,.05,.08),bev=.01)
    box(b,(0,-2.845,.92),(1.18,.06,.26),bev=.02)
    for z in(.84,.92,1.0): box(c,(0,-2.88,z),(1.14,.02,.022),bev=.004)
    box(c,(0,-2.90,.60),(1.86,.16,.20),bev=.03);box(c,(0,2.93,.58),(1.84,.18,.18),bev=.03);box(b,(0,2.94,.69),(1.2,.17,.03),bev=.005);box(w,(0,2.835,.92),(1.44,.03,.70),bev=.01);box(b,(0,2.858,1.16),(.30,.012,.07),bev=.004);box(mat('pk_plate',(170,172,168),.5),(0,3.025,.58),(.30,.006,.15),bev=0)
    box(b,(0,0,.44),(1.5,5.0,.10),bev=0);out('pickup',math.pi)
def lamp():
    """The floor lamp: a black post of turned beads and a cream drum shade."""
    reset();b=mat('lamp_black',(26,22,20),.45);sh=mat('lamp_shade',(214,190,142),.9);br=mat('lamp_brass',(150,118,60),.35,.8);cyl(b,(0,0,.018),.155,.036,'z',36,.012);cyl(b,(0,0,.05),.10,.035,'z',30,.012);z=.085
    for i in range(14):
        r=.038 if i%2==0 else .030;bpy.ops.mesh.primitive_uv_sphere_add(segments=18,ring_count=10,radius=r,location=(0,0,z+r*.92));o=bpy.context.object;fin(o,b);z+=r*1.84;cyl(b,(0,0,z),.017,.012,'z',14)
    cyl(br,(0,0,z+.10),.008,.24,'z',12);z0=z+.09;n=40
    for r0,r1,flip in((.205,.185,0),(.200,.180,1)):
        P=[(r0*math.cos(i/n*math.tau),r0*math.sin(i/n*math.tau),z0) for i in range(n)]+[(r1*math.cos(i/n*math.tau),r1*math.sin(i/n*math.tau),z0+.27) for i in range(n)];F=[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)];poly(sh,P,[f[::-1] for f in F] if flip else F)
    torus(sh,(0,0,z0),.2025,.004,(0,0,0),40,6);torus(sh,(0,0,z0+.27),.1825,.004,(0,0,0),40,6);out('floor_lamp')
def pillow():
    reset();o_=mat('pil_orange',(214,98,40),.95);t=mat('pil_trim',(206,150,84),.95);n=14
    def cush(c,s,rot,m):
        P=[];F=[]
        for sd in(1,-1):
            b=len(P)
            for j in range(n+1):
                for i in range(n+1): u,v=i/n*2-1,j/n*2-1;h=(max(0,(1-u**4)*(1-v**4)))**.55*.42+.0;k=1-.07*(1-abs(u))*(abs(v)**3)-.0;P.append(Vector((u*(1-.09*(1-v*v)*0-.08*(1-abs(v))*abs(u)**3),v*(1-.08*(1-abs(u))*abs(v)**3),sd*h*.75))*s)
            for j in range(n):
                for i in range(n): q=(b+j*(n+1)+i,b+j*(n+1)+i+1,b+(j+1)*(n+1)+i+1,b+(j+1)*(n+1)+i);F.append(q if sd>0 else q[::-1])
        o=poly(m,P,F);o.location=c;o.rotation_euler=rot;return o
    a=cush((0,0,.23),.235,(math.radians(76),math.radians(9),0),o_)
    out('pillow')
def serape():
    """A striped wool blanket thrown over something."""
    reset();m=mat('serape_cloth',(255,255,255),.98);W,L,nu,nv=1.15,1.95,26,44;P=[];F=[];U=[];g=np.random.default_rng(6);ph=g.uniform(0,6,4)
    prof=[(-.34,.015),(-.27,.05),(-.235,.40),(-.20,.80),(-.10,.93),(.03,.90),(.09,.62),(.16,.30),(.30,.06),(.52,.012)];pr=np.array(prof);d=np.r_[0,np.cumsum(np.hypot(*np.diff(pr,axis=0).T))];d/=d[-1]
    for j in range(nv+1):
        v=j/nv;y,z=np.interp(v,d,pr[:,0]),np.interp(v,d,pr[:,1])
        for i in range(nu+1):
            u=i/nu*2-1;w=.030*math.sin(u*7+ph[0]+v*3)*(.3+v)+.018*math.sin(u*13+ph[1]);sag=.05*abs(u)**2*(z>.5);P.append((u*W/2*(1-.05*math.sin(v*9+ph[2]))+.05*v,y+w,max(.006,z-sag+.012*math.sin(u*9+ph[3]))));U.append((i/nu,v))
    for j in range(nv):
        for i in range(nu): a=j*(nu+1)+i;F.append((a,a+1,a+nu+2,a+nu+1))
    o=poly(m,P,F);uv=o.data.uv_layers.new(name='UVMap');[uv.data[l.index].uv.__init__(U[l.vertex_index]) if 0 else setattr(uv.data[l.index],'uv',U[l.vertex_index]) for l in o.data.loops];out('serape')
def tarps():
    """The heap at the left end of the cottage porch: camouflage and clear plastic over boxes."""
    reset();a=mat('tarp_a',(118,108,88),.85);c=mat('tarp_b',(168,160,146),.45);b=mat('tarp_box',(196,176,134),.9);k=mat('tarp_tray',(22,22,24),.7);n=34
    def heap(m,cx,cy,w,d,h,sd):
        g=np.random.default_rng(sd);q=g.normal(size=(7,2));f=g.uniform(0,6.28,7);P=[]
        for j in range(n+1):
            for i in range(n+1):
                u,v=i/n*2-1,j/n*2-1;r=math.hypot(u,v);e=max(0,1-r**2.2);z=h*e**.7*(.75+.25*math.sin(u*3.1+f[0])*math.cos(v*2.3+f[1]))+sum(.030*math.sin((u*q[t][0]+v*q[t][1])*6+f[t]) for t in range(7))*(e**.4)*.55;P.append((cx+u*w*(1+.10*math.sin(v*5+f[2])),cy+v*d*(1+.10*math.sin(u*4+f[3])),max(.008+.004*abs(math.sin(u*20)),z)))
        poly(m,P,[(j*(n+1)+i,j*(n+1)+i+1,(j+1)*(n+1)+i+1,(j+1)*(n+1)+i) for j in range(n) for i in range(n)])
    heap(a,-.25,.0,.62,.42,.66,3);heap(c,.42,-.04,.60,.40,.44,8);box(b,(.02,-.46,.20),(.26,.22,.40),bev=.01);box(k,(.55,-.50,.06),(.72,.26,.11),bev=.02);cyl(k,(-1.02,-.1,.19),.17,.38,'z',24,.01,.14);out('tarp_heap')
def bits():
    """Iron ball, box fan, bucket, wire plant cone, plank, utility pedestal, planters."""
    reset();m=mat('ball_iron',(46,42,38),.42,.6);bpy.ops.mesh.primitive_uv_sphere_add(segments=36,ring_count=20,radius=.36,location=(0,0,.35));fin(bpy.context.object,m);out('iron_ball')
    reset();m=mat('fan_box',(176,166,142),.6);k=mat('fan_dark',(40,38,34),.7);box(m,(0,0,.21),(.30,.14,.42),bev=.012);box(k,(0,-.072,.22),(.24,.006,.32),bev=0);[box(m,(0,-.077,.08+i*.028),(.24,.006,.008),bev=0) for i in range(11)];tube(m,[(-.11,0,.42),(-.11,0,.50),(.11,0,.50),(.11,0,.42)],.007);out('box_fan',math.pi)
    reset();m=mat('buck_grey',(150,148,142),.6);cyl(m,(0,0,.14),.115,.28,'z',28,.004,.145);torus(m,(0,0,.28),.146,.007,(0,0,0),30,6);cyl(mat('buck_in',(60,58,54),.9),(0,0,.283),.138,.002,'z',28);out('bucket_grey')
    reset();m=mat('cone_rust',(108,52,32),.8,.3)
    for a in range(4): t=a*math.pi/2;tube(m,[(.19*math.cos(t),.19*math.sin(t),0),(.012*math.cos(t),.012*math.sin(t),1.28)],.0045)
    for z in(.10,.42,.74,1.02): torus(m,(0,0,z),.19*(1-z/1.36),.004,(0,0,0),24,5)
    out('plant_cone')
    reset();m=mat('ped_green',(142,166,140),.6);box(m,(0,0,.30),(.24,.24,.60),bev=.04,taper=(.94,.94,0));box(m,(0,0,.62),(.27,.27,.07),bev=.03);box(mat('ped_plate',(196,196,186),.5),(0,-.122,.45),(.10,.004,.07),bev=0);out('pedestal',math.pi)
    reset();m=mat('pic_wood',(74,62,50),.95)
    for i in range(5): box(m,(0,-.30+i*.15,.74),(1.83,.135,.04),bev=.006)
    for s in(1,-1):
        for i in(0,1): box(m,(0,s*(.62+i*.14),.44),(1.83,.13,.04),bev=.006)
        box(m,(s*.62,0,.42),(.045,1.50,.09),bev=.006);box(m,(s*.62,0,.69),(.045,.74,.09),bev=.006)
        for q in(1,-1): box(m,(s*.665,q*.42,.36),(.045,.10,.86),(math.radians(q*29),0,0),bev=.006)
    out('picnic_table')
    reset();m=mat('ben_blue',(134,166,182),.75)
    for i in range(6): box(m,(-.55+i*.22,.22,.66),(.10,.025,.62),(math.radians(-14),0,0),bev=.005)
    for i in range(5): box(m,(0,-.24+i*.10,.40-i*.016),(1.28,.085,.025),bev=.005)
    for s in(1,-1): box(m,(s*.62,-.25,.28),(.06,.05,.58),bev=.005);box(m,(s*.62,.22,.20),(.06,.05,.42),bev=.005);box(m,(s*.62,-.03,.60),(.13,.66,.028),bev=.006)
    box(m,(0,.16,.93),(1.28,.03,.10),(math.radians(-14),0,0),bev=.005);out('blue_bench')
def bowl():
    """One of the cat's steel bowls."""
    reset();m=mat('bowl_steel',(188,188,186),.28,.9);P=[(.098,0),(.100,.004),(.088,.062),(.088,.068),(.083,.070),(.078,.066),(.072,.030),(.058,.018),(0,.016)];n=40;V=[(r*math.cos(2*math.pi*i/n),r*math.sin(2*math.pi*i/n),z) for r,z in P[:-1] for i in range(n)]+[(0,0,P[-1][1])];F=[(k*n+i,k*n+(i+1)%n,(k+1)*n+(i+1)%n,(k+1)*n+i) for k in range(len(P)-2) for i in range(n)]+[((len(P)-2)*n+i,(len(P)-2)*n+(i+1)%n,len(V)-1) for i in range(n)]
    poly(m,V,F);out('steel_bowl')
def pump():
    """The old cast-iron hand pump by the spring house, on its stone."""
    reset();m=mat('pump_iron',(44,52,46),.55,.5);w=mat('pump_rust',(104,62,40),.85,.2);cyl(mat('pump_stone',(138,134,124),.95),(0,0,.05),.27,.10,'z',24,.01)
    cyl(m,(0,0,.125),.115,.05,'z',28,.006);cyl(m,(0,0,.52),.048,.78,'z',24,.002);cyl(m,(0,0,.93),.062,.07,'z',28,.008);cyl(m,(0,0,1.10),.082,.30,'z',28,.012,.090);torus(m,(0,0,1.25),.090,.012,(0,0,0),30,8);cyl(m,(0,0,1.285),.088,.05,'z',28,.01,.045);cyl(w,(0,0,1.37),.013,.16,'z',12,.001)
    tube(m,[(0,-.07,1.10),(0,-.20,1.12),(0,-.27,1.10),(0,-.295,1.02)],.030);cyl(m,(0,-.296,1.005),.040,.03,'z',20,.004)
    box(m,(0,.085,1.33),(.030,.05,.14),bev=.006);tube(w,[(0,-.02,1.445),(0,.10,1.40),(0,.24,1.28),(0,.36,1.06),(0,.42,.80),(0,.47,.70)],.014);cyl(w,(0,.10,1.398),.017,.05,'x',12,.002)
    out('hand_pump',math.pi)
def gate():
    """White walk-through baby gate. The leaf swings; the frame stays in the doorway."""
    reset();w=mat('gate_white',(214,214,210),.4);h=mat('gate_latch',(120,150,176),.4);r=mat('gate_red',(170,40,30),.5)
    box(w,(.31,0,.045),(.62,.024,.024),bev=.004);box(w,(.31,0,.745),(.62,.024,.024),bev=.004)
    for i in range(9): cyl(w,(.012+i*.0745,0,.395),.0062,.70,'z',10,.001)
    box(w,(.565,0,.775),(.14,.040,.045),bev=.012);box(h,(.545,-.021,.775),(.05,.004,.022),bev=0);box(r,(.625,0,.79),(.016,.034,.030),bev=.004)
    ms=[o for o in bpy.data.objects if o.type=='MESH']
    for o in ms:
        bpy.context.view_layer.objects.active=o;bpy.ops.object.select_all(action='DESELECT');o.select_set(True)
        for m in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=m.name)
    [o.select_set(True) for o in ms];bpy.context.view_layer.objects.active=ms[0];bpy.ops.object.join();o=bpy.context.object;bpy.ops.object.transform_apply(location=True,rotation=True,scale=True);o.name='gate_leaf';bpy.ops.export_scene.gltf(filepath=O+'../world/gate.glb',export_format='GLB',use_selection=True,export_yup=True,export_animations=False);print('gate ok')
for f in(sys.argv[1:] or['mower','binbags','cabinet','toy','wreath','pickup','lamp','pillow','serape','tarps','bits','gate']): globals()[f]()
D=json.load(open(O+'dims.json'));D.update(dims);json.dump(D,open(O+'dims.json','w'),indent=0)
