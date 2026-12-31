import math,numpy as np
def star(k,m,c,r,d,ax='z',side=1,depth=.05):
    """A five-point barn star with a raised centre, facing along ax."""
    Q=lambda a,rr,o:((c[0]+rr*math.cos(a)*side,c[1]+rr*math.sin(a),c[2]+o*side) if ax=='z' else (c[0]+o*side,c[1]+rr*math.sin(a),c[2]-rr*math.cos(a)*side))
    for i in range(5):
        a=math.pi/2+i*math.tau/5;T_=Q(a,r,d);C_=Q(0,0,d+depth)
        for s_ in(-1,1): I_=Q(a+s_*math.pi/5,r*.40,d);k.quad(m,C_,I_,T_,tuple((np.array(T_)+np.array(C_))/2),n=(0,0,side) if ax=='z' else (side,0,0),uv=[(0,0),(.1,0),(.2,.1),(.1,.1)],col=False,cut=9)
