from kit import *
from barns_star import star
OUT='/home/claude/fermi/game/assets/world/'
def boards(k,ax,at,a0,a1,y0,yt,side,ops=(),w=.25,mo='barn_white',mi='barn_wood',gap=.014,slit=True):
    """Vertical barn boards with daylight between them. yt(a) gives the top edge."""
    n=int(round((a1-a0)/w));w=(a1-a0)/n;P=(lambda a,y,o:(a,y,at+o)) if ax=='x' else (lambda a,y,o:(at+o,y,a));N=(0,0,side) if ax=='x' else (side,0,0);M=tuple(-q for q in N);r=np.random.default_rng(int(abs(at)*10)+n)
    for i in range(n):
        go=0.;A_,B_=a0+i*w+go/2,a0+(i+1)*w-go/2;a,b=a0+i*w+gap/2,a0+(i+1)*w-gap/2;c=(a+b)/2;d=r.uniform(-.006,.006);segs=[(y0,None)]
        for o in ops:
            if o[0]<c<o[1]: segs=[(y0,o[2])] if o[2]>y0+.05 else [];segs+=[(o[3],None)]
        for s0,s1 in segs:
            ta,tb=(yt(a),yt(b)) if s1 is None else (s1,s1);u=r.uniform(0,9);uv=[(s0,u),(s0,u+w),(tb,u+w),(ta,u)]
            if mo: k.quad(mo,P(A_,s0,side*.014+d),P(B_,s0,side*.014+d),P(B_,tb,side*.014+d),P(A_,ta,side*.014+d),n=N,uv=uv,cut=2.2)
            k.quad(mi,P(a,s0,-side*.014+d),P(b,s0,-side*.014+d),P(b,tb,-side*.014+d),P(a,ta,-side*.014+d),n=M,uv=uv,col=False,cut=2.2)
            if i<n-1: g=b+gap/2;k.quad('soot',P(g-gap*.9,s0,side*.004),P(g+gap*.9,s0,side*.004),P(g+gap*.9,tb,side*.004),P(g-gap*.9,ta,side*.004),n=N,col=False,cut=9)
            if slit and i<n-1: k.quad('slit',P(g-gap*.8,s0,side*.002),P(g+gap*.8,s0,side*.002),P(g+gap*.8,tb,side*.002),P(g-gap*.8,ta,side*.002),n=M,col=False,cut=9)
def skin(k,ax,at,a0,a1,yb,yt,side,ops=(),m='barn_board',brk=(),cut=1.25,uvf=None,step=1.7):
    """The weather side of a wall: one flat face with holes in it. yb(a) and yt(a) give the lower and upper edge. The joints are in the paint, so nothing shows through.
    Extra cuts just off every edge keep the baked shading of a frame next to the frame."""
    N=(0,0,side) if ax=='x' else (side,0,0);must={a0,a1,*[q for q in brk if a0<q<a1],*[q for o in ops for q in o[:2]]};A=sorted(must);uvf=uvf or (lambda a,y:(a*side if ax=='x' else -a*side,y));e=1e-6
    for q in [a0+.17,a1-.17]+[o[0]-.14 for o in ops]+[o[1]+.14 for o in ops]:
        if a0<q<a1 and min(abs(q-v) for v in A)>.05: A=sorted(A+[q])
    def lay(mat,off,A,fine):
        P=(lambda a,y:(a,y,at+off)) if ax=='x' else (lambda a,y:(at+off,y,a))
        for p0,q0 in zip(A[:-1],A[1:]):
            n=max(1,int(math.ceil((q0-p0)/step))) if fine else 1
            for i in range(n):
                p,q=p0+(q0-p0)*i/n,p0+(q0-p0)*(i+1)/n;c=(p+q)/2;seg=[[yb(p+e),yb(q-e),None,False]]
                for o in sorted([o for o in ops if o[0]<c<o[1]],key=lambda o:o[2]):
                    if o[2]>yb(c)+.02: seg[-1][2]=o[2]
                    else: seg.pop()
                    seg.append([o[3],o[3],None,True])
                for l0,l1,h,oo in seg:
                    h0,h1=(yt(p+e),yt(q-e)) if h is None else (h,h);H=(h0+h1-l0-l1)/2
                    if H<.01: continue
                    t=[0.,1.]
                    if fine and H>.7: t=[0.,(.14 if oo else .20)/H,1-(.30 if h is None else .14)/H,1.]
                    for u,v in zip(t[:-1],t[1:]): V=((p,l0+(h0-l0)*u),(q,l1+(h1-l1)*u),(q,l1+(h1-l1)*v),(p,l0+(h0-l0)*v));k.quad(mat,*[P(*w) for w in V],n=N,uv=[uvf(*w) for w in V],cut=cut if fine else 6,col=fine)
    lay(m,0.,A,True);lay('soot',-side*.006,sorted(must),False)
def louvre(k,ax,at,c,w,y0,y1,side,rd='barn_red'):
    """A small window filled with tilted slats: black from the yard, thin bars of light from the loft."""
    B=lambda a,b,ya,yb,d0,d1,m=rd:k.tb(ax,m,a,b,ya,yb,*sorted((at+side*d0,at+side*d1)));f=.075
    for q in((c-w/2-f,c-w/2,y0-f,y1+f),(c+w/2,c+w/2+f,y0-f,y1+f),(c-w/2,c+w/2,y1,y1+f),(c-w/2,c+w/2,y0-f,y0)): B(*q,-.02,.03)
    P=(lambda a,y,o:(a,y,at+side*o)) if ax=='x' else (lambda a,y,o:(at+side*o,y,a));N=lambda v,n:(0,v,side*n) if ax=='x' else (side*n,v,0);n=int(round((y1-y0)/.105));h=(y1-y0)/n
    k.quad(rd,P(c-w/2-f,y1+f-.002,.03),P(c+w/2+f,y1+f-.002,.03),P(c+.006,y1+f+.17*w+.05,.03),P(c-.006,y1+f+.17*w+.05,.03),n=N(0,1),col=False,cut=3)   # every one of them comes to a slight point
    for i in range(n):
        y=y0+i*h;k.quad('red_door',P(c-w/2,y,.012),P(c+w/2,y,.012),P(c+w/2,y+h*.96,-.055),P(c-w/2,y+h*.96,-.055),n=N(.6,1),cut=3);k.quad('barn_wood',P(c-w/2,y,.008),P(c+w/2,y,.008),P(c+w/2,y+h*.96,-.060),P(c-w/2,y+h*.96,-.060),n=N(-.6,-1),col=False,cut=3)
        k.quad('slit',P(c-w/2,y+h*.80,-.05),P(c+w/2,y+h*.80,-.05),P(c+w/2,y+h*1.0,-.05),P(c-w/2,y+h*1.0,-.05),n=N(0,-1),col=False,cut=9)
def gable(k,x0,x1,ey,ry,hz,ov,xo,m='roof',rib=.62,under='barn_wood',tr='trim'):
    L=math.hypot(hz+ov,ry-ey);sl=(ry-ey)/hz;e=ey-sl*ov
    for s in(1,-1):
        z=s*(hz+ov);a,b,c,d=(x0-xo,e,z),(x1+xo,e,z),(x1+xo,ry,0),(x0-xo,ry,0);W=x1-x0+2*xo;q=np.array([0,.07,0]);k.quad(m,*[tuple(np.array(p)+q) for p in(a,b,c,d)],n=(0,1,s*.5),uv=[(0,0),(W,0),(W,L),(0,L)],cut=1.6);k.quad(under,a,b,c,d,n=(0,-1,-s*.5),uv=[(0,0),(W,0),(W,L),(0,L)],col=False,cut=1.6)
        for i in range(int(W/rib)+1): x=x0-xo+min(i*rib,W);k.beam(m,(x,e+.085,z),(x,ry+.085,0),.035,.035)
        k.quad(m,a,b,tuple(np.array(b)+q),tuple(np.array(a)+q),n=(0,0,s),col=False)
        for x,n in((x0-xo,-1),(x1+xo,1)): k.quad(tr,(x,e-.12,z),(x,e+.07,z),(x,ry+.07,0),(x,ry-.12,0),n=(n,0,0),col=False);k.quad(tr,(x-n*.03,e-.12,z),(x-n*.03,e+.07,z),(x-n*.03,ry+.07,0),(x-n*.03,ry-.12,0),n=(-n,0,0),col=False);k.quad(tr,(x,e-.12,z),(x-n*.03,e-.12,z),(x-n*.03,ry-.12,0),(x,ry-.12,0),n=(0,-1,0),col=False)
    k.beam(m,(x0-xo,ry+.09,0),(x1+xo,ry+.09,0),.3,.05)
from land import BANK,BK,height
BX0,BZ0,BY0=-38.55,8.75,-1.0
def arch(k,m,x0,x1,y0,yt,z,side,w=.14,head=.0,n=14,rise=None,top=None,d=.05):
    """A dark frame with a round head: two posts, and everything above the curve filled in up to a level line."""
    r=(x1-x0)/2-w;c=(x0+x1)/2;rise=r if rise is None else rise;top=yt if top is None else top;ys=yt-rise-head;o=z+side*d;S=(0,0,side)
    for a,b in((x0,x0+w),(x1-w,x1)): k.box(m,a,y0,min(z,o),b,top,max(z,o),col=False,cut=2)
    V=[(c+r*math.cos(t),ys+rise*math.sin(t)) for t in np.linspace(0,math.pi,n+1)]
    for p,q in zip(V[:-1],V[1:]):
        k.quad(m,(p[0],p[1],o),(q[0],q[1],o),(q[0],top,o),(p[0],top,o),n=S,col=False,cut=3);k.quad(m,(p[0],p[1],z),(q[0],q[1],z),(q[0],q[1],o),(p[0],p[1],o),n=(c-(p[0]+q[0])/2,ys-(p[1]+q[1])/2,0),col=False,cut=3)
def drywall(k,x0,x1,z0,z1,yb,yt,m='dry_stone',seed=3,out=1):
    """A laid-stone wall along z that holds back earth: bellied faces, uneven courses on top, a few stones down in the grass. yb and yt give the lower and upper edge."""
    r=np.random.default_rng(seed);n=max(2,int((z1-z0)/.42));Z_=np.linspace(z0,z1,n+1);xf=x1 if out>0 else x0;xb=x0 if out>0 else x1;rows=7;J=r.normal(size=(n+1,rows+1))*.028
    def P(i,j): a=yb(Z_[i]);b=yt(Z_[i]);t=j/rows;return (xf+out*(.055*math.sin(t*math.pi)+J[i,j]-.05*t+.03),a+(b-a)*t,Z_[i])
    for i in range(n):
        for j in range(rows): k.quad(m,P(i,j),P(i+1,j),P(i+1,j+1),P(i,j+1),n=(out,0,0),uv=[(Z_[i],P(i,j)[1]),(Z_[i+1],P(i+1,j)[1]),(Z_[i+1],P(i+1,j+1)[1]),(Z_[i],P(i,j+1)[1])],col=False,cut=2)
        k.quad(m,P(i,rows),P(i+1,rows),(xb,yt(Z_[i+1]),Z_[i+1]),(xb,yt(Z_[i]),Z_[i]),n=(0,1,0),col=False,cut=2);k.quad(m,(xb,yb(Z_[i]),Z_[i]),(xb,yb(Z_[i+1]),Z_[i+1]),(xb,yt(Z_[i+1]),Z_[i+1]),(xb,yt(Z_[i]),Z_[i]),n=(-out,0,0),col=False,cut=2)
    for a,b in zip(np.linspace(z0,z1,7)[:-1],np.linspace(z0,z1,7)[1:]): k.col.append([np.array(p,float) for p in((xf+out*.05,yb(a)-.3,a),(xf+out*.05,yb(b)-.3,b),(xf+out*.05,yt(b)+.05,b),(xf+out*.05,yt(a)+.05,a))])
    z=z0+.1
    while z<z1-.2:   # the cap: flat stones, no two alike, bedded a little into the grass
        l=r.uniform(.26,.60);h=r.uniform(.07,.17);zz=min(z+l,z1);y=yt((z+zz)/2)-.03;t=r.normal()*.035;u=r.normal()*.03;a,b=xb+(-out)*r.uniform(-.06,.05),xf+out*r.uniform(-.03,.07);a,b=min(a,b),max(a,b);B=[(a,z+.01),(b,z+.01+u),(b,zz-.01),(a,zz-.01-u)];T=[(x+r.normal()*.012,y+h+(t if x==b else -t)+r.normal()*.012,q) for x,q in B]
        k.quad(m,*T,n=(0,1,0),col=False,cut=2)
        for e in range(4): p,q=e,(e+1)%4;nn=((B[p][0]+B[q][0])/2-(a+b)/2,0,(B[p][1]+B[q][1])/2-(z+zz)/2);k.quad(m,(B[p][0],y-.02,B[p][1]),(B[q][0],y-.02,B[q][1]),T[q],T[p],n=nn,uv=[(0+z,y),(.4+z,y),(.4+z,y+h),(z,y+h)],col=False,cut=2)
        z=zz+r.uniform(-.005,.05)
def barn():
    clear();k=Kit();X=11.45;Z=7.0;F=2.75;E=7.95;R=12.55;fz=5.45;st='stone_wall';wb='barn_board';PL=F+.70;PT=F+.86;XA,XB=4.6,5.4;rd='barn_red'   # at the lane end the siding stops higher up, front and back
    yt=lambda z:E+(R-E)*(1-abs(z)/Z);zo=Z+.016;full=lambda a:E;op=lambda q:(q[0]-q[1]/2,q[0]+q[1]/2,q[2],q[3])
    # ---------------------------------------------------------------- the stable
    k.quad('dirt_floor',(-X,.04,-Z),(X,.04,-Z),(X,.04,Z),(-X,.04,Z),n=(0,1,0),cut=1);k.wall('x',-Z+.25,.5,-X,X,-.9,F-.055,[],st,'white_stone',ends=False);k.wall('z',-X+.25,.5,-Z,fz,-.9,F-.055,[(-1.0,0,1.0,1.7)],st,'white_stone',ends=False);k.wall('z',X-.25,.5,-Z,fz-.01,-.9,F-.055,[],'white_stone',st,ends=False)
    FD=((-11.05,-8.80,0,2.2),(-7.70,-6.60,0,2.1),(-4.20,-3.10,0,2.1),(-.40,1.0,0,2.15),(2.65,3.75,0,2.1))   # open bay, door, door, open doorway, door
    k.wall('x',fz-.15,.3,-X,4.06,-.9,F-.25,FD,wb,st,reveal='beam',ends=True)
    k.box('white_stone',-X,-.9,fz,-X+.42,F-.3,Z-.06)   # the white end wall comes forward to meet the overhang
    for a,b in((-11.05,-8.80),): k.wall('x',2.4,.06,a-.1,b+.1,0,F-.25,[],'barn_wood','barn_wood',ends=False);k.wall('z',a-.06,.06,2.4,fz-.3,0,F-.25,[],'barn_wood','barn_wood',ends=False);k.wall('z',b+.06,.06,2.4,fz-.3,0,F-.25,[],'barn_wood','barn_wood',ends=False)
    k.wall('z',3.95,.2,-Z+.5,fz-.29,0,F-.25,[(-1.2,-.1,0,2.05)],'barn_wood','barn_wood',reveal='beam',ends=False)
    for a,b,o_ in((-7.70,-6.60,1),(-4.20,-3.10,0),(2.65,3.75,0)):   # dark red doors, one of which opens
        for q in((a-.11,a,.0,2.22),(b,b+.11,.0,2.22),(a-.11,b+.11,2.1,2.24)): k.box(rd,q[0],q[2],fz,q[1],q[3],fz+.04,col=False)
        if not o_:
            k.box('red_door',a,.03,fz-.11,b,2.1,fz-.05)
            for y in(.35,1.15,1.85): k.box(rd,a+.03,y,fz-.05,b-.03,y+.13,fz-.028,col=False)
            k.beam(rd,(a+.1,.5,fz-.036),(b-.1,1.85,fz-.036),.12,.02);k.box('iron',b-.16,1.0,fz-.05,b-.08,1.16,fz-.01,col=False)
    for a,b in((-11.05,-8.80),(-.40,1.0)): [k.box('beam',q[0],q[2],fz-.02,q[1],q[3],fz+.03,col=False) for q in((a-.10,a,0,2.3),(b,b+.10,0,2.3),(a-.10,b+.10,FD[0][3] if a<-9 else 2.15,2.32))]
    for z in(-2.4,1.4):
        k.box('beam',-X+.5,F-.55,z-.12,X-.5,F-.25,z+.12,col=False)
        for x in(-8,-4.6,-1.2,5.9,8.6): k.box('beam',x-.1,0,z-.1,x+.1,F-.5,z+.1)
    for x in(4.16,6.4,9.2,11.1): k.box('beam',x-.11,0,fz-.2,x+.11,F-.25,fz)
    for x in(-9.6,-6.0,-2.0,1.8): k.box('trim',x-.09,-.1,Z-.22,x+.09,F-.3,Z-.04)
    k.box('trim',4.52,-.1,Z-.26,4.74,F-.3,Z-.04);k.box('trim',9.64,-.1,Z-.26,9.86,PL,Z-.04);k.box('trim',11.16,-.1,Z-.26,11.38,PL,Z-.04)   # the white posts at the open bay
    hx0,hx1,hz0,hz1=-10.1,-6.9,-6.4,-5.35   # the stairs come up through here
    for i in range(28):   # the joists stop either side of the stairs, and hang on a beam along each edge of the hole
        x=-X+.4+i*.82;e=fz-.02 if x>XA-.1 else Z-.03
        for a,b in (((-Z+.3,hz0-.09),(hz1+.09,e)) if hx0-.06<x<hx1+.06 else ((-Z+.3,e),)): k.box('beam',x-.05,F-.25,a,x+.05,F-.05,b,col=False,cut=2.5)
    for z in(hz0-.05,hz1+.05): k.box('beam',hx0-.5,F-.27,z-.045,hx1+.5,F-.05,z+.045,col=False,cut=2.5)
    for x in(hx0-.05,hx1+.05): k.box('beam',x-.045,F-.27,hz0,x+.045,F-.05,hz1,col=False)
    for a,b in((-9.6,-7.0),(-6.9,-4.4),(-4.3,-1.6)):   # stall dividers
        k.box('barn_wood',a,.0,-2.4,a+.06,1.35,1.2);k.box('barn_wood',a+.1,.55,-Z+.55,b-.1,.95,-Z+1.05)
    # ---------------------------------------------------------------- loft floor with a stair hole, and the raised deck over the open bay
    for a,b,c,d in((-X,-Z,hx0,Z),(hx1,-Z,XA,Z),(XA,-Z,X,fz),(hx0,-Z,hx1,hz0),(hx0,hz1,hx1,Z)): k.quad('barn_floor',(a,F,b),(c,F,b),(c,F,d),(a,F,d),n=(0,1,0),cut=1);k.quad('barn_floor',(a,F-.05,b),(c,F-.05,b),(c,F-.05,d),(a,F-.05,d),n=(0,-1,0),cut=1.4)
    for p,q,nn in(((hx0,hz0),(hx0,hz1),(1,0,0)),((hx1,hz0),(hx1,hz1),(-1,0,0)),((hx0,hz0),(hx1,hz0),(0,0,1)),((hx0,hz1),(hx1,hz1),(0,0,-1))): k.quad('beam',(p[0],F-.28,p[1]),(q[0],F-.28,q[1]),(q[0],F,q[1]),(p[0],F,p[1]),n=nn,col=False)
    k.quad('barn_floor',(XA,PT,fz),(X,PT,fz),(X,PT,Z),(XA,PT,Z),n=(0,1,0),cut=1);k.quad('barn_wood',(XA,F,fz),(X,F,fz),(X,PT,fz),(XA,PT,fz),n=(0,0,-1),uv=[(XA,0),(X,0),(X,.8),(XA,.8)],cut=1);k.quad('barn_wood',(XA,F,fz),(XA,F,Z),(XA,PT,Z),(XA,PT,fz),n=(-1,0,0),cut=1);k.box('beam',XA-.03,PT-.05,fz-.04,X,PT+.02,fz+.06,col=False)
    k.quad('soffit',(XB,PL,fz),(X,PL,fz),(X,PL,Z),(XB,PL,Z),n=(0,-1,0),uv=[(XB,fz),(X,fz),(X,Z),(XB,Z)],cut=1);k.quad('soffit',(XA,F-.3,fz),(XB,PL,fz),(XB,PL,Z),(XA,F-.3,Z),n=(.6,-.6,0),uv=[(XA,fz),(XB,fz),(XB,Z),(XA,Z)],cut=1)
    k.quad('beam',(XA,F-.3,fz),(X,F-.3,fz),(X,PL,fz),(XA,PL,fz),n=(0,0,1),uv=[(XA,0),(X,0),(X,.9),(XA,.9)],cut=1);k.quad('soffit',(X-.05,F-.34,fz),(X-.05,F-.34,Z),(X-.05,PL,Z),(X-.05,PL,fz),n=(-1,0,0),uv=[(0,fz),(0,Z),(.9,Z),(.9,fz)],cut=1);k.quad('soffit',(XB,F+.5,Z-.02),(X,F+.5,Z-.02),(X,PL,Z-.02),(XB,PL,Z-.02),n=(0,0,-1),col=False)
    k.quad('soffit',(-X,F-.3,fz),(XA,F-.3,fz),(XA,F-.3,Z),(-X,F-.3,Z),n=(0,-1,0),uv=[(-X,fz),(XA,fz),(XA,Z),(-X,Z)],cut=1.2)
    for i in range(13): x=hx0+.22+i*.222;y=.05+(i+1)*(F-.05)/13;k.box('barn_wood',x,y-.04,hz0+.08,x+.25,y,hz1-.05,col=False,along='z')
    for z in(hz0+.06,hz1-.06): k.beam('beam',(hx0+.2,.0,z),(hx1+.1,F-.02,z),.05,.24)
    k.box('white_stone',11.2,-.9,fz-.05,X+.002,F-.055,fz+.004,col=False);k.box('trim',X-.07,-.9,fz-.06,X+.030,PL-.03,fz+.016,col=False)   # the end of the wall, and the board that finishes off the siding
    k.col.append([np.array(p,float) for p in((hx0-.1,0,hz0),(hx0-.1,0,hz1),(hx1,F,hz1),(hx1,F,hz0))])
    k.box('beam',hx0-.05,F,hz1,hx1,F+.95,hz1+.06);k.box('beam',hx0-.08,F,hz0,hx0-.02,F+.95,hz1)
    # ---------------------------------------------------------------- outside: flat white siding with dark red lines at the eave, the corners and the lower edge
    yb=lambda a:F-.35 if a<=XA else PL-.05 if a>=XB else F-.35+(PL-.05-F+.35)*(a-XA)/(XB-XA);W1=(-7.8,.50,4.60,5.75);W2=(7.6,.50,5.0,6.15)
    skin(k,'x',zo,-X,X,yb,full,1,[op(W1),op(W2)],brk=(XA,XB));B1,B2=(-2.9,.50,5.35,6.75),(2.9,.50,5.35,6.75);SL_=(0,.42,9.5,11.0);V1,V2=(3.2,.60,5.2,6.1),(-2.35,.50,4.7,5.6);loE=lambda a:PL-.05;loW=lambda a:F-.35
    skin(k,'z',X+.016,-Z,Z,loE,yt,1,[op(B1),op(B2),op(SL_)],brk=(0,));skin(k,'z',-X-.016,-Z,Z,loW,yt,-1,[op(V1),op(V2),op(SL_)],brk=(0,))
    AX=(-4.65,-2.475,-.30,1.875,4.05);AT=F+3.72;xs=5.05;yb2=lambda a:F-.16 if a<xs else PL-.05   # the four tall doorways over the ramp
    skin(k,'x',-Z-.016,-X,X,yb2,full,-1,[(AX[1],AX[3],F-.17,AT)],brk=(xs,AX[0],AX[4]))
    for a_ in(-Z,Z): k.quad(wb,(X-.05,F-.35,a_),(X+.016,F-.35,a_),(X+.016,PL,a_),(X-.05,PL,a_),n=(0,0,a_),uv=[(0,0),(.06,0),(.06,.9),(0,.9)],col=False)
    k.quad('soffit',(-X-.016,F-.35,-Z),(-X+.05,F-.35,-Z),(-X+.05,F-.35,Z),(-X-.016,F-.35,Z),n=(0,-1,0),col=False);k.quad('soffit',(X-.5,PL-.05,-Z),(X+.016,PL-.05,-Z),(X+.016,PL-.05,Z),(X-.5,PL-.05,Z),n=(0,-1,0),col=False)
    lap(k,'z',X+.002,-Z,fz,-.9,lambda a:PL-.03,1,m='siding',ex=.19)   # whitewashed lap boards below, on the lane end
    # inside: rough boards with the sky between them
    for a0,a1,y0,o in((-X,XA,F,[op(W1)]),(XA,X,PT,[op(W2)])): boards(k,'x',Z,a0,a1,y0,full,1,o,mo=None)
    boards(k,'x',-Z,-X,X,F,full,-1,[(AX[1],AX[3],F-.2,AT)],mo=None);boards(k,'z',X,-Z,Z,F,yt,1,[op(B1),op(B2),op(SL_)],mo=None);boards(k,'z',-X,-Z,Z,F,yt,-1,[op(V1),op(V2),op(SL_)],mo=None)
    for q,at,ax,sd in((W1,zo,'x',1),(W2,zo,'x',1),(B1,X+.016,'z',1),(B2,X+.016,'z',1),(SL_,X+.016,'z',1),(V1,-X-.016,'z',-1),(V2,-X-.016,'z',-1),(SL_,-X-.016,'z',-1)): louvre(k,ax,at,*q,sd)
    TR=lambda a0,y0,a1,y1,d=.05:k.box(rd,a0,y0,Z+.012,a1,y1,Z+d,col=False);TB=lambda a0,y0,a1,y1,d=.05:k.box(rd,a0,y0,-Z-d,a1,y1,-Z-.012,col=False)
    TR(-X-.03,F-.41,XA+.02,F-.30);TR(XB-.02,PL-.11,X+.03,PL);k.beam(rd,(XA,F-.355,Z+.031),(XB,PL-.055,Z+.031),.038,.11);TR(-X-.03,E-.15,X+.03,E-.02)
    k.box(rd,-X-.05,F-.41,Z-.03,-X+.10,E,Z+.05,col=False);k.box(rd,X-.10,PL-.11,Z-.03,X+.05,E,Z+.05,col=False);k.box(rd,X-.03,F-.41,Z-.03,X+.05,PL,Z+.05,col=False)
    k.box(rd,-X-.05,F-.38,-Z-.05,-X+.10,E,-Z+.05,col=False);k.box(rd,X-.30,-.9,-Z-.055,X+.055,E,-Z+.05,col=False)   # the heavy corner at the lane end
    for c in(-3.4,1.4):   # the tall doors in front: a thin outline, a heavy head, rounded panels, a middle line and a rail
        w,y0,ye=.76,F-.30,E-.62
        for q in((c-w,y0,c-w+.065,ye),(c+w-.065,y0,c+w,ye),(c-w-.07,ye,c+w+.07,ye+.16)): TR(*q,.055)
        TR(c-.022,y0,c+.022,ye-.1,.036);TR(c-w,y0+(ye-y0)*.47,c+w,y0+(ye-y0)*.47+.045,.036)
        for h in(-1,1):   # dark corners that leave a round-headed panel
            m=c+h*w/2;r=w/2-.03;V=[(m+r*math.cos(t),ye-.40+(.34)*math.sin(t)) for t in np.linspace(0,math.pi,13)]
            for p,q in zip(V[:-1],V[1:]): k.quad(rd,(p[0],p[1],Z+.03),(q[0],q[1],Z+.03),(q[0],ye+.01,Z+.03),(p[0],ye+.01,Z+.03),n=(0,0,1),col=False,cut=3)
            for t in(-1,1): k.quad(rd,(m+t*r,ye-.40,Z+.03),(m+t*w/2,ye-.40,Z+.03),(m+t*w/2,ye+.01,Z+.03),(m+t*r,ye+.01,Z+.03),n=(0,0,1),col=False,cut=3)
    # ---------------------------------------------------------------- the hill side: four round-headed doorways in a dark red frame, a white panel over them
    TB(AX[0]-.20,AT-.02,AX[4]+.20,AT+.26);TB(AX[0]-.20,F-.2,AX[0]+.14,E-.1);TB(AX[4]-.14,F-.2,AX[4]+.20,E-.1);TB(-X-.03,E-.17,X+.03,E-.02)
    for i in(0,3): arch(k,rd,AX[i],AX[i+1],F-.1,AT-.06,-Z-.012,-1,w=.15,rise=.80,top=AT)
    for x in(AX[1],AX[3]): TB(x-.13,F-.15,x+.13,AT,.06)
    for a,b in((AX[3]+1.05,AX[3]+1.86),(AX[0]+.32,AX[0]+1.13)):   # a small door cut in the first and the last
        arch(k,rd,a,b,F,F+1.78,-Z-.014,-1,w=.075,rise=.33,d=.045)
        for y in(.5,1.3): k.box('iron',a+.08,F+y,-Z-.05,a+.48,F+y+.05,-Z-.03,col=False)
    for a,b in((AX[0]+.15,AX[0]+1.1),(AX[3]+.15,AX[3]+1.1)): [k.box('iron',a,F+y,-Z-.045,b,F+y+.05,-Z-.02,col=False) for y in(.42,2.6)]
    gy=.78   # down at ground level by the lane: one narrow arch with a white panel over it, then a wide pair
    lap(k,'x',-Z-.002,xs,X-.30,-.9,lambda a:PL-.05,-1,m='barn_board',ex=4.)
    TB(xs,PL-.22,X,PL+.02,.075);TB(10.12,gy-.4,10.32,PL-.05,.06);TB(xs,gy-.4,xs+.16,PL-.05,.06)
    arch(k,rd,10.28,X-.26,gy-.4,gy+1.72,-Z-.014,-1,w=.10,rise=.36,top=gy+1.86);k.box('siding',10.36,gy+1.90,-Z-.05,X-.34,PL-.26,-Z-.02,col=False)
    for a,b in((xs+.14,7.66),(7.60,10.16)):
        arch(k,rd,a,b,gy-.4,PL-.24,-Z-.014,-1,w=.14,rise=.82,top=PL-.2)
        for y in(gy+.35,gy+1.45): k.box('iron',b-.95 if b<9 else a+.16,y,-Z-.05,b-.16 if b<9 else a+.95,y+.055,-Z-.02,col=False)
    for x in np.arange(xs+.5,10.0,.48): k.box('soot',x-.004,gy-.3,-Z-.022,x+.004,PL-.3,-Z-.016,col=False)
    k.box('soot',6.35,gy,-Z-.03,6.56,gy+.26,-Z-.02,col=False);k.beam('grey_wood',(8.5,gy-.02,-Z-.62),(7.35,gy+1.95,-Z-.10),.10,.09);k.beam('grey_wood',(8.62,gy-.02,-Z-.60),(7.52,gy+1.75,-Z-.10),.09,.05)
    # ---------------------------------------------------------------- the ramp: laid stone both sides, a few white boards along the edge nearest the lane
    a,b,c,d=BANK;yr=lambda z:float(np.interp(z+BZ0,*BK))-BY0;za,zb=c-BZ0+.1,d-BZ0
    drywall(k,a-BX0,a-BX0+.40,za,zb,lambda z:float(height(a-.35,z+BZ0))-BY0-.35,lambda z:yr(z)+.06,seed=5,out=-1);drywall(k,b-BX0-.40,b-BX0,za,zb,lambda z:float(height(b+.35,z+BZ0))-BY0-.35,lambda z:yr(z)+.06,seed=9,out=1)
    for xf,(z0,z1) in((b-BX0-.62,(-12.9,-8.0)),(a-BX0+.62,(-10.6,-8.0))):
        n=max(1,round((z1-z0)/2.45))
        for i in range(n+1): z=z0+(z1-z0)*i/n;k.box('trim_peel',xf-.06,yr(z)-.4,z-.06,xf+.06,yr(z)+1.16,z+.06)
        for i in range(n):
            p,q=z0+(z1-z0)*i/n,z0+(z1-z0)*(i+1)/n
            for h in(.30,.66,1.02): k.beam('trim_peel',(xf+.075,yr(p)+h,p-.08),(xf+.075,yr(q)+h,q+.08),.025,.15)
        k.col.append([np.array(p,float) for p in((xf,yr(z0),z0),(xf,yr(z1),z1),(xf,yr(z1)+1.3,z1),(xf,yr(z0)+1.3,z0))])
    k.box('lime_stone',AX[0]-.3,F-.5,-Z-.42,AX[4]+.0,F-.005,-Z+.02)   # the sill you step over
    # ---------------------------------------------------------------- a round metal ventilator on the ridge, with a finial, and lightning rods
    def ring(y0,y1,r0,r1,m='roof',n=16):
        for i in range(n): t,u=i/n*math.tau,(i+1)/n*math.tau;k.quad(m,(r0*math.cos(t),y0,r0*math.sin(t)),(r0*math.cos(u),y0,r0*math.sin(u)),(r1*math.cos(u),y1,r1*math.sin(u)),(r1*math.cos(t),y1,r1*math.sin(t)),n=(math.cos((t+u)/2),(r0-r1)*.8,math.sin((t+u)/2)),uv=[(i/n*2,y0),((i+1)/n*2,y0),((i+1)/n*2,y1),(i/n*2,y1)],col=False,cut=3)
    ring(R-.3,R+.62,.34,.34);ring(R-.12,R-.02,.40,.38);ring(R+.56,R+.70,.34,.60);ring(R+.70,R+.78,.60,.58);ring(R+.78,R+1.02,.58,.16);ring(R+1.02,R+1.70,.10,.035);ring(R+1.34,R+1.42,.06,.12);ring(R+1.42,R+1.52,.12,.05);ring(R+1.70,R+2.25,.03,.012)
    for x in(-X+.6,X-.6): k.box('iron',x-.012,R,-.012,x+.012,R+1.35,.012,col=False);k.box('iron',x-.04,R+.85,-.04,x+.04,R+.93,.04,col=False)
    # concrete apron along the front, broken at the far end
    r_=np.random.default_rng(4)
    for i in range(9): x0=-X-.6+i*2.72;k.box('concrete',x0+.015,-.5,Z-.5,x0+2.705,.06+r_.uniform(-.02,.02),Z+2.9+r_.uniform(-.12,.12),cut=1.2)
    k.quad('dirt_floor',(-X,.05,fz),(X,.05,fz),(X,.05,Z-.45),(-X,.05,Z-.45),n=(0,1,0),col=False,cut=1)
    # ---------------------------------------------------------------- the frame
    zk=3.0
    for x in(-11.2,-6.7,-3.0,2.6,6.7,11.2):
        for z in(-6.78,-zk,zk,6.78): k.box('beam',x-.12,PT if z>6 and x>XA else F,z-.12,x+.12,(E if abs(z)>5 else yt(z)-.35),z+.12)
        k.beam('beam',(x,7.35,-6.85),(x,7.35,6.85),.2,.24);k.beam('beam',(x,9.8,-zk),(x,9.8,zk),.16,.2)
        for s in(1,-1): k.beam('beam',(x,6.0,s*zk),(x,7.25,s*(zk+1.25)),.1,.12);k.beam('beam',(x,6.0,s*zk),(x,7.25,s*(zk-1.25)),.1,.12);k.beam('beam',(x,6.1,s*6.78),(x,7.25,s*5.6),.1,.12)
    for z in(-zk,zk): k.beam('beam',(-X,yt(z)-.32,z),(X,yt(z)-.32,z),.18,.22)
    for z in(-6.78,6.78): k.beam('beam',(-X,E-.32,z),(X,E-.32,z),.18,.22)
    for i in range(20):
        x=-X+.3+i*1.14
        for s in(1,-1): k.beam('beam',(x,E-.12,s*Z),(x,R-.12,0),.07,.12)
    for y in(4.3,6.55):
        for z in(-6.93,6.93):
            for a_,b_ in(((-X,X),) if z>0 else((-X,AX[1]-.06),(AX[3]+.06,X))): k.box('beam',a_,y-.05,z-.05,b_,y+.05,z+.05,col=False)
    for y in(4.25,7.1):
        for x in(-X+.07,X-.07): k.box('beam',x-.05,y-.05,-Z,x+.05,y+.05,Z,col=False)
    k.beam('iron',(-X+.4,R-.75,0),(X-.4,R-.75,0),.07,.12)   # hay track
    gable(k,-X,X,E,R,Z,.45,.4,rib=.7);k.box('beam',X-.35,F+1.5,-.3,X-.25,F+1.62,.3)
    for i in range(13): x=-X+1.0+i*1.62;k.box('iron',x-.02,E+.18,-Z+.15,x+.02,E+.38,-Z+.28,col=False)   # snow guards
    export(OUT+'barn.glb',k.bake('Barn',OUT,rays=16,dist=3.2,floor=.12,cells=([-4.,4.05],[2.6],[-7.05,0.])))
def shed():
    clear();k=Kit();b='brick_wall';k.box('concrete',-3.7,-.3,-2.4,3.7,.08,2.4,cut=1);E,R=2.35,4.35
    wy0,wy1,ww=1.40,1.98,.56;yr=lambda z:E+(R-E)*(1-abs(z)/2.4)-.03   # the lane gable, with its window in the middle
    k.wall('x',2.28,.24,-.5,3.7,.08,E,[],b,b);k.wall('x',-2.28,.24,-.5,3.7,.08,E,[(-.18,.58,.08,2.02),(1.4,2.1,1.1,1.8)],b,b,reveal='old_wood');k.wall('z',3.58,.24,-2.4,2.4,.08,E,[(-ww/2,ww/2,wy0,wy1)],None,b,reveal='old_wood',ends=False)
    skin(k,'z',3.70,-2.4,2.4,lambda a:-.02,yr,1,[(-ww/2,ww/2,wy0,wy1)],m='spring_brick',brk=(0,),uvf=lambda z,y:(2.4-z,y+1.0),cut=.9);k.box('lime_stone',3.66,-.35,-2.43,3.75,.12,2.43)
    k.window('z',3.58,.24,0,ww,wy0,wy1,bars=(2,1),sill='trim_peel')
    for q in((-ww/2-.10,wy0-.02,-ww/2,wy1+.02),(ww/2,wy0-.02,ww/2+.10,wy1+.02),(-ww/2-.12,wy1,ww/2+.15,wy1+.11),(-ww/2-.16,wy0-.13,ww/2+.15,wy0)): k.box('trim_peel',3.68,q[1],q[0],3.745,q[3],q[2],col=False)
    k.quad(b,(3.46,E-.02,-2.4),(3.46,E-.02,2.4),(3.46,R-.02,.001),(3.46,R-.02,-.001),n=(-1,0,0),col=False);k.wall('z',-.38,.24,-2.4,2.4,.08,E,[(-.2,.72,.08,2.06)],b,b);k.casing('z',-.38,.24,.26,.92,.08,1.98,'old_wood');k.window('x',-2.28,.24,1.75,.7,1.1,1.8,out=-1,bars=(2,1))
    yt=lambda z:E+(R-E)*(1-abs(z)/2.4)
    for x,s in((-3.7,-1),): boards(k,'z',x,-2.4,2.4,E-.2,yt,s,mo='grey_wood',mi='grey_wood',w=.16)
    boards(k,'z',-.4,-2.4,2.4,E,yt,-1,mo='grey_wood',mi='grey_wood',w=.16,slit=False)
    for z in(-2.25,2.25): k.box('trim',-3.62,.08,z-.07,-3.48,E,z+.07);k.box('beam',-3.7,E-.14,z-.06,-.4,E,z+.06,col=False)
    for z,s in((2.25,1),(-2.25,-1)):   # white lattice filling the upper corners of the bay
        for x0,d in((-3.48,1),(-.52,-1)):
            L=1.02;k.beam('trim',(x0,E-.14-L,z),(x0+d*L*.92,E-.14,z),.03,.06)
            for i in range(1,11):
                t=i/11*L;k.beam('trim',(x0+d*t*.92,E-.14,z+.008),(x0+d*.0,E-.14-t,z+.008),.008,.028)
                q=t/L;k.beam('trim',(x0,E-.14-t,z-.006),(x0+d*(L-t)*.46,E-.14-t+(L-t)*.5,z-.006),.008,.028);k.beam('trim',(x0+d*t*.92,E-.14,z-.006),(x0+d*(t+(L-t)*.0+0)*.92-d*t*.46,E-.14-t*.5,z-.006),.008,.028) if i%2 else None
    k.box('brick_wall',-3.4,-.35,-3.05,-.30,.20,-2.78);k.box('brick_wall',.72,-.35,-3.05,3.7,.20,-2.78);k.box('flag',-.30,-.35,-3.05,.72,.06,-2.40)
    for q in((-.30,.06,-.18,2.14),(.58,.06,.70,2.14),(-.30,2.02,.70,2.16)): k.box('trim_peel',q[0],q[1],-2.44,q[2],q[3],-2.40,col=False)   # the door on the far side, set deep, with the pump beside it
    k.box('grey_wood',.86,.34,-2.72,1.95,.40,-2.44,col=False);[k.box('grey_wood',x,.0,-2.68,x+.05,.34,-2.48,col=False) for x in(.94,1.82)]
    for i in range(7): x=-3.5+i*1.15;[k.beam('grey_wood',(x,E,s*2.4),(x,R-.05,0),.05,.1) for s in(1,-1)]
    gable(k,-3.7,3.7,E,R,2.4,.3,.25,m='roof_tin',rib=.6,under='grey_wood',tr='trim_peel');export(OUT+'shed.glb',k.bake('Shed',OUT,rays=20))
BX=3.2/28
def gablehouse(n,X,Z,E,R,porch,chimney,ell):
    """The little white house from the lane: three tall sash windows in a peeling clapboard gable, a two-pane attic light, red tin roof. Front faces +x."""
    k=Kit();r=np.random.default_rng(len(n));sl=(R-E)/Z;yt=lambda z:E+(R-E)*(1-abs(z)/Z);w,y0,y1=.80,.86,2.86;WN=[-Z*.49,0.,Z*.49];AT=(0.,.54,E+(R-E)*.34,E+(R-E)*.34+.82)
    def face(sd,ops):   # clapboards, one at a time, each lapped over the next
        x=sd*X
        for i in range(int((R+.7)/BX)+1):
            a,b=-.7+i*BX,-.7+(i+1)*BX;a=round(a/BX)*BX;b=a+BX;hw=lambda y:Z if y<=E else max(0.,(R-y)/sl)
            za,zb=hw(a),hw(b)
            if za<.02: break
            seg=[(-1.,1.)]
            for c,ww,o0,o1 in ops:
                if a+BX*.5>o0-.12 and a+BX*.5<o1+.10:
                    ns=[]
                    for u,v in seg:
                        l,h=(c-ww/2-.115)/za,(c+ww/2+.115)/za
                        if h<=u or l>=v: ns.append((u,v));continue
                        if l>u: ns.append((u,l))
                        if h<v: ns.append((h,v))
                    seg=ns
            t=.016;j=r.uniform(-.002,.003)
            for u,v in seg:
                p,q=u*za,v*za;p2,q2=(u*zb if abs(u)==1 else p),(v*zb if abs(v)==1 else q);p2=max(-zb,min(zb,p2));q2=max(-zb,min(zb,q2))
                uv=[(sd*-p,a),(sd*-q,a),(sd*-q2,b),(sd*-p2,b)];k.quad('clap',(x+sd*(t+j),a,p),(x+sd*(t+j),a,q),(x+sd*.002,b,q2),(x+sd*.002,b,p2),n=(sd,.1,0),uv=uv,col=False,cut=.9);k.quad('soot',(x+sd*(t+j),a,p),(x+sd*(t+j),a,q),(x,a,q),(x,a,p),n=(0,-1,0),col=False,cut=3)
        k.col.append([np.array(v_,float) for v_ in((x,-.7,-Z),(x,-.7,Z),(x,E+.4,Z),(x,E+.4,-Z))])
    front=[(c,w,y0,y1) for c in WN]+[(AT[0],AT[1],AT[2],AT[3])];face(1,front)
    back=[(c,w,y0,y1) for c in(-Z*.45,)] if not chimney else [(-1.15,.42,AT[2],AT[3]-.1)];face(-1,back)
    def cas(sd,c,ww,a,b,g='sage',s_=.11):
        x=sd*X;D=lambda z0,ya,z1,yb,d0,d1,m:k.box(m,x+sd*d0,ya,z0,x+sd*d1,yb,z1,col=False)
        D(c-ww/2-s_,a-.02,c-ww/2,b+.02,-.06,.032,g);D(c+ww/2,a-.02,c+ww/2+s_,b+.02,-.06,.032,g);D(c-ww/2-s_-.03,b,c+ww/2+s_+.03,b+.13,-.06,.04,g);D(c-ww/2-s_-.04,a-.075,c+ww/2+s_+.04,a,-.06,.075,g)
    def sash(sd,c,ww,a,b,nx,ny,d=.012,glass=True,gone=()):
        x=sd*X;f=.042;m='trim_peel';D=lambda z0,ya,z1,yb:k.box(m,x+sd*(d-.032),ya,z0,x+sd*d,yb,z1,col=False);z0,z1=c-ww/2,c+ww/2
        D(z0,a,z0+f,b);D(z1-f,a,z1,b);D(z0,a,z1,a+f*1.2);D(z0,b-f,z1,b)
        for i in range(1,nx): q=z0+f+(ww-2*f)*i/nx;D(q-.010,a+f,q+.010,b-f)
        for j in range(1,ny): q=a+f+(b-a-2*f)*j/ny;D(z0+f,q-.010,z1-f,q+.010)
        for i in range(nx):
            for j in range(ny):
                if (i,j) in gone: continue
                zz0,zz1=z0+f+(ww-2*f)*i/nx,z0+f+(ww-2*f)*(i+1)/nx;yy0,yy1=a+f+(b-a-2*f)*j/ny,a+f+(b-a-2*f)*(j+1)/ny;xx=x+sd*(d-.018);k.quad('pane',(xx,yy0,zz0),(xx,yy0,zz1),(xx,yy1,zz1),(xx,yy1,zz0),n=(sd,0,0),col=False,cut=9)
    ym=(y0+y1)/2
    for i,c in enumerate(WN):
        cas(1,c,w,y0,y1);sash(1,c,w,ym-.02,y1,3,3,.0,gone={(0,0)} if i==2 else ())
        if i!=1: sash(1,c,w,y0,ym+.02,3,3,-.035,gone={(1,0),(2,1)} if i==2 else {(0,2)})
        k.box('trim_peel',X-.35,y0-.05,c-w/2-.05,X-.03,y0,c+w/2+.05)   # inner sill, wide enough for a cat
    cas(1,*AT,s_=.085);sash(1,AT[0],AT[1],AT[2],AT[3],2,1,.0,gone={(0,0),(1,0)})
    if chimney:
        c,ww,a,b=back[0];cas(-1,c,ww,a,b,'trim',.07);sash(-1,c,ww,a,b,2,2,.0)
        k.box('brick_wall',-X-.62,-.7,-.34,-X-.02,1.7,.34);k.box('brick_wall',-X-.52,1.7,-.27,-X-.02,R+1.05,.27,col=False);k.box('brick_wall',-X-.57,R+.86,-.32,-X+.03,R+.98,.32,col=False)
    else: cas(-1,back[0][0],w,y0,y1);sash(-1,back[0][0],w,ym-.02,y1,3,3);sash(-1,back[0][0],w,y0,ym+.02,3,3,-.035)
    # corner boards and frieze
    for x in(X,-X):
        for z in(Z,-Z): s1,s2=np.sign(x),np.sign(z);k.box('sage',x-s1*.01,-.7,z-s2*.12,x+s1*.034,E+.05,z+s2*.02,col=False);k.box('sage',x-s1*.12,-.7,z-s2*.01,x+s1*.03,E,z+s2*.034,col=False)
    k.box('stone_wall',-X+.02,-1.2,-Z+.03,X-.02,-.02,Z-.03,cut=1)
    # the lane side: dark boards at the corner, a sheet of grey metal over the old door, a gap, then white boards
    zs=Z;B=lambda a,b,y,mo,gap=.008,ww=.2:boards(k,'x',zs,a,b,-.55,lambda q:y,1,mo=mo,mi='soot',w=ww,gap=gap,slit=False)
    B(X-.62,X-.03,E,'grey_wood');k.box('sheet',X-2.02,-.1,zs+.02,X-.58,E-.12,zs+.045);k.box('sheet',X-1.32,-.1,zs+.045,X-1.29,E-.12,zs+.06,col=False);k.box('iron',X-2.4,E-.1,zs+.02,X-.4,E-.04,zs+.09,col=False)
    B(X-2.0,X-.62,E,'grey_wood');k.box('soot',X-2.42,-.1,zs-.05,X-2.0,E-.15,zs-.03);B(-X+.03,X-2.42,E,'barn_white');k.box('beam',X-2.44,-.3,zs-.06,X-1.98,-.1,zs+.02)
    boards(k,'x',-zs,-X+.03,X-.03,-.55,lambda q:E,-1,mo='barn_white',mi='soot',w=.2,slit=False)
    # dark inside, so the windows are holes
    for q in((( -X+.05,0,-Z+.05),(X-.05,0,-Z+.05),(X-.05,0,Z-.05),(-X+.05,0,Z-.05)),):
        k.quad('barn_floor',*q,n=(0,1,0),cut=1)
    k.quad('soot',(X-2.2,0,-Z+.05),(X-2.2,0,Z-.05),(X-2.2,E+1.5,Z-.05),(X-2.2,E+1.5,-Z+.05),n=(1,0,0),cut=1.5)
    for s_ in(1,-1): k.quad('soot',(X-2.2,0,s_*(Z-.05)),(X-.02,0,s_*(Z-.05)),(X-.02,E,s_*(Z-.05)),(X-2.2,E,s_*(Z-.05)),n=(0,0,-s_),col=False,cut=1.5)
    # roof, its far slope run on over a low porch
    L=math.hypot(Z+.28,(Z+.28)*sl);xo=.22
    def slope(s_,x0,x1,zz,y_e,ztop,ytop,m='roof_tin'):
        W=x1-x0;l=math.hypot(zz-ztop,ytop-y_e);k.quad(m,(x0,y_e+.05,s_*zz),(x1,y_e+.05,s_*zz),(x1,ytop+.05,s_*ztop),(x0,ytop+.05,s_*ztop),n=(0,1,s_*.5),uv=[(0,0),(W,0),(W,l),(0,l)],cut=1.2);k.quad('grey_wood',(x0,y_e,s_*zz),(x1,y_e,s_*zz),(x1,ytop,s_*ztop),(x0,ytop,s_*ztop),n=(0,-1,-s_*.5),col=False,cut=1.6)
        for i in range(int(W/.32)+1): x=x0+min(i*.32,W);k.beam(m,(x,y_e+.056,s_*zz),(x,ytop+.056,s_*ztop),.02,.018)
    ye=E-sl*.28
    for s_ in(1,-1): slope(s_,-X-xo,X+xo,Z+.28,ye,0,R)
    k.beam('roof_tin',(-X-xo,R+.07,0),(X+xo,R+.07,0),.24,.045)
    for sd in(1,-1):
        for s_ in(1,-1): k.beam('trim_peel',(sd*(X+xo),ye-.045,s_*(Z+.28)),(sd*(X+xo),R-.045,0),.03,.15);k.beam('trim_peel',(sd*(X+.035),ye+.08,s_*(Z+.12)),(sd*(X+.035),R-.13,0),.03,.12)
    if porch:
        x0,x1=-X-xo,X-2.3;zo=Z+2.0;yo=ye-.62;slope(1,x0,x1,zo,yo,Z+.2,ye-.02);k.box('porch_floor',x0+.2,-.25,Z,x1-.1,-.05,zo-.15,along='z')
        for x in(x0+.3,(x0+x1)/2,x1-.2): k.box('trim_peel',x-.05,-.3,zo-.3,x+.05,yo+.02,zo-.2)
        k.box('trim_peel',x0+.2,yo-.13,zo-.3,x1-.1,yo+.02,zo-.2,col=False);k.box('old_wood',-X+1.4,-.05,Z+.02,-X+2.3,1.95,Z+.06)
    if ell:
        a0,a1,zb=-1.9,.9,-Z-2.3;xm=(a0+a1)/2;eh=2.3;k.wall('z',a0,.12,zb,-Z,-.8,eh,[],'soot','barn_white');k.wall('z',a1,.12,zb,-Z,-.8,eh,[(-Z-1.5,-Z-.9,.9,1.8)],'barn_white','soot');k.window('z',a1,.12,-Z-1.2,.6,.9,1.8,bars=(2,2));k.wall('x',zb,.12,a0,a1,-.8,eh,[],'soot','barn_white');k.quad('barn_white',(a0,eh,zb-.06),(a1,eh,zb-.06),(xm+.001,3.6,zb-.06),(xm-.001,3.6,zb-.06),n=(0,0,-1),col=False)
        for s_ in(1,-1):
            xe=xm+s_*1.62
            for n_,d_,m in((1,.04,'roof_tin'),(-1,0,'grey_wood')): k.quad(m,(xe,2.1+d_,zb-.2),(xe,2.1+d_,-Z+.3),(xm,3.65+d_,-Z+.3),(xm,3.65+d_,zb-.2),n=(s_*.5*n_,n_,0),uv=[(0,0),(2.8,0),(2.8,2.2),(0,2.2)],col=n_>0)
    q=k.bake(n,OUT,rays=14,dist=1.8);q[-1].name=n+'Body-colonly';return q
def lap(k,ax,at,a0,a1,y0,top,side,ops=(),m='siding',ex=.114,low=None):
    """White lap siding, board by board, on a wall along x or z. top(a) gives the upper edge."""
    P=(lambda a,y,o:(a,y,at+side*o)) if ax=='x' else (lambda a,y,o:(at+side*o,y,a));N=(0,.1,side) if ax=='x' else (side,.1,0);r=np.random.default_rng(int(abs(at)*31+a1*7)+3);y=y0;ym=max(top(a) for a in np.linspace(a0,a1,41))
    while y<ym-.02:
        b=y+ex;A=np.linspace(a0,a1,161);ok=[a for a in A if top(a)>=y+ex*.4]
        if ok:
            l,h=min(ok),max(ok);seg=[(l,h)]
            for o in ops:
                if o[2]-.02<y+ex*.5<o[3]+.02:
                    n=[]
                    for u,v in seg:
                        if o[1]<=u or o[0]>=v: n.append((u,v));continue
                        if o[0]>u: n.append((u,o[0]))
                        if o[1]<v: n.append((o[1],v))
                    seg=n
            j=r.uniform(-.0015,.002)
            for u,v in seg: k.quad(m,P(u,y,.017+j),P(v,y,.017+j),P(v,b,.003),P(u,b,.003),n=N,uv=[(u,y),(v,y),(v,b),(u,b)],col=False,cut=1.1);k.quad('soot',P(u,y,.017+j),P(v,y,.017+j),P(v,y,0),P(u,y,0),n=(0,-1,0),col=False,cut=4)
        y=b
    k.col.append([np.array(v_,float) for v_ in(P(a0,y0,0),P(a1,y0,0),P(a1,min(top(a1)+.3,ym),0),P(a0,min(top(a0)+.3,ym),0))])
def cottage():
    """The house at the end of the lane: long, low and white, one porch across the front, a lower wing on the right. The porch faces +z."""
    k=Kit();r=np.random.default_rng(17);X0,X1,XW=-4.5,4.93,8.74;Zf,Zb=2.2,-4.2;ZR=-1.0;E,R=2.75,5.35;zp=4.15;ye=2.14;w3=lambda c,w,a,b:(c-w/2,c+w/2,a,b)
    WN=[(-2.52,.88,.98,2.10),(.93,.88,.98,2.10),(3.66,.88,.98,2.10)];DR=[-.28,2.5];op=[w3(c,w+.2,a-.08,b+.12) for c,w,a,b in WN]+[(c-.55,c+.55,-.1,2.17) for c in DR]
    gt=lambda z:E+(R-E)*(1-abs(z-ZR)/3.2)
    lap(k,'x',Zf,X0,X1,-.02,lambda a:2.62,1,op);lap(k,'x',Zb,X0,X1,-.35,lambda a:E,-1,[w3(-2.4,.8,.9,2.0),w3(2.6,.8,.9,2.0)])
    lap(k,'z',X0,Zb,Zf,-.35,gt,-1,[(.62,1.10,3.35,4.15)]);lap(k,'z',X1,Zb,Zf,2.2,gt,1)
    # wing
    wt=lambda z:2.52+.55*(1-abs(z-.45)/1.75);lap(k,'x',Zf,X1,XW,-.35,lambda a:2.5,1,[(6.42,7.26,.98,2.06)]);lap(k,'x',-1.3,X1,XW,-.35,lambda a:2.5,-1);lap(k,'z',XW,-1.3,Zf,-.35,wt,1)
    k.box('soot',X0+.03,-.3,Zb+.03,X1-.03,2.6,Zf-.55,col=False,cut=3);k.box('soot',X1,-.3,-1.25,XW-.03,2.4,Zf-.5,col=False,cut=3)
    k.box('concrete',X0-.02,-.8,Zb-.02,X1,-.3,Zf-.02,cut=1.5);k.box('concrete',X1,-.8,-1.32,XW+.02,-.3,Zf+.0,cut=1.5)
    def tr(a0,y0,a1,y1,d0,d1,m='trim',z=Zf): k.box(m,a0,y0,z+d0,a1,y1,z+d1,col=False)
    for c,w,a,b in WN:   # nine panes in a deep white frame, a blind behind
        for q in((c-w/2-.1,a-.08,c-w/2,b+.12),(c+w/2,a-.08,c+w/2+.1,b+.12),(c-w/2-.1,b,c+w/2+.1,b+.12),(c-w/2-.13,a-.10,c+w/2+.13,a)): tr(q[0],q[1],q[2],q[3],-.04,.045)
        for q in((c-w/2,a,c-w/2+.045,b),(c+w/2-.045,a,c+w/2,b),(c-w/2,a,c+w/2,a+.05),(c-w/2,b-.045,c+w/2,b)): tr(*q,-.03,.012)
        for i in(1,2): x=c-w/2+w*i/3;tr(x-.011,a,x+.011,b,-.024,.004);y=a+(b-a)*i/3;tr(c-w/2,y-.011,c+w/2,y+.011,-.024,.004)
        k.quad('pane',(c-w/2,a,Zf-.012),(c+w/2,a,Zf-.012),(c+w/2,b,Zf-.012),(c-w/2,b,Zf-.012),n=(0,0,1),col=False,cut=9);k.quad('blind',(c-w/2,a,Zf-.10),(c+w/2,a,Zf-.10),(c+w/2,b,Zf-.10),(c-w/2,b,Zf-.10),n=(0,0,1),col=False)
    for i,c in enumerate(DR):
        for q in((c-.55,0,c-.43,2.15),(c+.43,0,c+.55,2.15),(c-.55,2.05,c+.55,2.17)): tr(*q,-.04,.045)
        k.box('cot_door',c-.43,.02,Zf-.06,c+.43,2.05,Zf-.015);a,b,w=1.16,1.94,.62   # half glass, half panel
        for q in((c-w/2-.03,a-.03,c-w/2,b+.03),(c+w/2,a-.03,c+w/2+.03,b+.03),(c-w/2,b,c+w/2,b+.03),(c-w/2,a-.03,c+w/2,a)): tr(*q,-.02,.004,'cot_door')
        k.quad('blind',(c-w/2,a,Zf-.0135),(c+w/2,a,Zf-.0135),(c+w/2,b,Zf-.0135),(c-w/2,b,Zf-.0135),n=(0,0,1),col=False);k.quad('pane',(c-w/2,a,Zf-.008),(c+w/2,a,Zf-.008),(c+w/2,b,Zf-.008),(c-w/2,b,Zf-.008),n=(0,0,1),col=False,cut=9)
        for q in(1,2): x=c-w/2+w*q/3;tr(x-.010,a,x+.010,b,-.012,.002,'cot_door')
        for q in(1,2): y=a+(b-a)*q/3;tr(c-w/2,y-.010,c+w/2,y+.010,-.012,.002,'cot_door')
        for q in((c-.31,.24,c+.31,.27),(c-.31,.99,c+.31,1.02),(c-.31,.24,c-.28,1.02),(c+.28,.24,c+.31,1.02)): tr(*q,-.018,-.004,'cot_door')
        k.box('brass',c+.34 if i else c-.38,1.00,Zf-.015,c+.38 if i else c-.34,1.07,Zf+.045,col=False)
    # the storm door standing open beside the first, and a louvred shutter leaned by it
    k.box('trim',-.80,.03,Zf+.01,-.745,2.05,Zf+.10,col=False);k.box('trim',-.835,.03,Zf+.01,-.81,2.05,Zf+.14,col=False)
    k.box('siding',-1.60,.02,Zf+.03,-.88,1.52,Zf+.065,col=False)
    for i in range(16): y=.12+i*.088;k.beam('trim',(-1.55,y,Zf+.07),(-.93,y,Zf+.07),.012,.05)
    for q in((-1.62,.0,-1.55,1.54),(-.93,.0,-.86,1.54),(-1.62,1.47,-.86,1.54),(-1.62,.74,-.86,.80)): tr(*q,.05,.085)
    # the red board with the yellow star
    k.box('sign_red',-1.88,1.70,Zf+.02,-.84,2.06,Zf+.045,col=False);star(k,'sign_star',(-1.36,1.88,Zf),.155,.047,'z',1,.018)
    # wing window: one over one, dark, with a sill deep enough for a cat
    c,w,a,b=6.84,.72,1.03,2.0
    for q in((c-w/2-.09,a-.09,c-w/2,b+.09),(c+w/2,a-.09,c+w/2+.09,b+.09),(c-w/2-.09,b,c+w/2+.09,b+.09),(c-w/2-.12,a-.09,c+w/2+.12,a)): tr(*q,-.05,.045)
    for q in((c-w/2,1.50,c+w/2,1.54),(c-w/2,a,c-w/2+.035,b),(c+w/2-.035,a,c+w/2,b),(c-w/2,b-.035,c+w/2,b)): tr(*q,-.03,.0)
    k.quad('pane',(c-w/2,1.52,Zf-.015),(c+w/2,1.52,Zf-.015),(c+w/2,b,Zf-.015),(c-w/2,b,Zf-.015),n=(0,0,1),col=False,cut=9);k.box('trim',c-w/2-.05,a-.04,Zf-.42,c+w/2+.05,a,Zf-.02)
    for z,x0,x1 in((Zf,X0,X1),): tr(X1-.07,-.35,X1+.07,2.6,.0,.05);tr(XW-.11,-.35,XW+.02,2.5,.0,.05);tr(X0-.02,-.3,X0+.10,2.6,.0,.05)
    for x,s_ in((X0,-1),(XW,1)): k.box('trim',x-(.0 if s_>0 else .04),-.35,Zf-.12,x+(.04 if s_>0 else .0),2.55,Zf+.03,col=False)
    # attic light beside the chimney, and the chimney
    for q in((.62,3.35,.68,4.15),(1.04,3.35,1.10,4.15),(.62,4.09,1.10,4.15),(.62,3.35,1.10,3.41),(.62,3.73,1.10,3.77),(.85,3.35,.87,4.15)): k.box('trim',X0-.04,q[1],q[0],X0+.02,q[3],q[2],col=False)
    k.quad('pane',(X0-.005,3.4,.66),(X0-.005,3.4,1.06),(X0-.005,4.1,1.06),(X0-.005,4.1,.66),n=(-1,0,0),col=False,cut=9);k.quad('soot',(X0+.03,3.4,.62),(X0+.03,3.4,1.1),(X0+.03,4.15,1.1),(X0+.03,4.15,.62),n=(-1,0,0),col=False)
    k.box('brick_wall',X0-.60,-.8,-1.35,X0-.02,1.9,-.65);k.box('brick_wall',X0-.50,1.9,-1.25,X0-.02,R+.75,-.75,col=False);k.box('brick_wall',X0-.56,R+.55,-1.31,X0+.04,R+.68,-.69,col=False);k.box('brick_wall',X1-.9,R-.5,-1.25,X1-.4,R+.75,-.75,col=False);k.box('brick_wall',X1-.96,R+.55,-1.31,X1-.34,R+.68,-.69,col=False)
    # porch
    k.box('concrete',X0-.05,-.75,Zf,4.45,.0,zp-.12,cut=.9);k.box('grey_wood',-3.5,.0,zp-.40,-1.15,.045,zp-.14,col=False)
    for x in(-1.59,1.36,4.17): k.box('post_dark',x-.055,-.1,zp-.32,x+.055,ye+.10,zp-.21)
    k.box('trim',X0-.06,-.1,zp-.36,X0+.10,ye+.10,zp-.20);k.box('gutter',X0-.12,.1,zp-.18,X0-.05,ye,zp-.10,col=False)
    k.box('trim',X0-.05,ye-.02,zp-.33,4.5,ye+.13,zp-.2,col=False);k.box('iron',X0-.32,ye-.03,zp-.02,4.62,ye+.09,zp+.10,col=False)
    k.quad('beadboard',(X0,2.50,Zf),(4.5,2.50,Zf),(4.5,ye+.1,zp-.2),(X0,ye+.1,zp-.2),n=(0,-1,0),uv=[(X0,0),(4.5,0),(4.5,1.8),(X0,1.8)],col=False)
    for q in((X0,Zf,X0,zp-.3),): k.quad('siding',(q[0],ye+.1,q[1]),(q[2],ye+.1,q[3]),(q[2],ye+.12,q[3]),(q[0],2.62,q[1]),n=(-1,0,0),col=False)
    k.box('brass',2.98,1.86,Zf+.03,3.08,1.90,Zf+.10,col=False);k.box('trim',2.96,1.72,Zf+.02,3.10,2.02,Zf+.04,col=False)   # the lamp
    # roofs
    def slope(x0,x1,z0,y0,z1,y1,m='roof_tin'):
        W=x1-x0;l=math.hypot(z1-z0,y1-y0);n=(0,abs(z1-z0),math.copysign(abs(y1-y0),z0-z1));k.quad(m,(x0,y0+.05,z0),(x1,y0+.05,z0),(x1,y1+.05,z1),(x0,y1+.05,z1),n=n,uv=[(0,0),(W,0),(W,l),(0,l)],cut=1.3);k.quad('grey_wood',(x0,y0,z0),(x1,y0,z0),(x1,y1,z1),(x0,y1,z1),n=tuple(-v for v in n),col=False,cut=1.8)
        for i in range(int(W/.36)+1): x=x0+min(i*.36,W);k.beam(m,(x,y0+.056,z0),(x,y1+.056,z1),.02,.018)
    a0,a1=X0-.28,X1+.2;slope(a0,a1,Zf+.05,E-.04,ZR,R);slope(a0,4.62,zp+.06,ye+.09,Zf-.05,E-.01);slope(a0,a1,Zb-.3,E-.24,ZR,R);k.beam('roof_tin',(a0,R+.07,ZR),(a1,R+.07,ZR),.24,.045)
    for x in(a0,a1):
        for z,y in((Zf+.05,E-.04),(Zb-.3,E-.24)): k.beam('trim',(x,y-.05,z),(x,R-.05,ZR),.03,.16)
    k.beam('trim',(a0,ye+.02,zp+.04),(a0,E-.08,Zf-.02),.03,.14);b0,b1=X1-.02,XW+.18;slope(b0,b1,Zf+.12,2.50,.45,3.08);slope(b0,b1,-1.45,2.42,.45,3.08)
    for z,y in((Zf+.12,2.50),(-1.45,2.42)): k.beam('trim',(b1,y-.04,z),(b1,3.04,.45),.03,.12)
    # what has collected along the front of it: an old sash leaned up, a tyre bed
    for q in((4.74,-.32,5.56,-.27),(4.74,.62,5.56,.67),(4.74,-.32,4.80,.67),(5.50,-.32,5.56,.67),(4.74,.18,5.56,.22)): k.box('trim',q[0],q[1],Zf+.16-(q[1]+.32)*.12,q[2],q[3],Zf+.20-(q[1]+.32)*.12,col=False)
    q=k.bake('Cottage',OUT,rays=14,dist=1.8);q[-1].name='CottageBody-colonly';return q
def treehouse():
    """The cabin in the trees: a dark board box on posts, a little deck under the long end of its roof, a climbing wall up to that deck on the side by the spruce, and a swing beam run out past the spruce, to the left as you look from the patio."""
    k=Kit();H=2.4;X0,X1,XD,Z=-1.75,1.25,2.35,1.38;E=H+1.95;R=H+2.95;c='cabin';full=lambda a:E;yt=lambda z:E+(R-E)*(1-abs(z)/Z);r=np.random.default_rng(6)
    for x in(X0+.12,1.15,XD-.1):
        for z in(-Z+.12,Z-.12): k.box('beam',x-.085,-.7,z-.085,x+.085,H-.02,z+.085)
    for z in(-Z+.12,Z-.12): k.box('beam',X0,H-.24,z-.045,XD,H-.05,z+.045,col=False);k.beam('beam',(X0+.12,1.15,z),(-.85,H-.2,z),.09,.11);k.beam('beam',(1.15,1.25,z),(.25,H-.2,z),.09,.11)
    for x in(X0+.12,1.15,XD-.1): k.beam('beam',(x,1.15,-Z+.12),(x,H-.2,-.35),.09,.11)
    for i in range(20): x=X0+.02+i*.205;k.box('old_wood',x,H-.05,-Z,x+.19,H,Z,along='z',cut=1.4)
    W1,W2=(-.95,-.25,H+.85,H+1.45),(-.55,.05,H+.85,H+1.4)
    boards(k,'x',Z,X0,X1,H-.06,full,1,[W1],mo=c,mi='old_wood',w=.17,slit=False,gap=.006);boards(k,'x',-Z,X0,X1,H-.06,full,-1,mo=c,mi='old_wood',w=.17,slit=False,gap=.006);boards(k,'z',X0,-Z,Z,H-.06,yt,-1,[W2],mo=c,mi='old_wood',w=.17,slit=False,gap=.006);boards(k,'z',X1,-Z,Z,H-.06,yt,1,[(-.42,.36,H-.1,H+1.66)],mo=c,mi='old_wood',w=.17,slit=False,gap=.006)
    for q,ax,at,sd in((W1,'x',Z,1),(W2,'z',X0,-1)):
        for e in((q[0]-.07,q[0],q[2]-.07,q[3]+.07),(q[1],q[1]+.07,q[2]-.07,q[3]+.07),(q[0],q[1],q[3],q[3]+.07),(q[0],q[1],q[2]-.07,q[2])): k.tb(ax,'post_dark',*e,*sorted((at-sd*.02,at+sd*.045)))
        k.tb(ax,'egg_foam',q[0],q[1],q[2],q[3],*sorted((at-sd*.03,at-sd*.06)))   # foam nailed over it from inside
    for e in((-.50,-.42,H,H+1.74),(.36,.44,H,H+1.74),(-.50,.44,H+1.66,H+1.74)): k.box('post_dark',X1-.03,e[2],e[0],X1+.05,e[3],e[1],col=False)
    for x in(X0,X1):
        for z in(-Z,Z): k.box('post_dark',x-.05,H-.1,z-.05,x+.05,E,z+.05,col=False)
    gable(k,X0,XD+.15,E,R,Z,.30,.22,m='roof_tin',rib=.4,under='old_wood')
    for z in(-Z+.10,Z-.10):   # the deck: two posts carry the roof, rails on two sides, open where the wall comes up
        k.box('beam',XD-.15,H,z-.045,XD-.05,E+.05,z+.045,col=False);k.beam(c,(X1,H+.92,z),(XD-.05,H+.92,z),.05,.09);k.beam(c,(X1,H+.50,z),(XD-.05,H+.50,z),.03,.09);k.col.append([np.array(p,float) for p in((X1,H,z),(XD,H,z),(XD,H+1,z),(X1,H+1,z))])
    k.col.append([np.array(p,float) for p in((XD+.02,H,-Z),(XD+.02,H,Z),(XD+.02,H+1,Z),(XD+.02,H+1,-Z))])   # nobody walks off the edge by accident
    a,b=(XD+.02,H-.01),(XD+1.02,-.12);L=math.hypot(b[0]-a[0],b[1]-a[1]);ux,uy=(b[0]-a[0])/L,(b[1]-a[1])/L;nx,ny=-uy,ux;w=1.16   # the climbing wall
    P=lambda t,z,o=0.:(a[0]+ux*t+nx*o,a[1]+uy*t+ny*o,z)
    for i in range(2):
        t0,t1=L*i/2+.004,L*(i+1)/2-.004
        k.quad('climb_ply',P(t0,-w,.02),P(t0,w,.02),P(t1,w,.02),P(t1,-w,.02),n=(nx,ny,0),uv=[(t0,0),(t0,2*w),(t1,2*w),(t1,0)],cut=.8);k.quad('climb_ply',P(t0,-w,0),P(t0,w,0),P(t1,w,0),P(t1,-w,0),n=(-nx,-ny,0),uv=[(t0,0),(t0,2*w),(t1,2*w),(t1,0)],col=False,cut=.8)
    for z in(-w,0,w): k.beam('beam',P(0,z,-.05),P(L,z,-.05),.05,.10)
    k.quad('beam',P(L/2-.05,-w,.008),P(L/2-.05,w,.008),P(L/2+.05,w,.008),P(L/2+.05,-w,.008),n=(nx,ny,0),col=False)   # a batten behind the joint, or daylight shows through it
    for z in(-w,w): k.quad('beam',P(0,z,0),P(L,z,0),P(L,z,.02),P(0,z,.02),n=(0,0,z),col=False)
    HC=('hold_red','hold_blue','hold_yellow','hold_green');n=0   # holds: lumps of cast resin, bolted on, the lower ones worn pale
    for row in range(8):
        for col_ in range(4):
            t=L-.22-row*.285+r.normal()*.05;z=-.82+col_*.55+(.27 if row%2 else 0)-.06+r.normal()*.05
            if t<.1 or abs(z)>1.05 or r.random()<.12: continue
            m=HC[n%4];n+=1;s1,s2,s3=r.uniform(.045,.085),r.uniform(.04,.07),r.uniform(.035,.065);ang=r.uniform(0,6.28);ring=[(math.cos(ang+q*math.tau/7),math.sin(ang+q*math.tau/7)) for q in range(7)];lo=[P(t+s2*v*1.15,z+s1*u*1.15,.018) for u,v in ring];hi=[P(t+s2*v*.62-.012,z+s1*u*.62,.02+s3*r.uniform(.8,1.1)) for u,v in ring];top=P(t-.02,z,.02+s3*1.12)
            for q in range(7): p_=(q+1)%7;k.quad(m,lo[q],lo[p_],hi[p_],hi[q],n=tuple(np.array(hi[q])+np.array(hi[p_])-2*np.array(P(t,z,.02))),col=False,cut=3);k.quad(m,hi[q],hi[p_],top,top,n=(nx,ny,0),col=False,cut=3)
    bz,by,bx=5.75,2.42,.15   # the swing beam and its A-frame
    k.beam('beam',(bx,by,Z-.10),(bx,by,bz+.12),.13,.15)
    for s_ in(1,-1): k.beam('beam',(bx,by+.10,bz),(bx+s_*1.35,-.5,bz+.10),.11,.11);k.col.append([np.array(p,float) for p in((bx+s_*1.35-.1,-.3,bz+.1),(bx+s_*1.35+.1,-.3,bz+.1),(bx+s_*.3+.1,2.,bz),(bx+s_*.3-.1,2.,bz))])
    k.beam('beam',(bx-.82,1.05,bz+.05),(bx+.82,1.05,bz+.05),.05,.10)
    for z in(2.15,2.65,3.35,3.85,4.55,5.05): k.box('iron',bx-.02,by-.11,z-.02,bx+.02,by-.06,z+.02,col=False)
    q=k.bake('Treehouse',OUT,rays=14);q[-1].name='TreehouseBody-colonly';return q
def shelter():
    """Six posts and a rusty roof behind the house, open on every side. Origin in the middle; the ground falls away to the right, so the posts get longer."""
    k=Kit();X,Z,E,R=2.55,3.62,2.35,3.45
    for x in(-X,X):
        for z in(-Z+.12,0,Z-.12):
            k.box('old_wood',x-.085,-1.6,z-.085,x+.085,E,z+.085)
            for s_ in(1,-1):
                if abs(z+s_*.7)<Z: k.beam('old_wood',(x,E-.78,z),(x,E-.06,z+s_*.72),.07,.09)
        k.box('old_wood',x-.05,E-.02,-Z-.1,x+.05,E+.16,Z+.1,col=False)
    for z in(-Z+.12,0,Z-.12): k.box('old_wood',-X-.05,E-.02,z-.04,X+.05,E+.13,z+.04,col=False);k.beam('old_wood',(0,E+.1,z),(0,R-.1,z),.08,.08)
    y=E+.17;rr=R+.12;L=math.hypot(X+.45,rr-y+.2)
    for s_ in(1,-1):
        xo=s_*(X+.45);yo=y-.45*(rr-y)/X
        for n_,d_,m in((1,.05,'roof_tin'),(-1,0,'old_wood')): k.quad(m,(xo,yo+d_,-Z-.4),(xo,yo+d_,Z+.4),(0,rr+d_,Z+.4),(0,rr+d_,-Z-.4),n=(s_*.5*n_,n_,0),uv=[(0,0),(2*Z+.8,0),(2*Z+.8,L),(0,L)],col=n_>0,cut=1.3)
        for i in range(20): z=-Z-.4+i*(2*Z+.8)/19;k.beam('roof_tin',(xo,yo+.06,z),(0,rr+.06,z),.02,.02)
        for i in range(9): z=-Z-.1+i*(2*Z+.2)/8;k.beam('old_wood',(xo,yo-.05,z),(0,rr-.05,z),.05,.09)
    k.beam('roof_tin',(0,rr+.07,-Z-.4),(0,rr+.07,Z+.4),.24,.04);q=k.bake('Shelter',OUT,rays=12);q[-1].name='ShelterBody-colonly';return q
def doghouse():
    k=Kit();X,Z,E,R=.48,.62,.62,.98;yt=lambda x:E+(R-E)*(1-abs(x)/X)
    boards(k,'z',X,-Z,Z,.04,lambda a:E,1,mo='barn_white',mi='soot',w=.155,slit=False);boards(k,'z',-X,-Z,Z,.04,lambda a:E,-1,mo='barn_white',mi='soot',w=.155,slit=False);boards(k,'x',-Z,-X,X,.04,yt,-1,mo='barn_white',mi='soot',w=.16,slit=False);boards(k,'x',Z,-X,X,.04,yt,1,[(-.20,.20,.0,.58)],mo='barn_white',mi='soot',w=.08,slit=False)
    k.box('old_wood',-X,-.3,-Z,X,.06,Z)
    for s_ in(1,-1):
        for n_,d_,m in((1,.03,'roof_tin'),(-1,0,'old_wood')): k.quad(m,(s_*(X+.12),E-.09+d_,-Z-.1),(s_*(X+.12),E-.09+d_,Z+.16),(0,R+d_,Z+.16),(0,R+d_,-Z-.1),n=(s_*.5*n_,n_,0),col=n_>0)
    k.box('sign_red',-.17,.64,Z+.02,.17,.75,Z+.035,col=False);q=k.bake('Doghouse',OUT,rays=10);q[-1].name='DoghouseBody-colonly';return q
def whiteshed():
    """The old frame building by the kennel. Three tall sashes in a peeling gable toward the road, two small windows over the dog run at the back, a door in the long side toward the yard with laid stone steps up to it. Front faces +x, the yard is +z."""
    k=Kit();r=np.random.default_rng(5);X,Z,E,R=4.7,3.5,2.5,4.4;sl=(R-E)/Z;yt=lambda z:E+(R-E)*(1-abs(z)/Z);w,y0,y1=.82,.50,2.38;WN=[-Z*.50,0.,Z*.50];AT=(0.,.54,3.05,3.78);BW=[(-Z*.46,.80,.72,2.02),(Z*.44,.62,1.10,1.94)];DX,DW,DH=.45,.92,1.98
    def face(sd,ops):   # clapboards, one at a time, each lapped over the next
        x=sd*X
        for i in range(int((R+.9)/BX)+1):
            a=round((-.9+i*BX)/BX)*BX;b=a+BX;hw=lambda y:Z if y<=E else max(0.,(R-y)/sl);za,zb=hw(a),hw(b)
            if za<.02: break
            seg=[(-1.,1.)]
            for c,ww,o0,o1 in ops:
                if a+BX*.5>o0-.12 and a+BX*.5<o1+.10:
                    ns=[]
                    for u,v in seg:
                        l,h=(c-ww/2-.115)/za,(c+ww/2+.115)/za
                        if h<=u or l>=v: ns.append((u,v));continue
                        if l>u: ns.append((u,l))
                        if h<v: ns.append((h,v))
                    seg=ns
            t=.016;j=r.uniform(-.002,.003)
            for u,v in seg:
                p,q=u*za,v*za;p2,q2=(u*zb if abs(u)==1 else p),(v*zb if abs(v)==1 else q);p2=max(-zb,min(zb,p2));q2=max(-zb,min(zb,q2));uv=[(sd*-p,a),(sd*-q,a),(sd*-q2,b),(sd*-p2,b)]
                k.quad('clap',(x+sd*(t+j),a,p),(x+sd*(t+j),a,q),(x+sd*.002,b,q2),(x+sd*.002,b,p2),n=(sd,.1,0),uv=uv,col=False,cut=.9);k.quad('soot',(x+sd*(t+j),a,p),(x+sd*(t+j),a,q),(x,a,q),(x,a,p),n=(0,-1,0),col=False,cut=3)
        k.col.append([np.array(v_,float) for v_ in((x,-.9,-Z),(x,-.9,Z),(x,E+.4,Z),(x,E+.4,-Z))])
    face(1,[(c,w,y0,y1) for c in WN]+[AT]);face(-1,BW)
    def cas(sd,c,ww,a,b,g='sage',s_=.11):
        x=sd*X;D=lambda z0,ya,z1,yb,d0,d1,m:k.box(m,x+sd*d0,ya,z0,x+sd*d1,yb,z1,col=False)
        D(c-ww/2-s_,a-.02,c-ww/2,b+.02,-.12,.032,g);D(c+ww/2,a-.02,c+ww/2+s_,b+.02,-.12,.032,g);D(c-ww/2-s_-.03,b,c+ww/2+s_+.03,b+.13,-.12,.04,g);D(c-ww/2-s_-.04,a-.075,c+ww/2+s_+.04,a,-.12,.075,g)
    def sash(sd,c,ww,a,b,nx,ny,d=.012,gone=()):
        x=sd*X;f=.042;m='trim_peel';D=lambda z0,ya,z1,yb:k.box(m,x+sd*(d-.032),ya,z0,x+sd*d,yb,z1,col=False);z0,z1=c-ww/2,c+ww/2
        D(z0,a,z0+f,b);D(z1-f,a,z1,b);D(z0,a,z1,a+f*1.2);D(z0,b-f,z1,b)
        for i in range(1,nx): q=z0+f+(ww-2*f)*i/nx;D(q-.010,a+f,q+.010,b-f)
        for j in range(1,ny): q=a+f+(b-a-2*f)*j/ny;D(z0+f,q-.010,z1-f,q+.010)
        for i in range(nx):
            for j in range(ny):
                if (i,j) in gone: continue
                zz0,zz1=z0+f+(ww-2*f)*i/nx,z0+f+(ww-2*f)*(i+1)/nx;yy0,yy1=a+f+(b-a-2*f)*j/ny,a+f+(b-a-2*f)*(j+1)/ny;xx=x+sd*(d-.018);k.quad('pane',(xx,yy0,zz0),(xx,yy0,zz1),(xx,yy1,zz1),(xx,yy1,zz0),n=(sd,0,0),col=False,cut=9)
    ym=(y0+y1)/2
    for i,c in enumerate(WN): cas(1,c,w,y0,y1);sash(1,c,w,ym-.02,y1,3,3,.0,gone={(0,0)} if i==2 else ());sash(1,c,w,y0,ym+.02,3,3,-.035,gone={(1,0),(2,1)} if i==2 else {(0,2)})
    cas(1,AT[0],AT[1],AT[2],AT[3],s_=.085);sash(1,*AT,2,1,.0,gone={(0,0),(1,0)});c,ww,a,b=BW[0];cas(-1,c,ww,a,b);sash(-1,c,ww,(a+b)/2-.02,b,3,2);sash(-1,c,ww,a,(a+b)/2+.02,3,2,-.035);c,ww,a,b=BW[1];cas(-1,c,ww,a,b);sash(-1,c,ww,a,b,2,2)
    for x in(X,-X):
        for z in(Z,-Z): s1,s2=np.sign(x),np.sign(z);k.box('sage',x-s1*.01,-.9,z-s2*.12,x+s1*.034,E+.05,z+s2*.02,col=False);k.box('sage',x-s1*.12,-.9,z-s2*.01,x+s1*.03,E,z+s2*.034,col=False)
    k.box('stone_wall',-X+.02,-1.7,-Z+.03,X-.02,-.03,Z-.03,cut=1)
    # the yard side: big sheets of white metal over the old boards, a dark post, the door just left of it
    d0,d1=DX-DW/2,DX+DW/2;top=lambda q:E
    boards(k,'x',Z,-X+.03,X-.03,-.75,top,1,[(d0-.02,d1+.02,-.1,DH+.02)],mo='grey_wood',mi=None,w=.2,gap=.008,slit=False) if 0 else None
    k.wall('x',Z-.01,.02,-X+.03,X-.03,-.75,E,[(d0,d1,0,DH)],'grey_wood',None,ends=False)
    for a,b in((-X+.14,-2.95),(-2.93,-1.55),(-1.53,d0-.10),(d1+.10,2.12),(2.62,3.95)): k.box('sheet',a,-.42,Z+.012,b,E-.08,Z+.030,col=False,along='y')
    k.box('sheet',d0-.10,DH+.10,Z+.012,d1+.10,E-.08,Z+.030,col=False);k.box('beam',2.16,-.75,Z-.02,2.42,E,Z+.09);k.box('soot',2.42,-.4,Z+.002,2.62,E-.1,Z+.006,col=False)
    for q in((d0-.10,d0,-.02,DH+.02),(d1,d1+.10,-.02,DH+.02),(d0-.10,d1+.10,DH,DH+.10)): k.box('trim_peel',q[0],q[2],Z-.14,q[1],q[3],Z+.05,col=False)
    k.wall('x',-Z+.01,.02,-X+.03,X-.03,-.75,E,[],None,'barn_white',ends=False)
    # inside: studs, boards, a plank floor, open rafters
    m='barn_wood';op=[(c-w/2,c+w/2,y0,y1) for c in WN]+[(AT[0]-AT[1]/2,AT[0]+AT[1]/2,AT[2],AT[3])];ob=[(c-ww/2,c+ww/2,a,b) for c,ww,a,b in BW]
    for at,o_,nn in((X-.12,op,-1),(-X+.12,ob,1)):
        N=(nn,0,0);A=sorted({-Z+.1,Z-.1,0.,*[v for q in o_ for v in q[:2]]})
        for a,b in zip(A[:-1],A[1:]):
            ys=[(0.,None)]
            for q in sorted([q for q in o_ if q[0]<(a+b)/2<q[1]],key=lambda q:q[2]): ys[-1]=(ys[-1][0],q[2]);ys.append((q[3],None))
            for u,v in ys: ta,tb=(yt(a)-.05,yt(b)-.05) if v is None else (v,v);k.quad(m,(at,u,a),(at,u,b),(at,tb,b),(at,ta,a),n=N,uv=[(u,a),(u,b),(tb,b),(ta,a)])
    k.wall('x',Z-.13,.02,-X+.1,X-.1,0,E,[(d0,d1,0,DH)],None,m,ends=False);k.wall('x',-Z+.13,.02,-X+.1,X-.1,0,E,[],m,None,ends=False);k.quad('barn_floor',(-X,0,-Z),(X,0,-Z),(X,0,Z),(-X,0,Z),n=(0,1,0),cut=.9)
    for i in range(9):
        x=-X+.35+i*1.0
        for s_ in(1,-1):
            k.beam('beam',(x,E-.10,s_*(Z-.02)),(x,R-.08,0),.05,.13)
            if s_<0 or not d0-.1<x<d1+.1: k.box('beam',x-.04,0,s_*(Z-.20)-.05,x+.04,E,s_*(Z-.20)+.05,col=False)
        k.box('beam',x+.03,E-.06,-Z+.1,x+.08,E+.08,Z-.1,col=False) if i%2 else None
    # roof
    def slope(s_,x0,x1,zz,y_e,ztop,ytop,m='roof_tin'):
        W=x1-x0;l=math.hypot(zz-ztop,ytop-y_e);k.quad(m,(x0,y_e+.05,s_*zz),(x1,y_e+.05,s_*zz),(x1,ytop+.05,s_*ztop),(x0,ytop+.05,s_*ztop),n=(0,1,s_*.5),uv=[(0,0),(W,0),(W,l),(0,l)],cut=1.2);k.quad('grey_wood',(x0,y_e,s_*zz),(x1,y_e,s_*zz),(x1,ytop,s_*ztop),(x0,ytop,s_*ztop),n=(0,-1,-s_*.5),col=False,cut=1.6)
        for i in range(int(W/.32)+1): x=x0+min(i*.32,W);k.beam(m,(x,y_e+.056,s_*zz),(x,ytop+.056,s_*ztop),.02,.018)
    xo=.26;ye=E-sl*.32
    for s_ in(1,-1): slope(s_,-X-xo,X+xo,Z+.32,ye,0,R)
    k.beam('roof_tin',(-X-xo,R+.07,0),(X+xo,R+.07,0),.24,.045)
    for sd in(1,-1):
        for s_ in(1,-1): k.beam('trim_peel',(sd*(X+xo),ye-.045,s_*(Z+.32)),(sd*(X+xo),R-.045,0),.03,.15);k.beam('trim_peel',(sd*(X+.035),ye+.08,s_*(Z+.14)),(sd*(X+.035),R-.13,0),.03,.12)
    # laid stone steps at the back corner, up to a ledge that runs along to the door
    k.box('dry_stone',-3.35,-1.2,Z-.02,1.35,-.05,Z+1.02,cut=.7)
    for i in range(3): k.box('dry_stone',-3.35-.34*(i+1),-1.2,Z+.02,-3.35-.34*i,-.05-.155*(i+1),Z+1.0,cut=.6,col=False)
    k.col.append([np.array(p,float) for p in((-4.55,-.56,Z),(-4.55,-.56,Z+1.02),(-3.33,-.05,Z+1.02),(-3.33,-.05,Z))]);k.col.append([np.array(p,float) for p in((d0,-.05,Z+.1),(d1,-.05,Z+.1),(d1,.0,Z-.06),(d0,.0,Z-.06))])
    for i in range(11):   # edge stones
        x=-3.3+i*.43;l=r.uniform(.30,.44);h=r.uniform(.05,.10);k.box('dry_stone',x,-.12,Z+.86+r.uniform(-.03,.03),x+l,-.05+h*.5,Z+1.06+r.uniform(-.03,.04),col=False)
    q=k.bake('Wagon',OUT,rays=14,dist=1.8);q[-1].name='WagonBody-colonly';return q
def deerstand():
    """A ladder stand strapped to a trunk, facing the house. The trunk is at the origin; the seat looks along +z."""
    k=Kit();H=3.6;r=.36;g='green_paint'
    for x in(-.27,.27): k.beam(g,(x,-.1,1.55),(x,H,.98),.045,.045);k.beam(g,(x,H,.36),(x,H,1.0),.045,.045);k.beam(g,(x,H+.02,.36),(x,H+1.25,.36),.04,.04);k.beam(g,(x,H+.92,.36),(x,H+.92,1.0),.035,.035);k.beam(g,(x,H+.02,1.0),(x,H+.92,1.0),.035,.035)
    for i in range(11): t=(i+.6)/11.2;k.beam(g,(-.27,-.1+(H+.1)*t,1.55-.57*t),(.27,-.1+(H+.1)*t,1.55-.57*t),.035,.035)
    for i in range(7): z=.38+i*.10;k.box('mossy',-.29,H+.01,z,.29,H+.035,z+.075,col=False)
    for i in range(3): k.box('old_wood',-.30,H+.42,.37+i*.095,.30,H+.45,.37+i*.095+.08,col=False)
    k.beam(g,(-.27,H+.92,1.0),(.27,H+.92,1.0),.05,.05);k.beam('soot',(-.27,H+.5,.36),(-.27,H+.5,-.36),.012,.04);k.beam('soot',(.27,H+.5,.36),(.27,H+.5,-.36),.012,.04);k.beam('soot',(-.27,H+.5,-.37),(.27,H+.5,-.37),.012,.04)
    k.beam(g,(0,1.75,1.24),(0,1.75,.30),.035,.035)   # the brace against the trunk
    for a,b in(((-.30,1.0),(.30,1.0)),((.30,1.0),(.30,1.5)),((.30,1.5),(-.30,1.5)),((-.30,1.5),(-.30,1.0))): k.col.append([np.array(p,float) for p in((a[0],-.3,a[1]),(b[0],-.3,b[1]),(b[0],3.4,b[1]),(a[0],3.4,a[1]))])   # enough to stop you, no more
    q=k.bake('Stand',OUT,rays=8);q[-1].name='StandBody-colonly'
    return q
def smokehouse():
    """The brick smokehouse by the big tree: soft red brick, a red roof with the ridge running away from the house, rows of little air holes, one low door toward the house (-x)."""
    k=Kit();X,Z,E,R=2.15,2.1,2.2,3.55;wb='red_brick';yt=lambda z:E+(R-E)*(1-abs(z)/Z);full=lambda a:E;dz,dw,dh=.35,.84,1.82;r=np.random.default_rng(3)
    k.box('dry_stone',-X-.04,-1.2,-Z-.04,X+.04,.05,Z+.04,cut=1);O=[(dz-dw/2,dz+dw/2,.05,dh)]
    uvf=lambda a,y:(a,y)
    skin(k,'z',-X,-Z,Z,lambda a:-.02,yt,-1,O,m=wb,brk=(0,),uvf=uvf);skin(k,'z',X,-Z,Z,lambda a:-.02,yt,1,[(-.16,.16,2.45,2.8)],m=wb,brk=(0,),uvf=uvf);skin(k,'x',Z,-X,X,lambda a:-.02,full,1,m=wb,uvf=uvf);skin(k,'x',-Z,-X,X,lambda a:-.02,full,-1,m=wb,uvf=uvf)
    t=.22;I='smoke_brick'
    for at,sd,o_ in((-X+t,1,O),(X-t,-1,[])):
        A=sorted({-Z+t,0.,Z-t,*[v for q in o_ for v in q[:2]]})
        for a,b in zip(A[:-1],A[1:]): u=dh if any(q[0]<(a+b)/2<q[1] for q in o_) else .05;k.quad(I,(at,u,a),(at,u,b),(at,yt(b)-.04,b),(at,yt(a)-.04,a),n=(sd,0,0))
    for at,sd in((Z-t,-1),(-Z+t,1)): k.quad(I,(-X+t,.05,at),(X-t,.05,at),(X-t,E,at),(-X+t,E,at),n=(0,0,sd))
    for p,q,nn in(((dz-dw/2,.05),(dz-dw/2,dh),(0,0,1)),((dz+dw/2,.05),(dz+dw/2,dh),(0,0,-1)),((dz-dw/2,dh),(dz+dw/2,dh),(0,-1,0))): k.quad(wb,(-X,p[1],p[0]),(-X,q[1],q[0]),(-X+t,q[1],q[0]),(-X+t,p[1],p[0]),n=nn)
    for side in(0,1,2):   # air holes, a brick left out every so often, in two rows
        for j,y in enumerate((1.55,1.95)):
            for i in range(5):
                a=-1.5+i*.72+(.36 if j else 0)
                if side==0: k.box('soot',a-.05,y,Z-.004,a+.05,y+.075,Z+.006,col=False)
                elif side==1: k.box('soot',a-.05,y,-Z-.006,a+.05,y+.075,-Z+.004,col=False)
                else: k.box('soot',X-.004,y,a-.05,X+.006,y+.075,a+.05,col=False)
    k.quad('dirt_floor',(-X,.055,-Z),(X,.055,-Z),(X,.055,Z),(-X,.055,Z),n=(0,1,0),cut=.8);k.box('post_dark',-X-.02,dh,dz-dw/2-.16,-X+.10,dh+.13,dz+dw/2+.16,col=False)
    for q in((dz-dw/2-.07,.0,dz-dw/2,dh),(dz+dw/2,.0,dz+dw/2+.07,dh)): k.box('barn_red',-X-.03,q[1],q[0],-X+.05,q[3],q[2],col=False)
    for z in(-1.25,0.,1.25): k.box('post_dark',-X+.05,2.02,z-.04,X-.05,2.10,z+.04,col=False)   # rails the hooks hang from
    for z in(-1.25,0.,1.25):
        for i in range(6):
            x=-1.7+i*.68
            for a,b in(((x,2.02,z),(x,1.95,z)),((x,1.95,z),(x+.035,1.92,z)),((x+.035,1.92,z),(x+.045,1.96,z))): k.beam('iron',a,b,.010,.010)
    for i in range(2): k.box('flag',-X-.34-.32*i,-.9,dz-.56,-X-.02-.32*i,-.03-.16*i,dz+.56,cut=.6)
    k.col.append([np.array(p,float) for p in((-X-.95,-.40,dz-.56),(-X-.95,-.40,dz+.56),(-X+.05,.058,dz+.56),(-X+.05,.058,dz-.56))]);k.box('soot',-.55,.056,-.5,.55,.11,.5,col=False)   # a burned patch in the middle of the floor
    for i in range(7): x=-X+.1+i*.66;[k.beam('post_dark',(x,E-.05,s*Z),(x,R-.08,0),.05,.09) for s in(1,-1)]
    gable(k,-X,X,E,R,Z,.26,.24,m='roof',rib=.45,under='post_dark',tr='barn_red');q=k.bake('Smoke',OUT,rays=16,dist=1.8);q[-1].name='SmokeBody-colonly';return q
def outb():
    clear();o=whiteshed()+cottage()+treehouse()+deerstand()+smokehouse()+shelter()+doghouse();export(OUT+'outbuildings.glb',o)
for f in(sys.argv[1:] or['barn','shed','outb']): globals()[f]()
