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
def barn():
    clear();k=Kit();X=11;Z=6.4;F=2.75;E=7.2;R=11.6;fz=4.4;st='stone_wall';wb='barn_board';PL=F+.60;PT=F+.80;XA,XB=4.6,5.4   # the lane-end corner of the front is cut up, so the loft has a raised deck behind it
    # stable
    k.quad('dirt_floor',(-X,.04,-Z),(X,.04,-Z),(X,.04,Z),(-X,.04,Z),n=(0,1,0),cut=1);k.wall('x',-Z+.25,.5,-X,X,-.6,F-.25,[],st,st);k.wall('z',-X+.25,.5,-Z,fz,-.6,F-.25,[(-1.0,0,1.0,1.7)],st,'white_stone');k.wall('z',X-.25,.5,-Z,fz,-.6,F-.25,[],'white_stone',st)
    k.wall('x',fz-.15,.3,-X,2.72,-.6,F-.25,[(-6.6,-5.4,0,2.1),(-9.4,-8.6,1.0,1.8),(-3.2,-2.4,1.0,1.8),(-.6,.6,0,2.1)],wb,st,reveal='beam')
    k.box('white_stone',-X,-.6,fz,-X+.55,F-.3,Z-.06)   # the white end wall comes forward to meet the overhang
    k.wall('z',2.6,.2,-Z+.5,fz-.29,0,F-.25,[(-1.2,-.1,0,2.05)],'barn_wood','barn_wood',reveal='beam');rd='barn_red'
    for a_,b_ in((-9.4,-8.6),(-3.2,-2.4)):
        for q in((a_-.07,a_,.93,1.87),(b_,b_+.07,.93,1.87),(a_-.07,b_+.07,1.80,1.87),(a_-.07,b_+.07,.93,1.0)): k.box(rd,q[0],q[2],fz,q[1],q[3],fz+.03,col=False)
    for a_,b_ in((-6.6,-5.4),(-.6,.6)):
        for q in((a_-.10,a_,.0,2.2),(b_,b_+.10,.0,2.2),(a_-.10,b_+.10,2.1,2.2)): k.box(rd,q[0],q[2],fz,q[1],q[3],fz+.035,col=False)
    for z in(-2.2,1.2):
        k.box('beam',-X+.5,F-.55,z-.12,X-.5,F-.25,z+.12,col=False)
        for x in(-8,-4.6,-1.2,5.2,8.2): k.box('beam',x-.1,0,z-.1,x+.1,F-.5,z+.1)
    for x in(3.0,6.2,9.2,10.75): k.box('beam',x-.11,0,fz-.2,x+.11,F-.25,fz)
    for x in(-9.0,-6,-1.2,1.9): k.box(rd,x-.09,-.1,Z-.22,x+.09,F-.3,Z-.04)
    k.box('trim',3.86,-.1,Z-.24,4.06,F-.3,Z-.04);k.box('trim',10.60,-.1,Z-.24,10.80,PL,Z-.04);k.box('trim',9.1,-.1,Z-.20,9.2,PL,Z-.10)   # the white posts at the open bay
    for i in range(27): x=-X+.4+i*.82;k.box('beam',x-.05,F-.25,-Z+.3,x+.05,F-.05,fz-.02 if x>XA-.1 else Z-.03,col=False,cut=2.5)
    for a,b in((-9.6,-7.0),(-6.9,-4.4),(-4.3,-1.6)):   # stall dividers
        k.box('barn_wood',a,.0,-2.2,a+.06,1.35,1.0);k.box('barn_wood',a+.1,.55,-Z+.55,b-.1,.95,-Z+1.05)
    # loft floor with a stair hole, and the raised deck over the open bay
    hx0,hx1,hz0,hz1=-9.7,-6.7,-5.8,-4.8
    for a,b,c,d in((-X,-Z,hx0,Z),(hx1,-Z,XA,Z),(XA,-Z,X,fz),(hx0,-Z,hx1,hz0),(hx0,hz1,hx1,Z)): k.quad('barn_floor',(a,F,b),(c,F,b),(c,F,d),(a,F,d),n=(0,1,0),cut=1);k.quad('barn_floor',(a,F-.05,b),(c,F-.05,b),(c,F-.05,d),(a,F-.05,d),n=(0,-1,0),cut=1.4)
    k.quad('barn_floor',(XA,PT,fz),(X,PT,fz),(X,PT,Z),(XA,PT,Z),n=(0,1,0),cut=1);k.quad('barn_wood',(XA,F,fz),(X,F,fz),(X,PT,fz),(XA,PT,fz),n=(0,0,-1),uv=[(XA,0),(X,0),(X,.8),(XA,.8)],cut=1);k.quad('barn_wood',(XA,F,fz),(XA,F,Z),(XA,PT,Z),(XA,PT,fz),n=(-1,0,0),cut=1);k.box('beam',XA-.03,PT-.05,fz-.04,X,PT+.02,fz+.06,col=False)
    k.quad('soffit',(XB,PL,fz),(X,PL,fz),(X,PL,Z),(XB,PL,Z),n=(0,-1,0),uv=[(XB,fz),(X,fz),(X,Z),(XB,Z)],cut=1);k.quad('soffit',(XA,F-.3,fz),(XB,PL,fz),(XB,PL,Z),(XA,F-.3,Z),n=(.6,-.6,0),uv=[(XA,fz),(XB,fz),(XB,Z),(XA,Z)],cut=1)
    k.quad('beam',(XA,F-.3,fz),(X,F-.3,fz),(X,PL,fz),(XA,PL,fz),n=(0,0,1),uv=[(XA,0),(X,0),(X,.9),(XA,.9)],cut=1);k.quad('soffit',(X-.05,F-.34,fz),(X-.05,F-.34,Z),(X-.05,PL,Z),(X-.05,PL,fz),n=(-1,0,0),uv=[(0,fz),(0,Z),(.9,Z),(.9,fz)],cut=1);k.quad('soffit',(XB,F+.5,Z-.02),(X,F+.5,Z-.02),(X,PL,Z-.02),(XB,PL,Z-.02),n=(0,0,-1),col=False)
    k.quad('soffit',(-X,F-.3,fz),(XA,F-.3,fz),(XA,F-.3,Z),(-X,F-.3,Z),n=(0,-1,0),uv=[(-X,fz),(XA,fz),(XA,Z),(-X,Z)],cut=1.2)
    for i in range(13): x=hx0+.25+i*.21;y=.05+(i+1)*(F-.05)/13;k.box('barn_wood',x,y-.04,hz0+.08,x+.24,y,hz1-.05,col=False,along='z')
    for z in(hz0+.06,hz1-.06): k.beam('beam',(hx0+.2,.0,z),(hx1+.1,F-.02,z),.05,.24)
    k.col.append([np.array(p,float) for p in((hx0+.1,0,hz0),(hx0+.1,0,hz1),(hx1,F,hz1),(hx1,F,hz0))])
    k.box('beam',hx0-.05,F,hz1,hx1,F+.95,hz1+.06);k.box('beam',hx0-.08,F,hz0,hx0-.02,F+.95,hz1)
    yt=lambda z:E+(R-E)*(1-abs(z)/Z);zo=Z+.016;full=lambda a:E
    # outside: flat white siding with dark red lines at the eave, the corners and the lower edge
    yb=lambda a:F-.35 if a<=XA else F+.55 if a>=XB else F-.35+.9*(a-XA)/(XB-XA);W1=(-7.5,.50,4.30,5.35);W2=(7.3,.50,4.72,5.77);op=lambda q:(q[0]-q[1]/2,q[0]+q[1]/2,q[2],q[3])
    skin(k,'x',zo,-X,X,yb,full,1,[op(W1),op(W2)],brk=(XA,XB));B1,B2=(-2.65,.62,5.15,6.45),(2.65,.62,5.15,6.45);SL=(0,.40,9.0,10.2);V1,V2=(2.9,.60,5.0,5.85),(-2.15,.50,4.4,5.3);lo=lambda a:F-.35
    skin(k,'z',X+.016,-Z,Z,lo,yt,1,[op(B1),op(B2),op(SL)],brk=(0,));skin(k,'z',-X-.016,-Z,Z,lo,yt,-1,[op(V1),op(V2),op(SL)],brk=(0,));skin(k,'x',-Z-.016,-X,X,lambda a:F-.15,full,-1,[(-2.25,2.25,F-.16,6.1)])
    for a_ in(-Z,Z): k.quad(wb,(X-.05,F-.35,a_),(X+.016,F-.35,a_),(X+.016,F+.5,a_),(X-.05,F+.5,a_),n=(0,0,a_),uv=[(0,0),(.06,0),(.06,.9),(0,.9)],col=False)
    k.quad('soffit',(X-.05,F-.35,-Z),(X+.016,F-.35,-Z),(X+.016,F-.35,Z),(X-.05,F-.35,Z),n=(0,-1,0),col=False);k.quad('soffit',(-X-.016,F-.35,-Z),(-X+.05,F-.35,-Z),(-X+.05,F-.35,Z),(-X-.016,F-.35,Z),n=(0,-1,0),col=False)
    # inside: rough boards with the sky between them
    for a0,a1,y0,o in((-X,XA,F,[op(W1)]),(XA,X,PT,[op(W2)])): boards(k,'x',Z,a0,a1,y0,full,1,o,mo=None)
    boards(k,'x',-Z,-X,X,F,full,-1,[(-2.25,2.25,F-.2,6.1)],mo=None);boards(k,'z',X,-Z,Z,F,yt,1,[op(B1),op(B2),op(SL)],mo=None);boards(k,'z',-X,-Z,Z,F,yt,-1,[op(V1),op(V2),op(SL)],mo=None)
    for q,at,ax,sd in((W1,zo,'x',1),(W2,zo,'x',1),(B1,X+.016,'z',1),(B2,X+.016,'z',1),(SL,X+.016,'z',1),(V1,-X-.016,'z',-1),(V2,-X-.016,'z',-1),(SL,-X-.016,'z',-1)): louvre(k,ax,at,*q,sd)
    zf=Z+.045;TR=lambda a0,y0,a1,y1,d=.05:k.box(rd,a0,y0,Z+.012,a1,y1,Z+d,col=False)
    TR(-X-.03,F-.41,XA+.02,F-.30);TR(XB-.02,F+.49,X+.03,F+.60);k.beam(rd,(XA,F-.355,Z+.031),(XB,F+.545,Z+.031),.038,.11);TR(-X-.03,E-.13,X+.03,E-.02)
    k.box(rd,-X-.05,F-.41,Z-.03,-X+.10,E,Z+.05,col=False);k.box(rd,X-.10,F+.49,Z-.03,X+.05,E,Z+.05,col=False);k.box(rd,X-.03,F-.41,Z-.03,X+.05,F+.60,Z+.05,col=False)
    for x in(-X,X): k.box(rd,x-.05,F-.38,-Z-.05,x+.05,E,-Z+.05,col=False)
    for c in(-3.2,1.6):   # the tall doors: a thin outline, a heavy head, rounded panels, a middle line and a rail
        w,y0,ye=.74,F-.30,E-.56
        for q in((c-w,y0,c-w+.065,ye),(c+w-.065,y0,c+w,ye),(c-w-.07,ye,c+w+.07,ye+.16)): TR(*q,.055)
        TR(c-.022,y0,c+.022,ye-.1,.036);TR(c-w,y0+(ye-y0)*.47,c+w,y0+(ye-y0)*.47+.045,.036)
        for h in(-1,1):   # dark corners that leave a round-headed panel
            m=c+h*w/2;r=w/2-.03;V=[(m+r*math.cos(t),ye-.40+(.34)*math.sin(t)) for t in np.linspace(0,math.pi,13)]
            for p,q in zip(V[:-1],V[1:]): k.quad(rd,(p[0],p[1],Z+.03),(q[0],q[1],Z+.03),(q[0],ye+.01,Z+.03),(p[0],ye+.01,Z+.03),n=(0,0,1),col=False,cut=3)
            for t in(-1,1): k.quad(rd,(m+t*r,ye-.40,Z+.03),(m+t*w/2,ye-.40,Z+.03),(m+t*w/2,ye+.01,Z+.03),(m+t*r,ye+.01,Z+.03),n=(0,0,1),col=False,cut=3)
    # cupola on the ridge
    k.box('roof',-.42,R-.25,-.42,.42,R+.55,.42,col=False);k.box('trim',-.48,R+.5,-.48,.48,R+.6,.48,col=False)
    for a,b in(((-.5,-.5),(.5,-.5)),((.5,-.5),(.5,.5)),((.5,.5),(-.5,.5)),((-.5,.5),(-.5,-.5))): k.quad('roof',(a[0],R+.6,a[1]),(b[0],R+.6,b[1]),(b[0]*.02,R+1.25,b[1]*.02),(a[0]*.02,R+1.25,a[1]*.02),n=(a[0]+b[0],.6,a[1]+b[1]),col=False)
    k.box('barn_red',-.025,R+1.2,-.025,.025,R+2.1,.025,col=False);k.box('barn_red',-.09,R+1.45,-.09,.09,R+1.62,.09,col=False)
    for i in range(4): y=R-.1+i*.14;k.box('soot',-.3,y,.42,.3,y+.07,.425,col=False)
    # concrete apron along the front, broken at the far end
    r_=np.random.default_rng(4)
    for i in range(9): x0=-X-.6+i*2.7;k.box('concrete',x0+.015,-.5,Z-.4,x0+2.685,.06+r_.uniform(-.02,.02),Z+2.9+r_.uniform(-.12,.12),cut=1.2)
    # frame
    for x in(-10.8,-6.4,-2.5,2.5,6.4,10.8):
        for z in(-6.2,-2.7,2.7,6.2): k.box('beam',x-.12,PT if z>6 and x>XA else F,z-.12,x+.12,(E if abs(z)>5 else yt(z)-.35),z+.12)
        k.beam('beam',(x,6.75,-6.3),(x,6.75,6.3),.2,.24);k.beam('beam',(x,9.0,-2.7),(x,9.0,2.7),.16,.2)
        for s in(1,-1): k.beam('beam',(x,5.5,s*2.7),(x,6.7,s*3.9),.1,.12);k.beam('beam',(x,5.5,s*2.7),(x,6.7,s*1.5),.1,.12);k.beam('beam',(x,5.6,s*6.2),(x,6.7,s*5.1),.1,.12)
    for z in(-2.7,2.7): k.beam('beam',(-X,yt(z)-.32,z),(X,yt(z)-.32,z),.18,.22)
    for z in(-6.2,6.2): k.beam('beam',(-X,6.9,z),(X,6.9,z),.18,.22)
    for i in range(19):
        x=-X+.3+i*1.19
        for s in(1,-1): k.beam('beam',(x,E-.12,s*Z),(x,R-.12,0),.07,.12)
    for y in(4.1,6.05):
        for z in(-6.33,6.33):
            for a,b in(((-X,X),) if z>0 else((-X,-2.3),(2.3,X))): k.box('beam',a,y-.05,z-.05,b,y+.05,z+.05,col=False)
    for y in(4.05,6.58):
        for x in(-10.93,10.93): k.box('beam',x-.05,y-.05,-Z,x+.05,y+.05,Z,col=False)
    k.beam('iron',(-X+.4,R-.75,0),(X-.4,R-.75,0),.07,.12)   # hay track
    gable(k,-X,X,E,R,Z,.45,.4,rib=.7);k.box('beam',X-.35,F+1.5,-.3,X-.25,F+1.62,.3)
    export(OUT+'barn.glb',k.bake('Barn',OUT,rays=18,dist=3.2,floor=.12,cells=([-4.,4.],[2.6],[0.])))
def shed():
    clear();k=Kit();b='brick_wall';k.box('concrete',-3.7,-.3,-2.4,3.7,.08,2.4,cut=1);E,R=2.35,4.35
    wy0,wy1,ww=1.40,1.98,.56;yr=lambda z:E+(R-E)*(1-abs(z)/2.4)-.03   # the lane gable, with its window in the middle
    k.wall('x',2.28,.24,-.5,3.7,.08,E,[],b,b);k.wall('x',-2.28,.24,-.5,3.7,.08,E,[(1.4,2.1,1.1,1.8)],b,b);k.wall('z',3.58,.24,-2.4,2.4,.08,E,[(-ww/2,ww/2,wy0,wy1)],None,b,reveal='old_wood',ends=False)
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
    k.box('brick_wall',-3.4,-.35,-3.05,3.7,.20,-2.78);k.box('grey_wood',.1,.38,-2.74,1.35,.43,-2.44,col=False);[k.box('grey_wood',x,.0,-2.70,x+.05,.38,-2.48,col=False) for x in(.2,1.2)]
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
    k=Kit();r=np.random.default_rng(17);X0,X1,XW=-4.5,4.93,8.74;Zf,Zb=2.2,-2.2;E,R=2.75,5.45;zp=4.15;ye=2.14;w3=lambda c,w,a,b:(c-w/2,c+w/2,a,b)
    WN=[(-2.52,.88,.98,2.10),(.93,.88,.98,2.10),(3.66,.88,.98,2.10)];DR=[-.28,2.5];op=[w3(c,w+.2,a-.08,b+.12) for c,w,a,b in WN]+[(c-.55,c+.55,-.1,2.17) for c in DR]
    gt=lambda z:E+(R-E)*(1-abs(z)/2.2)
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
    k.box('brick_wall',X0-.60,-.8,-.72,X0-.02,1.9,-.02);k.box('brick_wall',X0-.50,1.9,-.62,X0-.02,R+.75,-.12,col=False);k.box('brick_wall',X0-.56,R+.55,-.68,X0+.04,R+.68,-.06,col=False)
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
    a0,a1=X0-.28,X1+.2;slope(a0,a1,Zf+.05,E-.06,0,R);slope(a0,4.62,zp+.06,ye+.09,Zf-.05,E-.01);slope(a0,a1,Zb-.3,E-.37,0,R);k.beam('roof_tin',(a0,R+.07,0),(a1,R+.07,0),.24,.045)
    for x in(a0,a1):
        for z,y in((Zf+.05,E-.06),(Zb-.3,E-.37)): k.beam('trim',(x,y-.05,z),(x,R-.05,0),.03,.16)
    k.beam('trim',(a0,ye+.02,zp+.04),(a0,E-.08,Zf-.02),.03,.14);b0,b1=X1-.02,XW+.18;slope(b0,b1,Zf+.12,2.50,.45,3.08);slope(b0,b1,-1.45,2.42,.45,3.08)
    for z,y in((Zf+.12,2.50),(-1.45,2.42)): k.beam('trim',(b1,y-.04,z),(b1,3.04,.45),.03,.12)
    # what has collected along the front of it: an old sash leaned up, a tyre bed
    for q in((4.74,-.32,5.56,-.27),(4.74,.62,5.56,.67),(4.74,-.32,4.80,.67),(5.50,-.32,5.56,.67),(4.74,.18,5.56,.22)): k.box('trim',q[0],q[1],Zf+.16-(q[1]+.32)*.12,q[2],q[3],Zf+.20-(q[1]+.32)*.12,col=False)
    q=k.bake('Cottage',OUT,rays=14,dist=1.8);q[-1].name='CottageBody-colonly';return q
def treehouse():
    """A little dark cabin on posts, back among the trees."""
    k=Kit();H=1.95
    for x in(-1.15,1.15):
        for z in(-.95,.95): k.box('beam',x-.07,-.6,z-.07,x+.07,H,z+.07)
    k.box('beam',-1.35,H-.16,-1.15,1.35,H,1.15);W=lambda z:H+1.85;boards(k,'x',1.1,-1.3,1.3,H,W,1,[(-.95,-.25,H,H+1.6),(.35,.85,H+.8,H+1.35)],mo='cabin',mi='cabin',w=.2,slit=False);boards(k,'x',-1.1,-1.3,1.3,H,W,-1,mo='cabin',mi='cabin',w=.2,slit=False)
    gy=lambda z:H+1.85+.75*(1-abs(z)/1.1);boards(k,'z',1.3,-1.1,1.1,H,gy,1,[(-.3,.3,H+.8,H+1.35)],mo='cabin',mi='cabin',w=.2,slit=False);boards(k,'z',-1.3,-1.1,1.1,H,gy,-1,mo='cabin',mi='cabin',w=.2,slit=False)
    k.quad('soot',(-1.25,H+.01,-1.05),(1.25,H+.01,-1.05),(1.25,H+.01,1.05),(-1.25,H+.01,1.05),n=(0,1,0));gable(k,-1.3,1.3,H+1.85,H+2.6,1.1,.28,.25,m='roof_tin',rib=.4,under='cabin')
    for i in range(7): y=.15+i*.28;k.beam('beam',(-.95,y,1.95-i*.115),(-.25,y,1.95-i*.115),.05,.05)
    for x in(-.97,-.23): k.beam('beam',(x,-.2,2.08),(x,H,1.2),.05,.09)
    q=k.bake('Treehouse',OUT,rays=12);q[-1].name='TreehouseBody-colonly';return q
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
    """The little square building by the big tree: whitewashed boards, red gable roof with the ridge running away from the house, one low door toward the porch (-x)."""
    k=Kit();X,Z,E,R=2.15,2.1,2.45,3.95;wb='barn_board';yt=lambda z:E+(R-E)*(1-abs(z)/Z);full=lambda a:E;dz,dw,dh=.35,.84,1.82
    k.box('stone_wall',-X+.03,-1.2,-Z+.03,X-.03,.06,Z-.03,cut=1)
    skin(k,'z',-X,-Z,Z,lambda a:-.02,yt,-1,[(dz-dw/2,dz+dw/2,.06,dh)],m=wb,brk=(0,));skin(k,'z',X,-Z,Z,lambda a:-.02,yt,1,[(-.16,.16,2.6,2.95)],m=wb,brk=(0,));skin(k,'x',Z,-X,X,lambda a:-.02,full,1,m=wb);skin(k,'x',-Z,-X,X,lambda a:-.02,full,-1,m=wb)
    boards(k,'z',-X,-Z,Z,.06,yt,-1,[(dz-dw/2,dz+dw/2,.06,dh)],w=.22,mo=None,mi='post_dark');boards(k,'z',X,-Z,Z,.06,yt,1,w=.22,mo=None,mi='post_dark');boards(k,'x',Z,-X,X,.06,full,1,w=.22,mo=None,mi='post_dark');boards(k,'x',-Z,-X,X,.06,full,-1,w=.22,mo=None,mi='post_dark')
    k.quad('dirt_floor',(-X,.065,-Z),(X,.065,-Z),(X,.065,Z),(-X,.065,Z),n=(0,1,0),cut=.8)
    for q in((dz-dw/2-.09,.0,dz-dw/2,dh+.02),(dz+dw/2,.0,dz+dw/2+.09,dh+.02),(dz-dw/2-.09,dh,dz+dw/2+.09,dh+.10)): k.box('barn_red',-X-.04,q[1],q[0],-X+.03,q[3],q[2],col=False)
    for z in(-1.25,0.,1.25): k.box('post_dark',-X+.05,2.06,z-.04,X-.05,2.14,z+.04,col=False)   # rails the hooks hang from
    for z in(-1.25,0.,1.25):
        for i in range(6):
            x=-1.7+i*.68
            for a,b in(((x,2.06,z),(x,1.97,z)),((x,1.97,z),(x+.035,1.94,z)),((x+.035,1.94,z),(x+.045,1.98,z))): k.beam('iron',a,b,.010,.010)
    k.box('flag',-X-.62,-.35,dz-.50,-X-.02,-.07,dz+.50,cut=.6);k.col.append([np.array(p,float) for p in((-X-.75,-.30,dz-.5),(-X-.75,-.30,dz+.5),(-X+.05,.068,dz+.5),(-X+.05,.068,dz-.5))])
    k.box('soot',-.55,.066,-.5,.55,.12,.5,col=False)   # a burned patch in the middle of the floor
    for i in range(7): x=-X+.1+i*.66;[k.beam('post_dark',(x,E-.05,s*Z),(x,R-.08,0),.05,.09) for s in(1,-1)]
    gable(k,-X,X,E,R,Z,.26,.24,m='roof',rib=.45,under='post_dark',tr='barn_red');q=k.bake('Smoke',OUT,rays=16,dist=1.8);q[-1].name='SmokeBody-colonly';return q
def outb():
    clear();o=gablehouse('Wagon',3.6,2.85,3.02,5.62,False,False,False)+cottage()+treehouse()+deerstand()+smokehouse();export(OUT+'outbuildings.glb',o)
for f in(sys.argv[1:] or['barn','shed','outb']): globals()[f]()
