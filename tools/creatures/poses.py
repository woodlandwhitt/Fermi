"""More ways for Everybody to be: sitting at a table, lying under a bed with a hand over the mouth, on hands and knees, pressed up against glass, leaning round a door.
   python3 tools/creatures/poses.py [name ...]"""
from mhlib import *
from scipy.optimize import minimize
G='/home/claude/fermi/game/assets/creatures/';C_='/home/claude/art/cre/';CU=float(os.environ.get('CU','1'))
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
def finger(A,arm,pose,at,drop=.13,thumb=True):
    """Right hand, index finger upright in front of the lips, the edge of the hand towards the face, and the elbow down. Tried from several places, because an arm has more than one way to get there."""
    f2=arm.pose.bones['finger2-1.R'];f5=arm.pose.bones['finger5-1.R'];el=arm.pose.bones['lowerarm01.R'];ks=['upperarm01.R','lowerarm01.R','wrist.R'];at=Vector(at);sz=arm.pose.bones['upperarm01.R'].head.z;A.start('tmp');up=Vector((.03,.10,1)).normalized()
    def put(x):
        for i,k in enumerate(ks):
            e=x[i*3:i*3+3];b=arm.pose.bones[k];R=Euler([math.radians(q) for q in e],'XYZ').to_matrix();r=A.rest[k];b.rotation_quaternion=(r.inverted()@R@r).to_quaternion()
        bpy.context.view_layer.update()
    for b in arm.pose.bones:
        e=pose.get(b.name,(0,0,0));R=Euler([math.radians(q) for q in e],'XYZ').to_matrix();r=A.rest[b.name];b.rotation_quaternion=(r.inverted()@R@r).to_quaternion()
    def f(x):
        put(x);d=(f2.head-at).length;u=(f2.tail-f2.head).normalized();ac=(f2.head-f5.head).normalized();c=.9*(1-u.dot(up))+.35*(1-ac.dot(Vector((-.25,1,0)).normalized()));e=el.head
        return d*d*220+c+3.*max(0,e.z-(sz-drop))**1+2.*max(0,e.y+.02)+2e-5*(np.abs(x[6:9])>50).sum()*100+4e-6*(x**2).sum()
    best=None
    for x0 in((-50,-30,0,-100,0,40,0,0,0),(-40,10,20,-120,0,60,0,0,0),(-60,-10,0,-90,40,20,0,0,40),(-30,-20,0,-130,0,0,0,40,0),(-45,0,30,-110,-40,40,0,0,-40)):
        b=minimize(f,np.array(x0,float),method='Powell',options=dict(maxiter=22,ftol=1e-5,xtol=.3))
        if best is None or b.fun<best.fun: best=b
    put(best.x);e=(f2.head-at).length,(f2.tail-f2.head).normalized()
    for i,k in enumerate(ks): pose[k]=tuple(best.x[i*3:i*3+3])
    ac=(f2.head-f5.head).normalized()   # the other three fold down into the palm
    for i,g in((3,104),(4,110),(5,112))+(((1,-26),) if thumb else ()):
        b=arm.pose.bones[f'finger{i}-1.R'];M=b.matrix.to_3x3();q=b.rotation_quaternion.to_matrix();n=q@M.inverted()@Matrix.Rotation(math.radians(CU*g),3,ac)@M;r=A.rest[b.name];pose[b.name]=tuple(math.degrees(v) for v in (r@n@r.inverted()).to_euler('XYZ'))
    act=bpy.data.actions['tmp'];arm.animation_data.action=None;bpy.data.actions.remove(act);return best.fun,round(e[0],3),[round(q,2) for q in e[1]]
def low(arm,names=None):   # the lowest joint, and where the hips are
    bpy.context.view_layer.update();return min(min(b.head.z,b.tail.z) for b in arm.pose.bones if names is None or any(b.name.startswith(n) for n in names))
def do(n):
    bpy.ops.wm.open_mainfile(filepath=C_+f'p_{n}.blend');arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0];body=bpy.data.objects['Body'];A=Anim(arm);arm.location.z=arm.location.z
    for a in list(bpy.data.actions):
        if a.name.split('.')[0] in('sit','lie','fours','crawl','press','peek','tmp','hush','ears','up'): bpy.data.actions.remove(a)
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
    # a finger to the lips, and both hands over the ears, and a face turned up at the sky
    jb=arm.data.bones['jaw'];lip=Vector(jb.tail_local);ey=hd.y-.02;print('  lips',[round(x,3) for x in lip],'head',[round(x,3) for x in hd])
    sh_=add({'upperarm01.L':(0,40,0),'lowerarm01.L':(-9,6,0),'upperleg01.L':(0,7,0),'upperleg01.R':(0,-7,0),'neck02':(4,0,0),'head':(4,0,0),'upperarm01.R':(-50,-30,0),'lowerarm01.R':(-100,0,40)},{k:v for k,v in curl.items() if k.endswith('.L')},{f'finger{i}-1.R':(-2,0,0) for i in range(2,6)})
    print('  hush',finger(A,arm,sh_,(lip.x-.004,lip.y-.034,lip.z+.024)));keep('hush',sh_,ground=0)
    er=add({'upperleg01.L':(0,7,0),'upperleg01.R':(0,-7,0),'spine03':(12,0,0),'spine05':(8,0,0),'neck02':(14,0,0),'head':(16,0,0),'upperarm01.L':(-70,40,0),'upperarm01.R':(-70,-40,0),'lowerarm01.L':(-120,0,0),'lowerarm01.R':(-120,0,0)},flat);r_=arm.pose.bones[0]
    A.start('tmp2');A.key(1,er,(0,0,0),0);bpy.context.view_layer.update();hb=arm.pose.bones['head'];hc=hb.head.copy();up=(hb.tail-hb.head).normalized();arm.animation_data.action=None;bpy.data.actions.remove(bpy.data.actions['tmp2']) if 'tmp2' in bpy.data.actions else None
    for s,sg in(('L',1),('R',-1)): e=solve(A,arm,s,er,(hc.x+sg*.105,hc.y-.005+up.y*.05,hc.z-.015),aim=(-sg*.1,.25,1),palm=(-sg*.35,.1,.9));print('  ears',s,round(e,3))
    keep('ears',er,ground=0);keep('up',add({'upperarm01.L':(0,38,0),'upperarm01.R':(0,-38,0),'lowerarm01.L':(-6,6,0),'lowerarm01.R':(-6,-6,0),'upperleg01.L':(0,7,0),'upperleg01.R':(0,-7,0),'spine03':(-7,0,0),'neck01':(-14,0,0),'neck02':(-20,0,0),'head':(-24,0,0)},curl,jaw),ground=0)
    bpy.ops.wm.save_as_mainfile(filepath=C_+f'p_{n}.blend');export(G+f'p_{n}.glb',[arm,body]);print('  ',sorted(a.name for a in bpy.data.actions),flush=True)
if __name__=='__main__':
    for n in(sys.argv[1:] or ['ruth','farmer','hunter','meter','boy','walt','dale','nell','nellold']): do(n)
