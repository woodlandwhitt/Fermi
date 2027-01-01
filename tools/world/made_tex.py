"""Surfaces that had to be made for this farm: peeling clapboard, basket-weave and running-bond brick, flagstone, the medallion rug."""
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
O='/home/claude/fermi/game/assets/tex/';g=np.random.default_rng(31)
def noise(h,w,fy,fx,oct=5,p=.55):
    out=np.zeros((h,w));a=1;t=0
    for o in range(oct):
        cy,cx=max(1,int(fy*2**o)),max(1,int(fx*2**o))
        if cy>h or cx>w: break
        n=g.random((cy,cx));n=np.pad(n,((3,3),(3,3)),'wrap');im=np.asarray(Image.fromarray((n*65535).astype('uint16')).convert('I;16').resize((int(w*(cx+6)/cx),int(h*(cy+6)/cy)),Image.BICUBIC) if 0 else Image.fromarray(n.astype('float32'),'F').resize((int(round(w*(cx+6)/cx)),int(round(h*(cy+6)/cy))),Image.BICUBIC))
        oy,ox=int(round(3*h/cy)),int(round(3*w/cx));out+=a*im[oy:oy+h,ox:ox+w];t+=a;a*=p
    out/=t;return (out-out.mean())/(out.std()+1e-6)
def nrm(H,k): dx=(np.roll(H,-1,1)-np.roll(H,1,1))*k;dy=(np.roll(H,-1,0)-np.roll(H,1,0))*k;n=np.stack([-dx,dy,np.ones_like(H)],-1);n/=np.linalg.norm(n,axis=-1)[...,None];return ((n*.5+.5)*255).astype('uint8')
def save(n,d,H,k,rough,ao=None):
    Image.fromarray(np.clip(d,0,255).astype('uint8')).save(O+n+'_d.jpg',quality=92);Image.fromarray(nrm(H,k)).save(O+n+'_n.jpg',quality=93);ao=np.ones_like(H) if ao is None else ao;Image.fromarray((np.stack([ao,rough,np.zeros_like(H)],-1)*255).clip(0,255).astype('uint8')).resize((1024,1024)).save(O+n+'_arm.jpg',quality=88);print(n,d.shape)
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def clap():
    S=2048;N=28;y=np.arange(S)[:,None]/S*N;row=np.floor(y).astype(int)%N;f=y%1   # f=1 at the bottom edge of each board
    fib=noise(S,S,170,5,4,.7);grain=noise(S,S,400,12,3,.6);tone=np.repeat(g.normal(size=N)[np.arange(N)],1)[row]
    wood=np.stack([118+15*fib+9*grain+9*tone,113+14*fib+9*grain+8*tone,105+13*fib+8*grain+7*tone],-1);dark=noise(S,S,60,6,4);wood*=(1-.28*sm(.6,2,dark))[...,None]
    shift=np.zeros((S,S));base=noise(S,S,9,4,3);m=noise(S,S,38,7,5,.7);fine=noise(S,S,240,60,3,.6);big=noise(S,S,2,2,2)
    b=np.zeros((S,S))
    for r in range(N): sl=slice(int(r*S/N),int((r+1)*S/N));b[sl]=np.roll(m[sl],int(g.integers(0,S)),1)+g.normal()*.32   # every board fails in its own places
    loss=b*.75+base*.5+fine*.3+big*.4+.55*(f**5)-.55*sm(.0,.15,f)*0+.0
    bare=sm(.58,.78,loss);thin=sm(.05,.58,loss)*(1-bare)
    paint=np.stack([233+4*fib,231+4*fib,223+4*fib],-1);dirt=noise(S,S,5,26,4);paint-=(9*sm(.3,2,dirt)+7*sm(0,2,noise(S,S,20,8,4)))[...,None]*np.array([1,1.05,1.2]);crack=(noise(S,S,300,20,3)>1.55)|(noise(S,S,30,330,2)>2.35);paint[crack]*=.8
    col=paint*(1-.24*thin)[...,None]*(1-bare)[...,None]+wood*bare[...,None];edge=np.abs(np.gradient(bare,axis=0))*30;col*=(1-.35*np.clip(edge,0,1))[...,None];col*=(1-.38*sm(.93,1,f))[...,None]*(1-.10*sm(.12,0,f))[...,None]
    H=(1-bare)*1.+.12*fib*bare+.05*grain;save('clap_peel',col,H,1.6,.62+.3*bare+.05*thin)
def brick(name,weave):
    S=2048;W=1.6;bl,bw=.2,.1;d=np.zeros((S,S,3));H=np.zeros((S,S));px=S/W;mort=np.stack([176+12*noise(S,S,120,120,3)]*3,-1)*np.array([1,.97,.9]);d[:]=mort;H+=.1*noise(S,S,150,150,3);rough=np.full((S,S),.95)
    spk=noise(S,S,190,190,4,.7);cloud=noise(S,S,16,16,4);moss=noise(S,S,7,7,5);R=[]
    if weave:
        n=int(W/bl)
        for i in range(n):
            for j in range(n):
                for k in(0,1): R.append((i*bl,j*bl+k*bw,bl,bw) if(i+j)%2 else (i*bl+k*bw,j*bl,bw,bl))
    else:
        for j in range(int(W/bw)):
            for i in range(int(W/bl)): R.append((i*bl+(j%2)*bl/2,j*bw,bl,bw))
    for x,y,w,h in R:
        q=.0052;x0,x1,y0,y1=[int(v*px) for v in(x+q,x+w-q,y+q,y+h-q)];xx=np.arange(x0,x1)%S;yy=np.arange(y0,y1)%S;I=np.ix_(yy,xx);c=np.array([[116,58,48],[104,50,43],[128,68,55],[92,46,42],[121,62,56]][g.integers(5)],float)*g.uniform(.86,1.1);hh,ww=len(yy),len(xx)
        u=np.minimum(np.arange(ww),np.arange(ww)[::-1])/9.;v=np.minimum(np.arange(hh),np.arange(hh)[::-1])/9.;e=np.minimum(u[None],v[:,None])+.35*spk[I];mk=sm(.1,.7,e);tx=c[None,None]*(1+.10*spk[I]+.07*cloud[I])[...,None];d[I]=d[I]*(1-mk[...,None])+tx*mk[...,None];H[I]=H[I]*(1-mk)+mk*(1+.10*spk[I]+g.normal()*.12);rough[I]=.95-.17*mk
    ms=sm(1.0,1.9,moss+.4*spk)*(.35+.65*sm(.8,.2,H));d=d*(1-ms[...,None]*.6)+np.array([62,66,38])*ms[...,None]*.6;save(name,d,H,2.2,rough,.75+.25*sm(0,.8,H))
def flag():
    S=1024;a=noise(S,S,5,5,6);b=noise(S,S,120,120,4,.7);c=noise(S,S,14,14,4);d=np.stack([139+9*a+8*b+4*c,131+9*a+8*b+4*c,117+8*a+8*b+3*c],-1);li=sm(1.1,1.8,c+.5*b);d=d*(1-.4*li[...,None])+np.array([150,152,132])*.4*li[...,None];cr=np.abs(noise(S,S,4,4,5))<.022;d[cr]*=.45;save('flagstone',d,.35*b+.6*a-1.2*cr,1.3,.86+.05*b)
def rug():
    """Cream wool with rust medallions and brown line flowers, after the one in the back room."""
    W,HH=1536,1024;im=Image.new('RGB',(W*2,HH*2),(206,194,170));d=ImageDraw.Draw(im);rust,orange,brown,sage=(158,74,42),(194,118,62),(88,60,44),(126,122,92)
    def flower(cx,cy,r,rot):
        for k in range(8): a=rot+k*np.pi/4;x,y=cx+np.cos(a)*r*.62,cy+np.sin(a)*r*.62;d.ellipse((x-r*.3,y-r*.3,x+r*.3,y+r*.3),fill=rust if k%2 else orange,outline=brown,width=5)
        d.ellipse((cx-r*.36,cy-r*.36,cx+r*.36,cy+r*.36),fill=orange,outline=brown,width=6);d.ellipse((cx-r*.16,cy-r*.16,cx+r*.16,cy+r*.16),fill=brown)
        d.ellipse((cx-r*1.12,cy-r*1.12,cx+r*1.12,cy+r*1.12),outline=brown,width=5)
    def vine(x,y,a,n,s):
        P=[(x,y)]
        for i in range(n):
            a+=.35*np.sin(i*.55+x);x+=np.cos(a)*s;y+=np.sin(a)*s;P.append((x,y))
            if i%4==2:
                for sg in(1,-1): b=a+sg*1.0;q=(x+np.cos(b)*s*2.2,y+np.sin(b)*s*2.2);d.line([(x,y),q],fill=brown,width=5);d.ellipse((q[0]-17,q[1]-17,q[0]+17,q[1]+17),outline=brown,width=5,fill=sage if i%8==2 else None)
        d.line(P,fill=brown,width=6,joint='curve')
    for i in range(5):
        for j in range(3): cx,cy=300+i*618,330+j*690;(flower(cx,cy,150+20*((i+j)%2),i*.3) if (i+j)%2==0 else flower(cx,cy,78,i));vine(cx+190,cy-60,.4+j,16,24);vine(cx-190,cy+70,3.4+i,14,22)
    for q,c in((36,brown),(58,rust),(96,brown)): d.rectangle((q,q,W*2-q,HH*2-q),outline=c,width=12 if c==brown else 26)
    im=im.resize((W,HH),Image.LANCZOS);a=np.asarray(im).astype(float);n=noise(HH,W,200,300,3,.8);w=noise(HH,W,5,7,4);yy,xx=np.mgrid[:HH,:W];pile=(np.sin(xx*1.6)*np.sin(yy*1.6))*.5;a=a*(1+.07*n+.05*w+.05*pile)[...,None];st=sm(1.2,2.2,noise(HH,W,3,4,4));a=a*(1-.25*st[...,None]);Image.fromarray(a.clip(0,255).astype('uint8')).save(O+'medallion_rug_d.jpg',quality=92);Image.fromarray(nrm(.4*n+.6*pile,1.2)).save(O+'medallion_rug_n.jpg',quality=92);print('rug')
def oriental():
    """The front room rug: moss green and brown field, gold vines, burgundy guard stripes."""
    W,HH=1536,1024;s=2;im=Image.new('RGB',(W*s,HH*s),(58,54,38));d=ImageDraw.Draw(im);gold,moss,brown,wine,ivory,teal=(150,112,52),(62,72,46),(84,58,40),(98,34,34),(176,158,118),(44,62,58);X,Y=W*s,HH*s
    def ring(m,w,c): d.rectangle((m,m,X-m,Y-m),outline=c,width=w)
    d.rectangle((0,0,X,Y),fill=gold);d.rectangle((26,26,X-26,Y-26),fill=moss);ring(26,10,wine);ring(66,34,gold);ring(104,8,wine);d.rectangle((300,300,X-300,Y-300),fill=brown);ring(262,30,gold);ring(296,14,wine)
    def bloom(x,y,r,a,cols):
        for k in range(8): q=a+k*np.pi/4;px,py=x+np.cos(q)*r*.6,y+np.sin(q)*r*.6;d.ellipse((px-r*.30,py-r*.30,px+r*.30,py+r*.30),fill=cols[k%2],outline=(40,30,22),width=4)
        d.ellipse((x-r*.38,y-r*.38,x+r*.38,y+r*.38),fill=cols[2],outline=(40,30,22),width=5);d.ellipse((x-r*.15,y-r*.15,x+r*.15,y+r*.15),fill=wine)
    def palm(x,y,r,a):
        for k in(-3,-2,-1,0,1,2,3): q=a+k*.36;d.polygon([(x,y),(x+np.cos(q-.13)*r*.7,y+np.sin(q-.13)*r*.7),(x+np.cos(q)*r,y+np.sin(q)*r),(x+np.cos(q+.13)*r*.7,y+np.sin(q+.13)*r*.7)],fill=ivory if k%2 else gold,outline=(40,30,22))
        for o in(-1,1): d.ellipse((x+np.cos(a+o*1.2)*r*.3-r*.12,y+np.sin(a+o*1.2)*r*.3-r*.12,x+np.cos(a+o*1.2)*r*.3+r*.12,y+np.sin(a+o*1.2)*r*.3+r*.12),fill=wine)
    for i in range(13):
        x=180+(X-360)*i/12
        for y,a in((183,np.pi/2),(Y-183,-np.pi/2)): (palm(x,y-38*np.sign(a),74,a) if i%2 else bloom(x,y,50,i,(gold,ivory,wine)))
    for j in range(1,8):
        y=180+(Y-360)*j/8
        for x,a in((183,0),(X-183,np.pi)): (palm(x-38*np.cos(a),y,74,a) if j%2 else bloom(x,y,50,j,(gold,ivory,wine)))
    for k in range(60): x=40+(X-80)*k/59;[d.rectangle((x-9,y-9,x+9,y+9),fill=wine if k%2 else ivory) for y in(83,Y-83)]
    r2=np.random.default_rng(12)
    F=Image.new('RGB',im.size,brown);e=ImageDraw.Draw(F);d0=d;d=e
    for q in range(-7,8):
        for sg in(1,-1): x0=X/2+q*430;e.line([(x0-sg*620,300),(x0+sg*620,Y-300)],fill=gold,width=9)
    for i in range(-6,7):
        for j in range(-3,4):
            x,y=X/2+i*215,Y/2+j*250
            if (i+j)%2: bloom(x,y,70,i*.4,(gold,ivory,teal))
            else:
                bloom(x,y,38,j,(ivory,gold,wine))
                for k in range(4): a=k*np.pi/2+.78;e.ellipse((x+np.cos(a)*82-13,y+np.sin(a)*82-13,x+np.cos(a)*82+13,y+np.sin(a)*82+13),fill=(172,140,58))
    d=d0;box=(310,310,X-310,Y-310);im.paste(F.crop(box),box[:2]);im=im.resize((W,HH),Image.LANCZOS);a=np.asarray(im).astype(float);n=noise(HH,W,200,300,3,.8);w=noise(HH,W,4,6,5);yy,xx=np.mgrid[:HH,:W];pile=np.sin(xx*1.5)*np.sin(yy*1.5)*.5;a*=(.82+.10*n+.09*w+.05*pile)[...,None];Image.fromarray(a.clip(0,255).astype('uint8')).save(O+'oriental_rug_d.jpg',quality=92);Image.fromarray(nrm(.4*n+.6*pile,1.3)).save(O+'oriental_rug_n.jpg',quality=92);print('oriental')
def serape():
    H,W=1024,640;C=dict(c=(206,190,154),b=(34,44,62),t=(42,108,104),r=(158,62,42),g=(78,92,62),o=(196,140,78),k=(48,34,28));seq=[('c',7),('k',1),('r',5),('k',1),('c',4),('t',5),('c',1),('b',3),('c',5),('o',3),('g',4),('c',2),('k',1),('r',4),('c',6),('b',4),('t',2)];tot=sum(q for _,q in seq);row=[]
    for n,q in seq: row+=[C[n]]*int(q*W/tot)
    row+=[C['c']]*(W-len(row));a=np.repeat(np.array(row[:W],float)[None],H,0);n=noise(H,W,300,200,3,.8);xx,yy=np.meshgrid(np.arange(W),np.arange(H));we=np.sin(yy*1.7)*.5+np.sin(xx*1.1)*.3;a*=(1+.09*n+.07*we)[...,None];Image.fromarray(a.clip(0,255).astype('uint8')).save(O+'serape_d.jpg',quality=92);print('serape')
def chainlink():
    S=512;s=2;im=Image.new('L',(S*s,S*s),0);d=ImageDraw.Draw(im);k=S*s//4
    for i in range(-5,10): d.line([(i*k,0),(i*k+S*s,S*s)],fill=255,width=13);d.line([(i*k,S*s),(i*k+S*s,0)],fill=255,width=13)
    m=np.asarray(im.resize((S,S),Image.LANCZOS)).astype(float);c=np.zeros((S,S,4));n=noise(S,S,30,30,4);c[...,:3]=(np.array([150,158,162])+n[...,None]*14);c[...,3]=m;Image.fromarray(c.clip(0,255).astype('uint8')).save(O+'chainlink.png');print('chainlink')
def barn_board():
    """Painted barn siding: wide upright boards, dark joints of uneven width, nails, a little paint gone along the edges. Two metres square."""
    S=2048;N=8;w=S//N;x=np.arange(S)[None];col=np.repeat((x//w).astype(int),S,0);f=np.repeat(((x%w)/w).astype(float),S,0);yy=np.arange(S)[:,None]/S
    fib=noise(S,S,5,190,4,.7);grain=noise(S,S,14,420,3,.6);big=noise(S,S,3,3,4);run=noise(S,S,2,60,4);tone=g.normal(size=N)[col];edge=np.minimum(f,1-f)*w
    d=np.stack([222+3.2*fib+2.2*grain+4.2*tone+3*big,222+3.2*fib+2.2*grain+4.0*tone+3*big,216+3*fib+2*grain+3.4*tone+2.5*big],-1);d-=(8*sm(.5,2.2,run))[...,None]*np.array([.8,1.,1.25])
    b=np.zeros((S,S));m=noise(S,S,9,40,5,.65)
    for i in range(N): b[:,i*w:(i+1)*w]=np.roll(m[:,i*w:(i+1)*w],int(g.integers(0,S)),0)+g.normal()*.25
    bare=sm(1.72,2.1,b+.95*np.exp(-edge/8.)-.25);wood=np.stack([126+13*fib+8*grain,121+12*fib+8*grain,112+11*fib+7*grain],-1);d=d*(1-bare[...,None]*.85)+wood*bare[...,None]*.85
    H=1-.35*bare+.05*fib+.03*grain;gap=np.zeros((S,S));wob=noise(S,1,7,1,3)[:,0] if 0 else None
    for i in range(N):
        gw=g.uniform(2.4,5.2);cx=i*w+1.6*np.sin(np.arange(S)/S*2*np.pi*int(g.integers(1,4))+g.uniform(0,6));dist=np.abs((x-cx[:,None]+S/2)%S-S/2);gap=np.maximum(gap,sm(gw+1.3,gw-.6,dist))
        for k in range(4):
            for o in(.16,.84):
                ny,nx=int((k+.5)/4*S+g.integers(-9,9)),int(i*w+o*w);yr=np.arange(ny-4,ny+5)%S;xr=np.arange(nx-4,nx+5)%S;q=np.hypot(*np.meshgrid(np.arange(-4,5),np.arange(-4,5),indexing='ij'))<3.4;d[np.ix_(yr,xr)]=np.where(q[...,None],(104,78,62),d[np.ix_(yr,xr)]);L=int(g.integers(30,150));ys=(ny+np.arange(L))%S
                for t in(-1,0,1): d[ys,(nx+t)%S]=d[ys,(nx+t)%S]*(1-.10*(1-np.arange(L)/L))[:,None]+np.array([128,84,58])*(.10*(1-np.arange(L)/L))[:,None]
    d=d*(1-gap[...,None])+np.array([30,28,25])*gap[...,None];d*=(1-.16*np.exp(-edge/5.))[...,None];H=H*(1-gap)-1.1*gap;save('barn_board',d,H,1.1,.86+.08*bare,1-.55*gap)
def spring_brick():
    """The lane gable of the spring house, drawn whole: running bond, one course in six of headers, a corner re-pointed in cream, cream patches and the crack below the window. 4.8 m square, v up from the ground."""
    S=2048;W=4.8;px=S/W;ch=.0726;bl=.218;q=.0052;d=np.zeros((S,S,3));spk=noise(S,S,230,230,4,.7);cloud=noise(S,S,14,14,4);damp=noise(S,S,5,9,4);H=.1*noise(S,S,240,240,3);rough=np.full((S,S),.96);d[:]=np.stack([150+10*spk,112+8*spk,93+7*spk],-1);J=np.zeros((S,S),bool)
    pal=np.array([[138,62,42],[126,55,39],[148,70,46],[116,52,40],[132,58,40],[104,50,42],[160,78,48]],float)
    def put(x0,x1,y0,y1,c):
        a,b,e,h=[int(round(v*px)) for v in(x0+q,x1-q,y0+q,y1-q)];a=max(a,0);b=min(b,S);e=max(e,0);h=min(h,S)
        if b-a<3 or h-e<3: return
        I=(slice(e,h),slice(a,b));ww,hh=b-a,h-e;u=np.minimum(np.arange(ww),np.arange(ww)[::-1])/3.;v=np.minimum(np.arange(hh),np.arange(hh)[::-1])/3.;m=sm(.05,.75,np.minimum(u[None],v[:,None])+.4*spk[I]);t=c[None,None]*(1+.10*spk[I]+.07*cloud[I])[...,None];d[I]=d[I]*(1-m[...,None])+t*m[...,None];H[I]=H[I]*(1-m)+m*(1+.1*spk[I]+g.normal()*.1);rough[I]=.96-.10*m
    for j in range(int(W/ch)+1):
        hd=j%6==3;L=bl/2 if hd else bl;o=(j%2)*bl/2 if not hd else bl/4
        for i in range(-1,int(W/L)+2):
            c=pal[g.choice(7,p=[.24,.2,.16,.14,.14,.06,.06])]*g.uniform(.88,1.1);put(i*L+o,(i+1)*L+o,j*ch,(j+1)*ch,c)
    X,Y=np.meshgrid(np.arange(S)/px,np.arange(S)/px);joint=H<.55
    cream=lambda m,a=.9:d.__setitem__(slice(None),d*(1-(m*a)[...,None])+np.stack([204+9*spk,182+9*spk,150+9*spk],-1)*(m*a)[...,None])
    def patch(cx,cy,rx,ry,k=.5): r=np.hypot((X-cx)/rx,(Y-cy)/ry)+.28*noise(S,S,60,60,4);return sm(1.05,.8,r)*k
    jm=np.asarray(Image.fromarray((joint*255).astype('uint8')).filter(ImageFilter.GaussianBlur(1.1))).astype(float)/255
    for cx,cy,rx,ry in((.52,2.17,.50,.16),(.38,2.02,.34,.09),(1.5,1.62,.10,.07)): cream(np.clip(jm*2.2,0,1)*(np.hypot((X-cx)/rx,(Y-cy)/ry)<1),.95)
    for cx,cy,rx,ry in((1.08,1.00,.07,.06),(1.40,1.03,.035,.02),(1.30,.72,.13,.045),(1.50,.66,.07,.08),(1.34,.58,.16,.03),(1.78,.21,.10,.06),(1.74,.13,.15,.035)): cream(patch(cx,cy,rx,ry,1.))
    def crack(P,w=2.):
        im=Image.new('L',(S,S),0);ImageDraw.Draw(im).line([(a*px,b*px) for a,b in P],fill=255,width=int(w*2),joint='curve');m=np.asarray(im.filter(ImageFilter.GaussianBlur(.9))).astype(float)/255;d[:]=d*(1-.82*m[...,None]);H[:]=H-1.1*m
    crack([(1.02,1.12),(1.24,.94),(1.22,.86),(1.22,.80),(1.43,.74)],1.6);crack([(1.68,.88),(1.90,.84),(2.00,.78),(2.01,.72),(2.20,.60),(2.20,.50),(1.98,.45),(2.0,.36),(1.97,.28)],1.8);crack([(1.36,.62),(1.56,.49),(1.66,.42),(1.94,.30)],3.)
    low=np.exp(-Y/.22);d*=(1-.20*low)[...,None];wet=sm(.4,1.8,damp)*np.exp(-Y/.9);d*=(1-.16*wet)[...,None];wt=noise(S,S,20,26,4);d=d*(1-.10*sm(.9,2.2,wt)[...,None])+np.array([176,150,130])*.10*sm(.9,2.2,wt)[...,None]
    save('spring_brick',d[::-1],H[::-1],2.0,rough[::-1],(.72+.28*sm(0,.8,H))[::-1])
if __name__=='__main__':
    import sys
    for f in(sys.argv[1:] or['clap','weave','bond','flag','rug','oriental','serape','chainlink','barn_board','spring_brick']): dict(weave=lambda:brick('brick_weave',True),bond=lambda:brick('brick_bond',False)).get(f,globals().get(f))()
