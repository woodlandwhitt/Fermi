"""Every standing tree, and two that needed doing by hand: the pear behind the tree house, and the cottonwood's roots, which follow the real ground.   python3 garden.py"""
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
def pear():
    """Old, never pruned: a short trunk, then a dozen steep limbs all racing each other up, and a round top of fine twigs and spurs."""
    m=Mesh();G=np.random.default_rng(77)
    def limb(p,d,L,r,lv,sw):
        k=[8,7,5,4][lv];q=np.array(p,float);v=np.array(d,float);pts=[q.copy()];rad=[r*(1.35 if lv==0 else 1)]
        for i in range(k):
            v=v+G.normal(size=3)*[.05,.11,.17,.22][lv];v[1]+=[.0,.10,.03,-.05][lv]
            if lv==1 and i>k*.55: v[1]-=.16;v[[0,2]]*=1.12   # the tops have bent over with the weight of fruit
            v/=np.linalg.norm(v);q=q+v*L/k;pts.append(q.copy());rad.append(max(r*(1-(i+1)/k*[.45,.78,.82,.85][lv]),.004))
        m.tube(pts,rad,[10,7,5,3][lv],0,1.1,(sw,min(1,sw+.25)))
        if lv<3:
            for i in range([13,9,6][lv]):
                t=([.36,.22,.2][lv])+(1-[.36,.22,.2][lv])*(i+G.uniform(.1,.9))/[13,9,6][lv];j=min(int(t*k),k-1);b=pts[j]+(pts[j+1]-pts[j])*(t*k-j);dd=pts[j+1]-pts[j];dd/=np.linalg.norm(dd);a=i*2.4+G.uniform(-.5,.5);s=np.cross(dd,[math.cos(a),.15,math.sin(a)]);s/=np.linalg.norm(s);an=[.62,.72,.85][lv]*G.uniform(.7,1.25);limb(b,dd*math.cos(an)+s*math.sin(an),L*([1.05,.52,.55][lv])*G.uniform(.7,1.1)*(1.15-.35*t),max(rad[j]*[.55,.55,.6][lv],.006),lv+1,min(1,sw+.25))
        if lv>=2:
            for _ in range(2):
                j=G.integers(1,k+1);u=v*.6+G.normal(size=3)*.6;u/=np.linalg.norm(u);sd=np.cross(u,G.normal(size=3));sd/=np.linalg.norm(sd);s=G.uniform(.7,1.15);m.card(pts[j],u,sd,s,s,1,1.)
                if G.random()<.16: m.card(pts[j],-u*.4+np.array([0,-.5,0]),sd,.62,.62,2,1.,bend=.2)
    limb((0,-.3,0),(.06,1,-.04),3.6,.27,0,0.);P=np.array(m.V);print('pear',P.min(0).round(1),P.max(0).round(1));return m.obj('pear',['bark_grey','twigs','leaf_yellow'])
clear();export(OUT+'garden.glb',[roots(),pear(),cotton()[0]]+standing());print(os.path.getsize(OUT+'garden.glb')/1e6)
