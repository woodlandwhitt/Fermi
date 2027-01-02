"""Every standing tree, the leaning spruce, and two that needed doing by hand: the pear behind the tree house, and the cottonwood's roots, which follow the real ground.   python3 garden.py"""
from land import *
HB=np.fromfile(OUT+'heights.bin','<f4').reshape(641,641);CW=json.load(open(OUT+'layout.json'))['cottonwood'];g=np.random.default_rng(31)
def gr(x,z):   # the ground exactly as the game has it
    u=np.clip(x*2+320,0,639);v=np.clip(z*2+280,0,639);i,j=int(u),int(v);a,b=u-i,v-j;return (HB[j,i]*(1-a)+HB[j,i+1]*a)*(1-b)+(HB[j+1,i]*(1-a)+HB[j+1,i+1]*a)*b
def roots():
    m=Mesh()
    def run(x,z,a,r0,L,lift,lv):
        n=int(L/.26);P=[];R=[];p=np.array([x,z]);turn=0.
        for i in range(n+1):
            s=i/n;r=r0*(1-s)**.85+.018;y=gr(*p)-CW[1];over=lift*(1-min(1,s*3.2))**1.8+r*(.42-1.75*s**1.6)+.05*math.sin(s*9+a*5)*(1-s);P.append([p[0]-CW[0],y+over,p[1]-CW[2]]);R.append(r);turn+=g.normal()*.09;turn*=.93;a+=turn
            if lv==0 and 2<i<n-5 and g.random()<.16: run(p[0],p[1],a+g.choice([-1,1])*g.uniform(.5,.9),r*.72,L*(1-s)*g.uniform(.5,.8),over*.6,1)
            p=p+np.array([math.cos(a),math.sin(a)])*L/n
        m.tube(P,R,9 if lv==0 else 7,0,2.2)
    for i in range(12): a=i/12*6.283+g.normal()*.13;run(CW[0]+math.cos(a)*1.25,CW[2]+math.sin(a)*1.25,a,g.uniform(.30,.46),g.uniform(3.6,6.6),g.uniform(.55,1.0),0)
    return m.obj('cotton_roots',['bark_big'])
# --- what the trees by the tree house have to keep clear of, in the world: the tree house, the swing frame and the truck
TH=json.load(open(OUT+'layout.json'))['thouse'];PEAR=(-16.5,-10.7,1.1,1.28);PINE=(-13.55,-2.95);SPR=json.load(open(OUT+'layout.json'))['spruce']
def _box(x,z,y0,yaw,lo,hi,pad):
    c,s_=math.cos(math.radians(yaw)),math.sin(math.radians(yaw))
    def f(p):
        a,b=p[0]-x,p[2]-z;q=(a*c-b*s_,p[1]-y0,a*s_+b*c);return all(lo[i]-pad<q[i]<hi[i]+pad for i in range(3))
    return f
_ty=gr(TH['x'],TH['z']);SOLID=[lambda p,pad=.22:_box(TH['x'],TH['z'],_ty,TH['yaw'],(-1.95,-.5,-1.75),(1.95,4.9,1.75),pad)(p),lambda p,pad=.22:_box(TH['x'],TH['z'],_ty,TH['yaw'],(-.95,-.5,1.75),(1.25,2.5,5.85),pad)(p),lambda p,pad=.22:_box(-17.75,-4.3,0,-3.,(-1.15,-.5,-3.1),(1.15,2.1,3.1),pad)(p)]
def hits(p,pad=.22): return any(f(p,pad) for f in SOLID)
def _lean(p):   # the leaning spruce keeps out of the straight one
    c,s_=math.cos(1.97),math.sin(1.97);x,z=SPR[0]+p[0]*c+p[2]*s_-PINE[0],SPR[2]-p[0]*s_+p[2]*c-PINE[1];y=p[1]+SPR[1]-gr(*PINE);return y<11.6 and math.hypot(x,z)<2.5*max(0,1-y/11.2)**.72+1.05
def _card(W_,p,up,sd,w,h,pad=.05): return any(hits(W_(p+up*h*f+sd*w*.5*k),pad) for f in(0,.5,1) for k in(-1,0,1))
def pine():
    """The straight spruce, hard up against the end of the swings: full to the ground, and worn back only where the frame stands in it. Drawn where it stands, so it isn't turned."""
    G=np.random.default_rng(58);m=Mesh();H=11.2;y0=gr(*PINE);W_=lambda p:(p[0]+PINE[0],p[1]+y0,p[2]+PINE[1])
    m.tube([np.array([.05*math.sin(t*5),H*t if t else -.3,.05*math.sin(t*4+1)]) for t in np.linspace(0,1,12)],[.21*(1-t)**.85+.014 for t in np.linspace(0,1,12)],9,0,1.1,(0,.35));N=190
    for i in range(N):
        t=.035+.95*(i/N)**.92;a=i*2.399+G.normal()*.18;L=(2.35*(1-t)**.72+.16)*G.uniform(.80,1.12);dn=(-.34 if t<.35 else -.12 if t<.7 else .30)+G.normal()*.07;q=np.array([0,H*t,0.]);d=np.array([math.cos(a),dn,math.sin(a)]);P=[q.copy()];n=5
        for k in range(n):
            d=d+np.array([0,(-.10 if k<3 else .20),0])+G.normal(size=3)*.05;d/=np.linalg.norm(d);e=q+d*L/n
            if hits(W_(e),.34) or e[1]<.22: break
            q=e;P.append(q.copy())
        if len(P)<2: continue
        m.tube(P,[.030*(1-t*.6)*(1-j/(n+1.)) for j in range(len(P))],3,0,.8,(.1+.3*t,.6))
        for j in range(1,len(P)):
            sd=np.cross(d,[0,1,0]);sd/=np.linalg.norm(sd)+1e-9;S=(.50+.42*(1-t))*(1.15 if j==len(P)-1 else 1.)
            for s_,f in((1,.0),(-1,.5)):
                up=d*G.uniform(.55,.95)+sd*s_*G.uniform(.45,.85)+np.array([0,G.uniform(-.42,-.05),0]);up/=np.linalg.norm(up);w=np.cross(up,[.1,1,.1]);w=w/np.linalg.norm(w)+np.array([0,G.uniform(-.55,.55),0]);b=P[j]*(1-f)+P[j-1]*f
                if b[1]+up[1]*S>.03 and not _card(W_,b,up,w/np.linalg.norm(w),S*.62,S): m.card(b,up,w/np.linalg.norm(w),S*.62,S,1,.55)
    P=np.array(m.V);print('pine',P.min(0).round(1),P.max(0).round(1),len(P));return m.obj('pine',['bark_cedar','needles'])
def pear():
    """Old, never pruned: a short trunk, then a dozen steep limbs all racing each other up, and a round top of fine twigs and spurs."""
    m=Mesh();G=np.random.default_rng(77);c_,s_=math.cos(PEAR[2]),math.sin(PEAR[2]);y0=gr(PEAR[0],PEAR[1]);W_=lambda p:(PEAR[0]+(p[0]*c_+p[2]*s_)*PEAR[3],y0+p[1]*PEAR[3],PEAR[1]+(-p[0]*s_+p[2]*c_)*PEAR[3])
    def limb(p,d,L,r,lv,sw):
        k=[8,7,5,4][lv];q=np.array(p,float);v=np.array(d,float);pts=[q.copy()];rad=[r*(1.35 if lv==0 else 1)]
        for i in range(k):
            v=v+G.normal(size=3)*[.05,.11,.17,.22][lv];v[1]+=[.0,.10,.03,-.05][lv]
            if lv==1 and i>k*.55: v[1]-=.16;v[[0,2]]*=1.12   # the tops have bent over with the weight of fruit
            v/=np.linalg.norm(v);e=q+v*L/k
            if lv and hits(W_(e)): break   # somebody has always kept it off the tree house
            q=e;pts.append(q.copy());rad.append(max(r*(1-(i+1)/k*[.45,.78,.82,.85][lv]),.004))
        k=len(pts)-1
        if k<1: return
        m.tube(pts,rad,[10,7,5,3][lv],0,1.1,(sw,min(1,sw+.25)))
        if lv<3:
            for i in range([13,9,6][lv]):
                t=([.36,.22,.2][lv])+(1-[.36,.22,.2][lv])*(i+G.uniform(.1,.9))/[13,9,6][lv];j=min(int(t*k),k-1);b=pts[j]+(pts[j+1]-pts[j])*(t*k-j);dd=pts[j+1]-pts[j];dd/=np.linalg.norm(dd);a=i*2.4+G.uniform(-.5,.5);s=np.cross(dd,[math.cos(a),.15,math.sin(a)]);s/=np.linalg.norm(s);an=[.62,.72,.85][lv]*G.uniform(.7,1.25);limb(b,dd*math.cos(an)+s*math.sin(an),L*([1.05,.52,.55][lv])*G.uniform(.7,1.1)*(1.15-.35*t),max(rad[j]*[.55,.55,.6][lv],.006),lv+1,min(1,sw+.25))
        if lv>=2:
            for _ in range(2):
                j=G.integers(1,k+1);u=v*.6+G.normal(size=3)*.6;u/=np.linalg.norm(u);sd=np.cross(u,G.normal(size=3));sd/=np.linalg.norm(sd);s=G.uniform(.7,1.15)
                if _card(W_,pts[j],u,sd,s,s): continue
                m.card(pts[j],u,sd,s,s,1,1.)
                lf=-u*.4+np.array([0,-.5,0])
                if G.random()<.16 and not _card(W_,pts[j],lf,sd,.62,.62,.16): m.card(pts[j],lf,sd,.62,.62,2,1.,bend=.2)
    limb((0,-.3,0),(.06,1,-.04),3.6,.27,0,0.);P=np.array(m.V);print('pear',P.min(0).round(1),P.max(0).round(1));return m.obj('pear',['bark_grey','twigs','leaf_yellow'])
clear();export(OUT+'garden.glb',[roots(),pear(),pine(),cotton()[0],spruce(_lean)]+standing());print(os.path.getsize(OUT+'garden.glb')/1e6)
