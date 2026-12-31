from PIL import Image
import os
S='/home/claude/art/ph_tex/';O='/home/claude/fermi/game/assets/tex/'
U={'painted_brick':2048,'leafy_grass':2048,'bark_willow':1024,'forest_leaves_03':1024,'corrugated_iron_02':1024,'weathered_plank_siding':1024,'wood_planks_grey':1024,'decrepit_wallpaper':2048,'worn_planks':1024,'gravel_road':1024,'mud_cracked_dry_03':1024}
for n in 'red_brick_03 brick_pavement_02 rusty_painted_metal old_planks_02 dark_wood damaged_plaster beige_wall_001 withered_grass dry_mud_field_001 pine_bark old_stone_wall dirt_floor concrete_floor_damaged_01 rock_tile_floor old_linoleum_flooring_01 rusty_metal_02 plank_flooring_02 dark_wooden_planks white_planks_clean weathered_brown_planks hessian_230 lichen_rock dirty_carpet knitted_fleece'.split(): U[n]=1024
for n,s in U.items():
    for k in('d','n','arm'):
        f=f'{S}{n}_{k}.jpg'
        if not os.path.exists(f): print('missing',f);continue
        im=Image.open(f).convert('RGB');z=s if k!='arm' else min(s,1024);im.thumbnail((z,z),Image.LANCZOS);im.save(f'{O}{n}_{k}.jpg',quality=88)
C='/home/claude/art/cre/';T='/home/claude/fermi/game/assets/creatures/tex/'
import numpy as np
for n in('hush','rafter','upright','skull'):
    d=np.asarray(Image.open(C+n+'_d.png').convert('RGB')).astype(float);a=np.asarray(Image.open(C+n+'_ao.png').convert('L')).astype(float)/255;Image.fromarray((d*(.25+.75*a[...,None])).astype('uint8')).save(T+n+'_d.jpg',quality=91);Image.open(C+n+'_n.png').convert('RGB').save(T+n+'_n.jpg',quality=93)
Image.open(C+'tkskin_d.png').convert('RGB').save(T+'turkey_d.jpg',quality=90)
# soft round fog puff and a flashlight lens pattern
r=np.random.default_rng(2);s=256;y,x=np.mgrid[-1:1:s*1j,-1:1:s*1j];q=np.hypot(x,y);n=sum(np.asarray(Image.fromarray((r.random((2**k,2**k))*255).astype('uint8')).resize((s,s),Image.BICUBIC)).astype(float)/255/2**(k-2) for k in range(2,7));n=(n-n.min())/(n.max()-n.min());a=np.clip(1-q,0,1)**1.3*(.25+n)
Image.fromarray(np.stack([np.full((s,s),255.)]*3+[np.clip(a*255,0,255)],-1).astype('uint8')).save(O+'puff.png')
s=512;y,x=np.mgrid[-1:1:s*1j,-1:1:s*1j];q=np.hypot(x,y);a=np.clip((1-q)/.12,0,1)*(.34+.66*np.exp(-(q/.42)**2))+.10*np.exp(-((q-.62)/.035)**2)+.06*np.exp(-((q-.36)/.02)**2);n=np.asarray(Image.fromarray((r.random((12,12))*255).astype('uint8')).resize((s,s),Image.BICUBIC)).astype(float)/255;a=np.clip(a*(.86+.2*n),0,1)*(q<1);c=np.stack([a,a*(.985-.03*q),a*(.95-.09*q)],-1);Image.fromarray((c*255).clip(0,255).astype('uint8')).save(O+'lens.png')
