"""More ways for Everybody to be: sitting at a table, lying under a bed with a hand over the mouth, on hands and knees, pressed up against glass, leaning round a door.
   python3 tools/creatures/poses.py [name ...]"""
from mhlib import *
from scipy.optimize import minimize
G='/home/claude/fermi/game/assets/creatures/';C_='/home/claude/art/cre/'
def solve(A,arm,side,pose,tip,aim=None,loc=(0,0,0),w0=None,palm=None):
    """Bends one arm so that the root of the middle finger lands on tip. pose is changed in place."""
    fb=arm.pose.bones[f'finger3-1.{side}'];el=arm.pose.bones[f'lowerarm01.{side}'];tip=Vector(tip);ks=[f'upperarm01.{side}',f'lowerarm01.{side}',f'wrist.{side}'];x0=np.array([v for k in ks for v in pose.get(k,(0,0,0))],float)
    A.start('tmp')
    def put(x):
        p=dict(pose);[p.__setitem__(k,tuple(x[i*3:i*3+3])) for i,k in enumerate(ks)]
        for b in arm.pose.bones:
            e=p.get(b.name,(0,0,0));R=Euler([math.radians(q) for q in e],'XYZ').to_matrix();r=A.rest[b.name];b.rotation_quaternion=(r.inverted()@R@r).to_quaternion()
        r=arm.pose.bones[0];r.location=A.rest[r.name].inverted()@Vector(loc);bpy.context.view_layer.update();return p
    def f(x):
        put(x);d=(fb.head-tip).length;c=0
        if aim is not None: v=(fb.tail-fb.head).normalized();c+=.10*(1-v.dot(Vector(aim).normalized()))
        if palm is not None: q=(el.tail-el.head).normalized();c+=.05*(1-q.dot(Vector(palm).normalized()))
        return d*d*40+c+2e-6*((x-x0)**2).sum()
    b=minimize(f,x0,method='Powell',options=dict(maxiter=14,ftol=1e-5,xtol=.2));pose.update({k:v for k,v in put(b.x).items() if k in ks});act=bpy.data.actions['tmp'];arm.animation_data.action=None;bpy.data.actions.remove(act);return (fb.head-tip).length
def low(arm,names=None):   # the lowest joint, and where the hips are
    bpy.context.view_layer.update();return min(min(b.head.z,b.tail.z) for b in arm.pose.bones if names is None or any(b.name.startswith(n) for n in names))
def do(n):
    bpy.ops.wm.open_mainfile(filepath=C_+f'p_{n}.blend');arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0];body=bpy.data.objects['Body'];A=Anim(arm);arm.location.z=arm.location.z
    for a in list(bpy.data.actions):
        if a.name.split('.')[0] in('sit','lie','fours','crawl','press','peek','tmp'): bpy.data.actions.remove(a)
    B=arm.data.bones;hz=B['upperleg01.L'].head_local.z;knee=B['lowerleg01.L'].head_local.z;ank=B['foot.L'].head_local.z;sh=B['upperarm01.L'].head_local;fl=A.floor;hd=B['head'].head_local;thigh=hz-knee;shin=knee-ank;print(n,'hip',round(hz,2),'knee',round(knee,2),'shoulder',[round(x,2) for x in sh],'head',[round(x,2) for x in hd],'floor',round(fl,2))
    curl={f'finger{i}-1.{s}':(-24-6*i,0,0) for s in 'LR' for i in range(2,6)};jaw={'jaw':(34,0,0)};flat={f'finger{i}-1.{s}':(-4,0,0) for s in 'LR' for i in range(2,6)}
    def keep(name,p,loc=(0,0,0),ground=None,ps=None):
        A.start(name)
        if ps is None: A.key(1,p,loc,ground);A.key(2,p,loc,ground)
        r=arm.pose.bones[0]
        if ps is None and ground is None:
            for f in(1,2): r.location=A.rest[r.name].inverted()@Vector(loc);r.keyframe_insert('location',frame=f)
    sit=add({'spine05':(6,0,0),'spine03':(10,0,0),'neck02':(10,0,0),'head':(10,0,0),'upperleg01.L':(-88,7,0),'upperleg01.R':(-88,-7,0),'lowerleg01.L':(86,0,0),'lowerleg01.R':(86,0,0),'upperarm01.L':(-26,40,0),'upperarm01.R':(-26,-40,0),'lowerarm01.L':(-50,0,-10),'lowerarm01.R':(-50,0,10)},curl);keep('sit',sit,ground=0)
    # on its back, one hand over the mouth, the other flat on the boards
    lie=add({'root':(-90,0,0),'neck02':(8,0,0),'head':(6,0,0),'upperarm01.L':(0,38,0),'lowerarm01.L':(-8,6,0),'upperarm01.R':(-60,-20,10),'lowerarm01.R':(-110,0,40),'upperleg01.L':(-4,5,0),'upperleg01.R':(-10,-4,0),'lowerleg01.R':(14,0,0)},flat);dz=fl+.115-hz
    lc=(0,0,dz);m=Vector((.0,-(hd.y*0),0));A.start('tmp2');A.key(1,lie,lc);r=arm.pose.bones[0];r.location=A.rest[r.name].inverted()@Vector(lc);bpy.context.view_layer.update();jb=arm.pose.bones['jaw'];mouth=jb.tail.copy();arm.animation_data.action=None;bpy.data.actions.remove(bpy.data.actions['tmp2']);e=solve(A,arm,'R',lie,mouth+Vector((-.01,.015,.045)),aim=(1,.15,-.1),loc=lc);print('  lie: hand is',round(e,3),'from the mouth',[round(x,2) for x in mouth]);keep('lie',lie,lc)
    # hands and knees
    base=add({'root':(78,0,0),'spine03':(-8,0,0),'neck01':(-22,0,0),'neck02':(-30,0,0),'head':(-34,0,0),'upperleg01.L':(-80,5,0),'upperleg01.R':(-80,-5,0),'lowerleg01.L':(92,0,0),'lowerleg01.R':(92,0,0),'foot.L':(40,0,0),'foot.R':(40,0,0),'upperarm01.L':(-78,24,0),'upperarm01.R':(-78,-24,0),'lowerarm01.L':(-6,0,0),'lowerarm01.R':(-6,0,0),'wrist.L':(-50,0,0),'wrist.R':(-50,0,0)},flat);fz=fl+thigh+.07-hz;fw=(0,0,fz)
    def fours(ph=None):
        p=dict(base);q={}
        for s,o in(('L',0),('R',math.pi)):
            t=(ph or 0)+o;sw=0 if ph is None else math.cos(t);l=0 if ph is None else max(0,-math.sin(t));q=add(q,{f'upperleg01.{s}':(17*sw-16*l,0,0),f'lowerleg01.{s}':(-6*sw+18*l,0,0),f'upperarm01.{s}':(-19*sw-26*l,0,0),f'lowerarm01.{s}':(-34*l,0,0),f'wrist.{s}':(30*l,0,0)})   # the arm moves with the same side's leg. People don't do that
        if ph is not None: q=add(q,{'root':(0,4*math.sin(ph),0),'spine03':(2*math.cos(2*ph),0,5*math.sin(ph)),'head':(5*math.sin(2*ph),8*math.sin(ph+.6),6*math.sin(ph))})
        return add(p,q)
    # let the arms reach the floor by themselves
    b0=dict(base)
    for s,sg in(('L',1),('R',-1)): e=solve(A,arm,s,b0,(sg*.20,-(sh.z-hz)*.98-.05,fl+.03),aim=(0,-1,-.25),loc=fw);print('  fours: hand',s,round(e,3))
    base=b0;keep('fours',fours(),fw);A.start('crawl');N=12;r=arm.pose.bones[0]
    for k in range(N+1): A.key(1+k*3,add(fours(k/N*2*math.pi),jaw),fw);r.location=A.rest[r.name].inverted()@Vector((0,0,fz+.018*math.sin(4*math.pi*k/N)));r.keyframe_insert('location',frame=1+k*3)
    # both hands and the face flat against a window
    pr=add(flat,{'jaw':(40,0,0),'spine05':(7,0,0),'spine03':(7,0,0),'neck02':(-10,0,0),'head':(-12,9,0),'upperarm01.L':(-95,20,0),'upperarm01.R':(-105,-20,0),'lowerarm01.L':(-40,0,0),'lowerarm01.R':(-40,0,0),'wrist.L':(30,0,0),'wrist.R':(30,0,0)})
    for s,sg,zz in(('L',1,.02),('R',-1,.13)): e=solve(A,arm,s,pr,(sg*.27,-.40,hd.z-.06+zz),aim=(0,-.15,1));print('  press: hand',s,round(e,3))
    keep('press',pr,ground=0)
    # round the edge of a door: the body stays back, the head comes out sideways
    pk=add(curl,{'spine05':(4,15,0),'spine03':(4,18,0),'neck01':(0,6,0),'neck02':(0,10,0),'head':(4,14,-6),'upperleg01.L':(0,7,0),'upperleg01.R':(0,-4,0),'upperarm01.R':(0,-36,0),'lowerarm01.R':(-9,-6,0),'upperarm01.L':(-70,10,0),'lowerarm01.L':(-60,0,0)});e=solve(A,arm,'L',pk,(.34,-.17,hd.z-.30),aim=(-.2,-1,.1));print('  peek: hand',round(e,3));keep('peek',pk,ground=0)
    bpy.ops.wm.save_as_mainfile(filepath=C_+f'p_{n}.blend');export(G+f'p_{n}.glb',[arm,body]);print('  ',sorted(a.name for a in bpy.data.actions),flush=True)
for n in(sys.argv[1:] or ['ruth','farmer','hunter','meter','boy','walt']): do(n)
