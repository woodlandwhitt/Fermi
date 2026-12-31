"""Marks every world texture as compressed, mip-mapped and correctly typed. Run once after the first import."""
import glob,re
n=0
for f in glob.glob('assets/**/*.import',recursive=True):
    s=open(f).read()
    if 'importer="texture"' not in s: continue
    b=f[:-7];o=s
    nm=bool(re.search(r'_n\.(jpg|png)$|nor_gl|normal',b,re.I));keep=b.endswith(('lens.png','puff.png'))
    colour=bool(re.search(r'diff|_d\.|col|albedo|base',b.split('/')[-1],re.I));arm=not colour and not nm and bool(re.search(r'_arm|rough|metal|_orm|_ao|spec',b.split('/')[-1],re.I))
    lim=512 if arm else ((512 if '/props/' in b else (2048 if 'hush' in b else 1024)) if nm else 0)   # normals and roughness can be smaller than colour
    for k,v in {'process/size_limit':lim,'compress/mode':0 if keep else 2,'mipmaps/generate':'true','compress/normal_map':1 if nm else 2,'detect_3d/compress_to':0,'roughness/mode':0,'compress/high_quality':'false'}.items(): s=re.sub(rf'^{re.escape(k)}=.*$',f'{k}={v}',s,flags=re.M)
    if s!=o: open(f,'w').write(s);n+=1
print('updated',n)
