"""The stone people. Takes the people from the field, stands them a certain way, and lets water run over them for a few hundred years.   python3 statues.py"""
import bpy,bmesh,math,numpy as np
from mathutils import Vector,noise
from cave import glb,A
C='/home/claude/fermi/game/assets/creatures/';OUT={}
WHO=[('farmer','stare',0),('hunter','stand_b',0),('boy','stand',0),('meter','reach',0),('farmer','press',0),('meter','lean',0),('hunter','twist',0)]
R=np.random.default_rng(3)
def cone(p,q,r0,r1,n=9):
    me=bpy.data.meshes.new('k');b=bmesh.new();d=(q-p);a=d.orthogonal().normalized();c=d.cross(a).normalized();L=[]
    for o,r in((p,r0),(q,r1)): L.append([b.verts.new(o+a*math.cos(6.2832*i/n)*r+c*math.sin(6.2832*i/n)*r) for i in range(n)])
    for i in range(n): b.faces.new((L[0][i],L[0][(i+1)%n],L[1][(i+1)%n],L[1][i]))
    b.faces.new(L[0][::-1]);b.faces.new(L[1]);b.to_mesh(me);b.free();o=bpy.data.objects.new('k',me);bpy.context.scene.collection.objects.link(o);return o
for w,(who,act,_) in enumerate(WHO):
    bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=C+f'p_{who}.glb');sc=bpy.context.scene;arm=next(o for o in bpy.data.objects if o.type=='ARMATURE');ac=next(a for a in bpy.data.actions if a.name.split('.')[0].replace('_'+arm.name,'')==act or a.name==act);arm.animation_data_create();arm.animation_data.action=ac
    if hasattr(ac,'slots') and len(ac.slots): arm.animation_data.action_slot=ac.slots[0]
    sc.frame_set(int(ac.frame_range[0]));dg=bpy.context.evaluated_depsgraph_get();b=bmesh.new();holes=[]
    for o in [o for o in bpy.data.objects if o.type=='MESH' and o.parent]:
        e=o.evaluated_get(dg);m=e.to_mesh();m.transform(o.matrix_world);names=[s.material.name if s.material else '' for s in o.material_slots];hv=set();V=[v.co.copy() for v in m.vertices]
        for p in m.polygons:
            n=names[p.material_index] if names else ''
            if n.startswith('void'): hv|=set(p.vertices)
            elif n.startswith('hair'): continue
            else:
                try: b.faces.new([b.verts.new(V[i]) for i in p.vertices])
                except ValueError: pass
        holes+=[V[i] for i in hv]
    me=bpy.data.meshes.new('s');bmesh.ops.remove_doubles(b,verts=b.verts,dist=.0004);b.to_mesh(me);b.free();ob=bpy.data.objects.new('s',me);sc.collection.objects.link(ob)
    z=np.array([v.co[:] for v in me.vertices]);lo=z[:,2].min();top=z[:,2].max();print(who,act,len(me.polygons),z.min(0).round(2),z.max(0).round(2),'holes',len(holes))
    K=[ob];c=Vector((z[z[:,2]<lo+.3].mean(0)));c.z=lo
    for i in range(7):   # what has run down him and set round his feet
        a=6.2832*i/7+R.uniform(-.3,.3);d=Vector((math.cos(a),math.sin(a),0));K.append(cone(c+d*.20+Vector((0,0,-.15)),c+d*.10+Vector((0,0,R.uniform(.35,1.0))),R.uniform(.13,.22),.035))
    pick=[i for i in range(len(z)) if z[i,2]>lo+.55];nr=np.array([v.normal[:] for v in me.vertices])
    for i in R.choice([i for i in pick if nr[i,2]<-.55],26): p=Vector(z[i]);K.append(cone(p+Vector((0,0,.03)),p-Vector((0,0,R.uniform(.05,.34))),R.uniform(.014,.032),.004,6))
    bpy.ops.object.select_all(action='DESELECT')
    for k in K: k.select_set(True)
    bpy.context.view_layer.objects.active=ob;bpy.ops.object.join();m=ob.modifiers.new('r','REMESH');m.mode='VOXEL';m.voxel_size=.017;bpy.ops.object.modifier_apply(modifier='r');m=ob.modifiers.new('k','SMOOTH');m.factor=.5;m.iterations=3;bpy.ops.object.modifier_apply(modifier='k')
    H=[]   # eyes and mouth, if they have any, stay open
    for p in holes:
        for h in H:
            if (h[0]-p).length<.035: h[1].append(p);break
        else: H.append([p,[p]])
    H=[(sum(q,Vector())/len(q),max(.012,max((a-sum(q,Vector())/len(q)).length for a in q))) for _,q in H];print('  holes',[(tuple(round(x,2) for x in a),round(r,3)) for a,r in H][:6])
    if len(H)>1: e=(H[0][0]+H[1][0])/2;f=Vector((e.x,e.y,0)).normalized() if act!='twist' else Vector((.4,1,0)).normalized();H.append((e+Vector((0,0,-.072))+f*.004,.021));H=[(a,r*1.25) for a,r in H]   # and every one of them was in the middle of saying something
    for v in ob.data.vertices:
        p=v.co.copy();n=v.normal.copy();run=noise.noise(Vector((p.x*14,p.y*14,p.z*1.7)));q=noise.noise(p*5.);v.co=p+n*(.011+.016*run+.014*q)
        for a,r in H:
            d=(p-a).length
            if d<r*1.5: v.co=v.co-n*.05*(1-d/(r*1.5))**.6
    ob.data.update();m=ob.modifiers.new('d','DECIMATE');m.ratio=min(1,3400/len(ob.data.polygons)/2);bpy.ops.object.modifier_apply(modifier='d');me=ob.data;me.calc_loop_triangles();P=np.array([v.co[:] for v in me.vertices]);N=np.array([v.normal[:] for v in me.vertices]);I=np.array([t.vertices[:] for t in me.loop_triangles])
    P=np.c_[P[:,0]-c.x,P[:,2]-lo,-(P[:,1]-c.y)];N=np.c_[N[:,0],N[:,2],-N[:,1]];Cc=np.ones((len(P),4));Cc[:,0]=.55+.45*np.clip(N[:,1]*.5+.5,0,1)
    for a,r in H: q=np.array([a.x-c.x,a.z-lo,-(a.y-c.y)]);Cc[:,0]*=np.clip(np.linalg.norm(P-q,axis=1)/(r*1.7),.05,1)
    OUT[f'man_{w}']={'P':P,'N':N,'C':Cc,'I':I,'mat':'rock'};print('  tris',len(I),'height',round(top-lo,2))
glb(A+'cave_people.glb',OUT)
