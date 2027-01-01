"""Converts source models to game-ready GLBs: joined, simplified, origin at the base centre, textures at sensible sizes."""
import bpy,sys,os,json,math,numpy as np
from mathutils import Matrix,Vector
A='/home/claude/art/';O='/home/claude/fermi/game/assets/props/';os.makedirs(O,exist_ok=True)
SKIP={'dead_tree_trunk_02','Camera_01','medium','namaqualand_boulder_02','rock_moss_set_02','nettle_plant','shrub_03','single_root','dry_branches_medium_01','boulder_01','trashbag','CoffeeTable_01','modular_electricity_poles','fern_02','grass_medium_01','rock_moss_set_01','cardboard_box_01','tree_small_02','wooden_barrels_01','covered_car_x'}
SZ={'bicycle':('y',1.82),'vulture':('z',.78),'stepladder':('z',1.82),'suv':('z',1.72),'fridge':('z',1.62),'bathtub':('y',1.62),'dish':('x',.86),'receiver':('x',.80),'nagra':('x',.36),'phone':('z',.33),'jars':('z',.21),'sink':('y',.80),'washer':('z',1.02),'hay':('z',1.78)}
TRI={'stone_fire_pit':3800,'rock_07':900,'rock_09':900,'rock_face_01':1400,'rock_face_02':1400,'namaqualand_boulder_04':1000,'tree_stump_02':2600,'vulture':3600,'suv':15000,'covered_car':16000,'dead_tree_trunk':5000,'root_cluster_01':7000,'root_cluster_02':7000,'shrub_04':6000,'anthurium_botany_01':5000,'potted_plant_02':6000,'Sofa_01':6000,'ArmChair_01':6000}
dims={}
def go(n,src,big=1024):
    bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=src);bpy.context.view_layer.update();ms=[o for o in bpy.data.objects if o.type=='MESH' and len(o.data.polygons)]
    if n=='jars': ms=[o for o in ms if max(o.dimensions)<12 ]
    for o in ms:
        if o.data.users>1:o.data=o.data.copy()
        M=o.matrix_world.copy();o.parent=None;o.data.transform(M);o.matrix_world=Matrix();[o.modifiers.remove(m) for m in list(o.modifiers)]
    parts=[(n,ms)]
    if n=='hay': ms.sort(key=lambda o:-max(o.dimensions));parts=[('hay_round',[ms[0]]),('hay_square',[ms[-1]])]
    k=1
    if n in SZ: ax,s=SZ[n];allv=np.concatenate([np.array([v.co for v in o.data.vertices]) for o in ms]);k=s/(allv.max(0)-allv.min(0))['xyz'.index(ax)]
    keep=[]
    for pn,os_ in parts:
        bpy.ops.object.select_all(action='DESELECT');[o.select_set(True) for o in os_];bpy.context.view_layer.objects.active=os_[0]
        if len(os_)>1: bpy.ops.object.join()
        o=bpy.context.view_layer.objects.active;f=sum(len(p.vertices)-2 for p in o.data.polygons);v0=np.array([x.co for x in o.data.vertices])*k;sz=float((v0.max(0)-v0.min(0)).max());lim=TRI.get(n,4200 if sz>1.2 else 2600 if sz>.45 else 1700)
        if f>lim:
            for t,kw in(('WELD',dict(merge_threshold=1e-5)),('DECIMATE',dict(ratio=lim/f))): m=o.modifiers.new('m',t);[setattr(m,a,b) for a,b in kw.items()];bpy.ops.object.modifier_apply(modifier=m.name)
        v=np.array([x.co for x in o.data.vertices])*k;lo,hi=v.min(0),v.max(0);v-=np.array([(lo[0]+hi[0])/2,(lo[1]+hi[1])/2,lo[2]]);o.data.vertices.foreach_set('co',v.ravel());o.data.update();o.name=pn;d=hi-lo;dims[pn]=[round(float(d[0]),2),round(float(d[2]),2),round(float(d[1]),2),min(f,lim)];keep.append((pn,o))
    for im in bpy.data.images:
        if im.size[0]: s=(big if max(d)>1.0 else 512)/max(im.size);(s<1 and im.scale(int(im.size[0]*s),int(im.size[1]*s)))
    for pn,o in keep:
        bpy.ops.object.select_all(action='DESELECT');o.select_set(True)
        bpy.ops.export_scene.gltf(filepath=O+pn+'.glb',export_format='GLB',use_selection=True,export_image_format='AUTO' if n in('potted_plant_02','shrub_04','anthurium_botany_01','weed_plant_02','jars','nagra') else 'JPEG',export_jpeg_quality=84,export_yup=True,export_animations=False)
J=[(m,f'{A}ph_mod/{m}/{m}.gltf') for m in sorted(os.listdir(A+'ph_mod')) if m not in SKIP]+[(n,f'{A}obj/{n}.glb') for n in SZ]
if len(sys.argv)>1: J=[j for j in J if j[0] in sys.argv[1:]]
for n,s in J:
    try: go(n,s)
    except Exception as e: print('FAIL',n,str(e)[:150],flush=True)
f=O+'dims.json';D=json.load(open(f)) if os.path.exists(f) else {};D.update(dims);json.dump(D,open(f,'w'),indent=0);print(' '.join(f"{k}:{v[0]}x{v[1]}x{v[2]}/{v[3]}" for k,v in dims.items()))
