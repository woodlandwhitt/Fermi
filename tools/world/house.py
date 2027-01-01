"""The farmhouse, built to its measured size: a brick block with a double porch set into its right-hand end, a low brick kitchen behind, an attic, and a cellar with a way out under the porch."""
from kit import *
from barns_star import star
from land import height
OUT='/home/claude/fermi/game/assets/world/'
G,CG,U,CU,C=.5,3.2,3.42,5.95,-2.1;X0,X1,Z0,Z1=-6.1,6.8,-3.85,5.6;T,I=.34,.12
AF,RY,RZ,EY=6.07,8.75,.9,6.02;SL=(RY-EY)/((Z1-Z0)/2)          # attic floor, ridge, eaves, pitch
XP,TP=.60,.30;XA,XB=XP-TP/2,XP+TP/2                              # the thick wall between the two halves
PZ0,PZ1=2.91,3.25;YP=-1.6                                        # the wall behind the porch, and the ground under it
xi0,xi1,zi0,zi1=X0+T,X1-T,Z0+T,Z1-T
SX0,SX1,SZ0,SZ1=-2.14,-1.22,-2.35,1.15                           # stairs up, and the cellar stairs below them
AX0,AX1,AZ0,AZ1,AH=-.40,.43,1.35,4.45,3.85                       # attic stairs: top, foot, and how far the hole runs
KX0,KX1,KZ0,KZ1=3.2,8.35,-9.85,-3.87;KW=.24;KF,KC=.18,2.62;KR,KE=4.32,3.0;KM=(KX0+KX1)/2
VX0,VX1,VZ0,VZ1=6.8,8.5,-3.67,-.85;VC=2.5                        # the little entry on the right-hand end
WG=(G+.78,G+2.3);WU=(U+.72,U+2.05);F0=-2.3
EB='ext_brick';ST='white_stone'
W=lambda c,w,y:(c-w/2,c+w/2,*y);D=lambda c,y,w=.92,h=2.06:(c-w/2,c+w/2,y,y+h)
pt=lambda *p:np.array(p,float)
def ramp(k,x0,x1,za,ya,zb,yb): k.col.append([pt(x0,ya,za),pt(x1,ya,za),pt(x1,yb,zb),pt(x0,yb,zb)])
def rampx(k,z0,z1,xa,ya,xb,yb): k.col.append([pt(xa,ya,z0),pt(xa,ya,z1),pt(xb,yb,z1),pt(xb,yb,z0)])
def slab(k,m,y,x0,z0,x1,z1,up=True,hole=None,col=True,cut=.55):
    """A floor or ceiling with one rectangular hole in it."""
    R=[(x0,z0,x1,z1)]
    if hole:
        a,b,c,d=hole;a,b,c,d=max(a,x0),max(b,z0),min(c,x1),min(d,z1)
        if a<c and b<d: R=[r for r in((x0,z0,x1,b),(x0,d,x1,z1),(x0,b,a,d),(c,b,x1,d)) if r[2]-r[0]>.001 and r[3]-r[1]>.001]
    for a,b,c,d in R: k.quad(m,(a,y,b),(c,y,b),(c,y,d),(a,y,d),n=(0,1 if up else -1,0),col=col,cut=cut)
def rim(k,m,x0,z0,x1,z1,ya,yb,sides='nsew'):
    """The four edges of a hole, so you never see between a floor and the ceiling under it."""
    if 'w' in sides: k.quad(m,(x0,ya,z0),(x0,ya,z1),(x0,yb,z1),(x0,yb,z0),n=(1,0,0))
    if 'e' in sides: k.quad(m,(x1,ya,z0),(x1,ya,z1),(x1,yb,z1),(x1,yb,z0),n=(-1,0,0))
    if 'n' in sides: k.quad(m,(x0,ya,z0),(x1,ya,z0),(x1,yb,z0),(x0,yb,z0),n=(0,0,1))
    if 's' in sides: k.quad(m,(x0,ya,z1),(x1,ya,z1),(x1,yb,z1),(x0,yb,z1),n=(0,0,-1))
def flight(k,n,y0,y1,za,zb,x0,x1,m='stair',riser='trim',open_=False):
    """A straight stair from (za,y0) to (zb,y1), with a smooth slope under it to walk on."""
    h=(y1-y0)/n;r=(zb-za)/n;s=1 if r>0 else -1
    for i in range(n):
        y=y0+h*(i+1);z=za+r*i;k.box(m,x0,y-.035,z-.025*s,x1,y,z+r,col=False,along='x')
        if not open_: k.quad(riser,(x0,y-h,z),(x1,y-h,z),(x1,y-.034,z),(x0,y-.034,z),n=(0,0,-s),col=False)
    ramp(k,x0,x1,za-abs(h)*s*.9,y0-.0,zb,y1)
def jack(k,ax,at,c,w,y,out,h=.23):
    """A flat arch of bricks on end over an opening."""
    o=at+out*.006;P=(lambda a,y_:(a,y_,o)) if ax=='x' else (lambda a,y_:(o,y_,a));a0,a1=c-w/2-.02,c+w/2+.02;k.quad(EB,P(a0,y),P(a1,y),P(a1+.09,y+h),P(a0-.09,y+h),n=(0,0,out) if ax=='x' else (out,0,0),uv=[(y,a0),(y,a1),(y+h,a1),(y+h,a0)],col=False,cut=2)
def house():
    clear();k=Kit()
    def ext(ax,at,a0,a1,side,gop,uop,inG,inU,y0=F0,top=6.1,t=T,lop=()):
        for(ya,yb,op,inn,out) in((y0,G-.34,lop,None,ST),(G-.34,G,lop,None,EB),(G,CG+.11,gop,inG,EB),(CG+.11,top,uop,inU,EB)): k.wall(ax,at,t,a0,a1,ya,yb,[o for o in op if o],*((out,inn) if side>0 else (inn,out)),ends=False)
    # ---------------------------------------------------------------- outer walls
    zf,zb,xw,xe,zp=Z1-T/2,Z0+T/2,X0+T/2,X1-T/2,(PZ0+PZ1)/2
    DR=(-3.3,-2.3,G,G+2.50)   # front door and the lights over it
    ext('x',zf,X0,-2.2,1,[W(-4.6,.92,WG),DR],[W(-4.6,.92,WU),W(-2.8,.92,WU)],'wallpaper','wallpaper_b');ext('x',zf,-2.2,XB,1,[W(-.6,.92,WG)],[W(-.6,.92,WU)],'wallpaper','hall_wall')
    ext('z',xw,Z0,1.24,-1,[W(-1.4,.86,WG)],[W(-1.4,.86,WU)],'wallpaper_c','wallpaper_b');ext('z',xw,1.24,Z1,-1,[W(3.3,.86,WG)],[W(3.3,.86,WU)],'wallpaper','wallpaper_b')
    ext('x',zb,X0,-2.2,-1,[W(-4.4,.86,WG)],[W(-4.4,.86,WU)],'wallpaper_c','wallpaper_b');ext('x',zb,-2.2,XP,-1,[W(-.85,.76,WG)],[W(-.85,.76,WU)],'hall_wall','hall_wall')
    ext('x',zb,XP,3.7,-1,[],[W(2.2,.86,WU)],'beige','wallpaper_c');ext('x',zb,3.7,X1,-1,[D(5.0,G,1.0,2.12)],[W(4.55,.86,WU)],'beige','plaster')
    ext('z',xe,Z0,PZ1,1,[],[],'beige','plaster')
    for ya,yb in((F0,G),(G,CG+.11),(CG+.11,6.1)): k.wall('z',xe,T,PZ1,Z1,ya,yb,[],ST if yb==G else EB,EB)
    ext('x',zp,XB,3.7,1,[D(2.05,G,.96,2.44)],[W(2.15,.80,WU)],'beige','tilewall',C,lop=());ext('x',zp,3.7,xi1,1,[W(4.45,.92,WG)],[D(4.95,U,.92,2.06)],'beige','plaster',C,lop=[(4.3,5.3,C,-.1)])
    # the thick wall down the middle: rooms on both sides as far as the porch, then porch on the right
    gate,back_,side_=D(2.1,G,.92),D(-2.3,G,.92),D(4.35,G,.88)
    k.wall('z',XP,TP,zi0,PZ1,G,CG+.11,[gate,back_],'beige','wallpaper',ends=False);k.wall('z',XP,TP,PZ1,Z1,G,CG+.11,[side_],EB,'wallpaper',ends=False)
    k.wall('z',XP-.001,TP,zi0,1.18,G,CG+.11,[back_],None,'hall_wall',ends=False,col=False)
    k.wall('z',XP,TP,zi0,-.14,CG+.11,6.1,[D(-2.6,U)],'wallpaper_c','hall_wall',ends=False);k.wall('z',XP,TP,-.14,PZ1,CG+.11,6.1,[D(.35,U,.8)],'tilewall','hall_wall',ends=False);k.wall('z',XP,TP,PZ1,Z1,CG+.11,6.1,[],EB,'hall_wall',ends=False)
    k.wall('z',XP,TP,PZ1,Z1,F0,G,[],EB,None,ends=False)
    # gables
    for x,n in((X0,-1),(X1,1)):
        w=[(-1.35,-.85),(2.65,3.15)];y0,y1=6.50,7.24
        for face,m,xx in((n,EB,x),(-n,'barn_wood',x-n*T)):
            zs=sorted({Z0,Z1,RZ,*[q for a in w for q in a]});top=lambda z:max(6.052,min(RY-.06-abs(z-RZ)*SL,RY))
            for a,b in zip(zs[:-1],zs[1:]):
                inw=any(q[0]<=(a+b)/2<=q[1] for q in w);ta,tb=top(a),top(b)
                if not inw: k.quad(m,(xx,6.05,a),(xx,6.05,b),(xx,tb,b),(xx,ta,a),n=(face,0,0))
                else: k.quad(m,(xx,6.05,a),(xx,6.05,b),(xx,y0,b),(xx,y0,a),n=(face,0,0));k.quad(m,(xx,y1,a),(xx,y1,b),(xx,tb,b),(xx,ta,a),n=(face,0,0))
        for a,b in w:
            c=(a+b)/2;k.window('z',x-n*T/2,T,c,b-a,y0,y1,out=n,bars=(2,3,1));jack(k,'z',x,c,b-a,y1,n,.18)
            for p,q,nn in(((a,y0),(a,y1),(0,0,1)),((b,y0),(b,y1),(0,0,-1)),((a,y1),(b,y1),(0,-1,0)),((a,y0),(b,y0),(0,1,0))): k.quad('trim',(x,p[1],p[0]),(x,q[1],q[0]),(x-n*T,q[1],q[0]),(x-n*T,p[1],p[0]),n=nn)
    # windows and their brick heads
    for c in(-4.6,-.6): k.window('x',zf,T,c,.92,*WG);jack(k,'x',Z1,c,.92,WG[1],1)
    for c in(-4.6,-2.8,-.6): k.window('x',zf,T,c,.92,*WU)
    for a in(WG,WU):
        for c in(-1.4,3.3): k.window('z',xw,T,c,.86,*a,out=-1);jack(k,'z',X0,c,.86,a[1],-1)
        for c,w in((-4.4,.86),(-.85,.76)): k.window('x',zb,T,c,w,*a,out=-1);jack(k,'x',Z0,c,w,a[1],-1)
    for c in(2.2,4.55): k.window('x',zb,T,c,.86,*WU,out=-1);jack(k,'x',Z0,c,.86,WU[1],-1)
    k.window('x',zp,T,4.45,.92,*WG);k.window('x',zp,T,2.15,.80,*WU);jack(k,'x',PZ1,4.45,.92,WG[1],1);jack(k,'x',PZ1,2.05,.96,G+2.44,1);jack(k,'x',Z1,-2.8,1.0,G+2.50,1)
    # front door: six panels under a three-light transom, tall shutters, a lantern on a scroll
    k.casing('x',zf,T,-2.8,1.0,G,2.50)
    for a,b,c_,d in((-3.3,-2.3,G+2.115,G+2.18),(-3.3,-2.3,G+2.45,G+2.50),(-3.3,-3.26,G+2.18,G+2.45),(-2.34,-2.3,G+2.18,G+2.45),(-2.98,-2.95,G+2.18,G+2.45),(-2.65,-2.62,G+2.18,G+2.45)): k.box('trim',a,c_,Z1-.16,b,d,Z1-.09,col=False)
    k.quad('glass',(-3.3,G+2.18,Z1-.125),(-2.3,G+2.18,Z1-.125),(-2.3,G+2.45,Z1-.125),(-3.3,G+2.45,Z1-.125),n=(0,0,1),cut=9)
    def shutter(c,y0,y1,z,m='door_red',w=.40):
        k.box(m,c-w/2,y0,z+.022,c+w/2,y1,z+.05,col=False);h=y1-y0
        for a,b in((.05,.34),(.38,.64),(.68,.95)): k.box(m,c-w*.33,y0+h*a,z+.05,c+w*.33,y0+h*b,z+.060,col=False)
    for c,w,y,h,z,m in((-2.8,1.0,G,2.50,Z1,'door_red'),(4.45,.92,G+.72,1.62,PZ1,'iron'),(4.95,.92,U,2.06,PZ1,'iron')):
        for s in(1,-1): shutter(c+s*(w/2+.27),y+.02,y+h,z,m)
    k.beam('iron',(-2.8,G+3.0,Z1+.02),(-2.8,G+3.02,Z1+.26),.022,.022);k.beam('iron',(-2.8,G+3.02,Z1+.26),(-2.8,G+2.92,Z1+.27),.016,.016);k.box('iron',-2.88,G+2.60,Z1+.19,-2.72,G+2.92,Z1+.35,col=False);k.box('glass',-2.855,G+2.64,Z1+.215,-2.745,G+2.86,Z1+.325,col=False)
    for c,w,y,at,t in((2.05,.96,G,zp,T),(4.95,.92,U,zp,T)): k.casing('x',at,t,c,w,y,2.44 if y==G else 2.06)
    # the porch door is the one on the left, with a light over it. The shuttered opening beside it is a window
    for a,b,c_,d in((1.57,2.53,G+2.105,G+2.165),(1.57,2.53,G+2.39,G+2.44),(1.57,1.61,G+2.165,G+2.39),(2.49,2.53,G+2.165,G+2.39),(1.872,1.898,G+2.165,G+2.39),(2.202,2.228,G+2.165,G+2.39)): k.box('trim',a,c_,PZ1-.16,b,d,PZ1-.09,col=False)
    k.quad('glass',(1.57,G+2.165,PZ1-.125),(2.53,G+2.165,PZ1-.125),(2.53,G+2.39,PZ1-.125),(1.57,G+2.39,PZ1-.125),n=(0,0,1),cut=9)
    k.casing('x',zb,T,5.0,1.0,G,2.12)
    # ---------------------------------------------------------------- inside walls
    hallF,stairF,stuF=D(-.38,G,.96,2.12),(SX0,SX1,G,G+2.16),D(-4.15,G,.86)
    k.wall('x',1.24,I,xi0,XA,G,CG,[stuF,stairF,hallF],'wallpaper','hall_wall',ends=False);k.wall('x',1.239,I,xi0,-2.2,G,CG,[stuF],None,'wallpaper_c',ends=False,col=False)
    k.wall('z',-2.2,I,zi0,1.18,C+2.3,CU,[D(-2.98,G,.80),D(-2.98,U,.80)],'hall_wall',None,ends=False)   # one face from the cellar to the attic, so the stairwell has no slot in it
    k.wall('z',-2.201,I,zi0,1.18,G,CG,[D(-2.98,G,.80)],None,'wallpaper_c',ends=False,col=False);k.wall('z',-2.201,I,zi0,1.24,U,CU,[D(-2.98,U,.80)],None,'wallpaper_b',ends=False,col=False)
    k.wall('z',-2.2,I,1.18,zi1,U,CU,[D(2.6,U,.86)],'hall_wall','wallpaper_b',ends=False);k.wall('x',1.24,I,xi0,-2.2,U,CU,[],'wallpaper_b','wallpaper_b',ends=False)
    k.wall('z',3.7,I,zi0,PZ0,U,CU,[D(-2.6,U,.86)],'plaster','wallpaper_c',ends=False);k.wall('z',3.699,I,-.14,PZ0,U,CU,[],None,'tilewall',ends=False,col=False);k.wall('x',-.14,I,XB,3.64,U,CU,[],'tilewall','wallpaper_c',ends=False)
    for ax,at,c,w,y,t,h in(('z',XP,2.1,.92,G,TP,2.06),('z',XP,-2.3,.92,G,TP,2.06),('z',XP,4.35,.88,G,TP,2.06),('z',XP,-2.6,.92,U,TP,2.06),('z',XP,.35,.8,U,TP,2.06),('x',1.24,-.38,.96,G,I,2.12),('x',1.24,-4.15,.86,G,I,2.06),('x',1.24,(SX0+SX1)/2,SX1-SX0,G,I,2.16),('z',-2.2,-2.98,.80,G,I,2.06),('z',-2.2,-2.98,.80,U,I,2.06),('z',-2.2,2.6,.86,U,I,2.06),('z',3.7,-2.6,.86,U,I,2.06)): k.casing(ax,at,t,c,w,y,h)
    # ---------------------------------------------------------------- floors and ceilings
    SH=(SX0,SZ0,SX1,SZ1);AHO=(AX0,AZ0,AX1,AH);gc='cellar_ceil'
    slab(k,'wood_floor',G,xi0,zi0,XA,zi1,hole=SH);slab(k,'carpet',G,XB,zi0,xi1,PZ0);slab(k,gc,G-.2,xi0,zi0,XA,zi1,False,SH);slab(k,gc,G-.2,XB,zi0,xi1,PZ0,False)
    slab(k,'ceiling',CG,xi0,zi0,XA,zi1,False,SH);slab(k,'ceiling',CG,XB,zi0,xi1,PZ0,False)
    slab(k,'wood_floor_b',U,xi0,zi0,XA,zi1,hole=SH);slab(k,'wood_floor_b',U,XB,zi0,3.7,-.14);slab(k,'lino',U,XB,-.14,3.7,PZ0);slab(k,'wood_floor_b',U,3.7,zi0,xi1,PZ0)
    slab(k,'ceiling',CU,xi0,zi0,XA,zi1,False,AHO);slab(k,'ceiling',CU,XB,zi0,xi1,PZ0,False);slab(k,'barn_floor',AF,xi0,zi0+.05,xi1,zi1-.05,hole=AHO)
    rim(k,'hall_wall',SX0,SZ0,SX1,SZ1,CG,U,'nse');rim(k,'old_wood',SX0,SZ0,SX1,SZ1,G-.2,G,'nsew');rim(k,'barn_wood',AX0,AZ0,AX1,AH,CU,AF)
    for x0,z0,x1,z1,y in((-3.3,zi1,-2.3,Z1,G),(1.57,PZ0,2.53,PZ1,G),(4.49,PZ0,5.41,PZ1,U),(4.5,Z0,5.5,zi0,G)): slab(k,'threshold',y,x0,z0,x1,z1)
    for c,w,y in((2.1,.92,G),(-2.3,.92,G),(4.35,.88,G),(-2.6,.92,U),(.35,.8,U)): slab(k,'threshold',y+.001,XA,c-w/2,XB,c+w/2)
    # ---------------------------------------------------------------- the stairs up
    flight(k,15,G,U,SZ1,SZ0,SX0,SX1);s0,s1=SX0,SX1
    k.quad('old_wood',(s0,G-.10,SZ1),(s1,G-.10,SZ1),(s1,CG-.06,SZ0+.01),(s0,CG-.06,SZ0+.01),n=(0,-1,.6))   # the boards under them, which are the cellar stairs' ceiling
    n=9
    for i in range(n):   # the panelled wall below the stairs, both faces
        a,b=SZ1+(SZ0-SZ1)*i/n,SZ1+(SZ0-SZ1)*(i+1)/n;ya,yb=G+(CG+.1-G)*i/n,G+(CG+.1-G)*(i+1)/n;k.quad('panel',(s1+.03,G,a),(s1+.03,G,b),(s1+.03,min(yb,CG),b),(s1+.03,min(ya,CG),a),n=(1,0,0));k.quad('old_wood',(s1-.005,G,a),(s1-.005,G,b),(s1-.005,min(yb,CG),b),(s1-.005,min(ya,CG),a),n=(-1,0,0),col=False)
    for i in range(1,8): z=SZ1+(SZ0-SZ1)*i/8;y=G+(CG-G)*i/8;k.box('trim',s1+.03,G+.13,z-.03,s1+.044,y-.05,z+.03,col=False)
    k.beam('trim',(s1+.02,G+.02,SZ1+.02),(s1+.02,U-.02,SZ0-.0),.045,.26)   # the string
    k.wall('x',SZ0-.06,.08,-2.14,s1+.05,G,CG,[D((s0+s1)/2,G,.76,1.98)],'old_wood','panel');k.casing('x',SZ0-.06,.08,(s0+s1)/2,.76,G,1.98);slab(k,'threshold',G+.001,s0+.08,SZ0-.10,s1-.08,SZ0)
    for i in range(15):   # banister
        z=SZ1-(i+.5)*(SZ1-SZ0)/15;y=G+(i+1)*(U-G)/15;k.box('trim',s1-.036,y,z-.014,s1-.008,y+.86,z+.014,col=False)
    k.beam('stair',(s1-.022,G+.98,SZ1+.02),(s1-.022,U+.9,SZ0-.02),.06,.07)
    k.beam('stair',(s1-.02,U+.95,SZ0+.02),(s1-.02,U+.95,SZ1+.05),.06,.06);k.beam('stair',(s1,U+.95,SZ1+.03),(s0,U+.95,SZ1+.03),.06,.06);k.box('stair',s1-.065,U,SZ1-.02,s1+.025,U+1.05,SZ1+.07);k.box('stair',s1-.065,U,SZ0-.06,s1+.025,U+1.05,SZ0+.03)
    for i in range(21): z=SZ0+.14+i*.162;k.box('trim',s1-.034,U,z-.012,s1-.010,U+.93,z+.012,col=False)
    for i in range(5): x=s0+.1+i*.17;k.box('trim',x-.012,U,SZ1+.018,x+.012,U+.93,SZ1+.042,col=False)
    k.col.append([pt(s1,U,SZ0),pt(s1,U,SZ1),pt(s1,U+1,SZ1),pt(s1,U+1,SZ0)]);k.col.append([pt(s0,U,SZ1+.02),pt(s1,U,SZ1+.02),pt(s1,U+1,SZ1+.02),pt(s0,U+1,SZ1+.02)]);k.col.append([pt(s1,G,SZ1),pt(s1,U,SZ0),pt(s1,U+1,SZ0),pt(s1,G+1,SZ1)])
    # ---------------------------------------------------------------- the attic stairs, with a closet under the high end
    flight(k,14,U,AF,AZ1,AZ0,AX0+.05,AX1,'old_wood','old_wood');a0=AX0
    def under(z): return U+(AF-U)*(AZ1-z)/(AZ1-AZ0)-.22
    k.quad('old_wood',(a0+.05,under(AZ1)+.02,AZ1),(AX1,under(AZ1)+.02,AZ1),(AX1,min(under(AZ0),CU),AZ0),(a0+.05,min(under(AZ0),CU),AZ0),n=(0,-1,.6),col=False)
    n=10
    for i in range(n):
        a,b=AZ1+(AZ0-AZ1)*i/n,AZ1+(AZ0-AZ1)*(i+1)/n;ya,yb=[min(CU,max(U,under(q)+.20)) for q in(a,b)];k.quad('panel',(a0,U,a),(a0,U,b),(a0,yb,b),(a0,ya,a),n=(-1,0,0));k.quad('old_wood',(a0+.05,U,a),(a0+.05,U,b),(a0+.05,yb,b),(a0+.05,ya,a),n=(1,0,0),col=False)
    k.wall('x',AZ0,.08,a0,AX1+.02,U,CU,[(a0+.08,a0+.76,U,U+1.98)],'old_wood','panel',ends=False);k.casing('x',AZ0,.08,a0+.42,.68,U,1.98,plain=True)
    k.beam('stair',(a0+.03,U+.92,AZ1),(a0+.03,CU-.02,AZ1-(CU-.94-U)/(AF-U)*(AZ1-AZ0)),.05,.06);k.box('stair',a0-.02,U,AZ1-.03,a0+.08,U+1.02,AZ1+.07)
    for i in range(9):
        z=AZ1-(i+.5)*(AZ1-AZ0)/14;y=U+(i+1)*(AF-U)/14;k.box('trim',a0+.016,y,z-.014,a0+.044,min(y+.84,CU),z+.014,col=False)
    k.col.append([pt(a0+.03,U,AZ1),pt(a0+.03,AF,AZ0),pt(a0+.03,AF+1,AZ0),pt(a0+.03,U+1,AZ1)])
    # a rail round the top of it
    for p,q in(((AX0,AZ0+.02),(AX0,AH)),((AX0,AH),(AX1+.02,AH))): k.beam('old_wood',(p[0],AF+.92,p[1]),(q[0],AF+.92,q[1]),.05,.07);k.beam('old_wood',(p[0],AF+.48,p[1]),(q[0],AF+.48,q[1]),.025,.07);k.col.append([pt(p[0],AF,p[1]),pt(q[0],AF,q[1]),pt(q[0],AF+1,q[1]),pt(p[0],AF+1,p[1])])
    for x,z in((AX0,AZ0+.04),(AX0,2.6),(AX0,AH),(AX1,AH)): k.box('old_wood',x-.035,AF,z-.035,x+.035,AF+.98,z+.035,col=False)
    # ---------------------------------------------------------------- the attic: rafters, collar ties, chimney stacks
    for i in range(23):
        x=xi0+.12+i*.555
        for s in(1,-1): k.beam('beam',(x,RY-.10,RZ+s*.03),(x,RY-.10-SL*4.62,RZ+s*4.62),.055,.13)
        if i%2==0: k.beam('beam',(x+.05,8.06,RZ-1.20),(x+.05,8.06,RZ+1.20),.035,.12)
    k.beam('beam',(xi0,RY-.16,RZ),(xi1,RY-.16,RZ),.035,.16)
    for s in(1,-1): k.box('barn_wood',xi0,AF,RZ+s*3.72-.012,xi1,RY-.15-SL*3.72,RZ+s*3.72+.012,cut=1.2)   # low knee walls
    for x0,x1 in((X0+.18,X0+1.0),(X1-1.0,X1-.18)):
        k.box('brick_wall',x0,AF,.2,x1,RY-.02,1.6,cut=.6);k.box('chimney',x0,RY-.6,.2,x1,9.72,1.6,col=False);k.box('chimney',x0-.07,9.40,.13,x1+.07,9.54,1.67,col=False);k.box('chimney',x0-.05,9.72,.15,x1+.05,9.84,1.65,col=False);k.box('soot',x0+.16,9.84,.36,x1-.16,9.845,1.44,col=False)
    # ---------------------------------------------------------------- hearths
    wx=xi0+.52;k.box('chimney',xi0,G,1.30,wx,CG,2.42);k.box('chimney',xi0,G,.38,wx,CG,1.18);k.box('chimney',xi0,U,.38,wx-.06,CU,1.18);k.box('chimney',xi0,U,1.30,wx-.06,CU,1.75)
    k.box('soot',wx-.01,G+.03,1.53,wx+.006,G+.80,2.19,col=False);k.box('stone_wall',wx,G,1.28,wx+.40,G+.035,2.44,col=False);k.box('stair',xi0,G+1.18,1.22+.08,wx+.17,G+1.24,2.50,col=False)
    for a,b in((1.36,1.50),(2.22,2.36)): k.box('trim',wx,G+.035,a,wx+.055,G+1.05,b,col=False)
    k.box('trim',wx,G+.86,1.36,wx+.055,G+1.05,2.36,col=False);k.box('trim',wx,G+1.05,1.33,wx+.10,G+1.18,2.39,col=False)
    fx=xi1-.56;b_='brick_wall'   # the den: dark brick to the ceiling, a real firebox you can see into
    for q in((fx,G,.02,xi1,CG,.46),(fx,G,1.34,xi1,CG,1.78),(fx,G+.80,.46,xi1,CG,1.34),(xi1-.10,G,.46,xi1,G+.80,1.34)): k.box(b_,*q)
    k.quad('soot',(xi1-.105,G,.46),(xi1-.105,G,1.34),(xi1-.105,G+.8,1.34),(xi1-.105,G+.8,.46),n=(-1,0,0),col=False);k.quad('soot',(fx+.02,G+.004,.46),(xi1-.1,G+.004,.46),(xi1-.1,G+.004,1.34),(fx+.02,G+.004,1.34),n=(0,1,0),col=False);k.quad('soot',(fx,G+.799,.46),(xi1-.1,G+.799,.46),(xi1-.1,G+.799,1.34),(fx,G+.799,1.34),n=(0,-1,0),col=False)
    for z,nn in((.461,1),(1.339,-1)): k.quad('soot',(fx+.01,G,z),(xi1-.1,G,z),(xi1-.1,G+.8,z),(fx+.01,G+.8,z),n=(0,0,nn),col=False)
    k.box('brick_floor',fx-.50,G,-.02,fx,G+.06,1.82,cut=.8);k.box('stair',fx-.20,G+1.22,-.06,fx,G+1.30,1.86,col=False);[k.box('stair',fx-.13,G+1.06,z-.06,fx,G+1.22,z+.06,col=False) for z in(.14,1.66)]
    k.box('chimney',fx+.10,U,.30,xi1,CU,1.50)
    # ---------------------------------------------------------------- skirting, a chair rail in the den
    def room(y,x0,x1,z0,z1,w=(),e=(),n=(),s=(),h=.14,rail=None):
        for ax,at,a0,a1,sd,g in(('z',x0,z0,z1,1,w),('z',x1,z0,z1,-1,e),('x',z0,x0,x1,1,n),('x',z1,x0,x1,-1,s)):
            k.base(ax,at,a0,a1,y,sd,g,h)
            if rail: A=[a0]+[v for q in sorted(list(g)+[r for r in rail if r[0]==(ax,round(at,2)) for r in [r[1]]]) for v in q]+[a1];[k.tb(ax,'trim',A[i],A[i+1],y+.84,y+.90,*sorted((at,at+sd*.032))) for i in range(0,len(A)-1,2) if A[i+1]-A[i]>.03]
    o=.125;g=lambda c,w:(c-w/2-o,c+w/2+o)
    room(G,xi0,XA,1.30,zi1,w=[(1.30,2.42)],e=[g(2.1,.92),g(4.35,.88)],n=[(xi0,wx),g(-4.15,.86),g((SX0+SX1)/2,.92),g(-.38,.96)],s=[g(-2.8,1.0)]);room(G,xi0,-2.26,zi0,1.18,w=[(.38,1.18)],e=[g(-2.98,.80)],s=[(xi0,wx),g(-4.15,.86)])
    k.base('x',zi0,-2.14,XA,G,1,(),.14);k.base('z',XA,zi0,1.18,G,-1,[g(-2.3,.92)],.14);k.base('x',1.18,-1.19,XA,G,-1,[g(-.38,.96)],.14);k.base('z',SX1+.045,SZ0,.9,G,1,(),.13)
    room(G,XB,xi1,zi0,PZ0,w=[g(2.1,.92),g(-2.3,.92)],e=[(.02,1.78)],n=[g(5.0,1.0)],s=[g(4.5,.96)],rail=[(('x',round(PZ0,2)),(1.50,2.60))])
    room(U,xi0,-2.26,1.30,zi1,w=[(1.30,1.75)],e=[g(2.6,.86)],n=[(xi0,wx-.06)]);room(U,xi0,-2.26,zi0,1.18,w=[(.38,1.18)],e=[g(-2.98,.80)],s=[(xi0,wx-.06)]);room(U,XB,3.64,zi0,-.20,w=[g(-2.6,.92)],e=[g(-2.6,.86)]);room(U,XB,3.64,-.08,PZ0,w=[g(.35,.8)]);room(U,3.76,xi1,zi0,PZ0,w=[g(-2.6,.86)],e=[(.30,1.50)],s=[g(4.95,.92)])
    k.base('x',zi0,-2.14,XA,U,1,(),.14);k.base('z',XA,zi0,1.31,U,-1,[g(-2.6,.92),g(.35,.8)],.14);k.base('z',-2.14,SZ1+.05,zi1,U,1,[g(2.6,.86)],.14);k.base('x',zi1,-2.14,XA,U,-1,(),.14)
    # ---------------------------------------------------------------- the cellar
    st='stone_wall';h1=G-.2
    k.wall('x',Z1-.18,.36,X0,XB,C,h1,[],None,st,ends=False);k.wall('x',Z0+.18,.36,X0,X1,C,h1,[],st,None,ends=False);k.wall('z',X0+.18,.36,Z0,Z1,C,h1,[],st,None,ends=False);k.wall('z',X1-.18,.36,Z0,PZ1,C,h1,[],None,st,ends=False)
    k.wall('z',XP,TP,zi0,zi1,C,h1,[(-3.06,-2.14,C,C+2.0)],st,st,reveal='beam',ends=False);k.wall('x',zp,T,XB,xi1,C,h1,[(4.3,5.3,C,-.1)],EB,st,reveal=st,ends=False)
    slab(k,'dirt_floor',C,X0,Z0,XP,Z1);slab(k,'concrete',C,XP,Z0,X1,PZ1);slab(k,'dirt_floor',C+.004,XP-.2,-3.06,XP+.2,-2.14,col=False)
    flight(k,14,C,G,SZ1-.03,SZ0+.0,SX0,SX1,'old_wood','old_wood',True)
    for z0,z1 in((SZ0-.02,SZ1),): k.wall('z',-2.26,.24,z0-.0,z1,C,C+2.32,[],st,st);k.wall('z',SX1+.03,.05,z0,z1,C,h1,[],'old_wood','old_wood')   # closed in on both sides all the way down
    k.wall('x',SZ0-.03,.05,-2.14,SX1+.05,C,h1,[],'old_wood','old_wood',ends=False)
    k.beam('old_wood',(SX1-.02,C+.92,SZ1-.1),(SX1-.02,G+.86,SZ0+.12),.045,.06)
    for i in range(22):
        z=zi0+.16+i*.41
        if z>zi1-.1: break
        for x0,x1 in(((X0+.36,XA),) if not SZ0-.1<z<SZ1+.1 else((X0+.36,-2.38),(SX1+.06,XA))): k.box('beam',x0,h1-.19,z-.035,x1,h1,z+.035,col=False,skip='t')
        if z<PZ0-.1: k.box('beam',XB,h1-.19,z-.035,X1-.36,h1,z+.035,col=False,skip='t')
    for a,b,px in((X0+.36,-2.38,-4.1),(XB,X1-.36,3.6)): k.box('beam',a,h1-.37,RZ-.1,b,h1-.18,RZ+.1,col=False);k.box('beam',px-.09,C,RZ-.09,px+.09,h1-.2,RZ+.09)
    # under the porch, the way out, and the steps up to the path
    slab(k,'dirt_floor',YP,XB,PZ1,4.3,zi1,cut=.8);slab(k,'dirt_floor',YP,5.3,PZ1,xi1,zi1,cut=.8);slab(k,'dirt_floor',YP,4.3,4.06,5.3,zi1,cut=.8);slab(k,'concrete',YP+.001,4.1,zi1,6.3,Z1+.16,cut=.8)
    for i in range(3): k.box('concrete',4.3,C-.2,PZ1+.27*i,5.3,C+(i+1)*(YP-C)/3,PZ1+.27*(i+1),col=False)
    ramp(k,4.3,5.3,PZ1-.12,C,PZ1+.60,YP)
    for x,nn in((4.3,1),(5.3,-1)): k.quad(st,(x,C,PZ1),(x,C,4.07),(x,YP,4.07),(x,YP,PZ1),n=(nn,0,0))
    k.wall('x',Z1-T/2,T,XB,4.1,F0,G-.30,[],ST,st,ends=True);k.wall('x',Z1-T/2,T,6.3,X1,F0,G-.30,[],ST,st,ends=True);k.box('beam',4.0,G-.42,Z1-T+.02,6.4,G-.28,Z1-.04,col=False)
    gp=-.87;r=(gp-YP)/4
    for i in range(4): k.box('concrete',4.1,YP-.5,Z1+.16+i*.27,6.3,YP+r*(i+1),Z1+.16+(i+1)*.27+(.02 if i==3 else 0),col=False,cut=.7)
    ramp(k,4.1,6.3,Z1+.05,YP,Z1+.16+.27*3+.1,gp)
    for a,b in((3.86,4.1),(6.3,6.54)): k.box('concrete',a,F0,Z1-.02,b,gp+.10,Z1+1.30,cut=.7)
    # ---------------------------------------------------------------- the roof
    ov=.34;ey=EY-SL*ov;LX=X1-X0+.64;A0,A1=X0-.32,X1+.32
    for s in(1,-1):
        zE=RZ+s*((Z1-Z0)/2+ov);L=math.hypot((Z1-Z0)/2+ov,RY-ey);a,b,c,d=(A0,ey,zE),(A1,ey,zE),(A1,RY,RZ),(A0,RY,RZ);q=pt(0,.07,0);k.quad('roof',*[tuple(pt(*p)+q) for p in(a,b,c,d)],n=(0,1,s*.5),uv=[(0,0),(LX,0),(LX,L),(0,L)]);k.quad('barn_wood',a,b,c,d,n=(0,-1,-s*.5),uv=[(0,0),(LX,0),(LX,L),(0,L)],col=True)
        nr=int(LX/.55)
        for i in range(nr+1): x=A0+i*LX/nr;k.beam('roof',(x,ey+.082,zE),(x,RY+.082,RZ),.028,.03)
        k.box('trim',A0,ey-.12,zE-.02,A1,ey+.07,zE+.02,col=False);k.box('gutter',A0,ey-.04,zE+s*.02,A1,ey+.06,zE+s*.14,col=False);zw=RZ+s*(Z1-Z0)/2
        k.box('soffit',A0,ey-.10,min(zw,zE),A1,ey-.08,max(zw,zE),col=False)   # boxed eave, a corbel, and a row of brick teeth
        k.box(EB,X0,ey-.30,zw,X1,ey-.20,zw+s*.075,col=False);k.box(EB,X0,ey-.20,zw,X1,ey-.10,zw+s*.13,col=False)
        for i in range(91): x=X0+.05+i*.1422;k.box(EB,x,ey-.385,zw,x+.07,ey-.30,zw+s*.07,skip='tn' if s>0 else 'ts',col=False,cut=3)
        # rake boards
        for x,n in((A0,-1),(A1,1)): k.beam('trim',(x,ey-.03,zE),(x,RY-.03,RZ),.03,.20);k.beam('roof',(x+n*.015,ey+.10,zE),(x+n*.015,RY+.10,RZ),.035,.06)
    k.beam('roof',(A0,RY+.10,RZ),(A1,RY+.10,RZ),.30,.05);star(k,'star_red',(X0,5.78,RZ),.19,.012,'x',-1,.05)
    for x,y0 in((X0+.09,-.45),(XP+.02,-.8),(X1-.10,-.95)): k.box('gutter',x-.04,y0,Z1+.02,x+.04,ey-.05,Z1+.10,col=False)
    # ---------------------------------------------------------------- awnings over the upstairs windows
    for c in(-4.6,-2.8,-.6):
        y1,y2=WU[1]+.24,WU[1]-.62;w1,w2=.56,.66
        for n_,d_ in((1,0),(-1,-.012)): k.quad('awning',(c-w1,y1+d_,Z1+.02),(c+w1,y1+d_,Z1+.02),(c+w2,y2+d_,Z1+.74),(c-w2,y2+d_,Z1+.74),n=(0,n_,.8*n_),col=False);k.quad('awning',(c-w2,y2,Z1+.74),(c+w2,y2,Z1+.74),(c+w2,y2-.17,Z1+.74),(c-w2,y2-.17,Z1+.74),n=(0,0,n_),col=False)
        for s in(1,-1):
            for n_ in(1,-1): k.quad('awning',(c+s*w1,y1,Z1+.02),(c+s*w2,y2,Z1+.74),(c+s*w2,y2-.17,Z1+.74),(c+s*w1,y2-.05,Z1+.02),n=(n_*s,0,0),col=False)
    # ---------------------------------------------------------------- the double porch
    PX=(XB+.09,2.10,4.28,xi1-.08)
    for y,yc in((G,CG+.1),(U,5.86)):
        k.box('porch_floor',XB,y-.16,PZ1,xi1,y,Z1,along='z');slab(k,'soffit',yc,XB,PZ1,xi1,Z1,False,col=False);k.box('trim',XB,yc-.2,Z1-.17,xi1,yc,Z1-.03,col=False)
        for x in PX:
            k.box('trim',x-.062,y,Z1-.162,x+.062,yc,Z1-.038)
            for q in((y,y+.14,.085),(yc-.34,yc-.2,.085)): k.box('trim',x-q[2],q[0],Z1-.10-q[2],x+q[2],q[1],Z1-.10+q[2],col=False)
        for i in range(0 if y==U else 1,3):   # close-set pickets
            a,b=PX[i]+.065,PX[i+1]-.065;k.box('trim',a,y+.86,Z1-.15,b,y+.92,Z1-.05,col=False);k.box('trim',a,y+.09,Z1-.12,b,y+.15,Z1-.08,col=False);k.col.append([pt(a-.1,y,Z1-.1),pt(b+.1,y,Z1-.1),pt(b+.1,y+1,Z1-.1),pt(a-.1,y+1,Z1-.1)]);m=int((b-a)/.118)
            for j in range(m): x=a+(j+.5)*(b-a)/m;k.box('trim',x-.022,y+.15,Z1-.115,x+.022,y+.86,Z1-.085,col=False)
    k.box('trim',XB,G-.30,Z1-.12,X1,G-.15,Z1+.012,col=False)
    for x in PX[1:3]: k.box('trim',x-.075,YP,Z1-.55,x+.075,G-.16,Z1-.40)
    # ---------------------------------------------------------------- brick steps to the front door and to the end of the porch
    def steps(x0,x1,z,ytop,ybot,n,tr,m='brick_bond'):
        r=(ytop-ybot)/n
        for i in range(1,n): k.box(m,x0,ybot-.6,z+(i-1)*tr,x1,ytop-r*i,z+i*tr,col=False,along='x',cut=.6)
        k.quad(m,(x0,ytop-r,z+.002),(x1,ytop-r,z+.002),(x1,ytop,z+.002),(x0,ytop,z+.002),n=(0,0,1),col=False);ze=z+(n-1)*tr;ramp(k,x0,x1,z-.02,ytop,ze+.12,ybot-.03)
        for x in(x0,x1): k.col.append([pt(x,ybot-.4,z),pt(x,ybot-.4,ze),pt(x,ybot,ze),pt(x,ytop,z)])
        return ze
    LT=.40;k.box('brick_weave',-3.85,-1.5,Z1,-1.75,LT,Z1+1.45,along='x',cut=.6);k.box('flag',-3.28,LT,Z1-.02,-2.32,G-.01,Z1+.20,cut=.6);steps(-3.85,-1.75,Z1+1.45,LT,-.66,5,.32);ramp(k,-3.3,-2.3,Z1+.30,LT,Z1-.02,G)
    ze=steps(XB+.10,2.02,Z1,G,-.80,7,.285);k.box('mossy',XB+.02,-1.3,ze-.06,XB+.14,.14,ze+.06);k.beam('mossy',(XB+.08,.06,ze-.02),(XB+.08,G+.88,Z1-.02),.05,.11);k.col.append([pt(XB+.08,-.8,ze),pt(XB+.08,G,Z1),pt(XB+.08,G+.9,Z1),pt(XB+.08,.1,ze)])
    k.box('iron',-3.78,LT,Z1+1.16,-3.53,LT+.12,Z1+1.34,col=False)
    # ---------------------------------------------------------------- the kitchen, low and behind
    kw,ke,kn=KX0+KW/2,KX1-KW/2,KZ0+KW/2;wk=(KF+1.06,KF+2.10);kx0,kx1,kz0=KX0+KW,KX1-KW,KZ0+KW
    for ya,yb,o1,o2,o3,out,inn in((F0,-.25,[],[],[],ST,None),(-.25,KF,[],[],[],EB,None),(KF,KE,[D(-4.78,KF,.94,2.03),W(-7.5,.9,wk)],[W(-6.55,.9,wk)],[W(5.95,.9,wk)],EB,'kit_wall')):
        k.wall('z',kw,KW,KZ0,Z0,ya,yb,o1,inn,out,ends=False);k.wall('z',ke,KW,KZ0,-3.67,ya,yb,o2,out,inn,ends=False);k.wall('x',kn,KW,KX0,KX1,ya,yb,o3,inn,out,ends=False)
    k.wall('x',-3.77,.20,X1-T,KX1,F0,KE-.1,[D(7.62,KF,.9,2.03)],EB,'kit_wall',ends=False);k.wall('x',Z0-.012,.024,KX0,X1,KF,KC,[(4.5,5.5,KF,G+2.12)],None,'kit_wall',ends=False)
    k.window('z',kw,KW,-7.5,.9,*wk,out=-1);k.window('z',ke,KW,-6.55,.9,*wk);k.window('x',kn,KW,5.95,.9,*wk,out=-1);jack(k,'z',KX0,-7.5,.9,wk[1],-1,.2);jack(k,'z',KX1,-6.55,.9,wk[1],1,.2);jack(k,'x',KZ0,5.95,.9,wk[1],-1,.2)
    k.casing('z',kw,KW,-4.78,.94,KF,2.03);k.casing('x',-3.77,.20,7.62,.9,KF,2.03)
    slab(k,'lino',KF,kx0,kz0,kx1,KZ1);slab(k,'ceiling',KC,kx0,kz0,kx1,KZ1,False);slab(k,'threshold',KF+.001,KX0,-5.25,kx0,-4.31);slab(k,'threshold',KF+.001,7.17,-3.87,8.07,-3.67)
    k.box('stair',4.42,KF,-4.19,5.58,KF+.16,-3.86,col=False,along='x');ramp(k,4.42,5.58,-4.42,KF,-3.86,G);k.quad('threshold',(4.5,KF+.15,-3.861),(5.5,KF+.15,-3.861),(5.5,G,-3.861),(4.5,G,-3.861),n=(0,0,-1),col=False)
    for a,b in((kx0,4.5),(5.5,kx1)): k.base('x',KZ1+.0,a,b,KF,-1,[(7.05,8.07)] if a>5 else (),.12)
    k.base('z',kx0,kz0,KZ1,KF,1,[(-5.37,-4.19)],.12)
    for s in(1,-1):   # its roof
        xo=KM+s*((KX1-KX0)/2+.34);sl=(KR-KE)/((KX1-KX0)/2);yo=KE-sl*.34+.04;z0,z1=KZ0-.30,(Z0 if s<0 else Z0);L=math.hypot(xo-KM,KR-yo)
        for n_,d_,m in((1,.05,'roof'),(-1,0,'soffit')): k.quad(m,(xo,yo+d_,z0),(xo,yo+d_,z1),(KM,KR+d_,z1),(KM,KR+d_,z0),n=(s*.5*n_,n_,0),uv=[(0,0),(6.3,0),(6.3,L),(0,L)],col=n_>0)
        if s>0:   # the part that stands out past the end of the house
            xa=X1;ya=KR-sl*(xa-KM)+.04
            for n_,d_,m in((1,.05,'roof'),(-1,0,'soffit')): k.quad(m,(xo,yo+d_,Z0),(xo,yo+d_,-3.42),(xa,ya+d_,-3.42),(xa,ya+d_,Z0),n=(.5*n_,n_,0),col=n_>0)
            k.quad(EB,(X1,KE-.1,-3.67),(KX1,KE-.1,-3.67),(KX1,KE+.02,-3.67),(X1,ya-.05,-3.67),n=(0,0,1),col=False);k.beam('trim',(xo,yo-.02,-3.42),(xa,ya-.02,-3.42),.03,.14)
        for i in range(11): z=z0+i*.63;k.beam('roof',(xo,yo+.06,z),(KM,KR+.06,z),.028,.03)
        k.beam('trim',(xo,yo-.03,z0),(KM,KR-.03,z0),.03,.17);k.box('gutter',xo-.05 if s<0 else xo-.05,yo-.06,z0,xo+.05,yo+.04,Z0 if s<0 else -3.42,col=False)
    k.quad(EB,(KX0,KE-.02,KZ0),(KX1,KE-.02,KZ0),(KM+.001,KR-.04,KZ0),(KM-.001,KR-.04,KZ0),n=(0,0,-1),col=False)
    k.box('chimney',4.42,KF,kz0,5.26,KC,kz0+.46);k.box('brick_wall',4.46,KC,KZ0+.02,5.22,5.55,KZ0+.62,col=False);k.box('brick_wall',4.40,5.30,KZ0-.04,5.28,5.44,KZ0+.68,col=False)
    # pantry in the far corner
    k.wall('z',6.72,.08,kz0,-8.16,KF,KC,[D(-8.60,KF,.68,1.98)],'plaster','kit_wall',ends=False);k.wall('x',-8.20,.08,6.68,kx1,KF,KC,[],'kit_wall','plaster',ends=True);k.casing('z',6.72,.08,-8.60,.68,KF,1.98,plain=True)
    # what is left of the porch roof, in the corner over the kitchen door
    for n_,d_,m in((1,.045,'roof_tin'),(-1,0,'soffit')): k.quad(m,(.52,2.02+d_,-5.72),(.52,2.02+d_,Z0),(KX0,2.42+d_,Z0),(KX0,2.42+d_,-5.72),n=(-.15*n_,n_,0),uv=[(0,0),(1.9,0),(1.9,2.7),(0,2.7)],col=n_>0)
    for i in range(6): z=-5.70+i*.37;k.beam('roof_tin',(.52,2.085,z),(KX0,2.485,z),.02,.02)
    k.box('trim',.50,1.90,-5.74,.58,2.05,Z0,col=False);k.beam('trim',(.52,1.97,-5.72),(KX0,2.37,-5.72),.035,.12);k.box('trim',.56,.0,-5.66,.67,2.0,-5.55);k.box('trim',.55,.08,-5.67,.68,.26,-5.54,col=False)
    for i in range(2): k.box('flag',KX0-.34-.30*(1-i),-.1,-5.30,KX0-.04 if i else KX0-.34,.10+.04 if not i else KF-.015,-4.26,col=False,cut=.6)
    k.col.append([pt(KX0-.72,.05,-5.3),pt(KX0-.72,.05,-4.26),pt(KX0,KF,-4.26),pt(KX0,KF,-5.3)])
    # ---------------------------------------------------------------- the small gabled entry at the back of the right-hand end, and its steps
    vm=(VX0+VX1)/2;t=.14;S='siding2'
    k.wall('z',VX1-t/2,t,VZ0,VZ1,F0+.6,VC+.12,[W(-2.35,.62,(KF+1.0,KF+1.9))],S,'beadboard',ends=False);k.wall('x',VZ1-t/2,t,VX0,VX1,F0+.6,VC+.12,[D(7.62,KF,.92,2.03)],S,'beadboard',ends=False);k.window('z',VX1-t/2,t,-2.35,.62,KF+1.0,KF+1.9,bars=(2,2));k.casing('x',VZ1-t/2,t,7.62,.92,KF,2.03,plain=True)
    slab(k,'porch_floor',KF,VX0,VZ0,VX1-t,VZ1);slab(k,'beadboard',VC,VX0,VZ0,VX1-t,VZ1-t,False);k.quad('beadboard',(VX0+.004,KF,VZ0),(VX0+.004,KF,VZ1),(VX0+.004,VC,VZ1),(VX0+.004,VC,VZ0),n=(1,0,0),col=False)
    vr=3.36;k.quad(S,(VX0,VC+.10,VZ1),(VX1,VC+.10,VZ1),(vm+.001,vr-.05,VZ1),(vm-.001,vr-.05,VZ1),n=(0,0,1),col=False)
    for s in(1,-1):
        xo=vm+s*((VX1-VX0)/2+(.22 if s>0 else 0));sl=(vr-VC-.12)/((VX1-VX0)/2);yo=vr-sl*abs(xo-vm);L=math.hypot(xo-vm,vr-yo)
        for n_,d_,m in((1,.045,'roof_tin'),(-1,0,'soffit')): k.quad(m,(xo,yo+d_,VZ0),(xo,yo+d_,VZ1+.26),(vm,vr+d_,VZ1+.26),(vm,vr+d_,VZ0),n=(s*.5*n_,n_,0),uv=[(0,0),(3.1,0),(3.1,L),(0,L)],col=n_>0)
        k.beam('trim',(xo,yo-.02,VZ1+.26),(vm,vr-.02,VZ1+.26),.03,.15)
        for i in range(7): z=VZ0+i*.50;k.beam('roof_tin',(xo,yo+.05,z),(vm,vr+.05,z),.018,.018)
    for x in(VX1,): k.box('trim',x-.07,F0+.6,VZ1-.07,x+.02,VC+.1,VZ1+.02,col=False)
    k.box('trim',VX0+.005,F0+.6,VZ1-.04,VX0+.09,VC+.1,VZ1+.02,col=False);k.box('concrete',6.98,-1.6,VZ1,8.26,KF-.03,VZ1+.62,cut=.6);steps(6.98,8.26,VZ1+.62,KF-.03,-.74,4,.31,'concrete')
    for z,y in((VZ1+.58,KF),(VZ1+1.50,-.72)): k.beam('iron',(8.22,y-.05,z),(8.22,y+.90,z),.032,.032)
    k.beam('iron',(8.22,KF+.90,VZ1+.03),(8.22,KF+.90,VZ1+.58),.032,.032);k.beam('iron',(8.22,KF+.90,VZ1+.58),(8.22,.18,VZ1+1.50),.032,.032)
    k.box('iron',7.54,KF+2.14,VZ1+.02,7.70,KF+2.34,VZ1+.18,col=False);k.box('glass',7.56,KF+2.10,VZ1+.04,7.68,KF+2.15,VZ1+.16,col=False)
    # ---------------------------------------------------------------- the patio, level with the grass; flagstones and the narrow walks, laid by eye on the real slope
    a,b,c,d=(-8.3,3.2,-9.5,Z0)
    for i in range(6):
        for j in range(3): x0,x1,z0,z1=a+(b-a)*i/6,a+(b-a)*(i+1)/6,c+(d-c)*j/3,c+(d-c)*(j+1)/3;k.box('patio',x0+.007,-.25,z0+.007,x1-.007,.10+((i*7+j*3)%5-2)*.0035,z1-.007,cut=.95)
    r=np.random.default_rng(12);ht=lambda x,z:float(height(x,z))
    def flag(P,up=.045,m='flag'):
        c=np.mean(P,0);Y=[ht(*p)+up for p in P];k.quad(m,*[(p[0],y,p[1]) for p,y in zip(P,Y)],n=(0,1,0),cut=.8)
        for i in range(4): p,q=P[i],P[(i+1)%4];n=pt((p[0]+q[0])/2-c[0],0,(p[1]+q[1])/2-c[1]);k.quad(m,(p[0],Y[i]-.14,p[1]),(q[0],Y[(i+1)%4]-.14,q[1]),(q[0],Y[(i+1)%4],q[1]),(p[0],Y[i],p[1]),n=n,col=False,cut=2)
    def walk(P,w,rows=1):
        P=[pt(*p) for p in P];S_=[0.]
        for a_,b_ in zip(P[:-1],P[1:]): S_.append(S_[-1]+np.linalg.norm(b_-a_))
        at=lambda s:pt(np.interp(s,S_,[p[0] for p in P]),np.interp(s,S_,[p[1] for p in P]))
        for row in range(rows):
            s=row*.35;o0,o1=(-w/2+w*row/rows+.02,-w/2+w*(row+1)/rows-.02)
            while s<S_[-1]-.25:
                l=min(r.uniform(.8,1.35),S_[-1]-s);p,q=at(s),at(s+l-.045);e=.3;dp=at(min(s+e,S_[-1]))-at(max(s-e,0));dq=at(min(s+l+e,S_[-1]))-at(max(s+l-e,0));dp/=np.linalg.norm(dp);dq/=np.linalg.norm(dq);np_,nq=pt(-dp[1],dp[0]),pt(-dq[1],dq[0]);j=lambda:r.uniform(-.03,.03,2);flag([tuple(p+np_*o0+j()),tuple(q+nq*o0+j()),tuple(q+nq*o1+j()),tuple(p+np_*o1+j())]);s+=l
    walk([(-14.3,10.5),(-10,9.75),(-6.2,9.05),(-4.1,8.75)],.72);walk([(-4.1,8.75),(-1.2,8.5),(1.4,8.05),(4.0,7.75),(7.1,7.35)],1.5,2);walk([(-3.0,9.4),(-4.4,11.4),(-5.6,13.6)],.62)
    walk([(7.1,7.35),(8.2,6.7),(8.85,5.4),(8.9,3.4),(8.75,1.9)],.95);walk([(8.9,2.2),(9.45,-.4),(9.6,-3.2),(9.55,-6.4),(9.2,-9.4),(7.9,-11.0),(5.2,-11.3),(1.8,-10.6)],.85)
    k.box('rubber',-3.2,ht(-2.8,8.55)+.05,8.35,-2.4,ht(-2.8,8.55)+.07,8.85,col=False)
    tag=lambda c,m:'C' if c[1]<.31 and m in('stone_wall','dirt_floor','concrete','old_wood','cellar_ceil','beam') and X0<c[0]<X1 and Z0<c[2]<Z1 and not(c[0]>XB and c[2]>PZ0+.1) else ''
    obs=k.bake('House',OUT,rays=22,cells=([-2.2,.6,6.78],[.29,3.3,6.0],[-3.86,1.24,5.58]),tag=tag);export(OUT+'house.glb',obs)
def leaf(n,w,h,m,panes=False,six=False,gl='glass',rows=2):
    k=Kit();t=.042;k.box(m,0,0,-t/2,w,h,t/2,col=False,cut=5)
    for s_ in(1,-1):
        z=s_*t/2;Q=[(.12,.18,w-.12,h*.42),(.12,h*.5,w-.12,h-.14)]
        if six: a,b,c,d=.11,w/2-.05,w/2+.05,w-.11;Q=[(p,y0,q,y1) for p,q in((a,b),(c,d)) for y0,y1 in((.20,h*.40),(h*.48,h*.76),(h*.82,h-.12))]
        for a,b,c,d in Q:
            if panes and d>h*.6:
                k.quad(gl,(a,b,z+s_*.004),(c,b,z+s_*.004),(c,d,z+s_*.004),(a,d,z+s_*.004),n=(0,0,s_),col=False,cut=9);[k.box(m,x-.012,b,min(z,z+s_*.012),x+.012,d,max(z,z+s_*.012),col=False) for x in(a,(a+c)/2,c)];[k.box(m,a,y-.012,min(z,z+s_*.012),c,y+.012,max(z,z+s_*.012),col=False) for y in[b+(d-b)*i/rows for i in range(rows+1)]];continue
            for q in((a,b,a+.025,d),(c-.025,b,c,d),(a,b,c,b+.025),(a,d-.025,c,d)): k.box(m,q[0],q[1],min(z,z+s_*.01),q[2],q[3],max(z,z+s_*.01),col=False,cut=5)
        k.box('brass',w-.085,h*.47,min(z,z+s_*.05),w-.045,h*.47+.04,max(z,z+s_*.05),col=False);k.box('iron',w-.115,h*.43,min(z,z+s_*.022),w-.015,h*.50,max(z,z+s_*.022),col=False)   # a box lock on the face of it, the old kind
    return k.bake(n,OUT,ao=False)
def backdoor(name='door_back',curtains=False):
    """Half glass, so you can see what is standing on the step."""
    k=Kit();m='door_paint';t=.021;w,h=.93,2.02;y0,y1,x0,x1=.96,1.88,.13,.80;B=lambda a,b,c,d,z0=-t,z1=t,q=m:k.box(q,a,b,z0,c,d,z1,col=False,cut=5)
    B(0,0,w,y0);B(0,y0,x0,h);B(x1,y0,w,h);B(x0,y1,x1,h)
    for s_ in(1,-1):
        z=s_*t
        for a,b,c,d in((.14,.18,.43,.82),(.50,.18,.79,.82)):
            for q in((a,b,a+.025,d),(c-.025,b,c,d),(a,b,c,b+.025),(a,d-.025,c,d)): B(q[0],q[1],q[2],q[3],min(z,z+s_*.01),max(z,z+s_*.01))
        for q in((x0-.02,y0-.02,x0+.012,y1+.02),(x1-.012,y0-.02,x1+.02,y1+.02),(x0,y0-.02,x1,y0+.012),(x0,y1-.012,x1,y1+.02)): B(q[0],q[1],q[2],q[3],min(z,z+s_*.012),max(z,z+s_*.012))
        k.box('brass',w-.085,.90,min(z,z+s_*.05),w-.045,.94,max(z,z+s_*.05),col=False);k.box('brass',w-.095,.84,min(z,z+s_*.006),w-.035,1.02,max(z,z+s_*.006),col=False)
    for i in(1,2): x=x0+(x1-x0)*i/3;B(x-.012,y0,x+.012,y1,-.014,.014)
    for i in(1,2): y=y0+(y1-y0)*i/3;B(x0,y-.012,x1,y+.012,-.014,.014)
    k.quad('pane',(x0,y0,0),(x1,y0,0),(x1,y1,0),(x0,y1,0),n=(0,0,1),col=False,cut=9)
    if curtains:   # two little curtains, tied back
        for sg in(1,-1):
            e=x0-.01 if sg>0 else x1+.01;N=9;row=[(y1+.03,.335),(y1-.16,.31),(y0+.42,.105),(y0+.30,.10),(y0-.02,.19)]
            at=lambda r,i:(e+sg*row[r][1]*i/N,row[r][0]-(.05*i/N if r==1 else 0),-t-.016-.008*math.sin(i*2.3+r)-.004*r)
            for r in range(4):
                for i in range(N):
                    for nz in(1,-1): k.quad('linen',*[(p[0],p[1],p[2]+nz*.0006) for p in(at(r+1,i),at(r+1,i+1),at(r,i+1),at(r,i))],n=(0,0,nz),col=False,cut=9)
        k.beam('brass',(x0-.03,y1+.028,-t-.018),(x1+.03,y1+.028,-t-.018),.007,.007)
    return k.bake(name,OUT,ao=False)
def springdoor():
    """Five old planks with a small square window in them."""
    k=Kit();w,h=.74,1.92;q=.10;cx,cy=.37,1.46
    for i in range(5):
        a,b=i*w/5,(i+1)*w/5-.006
        if b<cx-q or a>cx+q: k.box('old_wood',a,0,-.018,b,h,.018,col=False,cut=5)
        else: k.box('old_wood',a,0,-.018,b,cy-q,.018,col=False,cut=5);k.box('old_wood',a,cy+q,-.018,b,h,.018,col=False,cut=5)
    for s_ in(1,-1):
        z0,z1=sorted((s_*.018,s_*.034))
        for y in(.22,1.02,1.72): k.box('old_wood',.03,y,z0,w-.03,y+.11,z1,col=False,cut=5) if s_<0 else None
        for p in((cx-q-.03,cy-q-.03,cx-q,cy+q+.03),(cx+q,cy-q-.03,cx+q+.03,cy+q+.03),(cx-q,cy+q,cx+q,cy+q+.03),(cx-q,cy-q-.03,cx+q,cy-q)): k.box('old_wood',p[0],p[1],z0,p[2],p[3],z1,col=False,cut=5)
    k.quad('rubber',(cx-q,cy-q,0),(cx+q,cy-q,0),(cx+q,cy+q,0),(cx-q,cy+q,0),n=(0,0,1),col=False,cut=9);k.quad('rubber',(cx-q,cy-q,0),(cx+q,cy-q,0),(cx+q,cy+q,0),(cx-q,cy+q,0),n=(0,0,-1),col=False,cut=9)
    k.box('iron',w-.10,.94,.018,w-.05,1.06,.030,col=False);k.box('iron',w-.085,.985,.030,w-.065,1.005,.060,col=False)
    for y in(.28,1.66): k.box('iron',0,y,.018,.34,y+.045,.026,col=False)
    return k.bake('door_spring',OUT,ao=False)
def porchdoor():
    """The metal storm door: two panes with a bar between them, and a kick board. It opens outwards."""
    k=Kit();m='storm';t=.016;w,h=.955,2.10;x0,x1=.108,w-.108;ya,yb,yc,yd=.375,1.005,1.085,1.965;B=lambda a,b,c,d,z0=-t,z1=t,q=m:k.box(q,a,b,z0,c,d,z1,col=False,cut=5)
    B(0,0,w,ya);B(0,ya,x0,h);B(x1,ya,w,h);B(x0,yd,x1,h);B(x0,yb,x1,yc)
    for s_ in(1,-1):   # the kick board is plain on the inside: daylight leaks onto edges this thin
        z=s_*t
        for q in((.045,.05,.060,ya-.05),(w-.060,.05,w-.045,ya-.05),(.045,.05,w-.045,.064),(.045,ya-.064,w-.045,ya-.05)) if s_>0 else(): B(q[0],q[1],q[2],q[3],min(z,z+s_*.003),max(z,z+s_*.003))
        for y0,y1 in((ya,yb),(yc,yd)):   # the grey rubber and the bead round each pane
            for q in((x0-.020,y0-.020,x0+.010,y1+.020),(x1-.010,y0-.020,x1+.020,y1+.020),(x0,y0-.020,x1,y0+.010),(x0,y1-.010,x1,y1+.020)): B(q[0],q[1],q[2],q[3],min(z,z+s_*.007),max(z,z+s_*.007))
            for q in((x0+.010,y0+.010,x0+.016,y1-.010),(x1-.016,y0+.010,x1-.010,y1-.010),(x0+.010,y0+.010,x1-.010,y0+.016),(x0+.010,y1-.016,x1-.010,y1-.010)): B(q[0],q[1],q[2],q[3],min(z,z*.55),max(z,z*.55),'rubber')
    for a,b in((.0,.10),(.0,.95),(.0,1.9)): B(-.006,b,.012,b+.07,-t-.004,t+.004,'iron')
    B(w-.070,1.02,w-.034,1.14,t,t+.010,'iron');B(w-.078,1.065,w-.052,1.085,t+.010,t+.045,'iron');B(w-.14,1.060,w-.052,1.084,t+.040,t+.054,'iron');B(w-.066,1.02,w-.038,1.13,-t-.012,-t,'iron');B(w-.060,1.065,w-.044,1.085,-t-.040,-t-.012,'iron')
    for y0,y1 in((ya,yb),(yc,yd)): k.quad('glass',(x0,y0,0),(x1,y0,0),(x1,y1,0),(x0,y1,0),n=(0,0,1),col=False,cut=9)
    return k.bake('door_porch',OUT,ao=False)
def doors():
    clear();o=[]
    o+=leaf('door_in',.91,2.05,'door_paint');o+=leaf('door_front',.99,2.11,'door_red',six=True);o+=backdoor();o+=backdoor('door_side',True);o+=porchdoor();o+=leaf('door_cellar',.75,1.97,'old_wood')
    k=Kit()
    for i in range(6): k.box('barn_white',i*.2,0,-.02,i*.2+.19,2.3,.02,col=False,cut=5)
    for y in(.25,2.0): k.box('barn_white',0,y,.02,1.19,y+.14,.045,col=False)
    k.beam('barn_white',(.06,.4,.035),(1.12,1.98,.035),.13,.025);o+=k.bake('door_barn',OUT,ao=False)
    k=Kit()   # one leaf of the big loft doors: boards, and the red frame that carries its arches
    w,h=2.16,3.52;m='barn_board'
    for i in range(9): k.box(m,i*w/9+.004,0,-.022,(i+1)*w/9-.004,h-.02,.022,col=False,cut=5)
    for s_ in(1,-1):
        z0,z1=sorted((s_*.022,s_*.05))
        for q in((0,0,.10,h),(w-.10,0,w,h),(0,h-.16,w,h),(0,1.62,w,1.74),(0,0,w,.12)): k.box('barn_red' if s_>0 else 'barn_wood',q[0],q[1],z0,q[2],q[3],z1,col=False,cut=3)
        if s_>0:
            R=w/2-.10;cx=w/2;V=[(cx+R*math.cos(t),h-.16-.62+.62*math.sin(t)) for t in np.linspace(0,math.pi,15)]
            for p,q in zip(V[:-1],V[1:]): k.quad('barn_red',(p[0],p[1],.046),(q[0],q[1],.046),(q[0],h-.15,.046),(p[0],h-.15,.046),n=(0,0,1),col=False,cut=3)
        else: k.beam('barn_wood',(.1,.14,-.036),(w-.1,1.6,-.036),.14,.026)
    o+=k.bake('door_loft',OUT,ao=False)
    k=Kit()
    for i in range(3): k.box('green_paint',0,0,i*.165,2.72,.035,i*.165+.16,col=False,cut=5)
    for x in(.3,2.3): k.box('green_paint',x,.035,0,x+.12,.06,.49,col=False)
    o+=k.bake('door_hatch',OUT,ao=False);o+=leaf('door_plank',.99,1.98,'green_paint',panes=True,gl='rubber',rows=3);o+=springdoor();export(OUT+'doors.glb',o)
if __name__=='__main__':
    for f in(sys.argv[1:] or['house','doors']): globals()[f]()
