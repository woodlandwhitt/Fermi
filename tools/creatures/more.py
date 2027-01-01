"""New ways for the Uprights to move, and the one that wears a man's coat. Opens the saved sources, so nothing is sculpted twice."""
from mhlib import *
G='/home/claude/fermi/game/assets/creatures/';C_='/home/claude/art/cre/'
def fing(s,c): return {f'finger{i}-{j}.{s}':(-c*(.6+.12*i),0,0) for i in range(2,6) for j in(1,2)}
def mix(a,b,t): return {k:tuple(x+(y-x)*t for x,y in zip(a.get(k,(0,0,0)),b.get(k,(0,0,0)))) for k in {*a,*b}}
STAND=add({'upperarm01.L':(-34,40,0),'upperarm01.R':(-34,-40,0),'lowerarm01.L':(-62,8,0),'lowerarm01.R':(-68,-8,0),'wrist.L':(96,0,0),'wrist.R':(98,0,0),'spine05':(10,0,0),'spine03':(12,0,0),'neck01':(6,0,0),'neck03':(-14,0,0),'head':(-10,0,0),'upperleg01.L':(-26,5,0),'upperleg01.R':(-26,-5,0),'lowerleg01.L':(52,0,0),'lowerleg01.R':(52,0,0),'foot.L':(-16,0,0),'foot.R':(-16,0,0)})
FOUR={'root':(78,0,0),'spine05':(3,0,0),'spine03':(3,0,0),'spine01':(-4,0,0),'neck01':(-16,0,0),'neck02':(-16,0,0),'neck03':(-12,0,0),'head':(-34,0,0),'upperarm01.L':(-64,0,-34),'upperarm01.R':(-64,0,34),'lowerarm01.L':(-10,0,0),'lowerarm01.R':(-10,0,0),'wrist.L':(-8,0,0),'wrist.R':(-8,0,0)}
ARMS=['upperarm01.L','upperarm01.R','lowerarm01.L','lowerarm01.R']
def reach(A,f,s=1.,side=''):   # on all fours its arms are as long as its legs
    for b in [b for b in ARMS if b.endswith(side)]: q=A.a.pose.bones[b];k=1+(s-1)*(1. if b[0]=='u' else 1.25);q.scale=(1,k,1);q.keyframe_insert('scale',frame=f)
def legs(c): return {**{f'upperleg01.{s}':(-78-24-c,4*g,0) for s,g in(('L',1),('R',-1))},**{f'lowerleg01.{s}':(44+c*1.55,0,0) for s in 'LR'},**{f'foot.{s}':(-6-c*.45,0,0) for s in 'LR'}}
def level(A,pose):
    """Settles a four-legged pose: bends the hind legs until hands and feet are on the same ground."""
    P=A.a.pose.bones;lo=lambda b:min(P[b].head.z,P[b].tail.z);l,h=0.,75.
    for _ in range(16):
        c=(l+h)/2;A.key(500,{**pose,**legs(c)});reach(A,500,1.5);bpy.context.view_layer.update();e=(lo('wrist.L')+lo('wrist.R'))/2-.07-(lo('foot.L')+lo('foot.R'))/2
        if e<0: h=c
        else: l=c
    print('crouch',round(c,1),'gap',round(e,3),'hip',round(P['upperleg01.L'].head.z-(lo('foot.L')),2));return {**pose,**legs(c)}
PALM,BIG=.041,1.3      # wrist joint to the underside of the palm, and how much larger the hands are once they are feet
def _R(e): return Euler([math.radians(x) for x in e],'XYZ').to_matrix()
def _ups(A,b): return [q.name for q in reversed(A.a.data.bones[b].parent_recursive)]
def flat(A,p,s):
    """The wrist angles that lay a hand on the ground: palm down, thumb in, fingers forward and a little out."""
    g=1 if s=='L' else -1;f0=Vector((.52*g,-.47,-.71)).normalized();u0=Vector((-.52*g,-.84,.18));u0=(u0-f0*u0.dot(f0)).normalized();n0=f0.cross(u0)*g
    f1=Vector((.20*g,-1,-.05)).normalized();u1=Vector((-g,-.20,0));u1=(u1-f1*u1.dot(f1)).normalized();n1=f1.cross(u1)*g
    D=Matrix((f1,u1,n1)).transposed()@Matrix((f0,u0,n0));Q=Matrix.Identity(3)
    for b in _ups(A,'wrist.'+s): Q=Q@_R(p.get(b,(0,0,0)))
    return Q.transposed()@D
def plant(A,f,p,lift=(0.,0.)):
    """Keys a four-legged pose with both hands on the ground, or one hanging limp as it comes forward."""
    A.key(f,p,ground=0);P=A.a.pose.bones;zt=-A.a.location.z+PALM*BIG-.006
    for s,l in zip('LR',lift):
        a,b=1.1,2.1
        for _ in range(13):
            m=(a+b)/2;reach(A,f,m,s);bpy.context.view_layer.update()
            if P['wrist.'+s].head.z>zt: a=m
            else: b=m
        reach(A,f,m+(1.5-m)*min(1,l*1.6),s);r=A.rest['wrist.'+s].to_quaternion();q=flat(A,p,s).to_quaternion().slerp(_R((52,0,0)).to_quaternion(),min(1,l*1.5));w=P['wrist.'+s];w.rotation_quaternion=r.inverted()@q@r;w.keyframe_insert('rotation_quaternion',frame=f)
def freehands(A):
    """The arms stretch and the hands must not, so each hand is taken off the arm and carried along at the end of it instead."""
    arm=A.a;P=arm.pose.bones;sc=bpy.context.scene;rec={}
    for ac in bpy.data.actions:
        arm.animation_data.action=ac
        for f in range(int(ac.frame_range[0]),int(ac.frame_range[1])+1):
            sc.frame_set(f)
            for s in 'LR':
                Q=Quaternion()
                for b in _ups(A,'wrist.'+s)+['wrist.'+s]: r=A.rest[b].to_quaternion();Q=Q@(r@P[b].rotation_quaternion@r.inverted())
                rec[ac.name,f,s]=(P['wrist.'+s].head.copy(),Q,1+(BIG-1)*min(1,max(0,(P['upperarm01.'+s].scale.y-1)/.45)))
    bpy.context.view_layer.objects.active=arm;bpy.ops.object.mode_set(mode='EDIT')
    for s in 'LR': e=arm.data.edit_bones['wrist.'+s];e.use_connect=False;e.parent=arm.data.edit_bones['root']
    bpy.ops.object.mode_set(mode='OBJECT')
    for ac in bpy.data.actions:
        arm.animation_data.action=ac
        for f in range(int(ac.frame_range[0]),int(ac.frame_range[1])+1):
            sc.frame_set(f)
            for s in 'LR':
                h,Q,k=rec[ac.name,f,s];M=(Q.to_matrix()@A.rest['wrist.'+s]).to_4x4()@Matrix.Scale(k,4);M.translation=h;w=P['wrist.'+s];w.matrix=M;[w.keyframe_insert(c,frame=f) for c in('location','rotation_quaternion','scale')]
def walk4(base,t,am=1.):
    p={}
    for s,ph in(('L',0.),('R',math.pi)):
        q=t+ph;l=max(0,-math.sin(q));p=add(p,{f'upperleg01.{s}':((-17*math.cos(q)-10*l)*am,0,0),f'lowerleg01.{s}':(26*l*am,0,0)});q+=math.pi*.5;l=max(0,-math.sin(q));p=add(p,{f'upperarm01.{s}':((-15*math.cos(q)-6*l)*am,0,0),f'lowerarm01.{s}':(-26*l*am,0,0),f'wrist.{s}':(34*l*am,0,0)})
    return add(base,p,{'neck02':(3*math.cos(2*t)*am,0,0),'root':(0,0,2.5*math.sin(t)*am)})
def run2(base,t,lean=14.):
    p={'root':(lean,4*math.sin(t),0),'spine03':(0,0,9*math.sin(t)),'neck02':(-lean*.5,0,0),'head':(-lean*.5+5*math.cos(2*t),0,-7*math.sin(t))}
    for s,ph,g in(('L',0.,1),('R',math.pi,-1)):
        q=t+ph;c=math.cos(q);l=max(0,-math.sin(q));p=add(p,{f'upperleg01.{s}':(-36*c-26*l-lean,0,0),f'lowerleg01.{s}':(22+62*l,0,0),f'foot.{s}':(14*c,0,0),f'upperarm01.{s}':(26*c,0,0)})
    return add(base,p)
def upright():
    bpy.ops.wm.open_mainfile(filepath=C_+'upright.blend');arm=bpy.data.objects['Rig'];A=Anim(arm);A.start('tmp');four=level(A,FOUR);four.update({'wrist.'+s:tuple(math.degrees(x) for x in flat(A,four,s).to_euler('XYZ')) for s in 'LR'});graze=add(four,{'neck01':(30,0,0),'neck02':(30,0,0),'neck03':(22,0,0),'head':(26,0,0),'spine02':(5,0,0)});bpy.data.actions.remove(bpy.data.actions['tmp']);d=STAND
    def K(f,p,s=1.): A.key(f,p,ground=0);reach(A,f,s)
    A.start('four')
    for f in range(0,121,12): t=f/120*2*math.pi;plant(A,f+1,add(four,{'spine03':(1.2*math.sin(2*t),0,0),'neck02':(3*math.sin(t),0,0),'head':(0,6*math.sin(t*2),10*math.sin(t))}))
    A.start('graze')
    for f in range(0,151,10): t=f/150*2*math.pi;plant(A,f+1,add(graze,{'neck02':(4*math.sin(t*3),0,0),'neck01':(0,0,8*math.sin(t)),'head':(5*math.sin(t*6),0,0)}))
    A.start('walk4')
    for k in range(25): t=k/24*2*math.pi;plant(A,1+k*1.75,walk4(add(four,{'neck01':(8,0,0)}),t),(max(0,-math.cos(t)),max(0,math.cos(t))))
    A.start('rise')
    up=mix(four,d,.62);plant(A,1,graze);plant(A,9,add(four,{'neck02':(-8,0,0),'head':(0,0,8)}));plant(A,16,add(four,{'neck02':(-8,0,0),'head':(0,20,8)}));K(27,mix(four,d,.38),1.35);K(30,add(mix(four,d,.45),{'head':(0,-26,0)}),1.3);K(42,add(up,{'upperarm01.L':(-20,0,0),'head':(18,0,0)}),1.1);K(45,add(up,{'upperarm01.L':(-20,0,0),'head':(18,24,0)}));K(56,add(d,{'spine03':(-9,0,0),'neck02':(-10,0,0),'head':(0,24,0)}));K(68,d)
    A.start('drop');K(1,d);K(7,add(d,{'upperleg01.L':(-22,0,0),'upperleg01.R':(-22,0,0),'lowerleg01.L':(44,0,0),'lowerleg01.R':(44,0,0),'spine03':(12,0,0),'head':(10,14,0)}));K(15,mix(d,four,.6),1.25);K(21,add(four,{'lowerarm01.L':(-34,0,0),'lowerarm01.R':(-34,0,0),'upperarm01.L':(22,0,0),'upperarm01.R':(22,0,0),'neck01':(14,0,0)}),1.45);plant(A,30,four);plant(A,48,graze)
    A.start('run')
    for k in range(13): K(1+k*1.5,run2(add(d,{'upperarm01.L':(-20,0,0),'upperarm01.R':(-20,0,0)}),k/12*2*math.pi))
    A.start('grab');hit=add(d,{'root':(16,0,0),'spine03':(10,0,0),'neck01':(8,0,0),'neck02':(10,0,0),'neck03':(6,0,0),'head':(-22,0,0),'upperarm01.L':(-62,0,-16),'upperarm01.R':(-58,0,16),'lowerarm01.L':(24,0,0),'lowerarm01.R':(30,0,0),'wrist.L':(-40,0,0),'wrist.R':(-44,0,0)});K(1,d);K(5,hit)
    for i in range(8): K(7+i*3,add(hit,{'head':(9*(-1)**i,17*(-1)**(i//2),12*(-1)**i),'neck02':(7*(-1)**i,0,0)}))
    freehands(A);bpy.ops.wm.save_as_mainfile(filepath=C_+'upright2.blend');export(G+'upright.glb',[arm,bpy.data.objects['Upright'],bpy.data.objects['Skull']]);print([a.name for a in bpy.data.actions])
def sitter():
    """One of Everybody, sitting in the deer stand with his hands on his knees."""
    bpy.ops.wm.open_mainfile(filepath=C_+'p_hunter.blend');arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0];body=bpy.data.objects['Body'];A=Anim(arm);curl={f'finger{i}-1.{s}':(-24-6*i,0,0) for s in 'LR' for i in range(2,6)}
    p=add({'spine05':(6,0,0),'spine03':(8,0,0),'neck02':(6,0,0),'head':(6,0,0),'upperleg01.L':(-88,9,0),'upperleg01.R':(-88,-9,0),'lowerleg01.L':(86,0,0),'lowerleg01.R':(86,0,0),'upperarm01.L':(-26,40,0),'upperarm01.R':(-26,-40,0),'lowerarm01.L':(-50,0,-10),'lowerarm01.R':(-50,0,10)},curl);A.start('sit');A.key(1,p,ground=0);A.key(2,p,ground=0);export(G+'p_hunter.glb',[arm,body]);print([a.name for a in bpy.data.actions])
def weights(o,order):
    W=np.zeros((len(o.data.vertices),len(order)));ix={o.vertex_groups[n].index:i for i,n in enumerate(order) if n in o.vertex_groups}
    for v in o.data.vertices:
        for g in v.groups:
            if g.group in ix: W[v.index,ix[g.group]]=g.weight
    return W/np.maximum(W.sum(1,keepdims=True),1e-6)
def drop_verts(o,mask):
    import bmesh;b=bmesh.new();b.from_mesh(o.data);b.verts.ensure_lookup_table();bmesh.ops.delete(b,geom=[b.verts[i] for i in np.nonzero(mask)[0]],context='VERTS');b.to_mesh(o.data);b.free()
def coat():
    """Something sitting where her father sat, in his clothes, with the striped blanket over its head. It broke its own antlers off to fit."""
    bpy.ops.wm.open_mainfile(filepath=C_+'p_walt.blend');arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0];body=bpy.data.objects['Body'];order=[b.name for b in arm.data.bones];zoff=arm.location.z;W=weights(body,order);ix={n:i for i,n in enumerate(order)};hd=np.array(arm.data.bones['head'].head_local);top=np.array(arm.data.bones['head'].tail_local);print('head',hd.round(2),'tail',top.round(2))
    drop_verts(body,(W[:,ix['head']]+W[:,ix['jaw']])>.45);V=np.array([v.co for v in body.data.vertices]);W=weights(body,order)
    with bpy.data.libraries.load(C_+'upright.blend') as (src,dst): dst.objects=['Skull','Rig']
    sk=dst.objects[0];r2=dst.objects[1];bpy.context.collection.objects.link(sk);h2=np.array(r2.data.bones['head'].head_local);q=np.array([v.co for v in sk.data.vertices])-h2
    # the antlers go, all but two ragged stumps
    import bmesh;b=bmesh.new();b.from_mesh(sk.data);b.verts.ensure_lookup_table();cz=np.quantile(q[np.abs(q[:,0])<.035][:,2],.995);print('cranium top',round(cz,3),'skull',q.min(0).round(3),q.max(0).round(3));cut=h2+np.array([0,0,cz+.045])
    g=bmesh.ops.bisect_plane(b,geom=list(b.verts)+list(b.edges)+list(b.faces),plane_co=cut,plane_no=(0,.18,1),clear_outer=True);ed=[e for e in g['geom_cut'] if isinstance(e,bmesh.types.BMEdge)];bmesh.ops.holes_fill(b,edges=ed,sides=0);
    for sx in(1,-1): g=bmesh.ops.bisect_plane(b,geom=list(b.verts)+list(b.edges)+list(b.faces),plane_co=h2+np.array([sx*.088,0,0]),plane_no=(sx,0,.35),clear_outer=True);bmesh.ops.holes_fill(b,edges=[e for e in g['geom_cut'] if isinstance(e,bmesh.types.BMEdge)],sides=0)
    b.to_mesh(sk.data);b.free();q=np.array([v.co for v in sk.data.vertices])-h2;q=q*.96+np.array([0,-.02,.075]);setv(sk,q+hd);sk.parent=None;sk.vertex_groups.clear();[sk.modifiers.remove(m) for m in list(sk.modifiers)];w=np.zeros((len(q),len(order)));w[:,ix['head']]=1;skin(sk,arm,order,w);sk.name='Skull';bpy.data.objects.remove(r2)
    # the blanket: over the crown, down the neck, round the shoulders, to the hips
    sh=np.array(arm.data.bones['upperarm01.L'].head_local);sp=np.array(arm.data.bones['spine01'].head_local);hip=np.array(arm.data.bones['upperleg01.L'].head_local);r=np.random.default_rng(4);NT,NA=26,64
    ring=[(hd[2]+.205,.012,.014,-.005),(hd[2]+.190,.070,.085,-.01),(hd[2]+.150,.104,.125,-.01),(hd[2]+.085,.116,.140,-.01),(hd[2]+.010,.112,.132,.0),(hd[2]-.060,.118,.118,.010),(sh[2]+.075,.150,.120,.012),(sh[2]+.045,.205,.138,.010),(sh[2]-.02,.262,.158,.005),(sh[2]-.13,.292,.182,.0),(sh[2]-.28,.300,.200,.0),(hip[2]+.10,.312,.222,.0),(hip[2]-.06,.335,.250,.0)]
    ts=np.linspace(0,len(ring)-1,NT);R=np.array([[np.interp(t,range(len(ring)),[q_[k] for q_ in ring]) for k in range(4)] for t in ts]);P=[];U=[]
    for j in range(NT):
        t=j/(NT-1);gap=math.radians(46 if t<.42 else 46-26*min(1,(t-.42)/.2));z,rx,ry,cy=R[j];z0=z
        for i in range(NA):
            u=i/(NA-1);a=gap/1.+(2*math.pi-2*gap)*u;f=1+t*(.050*math.sin(a*7+1.3*math.sin(t*5))+.030*math.sin(a*13+2+t*4))+.012*math.sin(a*5+t*9);hang=.05*math.sin(a*3+1)*max(0,t-.8)*5
            P.append((math.sin(a)*rx*f,sp[1]*.0+cy+hd[1]*max(0,1-t*2.1)+sp[1]*min(1,t*2.1)-math.cos(a)*ry*f,z0-hang));U.append((u*1.9,t*1.35))
    F=[(j*NA+i,j*NA+i+1,(j+1)*NA+i+1,(j+1)*NA+i) for j in range(NT-1) for i in range(NA-1)];bl=mkmesh('Blanket',np.array(P),F,None,bpy.data.materials.new('blanket'));bl.data.materials.clear();bl.data.materials.append(bpy.data.materials['blanket']);uv=bl.data.uv_layers.new(name='UVMap') if not bl.data.uv_layers else bl.data.uv_layers[0];li=np.empty(len(bl.data.loops),np.int32);bl.data.loops.foreach_get('vertex_index',li);uv.data.foreach_set('uv',np.array(U,np.float32)[li].ravel())
    T_=W.copy()
    for n in order:
        if n.startswith(('lowerarm','wrist','finger','foot','lowerleg')): T_[:,ix[n]]=0
    ok=T_.sum(1)>.3;T_=T_[ok]/T_[ok].sum(1,keepdims=True);Pn=np.array(P);wb=nearw(V[ok],T_,Pn,10)
    for k in range(len(Pn)):
        h_=min(1,max(0,(Pn[k,2]-(sh[2]+.05))/(hd[2]+.03-sh[2]-.05)))
        for n in order:
            if n.startswith(('upperarm','shoulder','clavicle')): wb[k,ix['spine01']]+=wb[k,ix[n]]*.62;wb[k,ix[n]]*=.38
        m=np.zeros(len(order));m[ix['head']]=max(0,h_*1.5-.5);m[ix['neck02']]=min(1,h_*2)*(1-m[ix['head']])*.5;m[ix['neck01']]=min(1,h_*2)*(1-m[ix['head']])*.5;wb[k]=wb[k]*(1-m.sum())+m
    for _ in range(6): wb_=wb.reshape(NT,NA,-1);wb_[1:-1]=(wb_[1:-1]*2+wb_[:-2]+wb_[2:])/4;wb_[:,1:-1]=(wb_[:,1:-1]*2+wb_[:,:-2]+wb_[:,2:])/4;wb=wb_.reshape(NT*NA,-1)
    skin(bl,arm,order,wb/wb.sum(1,keepdims=True));bl.data.shade_smooth()
    for a_ in list(bpy.data.actions): bpy.data.actions.remove(a_)
    A=Anim(arm);curl={f'finger{i}-1.{s}':(-30-5*i,0,0) for s in 'LR' for i in range(2,6)};K=lambda f,p:A.key(f,p,ground=0)
    d=add({'upperarm01.L':(-4,38,0),'upperarm01.R':(-4,-38,0),'lowerarm01.L':(-16,6,0),'lowerarm01.R':(-16,-6,0),'upperleg01.L':(0,7,0),'upperleg01.R':(0,-7,0),'spine03':(8,0,0),'neck01':(10,0,0),'head':(-4,0,0)},curl)
    sitp=add({'root':(4,0,0),'spine05':(14,0,0),'spine03':(16,0,0),'spine01':(8,0,0),'neck01':(14,0,0),'neck02':(10,0,0),'head':(4,0,0),'upperleg01.L':(-88,10,0),'upperleg01.R':(-88,-10,0),'lowerleg01.L':(84,0,0),'lowerleg01.R':(84,0,0),'upperarm01.L':(-30,46,0),'upperarm01.R':(-30,-46,0),'lowerarm01.L':(-66,0,-34),'lowerarm01.R':(-66,0,34)},curl)
    A.start('sit')
    for f in range(0,181,12): t=f/180*2*math.pi;K(f+1,add(sitp,{'spine03':(1.6*math.sin(t*2),0,0),'head':(2*math.sin(t*2+1),0,3*math.sin(t)),'neck02':(0,2*math.sin(t),0)}))
    tw=lambda a:{'neck01':(-6*a/180,0,a*.22),'neck02':(-4*a/180,0,a*.28),'neck03':(0,0,a*.24),'head':(-8*a/180,0,a*.26)}   # all the way round
    A.start('look');K(1,sitp);f=8
    for a in(10,24,26,52,70,72,104,128,131,158,180): K(f,add(sitp,tw(a)));f+=5 if a in(26,72,131) else 9
    K(f+12,add(sitp,tw(182)))
    A.start('looked');[K(f,add(sitp,tw(180),{'head':(0,g,0),'neck02':(0,g*.6,0)})) for f,g in((1,0),(24,0),(46,15),(80,15))]
    A.start('rise');up=add(d,tw(180));K(1,add(sitp,tw(180)));K(12,add(mix(sitp,d,.25),tw(180),{'spine05':(14,0,0)}));K(30,add(mix(sitp,d,.72),tw(180),{'spine05':(8,0,0)}));K(44,up);K(60,add(up,{'head':(0,12,0)}))
    A.start('unwind')
    for i in range(13): K(1+i*2,add(d,tw(180*(1-i/12)),{'upperleg01.L':(-10*abs(math.sin(i*.8)),0,0),'lowerleg01.L':(18*abs(math.sin(i*.8)),0,0)}))
    A.start('stand')
    for f in range(0,121,12): t=f/120*2*math.pi;K(f+1,add(d,{'spine03':(2*math.sin(2*t),2*math.sin(t),0),'head':(3*math.sin(t*3),9*math.sin(t),4*math.sin(t+1))}))
    sq=add(d,{'spine05':(16,0,0),'spine03':(12,0,0),'neck01':(-10,0,0),'head':(-16,0,0),'upperleg01.L':(-112,16,0),'upperleg01.R':(-112,-16,0),'lowerleg01.L':(124,0,0),'lowerleg01.R':(124,0,0),'foot.L':(-18,0,0),'foot.R':(-18,0,0),'upperarm01.L':(-44,-6,0),'upperarm01.R':(-44,6,0),'lowerarm01.L':(-30,0,0),'lowerarm01.R':(-30,0,0)})
    A.start('squat');K(1,d);K(12,add(mix(d,sq,.5),{'spine03':(8,0,0)}));K(26,sq);K(44,add(sq,{'head':(0,30,0),'neck02':(0,16,0)}));K(90,add(sq,{'head':(0,32,0),'neck02':(0,17,0)}))
    for n,nk,am in(('walk',5.,.55),('run',1.55,1.)):
        A.start(n)
        for k in range(13):
            t=k/12*2*math.pi;ln=16*am;p={'root':(ln,4*math.sin(t)*am,0),'spine03':(0,0,10*math.sin(t)*am),'neck01':(-ln*.3,0,0),'neck02':(-ln*.3,0,0),'head':(-ln*.6+4*math.cos(2*t),12*math.sin(t),-8*math.sin(t)*am)}
            for s,ph in(('L',0.),('R',math.pi)):
                q=t+ph;c=math.cos(q);l=max(0,-math.sin(q));p=add(p,{f'upperleg01.{s}':((-38*c-24*l)*am-ln,0,0),f'lowerleg01.{s}':((16+66*l)*am,0,0),f'foot.{s}':(14*c*am,0,0),f'upperarm01.{s}':((40*c-20)*am,0,0),f'lowerarm01.{s}':(-46*am,0,0)})
            K(1+k*nk,add(d,p))
    A.start('grab');hit=add(d,{'root':(12,0,0),'spine05':(8,0,0),'neck01':(6,0,0),'neck02':(8,0,0),'head':(-14,0,0),'upperarm01.L':(-76,0,-10),'upperarm01.R':(-70,0,10),'lowerarm01.L':(-14,0,0),'lowerarm01.R':(-22,0,0)});K(1,d);K(5,hit)
    for i in range(8): K(7+i*3,add(hit,{'head':(8*(-1)**i,20*(-1)**(i//2),10*(-1)**i)}))
    bpy.ops.wm.save_as_mainfile(filepath=C_+'p_coat.blend');export(G+'p_coat.glb',[arm,body,sk,bl]);print([a.name for a in bpy.data.actions],'tris',sum(len(p.vertices)-2 for o in(body,sk,bl) for p in o.data.polygons))
if __name__=='__main__':
    for f in sys.argv[1:]: globals()[f]()
