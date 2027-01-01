"""Furniture that works: carcasses with separate drawers and doors, made beds, a fridge with a door, books, a trunk, and a blanket that really lies over its chair.
Every piece stands on the origin with its front toward +z. Drawers and doors are their own meshes, so the game can pull them open."""
from kit import *
import bmesh
OUT='/home/claude/fermi/game/assets/world/';PR='/home/claude/fermi/game/assets/props/';R=np.random.default_rng(11)
def knob(k,x,y,z,m='brass',r=.016):
    k.box(m,x-.006,y-.006,z,x+.006,y+.006,z+.014,col=False,cut=3);k.box(m,x-r,y-r*.8,z+.012,x+r,y+r*.8,z+.026,col=False,cut=3);k.box(m,x-r*.7,y-r,z+.014,x+r*.7,y+r,z+.024,col=False,cut=3)
def pull(k,x,y,z,w=.09,m='iron'): k.box(m,x-w/2,y-.006,z+.016,x+w/2,y+.006,z+.026,col=False,cut=3);[k.box(m,a-.005,y-.005,z,a+.005,y+.005,z+.018,col=False,cut=3) for a in(x-w/2+.006,x+w/2-.006)]
def drawer(n,w,h,d,m,inn='draw_in',hw='knob',two=False,lip=.012):
    """Front at z 0..0.02, tray behind it. Open at the top."""
    k=Kit();k.box(m,-w/2,0,0,w/2,h,.020,col=False,along='x',cut=1);k.box(m,-w/2+.022,.018,.020,w/2-.022,h-.018,.026,col=False,along='x',cut=1);t=.011;a,b=w/2-.018,h-.035
    for x in(-a,a-t): k.box(inn,x,.012,-d,x+t,b,0,col=False,cut=1)
    k.box(inn,-a,.012,-d,a,b,-d+t,col=False,cut=1);k.box(inn,-a+t,.012,-d+t,a-t,.020,0,col=False,cut=1)
    for x in((-w*.27,w*.27) if two else (0,)): (knob if hw=='knob' else pull)(k,x,h/2,.026 if hw=='knob' else .020)
    return k.bake(n,OUT,rays=10,dist=.5)
def cupdoor(n,w,h,m,hw=1):
    """Hinged on the left edge, panelled both sides."""
    k=Kit();k.box(m,0,0,0,w,h,.020,col=False,cut=1)
    for z0,z1 in((.020,.027),(-.005,0)):
        for q in((0,0,.055,h),(w-.055,0,w,h),(.055,0,w-.055,.06),(.055,h-.06,w-.055,h)): k.box(m,q[0]+.002,q[1]+.002,z0,q[2]-.002,q[3]-.002,z1,col=False,cut=1)
    knob(k,w-.03,h*.5 if h<.6 else h*.62,.027)
    for y in(.08,h-.12): k.box('iron',-.004,y,.004,.022,y+.045,.030,col=False,cut=3)
    return k.bake(n,OUT,rays=8,dist=.4)
def kitchen():
    o=[];c='white_cab'
    def unit(n,w,drawers,doors,sink=False,h=.88,d=.57):
        k=Kit();t=.018;z0,z1=-d,0.
        for x in(-w/2,w/2-t): k.box(c,x,.0,z0,x+t,h,z1,col=False,cut=1)
        k.box(c,-w/2,.085,z0,w/2,.10,z1,col=False,cut=1);k.box('soot',-w/2,0,z0,w/2,.085,z1-.05,col=False,cut=1);k.box('draw_in',-w/2+t,.10,z0,w/2-t,h,z0+.008,col=False,cut=1)
        for y0,y1 in((.10,.125),(.655,.685),(h-.022,h)): k.box(c,-w/2,y0,z1-.022,w/2,y1,z1,col=False,cut=1)
        m=max(drawers,doors)
        for i in range(m+1): x=-w/2+i*(w-.034)/m;k.box(c,x,.10,z1-.022,x+.034,h,z1,col=False,cut=1)
        k.box('draw_in',-w/2+t,.40,z0+.01,w/2-t,.415,z1-.06,col=False,cut=1)   # the shelf inside
        if sink: k.box(c,-w/2,.685,z1-.022,w/2,h-.02,z1-.004,col=False,cut=1)
        a,b=(.0,.0)
        if sink:
            for q in((-w/2-.005,z0,-.36,z1+.028),(.36,z0,w/2+.005,z1+.028),(-.36,z1-.10,.36,z1+.028),(-.36,z0,.36,z0+.07)): k.box('counter',q[0],h,q[1],q[2],h+.036,q[3],col=False,cut=1)
        else: k.box('counter',-w/2-.005,h,z0,w/2+.005,h+.036,z1+.028,col=False,cut=1)
        k.box('counter',-w/2-.005,h+.036,z0,w/2+.005,h+.12,z0+.018,col=False,cut=1);return k.bake(n,OUT,rays=14,dist=.9)
    o+=unit('kbase',.94,2,2)+unit('ksink',1.34,2,2,True);o+=drawer('dr_kit',.437,.155,.46,c,hw='pull');o+=cupdoor('cd_kit',.437,.50,c);o+=cupdoor('cd_sink',.637,.50,c)
    k=Kit();w,h,d,t=.94,.82,.31,.018
    for x in(-w/2,w/2-t): k.box(c,x,0,-d,x+t,h,0,col=False,cut=1)
    for y in(0,.27,.54,h-t): k.box(c if y in(0,h-t) else 'draw_in',-w/2+t,y,-d,w/2-t,y+t,-.012 if y in(0,h-t) else -.05,col=False,cut=1)
    k.box('draw_in',-w/2,0,-d,w/2,h,-d+.008,col=False,cut=1);k.box(c,-.016,0,-.02,.016,h,0,col=False,cut=1);k.box(c,-w/2-.02,h,-d,w/2+.02,h+.05,.03,col=False,cut=1);o+=k.bake('kwall',OUT,rays=14,dist=.8);o+=cupdoor('cd_wall',.452,.80,c);return o
def desk():
    k=Kit();m='walnut';w,h,d,t=1.36,.76,.64,.022;k.box(m,-w/2-.02,h-.032,-d/2-.015,w/2+.02,h,d/2+.02,col=False,cut=1);px=w/2-.40
    for x in(px,w/2-t): k.box(m,x,.05,-d/2,x+t,h-.032,d/2,col=False,cut=1)
    k.box(m,-w/2,.0,-d/2,-w/2+t,h-.032,d/2,col=False,cut=1);k.box(m,-w/2,.25,-d/2,w/2,h-.032,-d/2+.016,col=False,cut=1);k.box(m,px,.0,-d/2,w/2,.05,d/2-.03,col=False,cut=1)
    for y in(.05,.275,.50,.672): k.box(m,px+t,y,-d/2+.02,w/2-t,y+.014,d/2-.002,col=False,cut=1)
    for x in(-w/2+t,px-.018): k.box(m,x,h-.16,-d/2+.02,x+.018,h-.032,d/2,col=False,cut=1)
    k.box(m,-w/2+t,h-.16,d/2-.018,-w/2+t+.10,h-.032,d/2,col=False,cut=1);k.box(m,px-.118,h-.16,d/2-.018,px-.018,h-.032,d/2,col=False,cut=1);k.box(m,-w/2+.11,h-.046,d/2-.018,px-.11,h-.032,d/2,col=False,cut=1);o=k.bake('desk',OUT,rays=14,dist=.9)
    o+=drawer('dr_desk_s',.352,.206,.52,m)+drawer('dr_desk_t',.352,.146,.52,m)+drawer('dr_desk_c',.66,.10,.46,m,two=True);return o
def dresser():
    k=Kit();m='oak';w,h,d,t=1.04,.94,.46,.022
    for x in(-w/2,w/2-t): k.box(m,x,0,-d/2,x+t,h-.03,d/2,col=False,cut=1)
    k.box(m,-w/2-.02,h-.03,-d/2-.01,w/2+.02,h,d/2+.02,col=False,cut=1);k.box(m,-w/2,.06,-d/2,w/2,h-.03,-d/2+.014,col=False,cut=1);k.box(m,-w/2+t,.06,-d/2,w/2-t,.10,d/2,col=False,cut=1)
    for y in(.345,.59,.735): k.box(m,-w/2+t,y-.008,-d/2+.02,w/2-t,y+.008,d/2,col=False,cut=1)
    k.box(m,-.009,.743,-d/2+.02,.009,h-.03,d/2,col=False,cut=1);k.beam(m,(-w/2+.03,.055,d/2-.012),(w/2-.03,.055,d/2-.012),.022,.05);o=k.bake('dresser',OUT,rays=14,dist=.9);o+=drawer('dr_dres_l',.992,.233,.38,m,two=True)+drawer('dr_dres_m',.992,.225,.38,m,two=True)+drawer('dr_dres_n',.992,.125,.38,m,two=True)+drawer('dr_dres_s',.484,.160,.38,m);return o
def small():
    o=[];m='walnut'
    k=Kit();w,h,d=.46,.60,.38   # nightstand: one drawer, a shelf under it
    for x in(-1,1):
        for z in(-1,1): k.box(m,x*(w/2-.02)-.019,0,z*(d/2-.02)-.019,x*(w/2-.02)+.019,h-.022,z*(d/2-.02)+.019,col=False,cut=1)
    k.box(m,-w/2-.015,h-.022,-d/2-.01,w/2+.015,h,d/2+.02,col=False,cut=1);k.box(m,-w/2+.02,.15,-d/2+.01,w/2-.02,.168,d/2-.01,col=False,cut=1)
    for x in(-w/2+.004,w/2-.018): k.box(m,x,h-.20,-d/2+.02,x+.014,h-.022,d/2-.02,col=False,cut=1)
    k.box(m,-w/2+.02,h-.20,-d/2+.004,w/2-.02,h-.022,-d/2+.018,col=False,cut=1);k.box(m,-w/2+.03,h-.20,d/2-.03,w/2-.03,h-.182,d/2-.006,col=False,cut=1);o+=k.bake('nights',OUT,rays=14,dist=.7);o+=drawer('dr_night',.372,.152,.29,m)
    k=Kit();w,h,d=.86,.77,.34   # hall table: turned-looking legs, two drawers
    for x in(-1,1):
        for z in(-1,1):
            X,Z=x*(w/2-.03),z*(d/2-.03)
            for y0,y1,r in((0,.06,.014),(.06,.10,.022),(.10,.46,.016),(.46,.52,.026),(.52,h-.022,.024)): k.box(m,X-r,y0,Z-r,X+r,y1,Z+r,col=False,cut=1)
    k.box(m,-w/2-.02,h-.022,-d/2-.01,w/2+.02,h,d/2+.02,col=False,cut=1);k.box(m,-w/2+.02,h-.16,-d/2+.005,w/2-.02,h-.022,-d/2+.020,col=False,cut=1)
    for x in(-w/2+.012,w/2-.027): k.box(m,x,h-.16,-d/2+.02,x+.015,h-.022,d/2-.02,col=False,cut=1)
    k.box(m,-w/2+.05,h-.16,d/2-.03,w/2-.05,h-.146,d/2-.008,col=False,cut=1);k.box(m,-.012,h-.16,d/2-.03,.012,h-.022,d/2-.008,col=False,cut=1);o+=k.bake('hallt',OUT,rays=14,dist=.7);o+=drawer('dr_hall',.366,.120,.25,m)
    k=Kit();w,h,d=.46,.55,.46   # square side table with a drawer
    for x in(-1,1):
        for z in(-1,1): k.box(m,x*(w/2-.025)-.019,0,z*(d/2-.025)-.019,x*(w/2-.025)+.019,h-.022,z*(d/2-.025)+.019,col=False,cut=1)
    k.box(m,-w/2-.02,h-.022,-d/2-.02,w/2+.02,h,d/2+.02,col=False,cut=1);k.box(m,-w/2+.02,h-.155,-d/2+.01,w/2-.02,h-.022,-d/2+.025,col=False,cut=1)
    for x in(-w/2+.010,w/2-.025): k.box(m,x,h-.155,-d/2+.03,x+.015,h-.022,d/2-.03,col=False,cut=1)
    k.box(m,-w/2+.04,h-.155,d/2-.03,w/2-.04,h-.141,d/2-.010,col=False,cut=1);k.box(m,-w/2+.02,.14,-d/2+.02,w/2-.02,.155,d/2-.02,col=False,cut=1);o+=k.bake('sidet',OUT,rays=14,dist=.7);o+=drawer('dr_side',.366,.112,.36,m)
    k=Kit();m='ebony';w,h,d=.64,.60,.48   # a low stand for the television
    k.box(m,-w/2-.02,h-.028,-d/2-.01,w/2+.02,h,d/2+.02,col=False,cut=1);k.box(m,-w/2,.14,-d/2,w/2,.16,d/2,col=False,cut=1);k.box(m,-w/2,.14,-d/2,w/2,h-.028,-d/2+.012,col=False,cut=1)
    for x in(-w/2,w/2-.02): k.box(m,x,.0,-d/2,x+.02,h-.028,d/2,col=False,cut=1)
    o+=k.bake('tvst',OUT,rays=14,dist=.7);k=Kit();m='ebony';w,h,d=1.02,.79,.40   # the long dark console with the red stone top
    k.box('red_marble',-w/2-.02,h-.032,-d/2-.01,w/2+.02,h,d/2+.02,col=False,cut=1)
    for x in(-w/2+.022,w/2-.022):
        for z in(-d/2+.022,d/2-.022): k.box(m,x-.022,0,z-.022,x+.022,h-.032,z+.022,col=False,cut=1)
    for y in(.13,.38): k.box(m,-w/2+.01,y,-d/2+.01,w/2-.01,y+.022,d/2-.01,col=False,cut=1)
    k.box(m,-w/2+.02,h-.19,-d/2+.006,w/2-.02,h-.032,-d/2+.022,col=False,cut=1);k.box(m,-.012,h-.19,-d/2+.02,.012,h-.032,d/2-.008,col=False,cut=1);k.box(m,-w/2+.04,h-.19,-d/2+.02,w/2-.04,h-.174,d/2-.008,col=False,cut=1)
    for x in(-w/2+.006,w/2-.020): k.box(m,x,h-.19,-d/2+.03,x+.014,h-.032,d/2-.03,col=False,cut=1)
    o+=k.bake('console',OUT,rays=14,dist=.7);o+=drawer('dr_cons',.446,.138,.31,m);return o
def bookcase():
    k=Kit();m='white_cab';w,h,d,t=.88,1.96,.29,.022;BK=('book_a','book_b','book_c','book_d','book_e','book_f')
    for x in(-w/2,w/2-t): k.box(m,x,0,-d/2,x+t,h,d/2,col=False,cut=1)
    k.box('beadboard',-w/2,0,-d/2,w/2,h,-d/2+.010,col=False,cut=1,along='y');k.box(m,-w/2-.03,h,-d/2,w/2+.03,h+.05,d/2+.03,col=False,cut=1);k.box(m,-w/2+t,0,-d/2,w/2-t,.10,d/2-.01,col=False,cut=1)
    S=(.10,.46,.79,1.12,1.44,1.74)
    for y in S[1:]: k.box(m,-w/2+t,y-.02,-d/2+.01,w/2-t,y,d/2-.006,col=False,cut=1)
    for s,y in enumerate(S[:-1]):
        x=-w/2+t+.012;top=S[s+1]-y-.03
        while x<w/2-t-.05:
            if R.random()<.10: x+=R.uniform(.03,.14);continue
            b=R.uniform(.018,.052);hh=min(top-.01,R.uniform(.17,.30));dd=R.uniform(.13,.20);lean=R.random()<.07;q=BK[int(R.integers(0,6))];z1=d/2-.03-R.uniform(0,.025)
            if lean: k.beam(q,(x+.02,y,z1-dd/2),(x+.02+hh*.28,y+hh*.95,z1-dd/2),b,dd);x+=hh*.28+b+.02;continue
            k.box(q,x,y,z1-dd,x+b,y+hh,z1,col=False,along='y',cut=1);k.box('paper',x+.003,y+hh-.003,z1-dd+.003,x+b-.003,y+hh-.0015,z1-.004,col=False,cut=1)
            if R.random()<.5: k.box('brass',x+.002,y+hh*.78,z1,x+b-.002,y+hh*.80,z1+.0008,col=False,cut=1)
            x+=b+.0015
        if s in(1,3): k.box(BK[s],-.10,y+top-.06,-.02,.16,y+top-.02,.13,col=False,cut=1) if 0 else None
    return k.bake('bookcase',OUT,rays=14,dist=.7)
def fridge():
    """A round-shouldered old refrigerator. Solid all the way round, with a door."""
    def rbox(x0,y0,z0,x1,y1,z1,r,m,seg=4):
        bpy.ops.mesh.primitive_cube_add(size=1,location=((x0+x1)/2,-(z0+z1)/2,(y0+y1)/2));o=bpy.context.object;o.scale=(x1-x0,z1-z0,y1-y0);bpy.ops.object.transform_apply(location=True,rotation=False,scale=True);b=o.modifiers.new('b','BEVEL');b.width=r;b.segments=seg;b.limit_method='ANGLE';bpy.ops.object.modifier_apply(modifier='b');o.data.materials.clear();o.data.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m));o.data.shade_smooth();w=o.modifiers.new('w','WEIGHTED_NORMAL');bpy.ops.object.modifier_apply(modifier='w');return o
    def uvc(o):
        me=o.data
        if not me.uv_layers: me.uv_layers.new(name='UVMap')
        uv=me.uv_layers.active
        for p in me.polygons:
            n=p.normal;a=int(np.argmax(np.abs(np.array(n))))
            for li in p.loop_indices: c=me.vertices[me.loops[li].vertex_index].co;uv.data[li].uv=(c.y,c.z) if a==0 else (c.x,c.z) if a==1 else (c.x,c.y)
        ca=me.color_attributes.new('Color','FLOAT_COLOR','POINT')
        for i,v in enumerate(me.vertices): g=min(1,.55+v.co.z*1.1);ca.data[i].color=(g,g,g,1)
        me.color_attributes.active_color=ca
    def join(n,L):
        [uvc(o) for o in L];bpy.ops.object.select_all(action='DESELECT');[o.select_set(True) for o in L];bpy.context.view_layer.objects.active=L[0];bpy.ops.object.join();o=bpy.context.object;o.name=n;return o
    W,H,D=.74,1.60,.62
    L=[rbox(-W/2,.05,-D/2,W/2,H,D/2-.06,.055,'enamel')];bo=L[0];bpy.ops.mesh.primitive_cube_add(size=1,location=(0,-(D/2-.06-.20),.05+(H-.05)/2));q=bpy.context.object;q.scale=(W-.10,.44,H-.05-.14);bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);q.data.materials.append(bpy.data.materials.new('enamel_in'));md=bo.modifiers.new('c','BOOLEAN');md.object=q;md.operation='DIFFERENCE';md.solver='EXACT';md.material_mode='TRANSFER';bpy.context.view_layer.objects.active=bo;bpy.ops.object.select_all(action='DESELECT');bo.select_set(True);bpy.ops.object.modifier_apply(modifier='c');bpy.data.objects.remove(q)
    for y in(.44,.72,1.0,1.26): L+=[rbox(-W/2+.06,y,-D/2+.16,W/2-.06,y+.012,D/2-.10,.004,'chrome',1)]
    L+=[rbox(-W/2+.08,1.28,-D/2+.16,W/2-.08,1.47,D/2-.14,.02,'enamel_in',2),rbox(-W/2+.03,.0,-D/2+.05,W/2-.03,.06,D/2-.12,.01,'soot',1)]
    a=join('fridge2',L)
    L=[rbox(0,.07,0,W-.01,H-.005,.075,.034,'enamel'),rbox(.05,.14,-.045,W-.06,H-.10,.004,.02,'enamel_in',2),rbox(W-.13,.92,.07,W-.095,1.14,.115,.014,'chrome',3),rbox(W-.14,.90,.06,W-.085,.94,.095,.01,'chrome',2),rbox(.20,1.36,.072,.54,1.40,.082,.004,'chrome',1)]
    for y in(.20,1.44): L+=[rbox(-.012,y,.01,.03,y+.07,.085,.008,'chrome',2)]
    b=join('fridge2_door',L);return [a,b]
def wardrobe():
    k=Kit();m='oak';w,h,d=1.04,1.98,.56
    k.box(m,-w/2,.07,-d/2,w/2,h-.06,d/2-.012,col=False,cut=.7,along='y');k.box(m,-w/2-.015,0,-d/2,w/2+.015,.09,d/2+.01,col=False,cut=1);k.box(m,-w/2-.03,h-.07,-d/2,w/2+.03,h-.02,d/2+.03,col=False,cut=1);k.box(m,-w/2-.05,h-.02,-d/2,w/2+.05,h,d/2+.05,col=False,cut=1)
    for s in(-1,1):
        a,b=(-w/2+.03,-.006) if s<0 else(.006,w/2-.03);k.box(m,a,.12,d/2-.012,b,h-.10,d/2+.008,col=False,cut=.7,along='y')
        for q in((a,.12,a+.07,h-.10),(b-.07,.12,b,h-.10),(a+.07,.12,b-.07,.21),(a+.07,h-.19,b-.07,h-.10),(a+.07,.98,b-.07,1.06)): k.box(m,q[0],q[1],d/2+.008,q[2],q[3],d/2+.020,col=False,cut=1)
        knob(k,-.05 if s<0 else .05,1.02,d/2+.020)
        for i in range(9): k.box('soot',a+.12,1.20+i*.055,d/2+.009,b-.12,1.212+i*.055,d/2+.0105,col=False,cut=3)   # slots cut for air
    return k.bake('ward',OUT,rays=14,dist=.9)
def basins():
    o=[];k=Kit();x0,x1,z0,z1=-.35,.35,-.49,-.11;y=.884   # the kitchen sink, let into the worktop
    for q in((x0-.02,z0-.02,x1+.02,z0+.02),(x0-.02,z1-.02,x1+.02,z1+.02),(x0-.02,z0,x0+.02,z1),(x1-.02,z0,x1+.02,z1)): k.box('enamel',q[0],y-.19,q[1],q[2],y+.046,q[3],col=False,cut=1)
    k.box('enamel_in',x0,y-.20,z0,x1,y-.17,z1,col=False,cut=1);k.box('iron',-.03,y-.169,-.33,.03,y-.165,-.27,col=False)
    for a,b in(((0,y+.04,-.52),(0,y+.24,-.52)),((0,y+.24,-.52),(0,y+.27,-.47)),((0,y+.27,-.47),(0,y+.26,-.36)),((0,y+.26,-.36),(0,y+.21,-.335))): k.beam('chrome',a,b,.022,.022)
    for x in(-.10,.10): k.box('chrome',x-.012,y+.03,-.532,x+.012,y+.085,-.508,col=False);k.box('chrome',x-.035,y+.085,-.526,x+.035,y+.10,-.514,col=False)
    o+=k.bake('basin',OUT,rays=10,dist=.4);k=Kit()   # the bathroom one, on its foot
    k.box('enamel',-.09,0,-.10,.09,.66,.06,col=False,cut=1);k.box('enamel',-.13,0,-.13,.13,.05,.09,col=False)
    for q in((-.27,-.20,.27,-.15),(-.27,.14,.27,.19),(-.27,-.20,-.22,.19),(.22,-.20,.27,.19)): k.box('enamel',q[0],.66,q[1],q[2],.82,q[3],col=False,cut=1)
    k.box('enamel_in',-.24,.66,-.17,.24,.69,.16,col=False,cut=1);k.box('enamel',-.27,.82,-.20,.27,.90,-.185,col=False)
    for x in(-.13,.13): k.box('chrome',x-.012,.82,-.18,x+.012,.90,-.156,col=False);k.beam('chrome',(x,.88,-.168),(x*.9,.865,-.09),.016,.016)
    return o+k.bake('wbasin',OUT,rays=10,dist=.5)
def trunk():
    o=[];k=Kit();w,h,d=.92,.40,.50;m='trunk_hide'
    for q in((-w/2,0,-d/2,w/2,.02,d/2),(-w/2,0,-d/2,-w/2+.018,h,d/2),(w/2-.018,0,-d/2,w/2,h,d/2),(-w/2,0,-d/2,w/2,h,-d/2+.018),(-w/2,0,d/2-.018,w/2,h,d/2)): k.box(m,*q,col=False,cut=1)
    for x in(-w/2-.004,-w*.18,w*.18,w/2-.046): k.box('old_wood',x,.0,d/2,x+.05,h,d/2+.012,col=False,cut=1);k.box('old_wood',x,.0,-d/2-.012,x+.05,h,-d/2,col=False,cut=1)
    for y in(.02,h-.05): k.box('iron',-w/2-.006,y,d/2+.006,w/2+.006,y+.03,d/2+.016,col=False,cut=1);[k.box('iron',s*(w/2)-(.006 if s<0 else 0),y,-d/2,s*(w/2)+(.006 if s>0 else 0),y+.03,d/2,col=False,cut=1) for s in(-1,1)]
    k.box('brass',-.045,h-.10,d/2+.016,.045,h-.01,d/2+.026,col=False);o+=k.bake('trunk',OUT,rays=12,dist=.6)
    k=Kit()   # the lid, hinged at the back edge, which is its origin
    n=6;A=[(z,.02+.11*math.sin(math.pi*z/d)**.8) for z in np.linspace(0,d,n+1)]
    for (za,ya),(zb,yb) in zip(A[:-1],A[1:]):
        k.quad(m,(-w/2,ya,za),(w/2,ya,za),(w/2,yb,zb),(-w/2,yb,zb),n=(0,1,(za+zb)/2-d/2),col=False);k.quad(m,(-w/2,ya-.015,za),(w/2,ya-.015,za),(w/2,yb-.015,zb),(-w/2,yb-.015,zb),n=(0,-1,0),col=False)
        for x in(-w/2,w/2): k.quad(m,(x,0,za),(x,0,zb),(x,yb,zb),(x,ya,za),n=(x,0,0),col=False)
        for x in(-w*.34,0-.025,w*.34-.05): k.quad('old_wood',(x,ya+.008,za),(x+.05,ya+.008,za),(x+.05,yb+.008,zb),(x,yb+.008,zb),n=(0,1,(za+zb)/2-d/2),col=False)
    k.box('iron',-w/2-.006,-.004,d-.006,w/2+.006,.028,d+.008,col=False);k.box('brass',-.03,-.05,d+.006,.03,.03,d+.018,col=False);return o+k.bake('trunk_lid',OUT,rays=10,dist=.5)
def junk():
    """What is lying in the drawers."""
    o=[]
    def kit_(n,f): k=Kit();f(k);return k.bake(n,OUT,rays=8,dist=.2)
    def rot(k,m,x,z,w,d,h,a,y=.021): u=np.array([math.cos(a),0,math.sin(a)])*w/2;v=np.array([-math.sin(a),0,math.cos(a)])*d/2;c=np.array([x,y,z]);P=[c-u-v,c+u-v,c+u+v,c-u+v];T=[p+[0,h,0] for p in P];k.quad(m,*T,n=(0,1,0),col=False,cut=2);[k.quad(m,P[i],P[(i+1)%4],T[(i+1)%4],T[i],n=tuple((P[i]+P[(i+1)%4])/2-c),col=False,cut=2) for i in range(4)]
    def papers(k):
        for i in range(7): rot(k,'paper',R.uniform(-.06,.06),-.16+R.uniform(-.05,.05),.14,.20,.0012,R.uniform(-.5,.5),.021+i*.0015)
        rot(k,'book_c',-.03,-.17,.11,.16,.012,.2,.033);k.beam('walnut',(.03,.050,-.10),(.09,.050,-.20),.006,.006)
    def cutlery(k):
        for i in range(9): a=R.uniform(-.12,.12);x=-.13+i*.032;rot(k,'chrome',x,-.18,.008,.17,.002,a,.022+.001*(i%2));rot(k,'chrome',x-math.sin(a)*-.09*0,-.095,.020,.038,.0025,a,.022)
    def aids(k):
        for i in range(22): rot(k,'hear_aid',R.uniform(-.14,.14),R.uniform(-.28,-.06),.016,.024,.010,R.uniform(0,3),.021+.006*(i%2))
        for i in range(12): rot(k,'chrome',R.uniform(-.14,.14),R.uniform(-.28,-.06),.009,.009,.003,R.uniform(0,3),.021)
    def cloth_(k):
        for i in range(4): rot(k,('linen','quilt','linen','wool_grey')[i],-.10+.07*i,-.17,.13,.24,.03+.008*(i%2),R.uniform(-.1,.1))
    def photos(k):
        for i in range(9): rot(k,'photo_paper',R.uniform(-.09,.09),-.17+R.uniform(-.08,.08),.088,.108,.0012,R.uniform(-1.2,1.2),.021+i*.0016)
        rot(k,'iron',.10,-.10,.05,.03,.02,.4)
    for n,f in(('jk_paper',papers),('jk_cutlery',cutlery),('jk_aids',aids),('jk_cloth',cloth_),('jk_photo',photos)): o+=kit_(n,f)
    return o
# ---------------------------------------------------------------- soft things, settled by a cloth solver
def act(o): bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
def grid(n,w,l,nx,ny,z,c=(0,0)):
    V=[(c[0]-w/2+w*i/nx,c[1]-l/2+l*j/ny,z) for j in range(ny+1) for i in range(nx+1)];F=[(j*(nx+1)+i,j*(nx+1)+i+1,(j+1)*(nx+1)+i+1,(j+1)*(nx+1)+i) for j in range(ny) for i in range(nx)];me=bpy.data.meshes.new(n);me.from_pydata(V,[],F);o=bpy.data.objects.new(n,me);bpy.context.collection.objects.link(o);u=me.uv_layers.new(name='UVMap')
    for l_ in me.loops: v=V[l_.vertex_index];u.data[l_.index].uv=(v[0]-c[0]+w/2,v[1]-c[1]+l/2)
    return o
def collide(o,t=.008): o.modifiers.new('c','COLLISION');o.collision.thickness_outer=t;o.collision.cloth_friction=22
def settle(o,frames,mass=.45,bend=3.,tens=18,selfc=True,pins=None):
    m=o.modifiers.new('cl','CLOTH');s=m.settings;s.quality=7;s.mass=mass;s.tension_stiffness=tens;s.compression_stiffness=tens;s.shear_stiffness=6;s.bending_stiffness=bend;s.air_damping=2.;m.collision_settings.distance_min=.008;m.collision_settings.collision_quality=3;m.collision_settings.use_self_collision=selfc;m.collision_settings.self_distance_min=.006
    if pins is not None: g=o.vertex_groups.new(name='p');[g.add([i],w,'REPLACE') for i,w in pins];s.vertex_group_mass='p'
    sc=bpy.context.scene;sc.frame_start=1;sc.frame_end=frames;m.point_cache.frame_start=1;m.point_cache.frame_end=frames
    for f in range(1,frames+1): sc.frame_set(f)
    act(o);bpy.ops.object.modifier_apply(modifier='cl')
def finish(o,m,thick=.012,sub=0,ao=True):
    act(o)
    if thick: s=o.modifiers.new('s','SOLIDIFY');s.thickness=thick;s.offset=1.;bpy.ops.object.modifier_apply(modifier='s')
    o.data.materials.clear();o.data.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m));[setattr(p,'material_index',0) for p in o.data.polygons];o.data.shade_smooth();me=o.data
    if not me.color_attributes: ca=me.color_attributes.new('Color','FLOAT_COLOR','POINT');z=np.array([v.co.z for v in me.vertices]);n=np.array([v.normal.z for v in me.vertices]);g=np.clip(.62+.38*np.clip(n,0,1)+.0*z,0,1)*np.clip(.45+1.1*z,.35,1);[setattr(ca.data[i],'color',(g[i],g[i],g[i],1)) for i in range(len(g))];me.color_attributes.active_color=ca
    return o
def soft(n,w,l,h,m,c,plump=.5,nx=14,ny=14,rot=0.,sag=0.,seed=1):
    """A stuffed rectangle: pillow or mattress. Thin at the seams, full in the middle."""
    g=np.random.default_rng(seed);ph=g.uniform(0,6,4);V=[];F=[];U=[]
    for s in(1,-1):
        b=len(V)
        for j in range(ny+1):
            for i in range(nx+1):
                u,v=i/nx*2-1,j/ny*2-1;e=(max(0,(1-abs(u)**(2+4*(1-plump)))*(1-abs(v)**(2+4*(1-plump)))))**(.5 if plump>.3 else .22);k_=1-.05*(1-abs(u)**2)*abs(v)**4*plump;q=1-.05*(1-abs(v)**2)*abs(u)**4*plump;z=s*h/2*e+(.010*math.sin(u*5+ph[0])*math.sin(v*4+ph[1])*plump-sag*math.exp(-(u*u*3+v*v*2)))*(s>0);V.append((u*w/2*q,v*l/2*k_,z));U.append(((u+1)*w/2,(v+1)*l/2))
        for j in range(ny):
            for i in range(nx): a=b+j*(nx+1)+i;f=(a,a+1,a+nx+2,a+nx+1);F.append(f if s>0 else f[::-1])
    cr,sr=math.cos(rot),math.sin(rot);V=[(x*cr-y*sr+c[0],x*sr+y*cr+c[1],z+c[2]) for x,y,z in V];me=bpy.data.meshes.new(n);me.from_pydata(V,[],F);o=bpy.data.objects.new(n,me);bpy.context.collection.objects.link(o);uv=me.uv_layers.new(name='UVMap')
    for l_ in me.loops: uv.data[l_.index].uv=U[l_.vertex_index]
    act(o);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.remove_doubles(threshold=.0005);bpy.ops.object.mode_set(mode='OBJECT');return finish(o,m,0)
def bed(n,w,pillows,quilt,throw=None,seed=2):
    """Head toward -z in the game (blender +y), feet toward +z. Iron bedstead, mattress, sheet, pillows, a quilt that has been let fall over it."""
    L=2.0;top=.56;o=[];mt=soft('mat',w,L-.06,.20,'ticking',(0,0,top-.10),plump=.12,nx=18,ny=26,seed=seed);ps=[]
    for i in range(pillows): x=(i-(pillows-1)/2)*(w/pillows)*.96;ps.append(soft('pil%d'%i,min(.66,w/pillows*.94),.42,.17,'linen',(x,L/2-.30,top+.075),plump=.9,rot=R.normal()*.06,sag=.02,seed=seed+i+5))
    for q in [mt]+ps: collide(q)
    fl=grid('floor',4,4,1,1,.0);collide(fl)
    cl=grid('quilt',w+.86,1.66,46,40,top+.30,(R.normal()*.02,-.28));settle(cl,46,bend=5.);cl.data.transform(Matrix_(0,0,.002));finish(cl,quilt,.014)
    if throw: collide(cl,.010);t=grid('throw',w+.62,.62,40,20,top+.30,(.02,-.66));settle(t,40,bend=3.);finish(t,throw,.010);o.append(t)
    bpy.data.objects.remove(fl);o+=[mt,cl]+ps
    for q in o:
        for m in list(q.modifiers): q.modifiers.remove(m)
    k=Kit();m='bed_iron';X=w/2+.03;Z=L/2+.02
    def post(x,z,h): k.beam(m,(x,0,z),(x,h,z),.032,.032);k.box(m,x-.026,h-.01,z-.026,x+.026,h+.03,z+.026,col=False);k.box('brass',x-.018,h+.03,z-.018,x+.018,h+.066,z+.018,col=False)
    for z,h in((-Z,1.16),(Z,.86)):
        for x in(-X,X): post(x,z,h)
        for y in(.34,h-.06): k.beam(m,(-X,y,z),(X,y,z),.022,.022)
        N=max(5,int(w/.13))
        for i in range(1,N): x=-X+2*X*i/N;k.beam(m,(x,.34,z),(x,h-.06,z),.012,.012);k.box(m,x-.013,(h+.28)/2-.013,z-.013,x+.013,(h+.28)/2+.013,z+.013,col=False)
        V=[(-X*.72*math.cos(t),h-.06+.16*math.sin(t),z) for t in np.linspace(0,math.pi,11)]   # the bow over the top rail
        for a,b in zip(V[:-1],V[1:]): k.beam(m,a,b,.018,.018)
    for x in(-X,X): k.box(m,x-.014,.30,-Z,x+.014,.36,Z,col=False)
    for i in range(9): z=-Z+.12+i*(2*Z-.24)/8;k.box('old_wood',-X,.335,z-.04,X,.352,z+.04,col=False)
    fr=k.bake(n,OUT,rays=10,dist=.6)[0];act(fr)
    for q in o: q.select_set(True)
    fr.select_set(True);bpy.context.view_layer.objects.active=fr;bpy.ops.object.join();fr.name=n;print(n,'tris',sum(len(p.vertices)-2 for p in fr.data.polygons),flush=True);return [fr]
def Matrix_(x,y,z):
    from mathutils import Matrix
    return Matrix.Translation((x,y,z))
def beds():
    clear();a=bed('bed_his',1.02,1,'wool_brown');[setattr(q,'hide_viewport',False) for q in a];b=bed('bed_hers',1.02,1,'quilt',seed=4);c=bed('bed_both',1.36,2,'quilt_b','wool_grey',seed=8);export(OUT+'beds.glb',a+b+c)
def chairblanket():
    """Drops the striped blanket on the actual armchair, so nothing of the chair can come through it."""
    clear();bpy.ops.import_scene.gltf(filepath=PR+'ArmChair_01.glb');ch=[o for o in bpy.data.objects if o.type=='MESH'][0];act(ch);bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM');bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    V=np.array([v.co for v in ch.data.vertices]);print('chair',V.min(0).round(2),V.max(0).round(2));top=V[:,2].max();back=V[V[:,2]>top-.12][:,1].mean();sg=1 if back>V[:,1].mean() else -1;print('back at y',back)
    collide(ch,.012);fl=grid('floor',4,4,1,1,.0);collide(fl);w,l=.98,1.72;cl=grid('serape',w,l,28,48,top+.10,(.02,back-sg*.46));settle(cl,110,mass=.6,bend=2.4,tens=22)
    for m in list(cl.modifiers): cl.modifiers.remove(m)
    from mathutils.bvhtree import BVHTree
    dg=bpy.context.evaluated_depsgraph_get();T=BVHTree.FromObject(ch,dg);n=0   # push out anything that is still touching
    for v in cl.data.vertices:
        h=T.find_nearest(v.co)
        if h[0] is not None and h[3]<.012: v.co=h[0]+h[1]*.014;n+=1
    me=cl.data;uv=me.uv_layers.active
    for d in uv.data: d.uv=(d.uv[0]/w,d.uv[1]/l)
    finish(cl,'serape_cloth',.008);V=np.array([v.co for v in cl.data.vertices]);print('blanket',V.min(0).round(2),V.max(0).round(2),'pushed',n,'tris',sum(len(p.vertices)-2 for p in me.polygons));act(cl);bpy.ops.export_scene.gltf(filepath=PR+'serape.glb',export_format='GLB',use_selection=True,export_yup=True,export_animations=False)
def lamp():
    """The desk lamp came with a clamp that only makes sense on the edge of a drawing board. This one gets a round iron foot."""
    clear();bpy.ops.import_scene.gltf(filepath=PR+'desk_lamp_arm_01.glb');o=[o for o in bpy.data.objects if o.type=='MESH'][0];act(o);bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM');bpy.ops.object.transform_apply(location=True,rotation=True,scale=True);b=bmesh.new();b.from_mesh(o.data);bmesh.ops.delete(b,geom=[v for v in b.verts if v.co.z<.128],context='VERTS');b.to_mesh(o.data);b.free();V=np.array([v.co for v in o.data.vertices]);lo=V[V[:,2]<.20];cx,cy=lo[:,0].mean(),lo[:,1].mean();L=[o]
    for r,z,h in((.082,.113,.018),(.060,.126,.010),(.013,.160,.075)):
        bpy.ops.mesh.primitive_cylinder_add(vertices=30,radius=r,depth=h,location=(cx,cy,z));q=bpy.context.object;q.data.materials.append(bpy.data.materials.get('lamp_foot') or bpy.data.materials.new('lamp_foot'));q.data.shade_smooth();bv=q.modifiers.new('b','BEVEL');bv.width=.003;bv.segments=2;act(q);bpy.ops.object.modifier_apply(modifier='b');L.append(q)
    m=bpy.data.materials['lamp_foot'];m.use_nodes=True;p=m.node_tree.nodes['Principled BSDF'];p.inputs['Base Color'].default_value=(.11,.018,.01,1);p.inputs['Roughness'].default_value=.45
    bpy.ops.object.select_all(action='DESELECT');[q.select_set(True) for q in L];bpy.context.view_layer.objects.active=o;bpy.ops.object.join();o=bpy.context.object;o.data.transform(Matrix_(-cx,-cy,-.104));o.name='desk_lamp';V=np.array([v.co for v in o.data.vertices]);print('lamp',V.min(0).round(3),V.max(0).round(3));bpy.ops.export_scene.gltf(filepath=PR+'desk_lamp.glb',export_format='GLB',use_selection=True,export_image_format='JPEG',export_yup=True,export_animations=False)
    import json
    d=json.load(open(PR+'dims.json'));e=V.max(0)-V.min(0);d['desk_lamp']=[round(float(e[0]),2),round(float(e[2]),2),round(float(e[1]),2),2900];json.dump(d,open(PR+'dims.json','w'),indent=0)
def wood(): clear();o=kitchen()+desk()+dresser()+small()+bookcase()+wardrobe()+basins()+trunk()+junk()+fridge();export(OUT+'furn.glb',o)
if __name__=='__main__':
    for f in(sys.argv[1:] or['wood','beds','chairblanket','lamp']): globals()[f]()
