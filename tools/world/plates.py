"""Puts an invented number on the car, in place of the one its texture came with. Run after props.py."""
import json,struct,io,sys
import numpy as np
from PIL import Image,ImageDraw,ImageFont
P='/home/claude/fermi/game/assets/props/suv.glb';F='/home/claude/fermi/game/assets/fonts/uib.ttf'
def plate(w,h):
    s=6;im=Image.new('RGB',(w*s,h*s),(196,194,184));d=ImageDraw.Draw(im);d.rectangle((2*s,2*s,(w-2)*s,(h-2)*s),outline=(60,62,70),width=s);f=ImageFont.truetype(F,int(h*s*.66));t='51M 0351';b=d.textbbox((0,0),t,font=f);d.text(((w*s-b[2]-b[0])/2,(h*s-b[3]-b[1])/2),t,font=f,fill=(28,32,46))
    a=np.asarray(im.resize((w,h),Image.LANCZOS)).astype(float);a*=(.80+.10*np.random.default_rng(3).normal(size=(h,w,1)).clip(-1,1));a[int(h*.7):]*=.82;return Image.fromarray(a.clip(0,255).astype('uint8'))
b=open(P,'rb').read();n=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+n]);bo=20+n+8;views=[]
def boxes(I):   # the two bright plates: one lying flat on the left edge, one standing at the bottom right
    a=np.asarray(I.convert('L')).astype(int);out=[]
    for x0,y0,x1,y1 in((0,155,128,208),(908,870,960,1024)):
        q=a[y0:y1,x0:x1]>95;ys=np.where(q.mean(1)>.35)[0];xs=np.where(q.mean(0)>.35)[0];out.append((x0+xs[0],y0+ys[0],x0+xs[-1]+1,y0+ys[-1]+1))
    return out
for i,v in enumerate(j['bufferViews']):
    o=v.get('byteOffset',0);d=b[bo+o:bo+o+v['byteLength']];k=[m for m in j['images'] if m.get('bufferView')==i]
    if k and k[0]['name']=='Image_0':
        I=Image.open(io.BytesIO(d)).convert('RGB');B=boxes(I);print(B);x0,y0,x1,y1=B[0];x0=0;I.paste(plate(x1-x0,y1-y0).transpose(Image.FLIP_TOP_BOTTOM),(x0,y0));x0,y0,x1,y1=B[1];y1=1022;I.paste(plate(y1-y0,x1-x0).transpose(Image.FLIP_TOP_BOTTOM).rotate(90,expand=True),(x0,y0));q=io.BytesIO();I.save(q,'JPEG',quality=92);d=q.getvalue();I.crop((0,140,140,220)).resize((700,400)).save('/tmp/pl1.png');I.crop((890,860,980,1024)).resize((360,656)).save('/tmp/pl2.png')
    views.append(d)
bin_=b'';
for v,d in zip(j['bufferViews'],views): bin_+=b'\0'*((-len(bin_))%4);v['byteOffset']=len(bin_);v['byteLength']=len(d);bin_+=d
bin_+=b'\0'*((-len(bin_))%4);j['buffers'][0]['byteLength']=len(bin_);js=json.dumps(j,separators=(',',':')).encode();js+=b' '*((-len(js))%4);open(P,'wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(bin_))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(bin_),0x004E4942)+bin_)
