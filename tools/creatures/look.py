"""Studio render of a creature .blend: python3 look.py name [action frame]"""
import sys;sys.path.insert(0,'/home/claude/art')
from mhlib import *
from prev import shot
from PIL import Image
def studio(name,views,out,res=(430,860),act=None,frame=1,mats=None):
    p='/home/claude/art/cre/'+name;bpy.ops.wm.open_mainfile(filepath=p+'.blend');s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.device='CPU';s.cycles.use_denoising=False;s.view_settings.view_transform='AgX'
    s.world.use_nodes=True;bg=s.world.node_tree.nodes.get('Background') or s.world.node_tree.nodes.new('ShaderNodeBackground');bg.inputs[0].default_value=(.10,.12,.15,1);bg.inputs[1].default_value=.8
    for o in bpy.data.objects:
        if o.type=='MESH' and os.path.exists(p+'_d.png') and not o.get('keepmat'):
            m=bpy.data.materials.new('x');m.use_nodes=True;n=m.node_tree;b=n.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=.42
            def tx(suf,cs):
                t=n.nodes.new('ShaderNodeTexImage');t.image=bpy.data.images.load(p+suf);t.image.colorspace_settings.name=cs;return t
            d=tx('_d.png','sRGB');ao=tx('_ao.png','Non-Color');mx=n.nodes.new('ShaderNodeMixRGB');mx.blend_type='MULTIPLY';mx.inputs[0].default_value=1;n.links.new(d.outputs[0],mx.inputs[1]);n.links.new(ao.outputs[0],mx.inputs[2]);n.links.new(mx.outputs[0],b.inputs['Base Color'])
            t=tx('_n.png','Non-Color');nm=n.nodes.new('ShaderNodeNormalMap');n.links.new(t.outputs[0],nm.inputs[1]);n.links.new(nm.outputs[0],b.inputs['Normal']);o.data.materials.clear();o.data.materials.append(m)
    if act:
        for o in bpy.data.objects:
            if o.type=='ARMATURE': o.animation_data.action=bpy.data.actions[act];
        s.frame_set(frame)
    ims=[]
    for a,e,z,f in views: shot('/tmp/s.png',a,e,res,z,f,28);ims.append(Image.open('/tmp/s.png').convert('RGB'))
    S=Image.new('RGB',(sum(i.width for i in ims),res[1]));x=0
    for i in ims:S.paste(i,(x,0));x+=i.width
    S.save(out)
if __name__=='__main__':
    n=sys.argv[1];zf=float(sys.argv[2]) if len(sys.argv)>2 else 2.4
    studio(n,[(20,4,1.05,None),(200,4,1.05,None),(15,0,4.5,(0,-.05,zf)),(75,5,4.5,(0,-.05,zf))],f'/tmp/{n}.png')
