from mhlib import *
P='/home/claude/art/cre/hush';bpy.ops.wm.open_mainfile(filepath=P+'.blend');bpy.context.scene.render.fps=30
arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]
for a in list(bpy.data.actions): bpy.data.actions.remove(a)
A=Anim(arm);import random;random.seed(4)
def fing(s,c): return {f'finger{i}-{j}.{s}':(-c*(.6+.12*i)*(1 if j==1 else 1.3),0,0) for i in range(2,6) for j in(1,2)}
down=add({'upperarm01.L':(0,38,0)},mir({'upperarm01.L':(0,38,0)}),{'lowerarm01.L':(-14,4,0),'lowerarm01.R':(-20,-4,0)},fing('L',14),fing('R',22))
tall=add(down,{'spine05':(4,0,0),'spine03':(9,0,0),'spine01':(12,0,0),'neck01':(10,0,0),'neck03':(-16,0,0),'head':(-14,0,0),'upperleg01.L':(-6,0,0),'upperleg01.R':(-6,0,0),'lowerleg01.L':(10,0,0),'lowerleg01.R':(10,0,0)})
hunch=add(down,{'root':(10,0,0),'spine05':(20,0,0),'spine04':(14,0,0),'spine03':(14,0,0),'spine02':(12,0,0),'spine01':(14,0,0),'neck01':(-8,0,0),'neck02':(-22,0,0),'neck03':(-28,0,0),'head':(-30,0,0),
 'upperleg01.L':(-62,0,-8),'upperleg01.R':(-62,0,8),'lowerleg01.L':(74,0,0),'lowerleg01.R':(74,0,0),'foot.L':(-22,0,0),'foot.R':(-22,0,0),'upperarm01.L':(-52,0,0),'upperarm01.R':(-46,0,0),'lowerarm01.L':(-34,0,0),'lowerarm01.R':(-44,0,0),'wrist.L':(24,0,0),'wrist.R':(30,0,0)})
def idle(n,base,L=150,g=0):
    A.start(n)
    for f in range(0,L+1,15):
        t=f/L*2*math.pi;b=math.sin(t*2);A.key(f+1,add(base,{'spine02':(b*1.6,math.sin(t)*2,0),'spine01':(b*1.2,0,0),'neck02':(0,math.sin(t+1)*4,math.sin(t)*7),'head':(math.sin(t*2+.6)*3,math.sin(t)*13,math.sin(t+.8)*8),'upperarm01.L':(math.sin(t+.4)*3,0,0),'upperarm01.R':(math.sin(t+2)*3,0,0)}),(math.sin(t)*.02,0,0),ground=g)
idle('idle_out',tall);idle('idle_in',hunch)
def walk(n,base,L,leg,knee,arm_,sway,g=0):
    A.start(n);N=16
    for k in range(N+1):
        t=k/N*2*math.pi;p={}
        for s,ph in(('L',0),('R',math.pi)):
            q=t+ph;sw=math.cos(q);lift=max(0,-math.sin(q))
            p=add(p,{f'upperleg01.{s}':(-leg*sw-lift*leg*.5,0,0),f'lowerleg01.{s}':(knee*lift+4,0,0),f'foot.{s}':(leg*.55*sw-lift*12,0,0),f'upperarm01.{s}':(arm_*math.cos(q+.5),0,0),f'lowerarm01.{s}':(-abs(arm_)*.4*(1-math.cos(q))*.5,0,0)})
        p=add(p,{'root':(0,sway*math.sin(t),0),'spine03':(2*math.cos(2*t),-sway*.7*math.sin(t),6*math.cos(t)),'spine01':(0,0,-5*math.cos(t)),'neck02':(0,sway*.9*math.sin(t+.7),0),'head':(5*math.cos(2*t+.7),sway*1.6*math.sin(t+1.1),0)})
        A.key(1+k*L/N,add(base,p),(.03*math.sin(t),0,0),ground=g)
walk('walk_out',tall,52,24,46,14,4);walk('walk_in',hunch,46,20,30,20,5);walk('charge',add(hunch,{'spine05':(-6,0,0),'neck02':(8,0,0),'upperarm01.L':(-28,0,0),'upperarm01.R':(-28,0,0)}),20,46,52,54,7)
A.start('listen');f=1;y=0
for hold,(rz,ry,rx) in((10,(0,0,0)),(3,(38,18,0)),(26,(40,20,0)),(3,(-46,-24,6)),(30,(-48,-26,6)),(2,(-20,30,-10)),(24,(-18,32,-10)),(4,(0,0,0)),(12,(0,0,0))):
    A.key(f,add(hunch,{'neck02':(rx,ry*.4,rz*.4),'head':(rx,ry,rz*.6),'spine01':(0,0,rz*.2)}),ground=0);f+=hold
A.start('grab')
rear=add(tall,{'spine03':(-18,0,0),'spine01':(-16,0,0),'neck02':(-14,0,0),'upperarm01.L':(-70,40,20),'upperarm01.R':(-70,-40,-20),'lowerarm01.L':(-50,0,0),'lowerarm01.R':(-50,0,0)})
hit=add(tall,{'spine05':(18,0,0),'spine03':(16,0,0),'spine01':(12,0,0),'neck01':(10,0,0),'neck03':(-20,0,0),'head':(-34,0,0),'upperarm01.L':(-84,-6,-46),'upperarm01.R':(-84,6,46),'lowerarm01.L':(-12,0,0),'lowerarm01.R':(-12,0,0),'wrist.L':(-26,0,0),'wrist.R':(-26,0,0),'upperleg01.L':(-30,0,0),'lowerleg01.L':(30,0,0)},fing('L',-20),fing('R',-24))
A.key(1,tall,ground=0);A.key(7,rear,ground=0);A.key(12,hit,(0,-.35,0),ground=0)
for i in range(8): A.key(15+i*4,add(hit,{'head':(random.uniform(-9,9),random.uniform(-14,14),random.uniform(-9,9)),'neck02':(random.uniform(-5,5),random.uniform(-6,6),0),**fing('L',random.uniform(-10,30)),**fing('R',random.uniform(-10,30))}),(0,-.35-.02*i,0),ground=0)
# one long finger, held up where a mouth would be. And down on its haunches beside something small
from poses import finger
hb=arm.data.bones['head'];print('head',[round(x,2) for x in hb.head_local],[round(x,2) for x in hb.tail_local],'shoulder',[round(x,2) for x in arm.data.bones['upperarm01.R'].head_local],[b.name for b in arm.data.bones if b.name.startswith('finger') and b.name.endswith('.R')])
sh=add(tall,{'neck02':(10,0,0),'head':(12,0,0),'spine01':(6,0,0),'upperarm01.R':(-40,0,0)});A.start('t3');A.key(1,sh,ground=0);bpy.context.view_layer.update();h=arm.pose.bones['head'];c=h.head.copy();d=(h.tail-h.head).normalized();arm.animation_data.action=None
for i in(2,3,4,5): sh.pop(f'finger{i}-1.R',0);sh.pop(f'finger{i}-2.R',0)
print('shh',finger(A,arm,sh,(c.x-.01,c.y+d.y*.10-.20,c.z+d.z*.02-.10),drop=.35,thumb=False));A.start('shh');A.key(1,tall,ground=0)
for f,k in((10,.35),(22,.8),(34,1.),(60,1.)): A.key(f,{b:tuple(u+(v-u)*k for u,v in zip(tall.get(b,(0,0,0)),sh.get(b,(0,0,0)))) for b in set(tall)|set(sh)},ground=0)
sq=add(down,{'root':(8,0,0),'spine05':(18,0,0),'spine03':(18,0,0),'spine01':(12,0,0),'neck01':(-4,0,0),'neck02':(-10,0,0),'neck03':(-14,0,0),'head':(-10,0,0),'upperleg01.L':(-104,0,16),'upperleg01.R':(-104,0,-16),'lowerleg01.L':(128,0,0),'lowerleg01.R':(128,0,0),'foot.L':(-26,0,0),'foot.R':(-26,0,0),'upperarm01.L':(-38,-10,0),'upperarm01.R':(-38,10,0),'lowerarm01.L':(-20,0,0),'lowerarm01.R':(-20,0,0)})
idle('squat',sq,180)
bpy.ops.wm.save_as_mainfile(filepath=P+'.blend')
G='/home/claude/fermi/game/assets/creatures/';os.makedirs(G,exist_ok=True);export(G+'hush.glb',[arm]+[c for c in arm.children])
