from kit import *
from barns_star import star
OUT='/home/claude/fermi/game/assets/world/'
G,CG,U,CU,C=.5,3.2,3.42,5.95,-2.1;X0,XM,X1,Z0,Z1=-5.5,5.5,8.9,-4.2,4.2;T,I=.32,.12
Y0,YP=-.75,-1.5   # lawn level at the front door, and the lower ground under the porch
def house():
    clear();k=Kit();W=lambda c,w,y0,y1:(c-w/2,c+w/2,y0,y1);D=lambda c,y,w=.92,h=2.06:(c-w/2,c+w/2,y,y+h);wg=(G+.78,G+2.3);wu=(U+.72,U+2.05);EB='ext_brick';F0=-1.95
    # ---- outer shell. The house stands well clear of the ground, so the brick runs down past the floor
    def ext(ax,at,a0,a1,side,gop,uop,inG,inU,lop=(),y0=F0):
        for (ya,yb,op,inn) in((y0,G,lop,None),(G,CG+.11,gop,inG),(CG+.11,6.1,uop,inU)): k.wall(ax,at,T,a0,a1,ya,yb,[o for o in op if o],*((EB,inn) if side>0 else (inn,EB)),ends=False)
    FW=(-3.75,1.1);ext('x',Z1-T/2,X0,-2+I/2,1,[W(-3.75,.92,*wg)],[W(-3.75,.92,*wu)],'wallpaper','wallpaper_b')
    ext('x',Z1-T/2,-2+I/2,.2,1,[D(-.9,G,1.0,2.12)],[W(-.9,.92,*wu)],'plaster','plaster');ext('x',Z1-T/2,.2,2.0,1,[W(1.1,.92,*wg)],[W(1.1,.92,*wu)],'plaster','plaster')
    ext('z',X0+T/2,Z0,0,-1,[W(-2.1,.86,*wg)],[W(-2.1,.86,*wu)],'wallpaper_c','wallpaper_b');ext('z',X0+T/2,0,Z1,-1,[W(2.1,.86,*wg)],[W(2.1,.86,*wu)],'wallpaper','wallpaper_b')
    ext('x',Z0+T/2,X0,-2,-1,[W(-3.8,.86,*wg)],[W(-3.8,.86,*wu)],'wallpaper_c','wallpaper_b');ext('x',Z0+T/2,-2,.2,-1,[D(-.9,G,1.0,2.12)],[W(-.5,.8,*wu)],'plaster','plaster');ext('x',Z0+T/2,.2,XM,-1,[W(1.6,.86,G+1.12,G+2.3),W(3.7,.86,G+1.12,G+2.3)],[W(2.9,.86,*wu)],'plaster','wallpaper_c')
    ext('x',Z0+T/2,XM,X1,-1,[],[W(7.2,.86,*wu)],'beige','plaster');ext('z',X1-T/2,Z0,1.4,1,[W(-1.6,.86,*wg)],[W(-1.6,.86,*wu)],'beige','plaster')
    for ya,yb in((F0,G),(G,CG+.11),(CG+.11,6.1)): k.wall('z',X1-T/2,T,1.4-T/2,Z1,ya,yb,[],EB,EB)      # the solid end wall the wreath hangs on
    CD=(3.8,4.8,C,-.1);ext('x',1.4-T/2,2.0,XM,1,[D(3.0,G,.96,2.1),W(4.5,.8,*wg)],[D(3.4,U,.92,2.06),W(4.7,.7,*wu)],'plaster','wallpaper_c',[CD],C)
    ext('x',1.4-T/2,XM,X1-T,1,[W(7.0,.9,*wg)],[W(7.0,.9,*wu)],'beige','plaster');ext('z',2.0-T/2,1.4,Z1,1,[],[],'plaster','plaster')
    for c in FW: k.window('x',Z1-T/2,T,c,.92,*wg)
    for c in(-3.75,-.9,1.1): k.window('x',Z1-T/2,T,c,.92,*wu)
    for a,b in((wg,-2.1),(wg,2.1),(wu,-2.1),(wu,2.1)): k.window('z',X0+T/2,T,b,.86,*a,out=-1)
    k.window('x',Z0+T/2,T,-3.8,.86,*wg,out=-1);k.window('x',Z0+T/2,T,-3.8,.86,*wu,out=-1);k.casing('x',Z0+T/2,T,-.9,1.0,G,2.12);k.window('x',Z0+T/2,T,-.5,.8,*wu,out=-1);k.window('x',Z0+T/2,T,2.9,.86,*wu,out=-1);k.window('x',Z0+T/2,T,7.2,.86,*wu,out=-1)
    for c in(1.6,3.7): k.window('x',Z0+T/2,T,c,.86,G+1.12,G+2.3,out=-1,bars=(2,2))
    k.window('z',X1-T/2,T,-1.6,.86,*wg);k.window('z',X1-T/2,T,-1.6,.86,*wu);k.window('x',1.4-T/2,T,4.5,.8,*wg);k.window('x',1.4-T/2,T,4.7,.7,*wu);k.window('x',1.4-T/2,T,7.0,.9,*wg);k.window('x',1.4-T/2,T,7.0,.9,*wu)
    k.casing('x',Z1-T/2,T,-.9,1.0,G,2.12);k.casing('x',1.4-T/2,T,3.0,.96,G,2.1);k.casing('x',1.4-T/2,T,3.4,.92,U,2.06)
    for c,y,w,h,m,z in((-.9,G,1.0,2.12,'door_red',Z1),(3.0,G,.96,2.1,'iron',1.4),(3.4,U,.92,2.06,'iron',1.4)):   # shutters
        for s_ in(1,-1):
            q=c+s_*(w/2+.33);k.box(m,q-.2,y+.02,z+.022,q+.2,y+h,z+.05,col=False)
            for a,b in((.08,.46),(.54,.92)): k.box(m,q-.14,y+h*a,z+.05,q+.14,y+h*b,z+.062,col=False)
    k.box('iron',-.98,G+2.42,Z1+.02,-.82,G+2.72,Z1+.2,col=False);k.box('glass',-.955,G+2.46,Z1+.05,-.845,G+2.66,Z1+.18,col=False)
    # ---- rooms
    zi0,zi1,xi0,xi1,xe=Z0+T,Z1-T,X0+T,XM-T/2,X1-T
    k.wall('z',-2,I,zi0,zi1,G,CG,[D(3.25,G),D(-2.6,G)],'plaster',None);k.wall('z',-2.001,I,zi0,0,G,CG,[D(-2.6,G)],None,'wallpaper_c',col=False);k.wall('z',-2.001,I,0,zi1,G,CG,[D(3.25,G)],None,'wallpaper',col=False)
    k.wall('z',.2,I,zi0,zi1,G,CG,[D(-2.6,G,1.2,2.2),D(3.0,G,.86)],'plaster','plaster');k.wall('x',0,I,xi0,-2,G,CG,[],'wallpaper','wallpaper_c');k.wall('x',1.4-T/2,I,.2,2.0,G,CG,[],'plaster','plaster')
    k.wall('z',XM,T,zi0,1.4-T,G,CG,[D(-.55,G,.92)],'beige','plaster');k.wall('z',XM,T,zi0,1.4-T,U,CU,[D(-2.6,U)],'plaster','wallpaper_c')
    k.wall('z',-2,I,zi0,zi1,U,CU,[D(3.25,U),D(-2.6,U)],'plaster','wallpaper_b');k.wall('z',.2,I,zi0,zi1,U,CU,[D(-2.6,U),D(.2,U,.8),D(3.0,U,.86)],None,'plaster');k.wall('z',.201,I,zi0,-1,U,CU,[D(-2.6,U)],'wallpaper_c',None,col=False);k.wall('z',.201,I,-1,zi1,U,CU,[D(.2,U,.8),D(3.0,U,.86)],'plaster',None,col=False)
    k.wall('x',0,I,xi0,-2,U,CU,[],'wallpaper_b','wallpaper_b');k.wall('x',-1,I,.2,2.8,U,CU,[],'tilewall','wallpaper_c');k.wall('z',2.8,I,-1,1.4-T,U,CU,[],'wallpaper_c','tilewall');k.wall('x',1.4-T/2,I,.2,2.0,U,CU,[],'plaster','tilewall')
    for ax,at,c,w,y,t in(('z',-2,3.25,.92,G,I),('z',-2,-2.6,.92,G,I),('z',.2,3.0,.86,G,I),('z',-2,3.25,.92,U,I),('z',-2,-2.6,.92,U,I),('z',.2,-2.6,.92,U,I),('z',.2,.2,.8,U,I),('z',.2,3.0,.86,U,I),('z',XM,-.55,.92,G,T),('z',XM,-2.6,.92,U,T)): k.casing(ax,at,t,c,w,y,2.06)
    k.casing('z',.2,I,-2.6,1.2,G,2.2)
    # floors and ceilings (stairwell cut out)
    sx0,sx1,sz0,sz1=-1.94,-1.02,-1.34,2.3
    def slab(m,mc,y,yc,x0,z0,x1,z1,hole=False):
        if m: k.quad(m,(x0,y,z0),(x1,y,z0),(x1,y,z1),(x0,y,z1),n=(0,1,0))
        if mc: k.quad(mc,(x0,yc,z0),(x1,yc,z0),(x1,yc,z1),(x0,yc,z1),n=(0,-1,0))
    slab('wood_floor','cellar_ceil',G,G-.2,xi0,zi0,-2,zi1);slab('lino','cellar_ceil',G,G-.2,.2,zi0,XM+.02,1.4-T);slab('lino','cellar_ceil',G,G-.2,.2,1.4-T,2.0-T,zi1);slab('carpet','',G,0,XM+.02,zi0,xe,1.4-T)
    k.box('threshold',XM+T/2-.02,G,-1.05,XM+T/2+.05,G+.012,-.05,col=False)
    for z0,z1,f in((zi0,sz0,1),(sz1,zi1,1)): slab('wood_floor','cellar_ceil',G,G-.2,-2,z0,.2,z1)
    slab('wood_floor','cellar_ceil',G,G-.2,sx1,sz0,.2,sz1);slab('threshold','',G,0,-1.4,zi1,-.4,Z1);slab('threshold','',G,0,2.52,1.4-T,3.48,1.4)
    slab('',"ceiling",0,CG,xi0,zi0,-2,zi1);slab('','ceiling',0,CG,.2,zi0,xe,1.4-T);slab('','ceiling',0,CG,.2,1.4-T,2-T,zi1)
    for z0,z1 in((zi0,sz0),(sz1,zi1)): slab('','ceiling',0,CG,-2,z0,.2,z1)
    slab('','ceiling',0,CG,sx1,sz0,.2,sz1)
    slab('wood_floor_b','',U,0,xi0,zi0,-2,zi1);slab('wood_floor_b','',U,0,.2,zi0,2.8,-1);slab('wood_floor_b','',U,0,2.8,zi0,xe,1.4-T);slab('lino','',U,0,.2,-1,2.8,1.4-T);slab('wood_floor_b','',U,0,.2,1.4-T,2-T,zi1)
    for z0,z1 in((zi0,sz0),(sz1,zi1)): slab('wood_floor_b','',U,0,-2,z0,.2,z1)
    slab('wood_floor_b','',U,0,sx1,sz0,.2,sz1);slab('threshold','',U,0,2.94,1.4-T,3.86,1.4);slab('','ceiling',0,CU,xi0,zi0,xe,1.4-T);slab('','ceiling',0,CU,xi0,1.4-T,2-T,zi1)
    k.quad('plaster',(sx1,CG,sz0),(sx1,U,sz0),(sx1,U,sz1),(sx1,CG,sz1),n=(-1,0,0));k.quad('plaster',(sx0,CG,sz1),(sx1,CG,sz1),(sx1,U,sz1),(sx0,U,sz1),n=(0,0,-1));k.quad('plaster',(sx0,CG,sz0),(sx1,CG,sz0),(sx1,U,sz0),(sx0,U,sz0),n=(0,0,1))
    # stairs
    def stairs(n,y0,y1,za,zb,x0,x1,m='stair',riser='trim',open_=False):
        h=(y1-y0)/n;r=(zb-za)/n
        for i in range(n):
            y=y0+h*(i+1);z=za+r*i;k.box(m,x0,y-.035,z-(.025 if r>0 else -.025),x1,y,z+r,col=False,along='x')
            if not open_: k.quad(riser,(x0,y-h,z),(x1,y-h,z),(x1,y,z),(x0,y,z),n=(0,0,-1 if r>0 else 1),col=False)
        k.col.append([np.array(p,float) for p in((x0,y0,za),(x1,y0,za),(x1,y1,zb),(x0,y1,zb))])
    stairs(15,G,U,sz1,sz0,sx0,sx1);stairs(14,C,G,sz1-.05,sz0-.02,sx0,sx1,'old_wood','old_wood',True)
    k.quad('old_wood',(sx0,G-.12,sz1),(sx1,G-.12,sz1),(sx1,U-.12-.2,sz0+.02),(sx0,U-.32,sz0+.02),n=(0,-1,.6))
    n=9
    for i in range(n):   # panelled wall below the stairs
        a,b=sz1+(sz0-sz1)*i/n,sz1+(sz0-sz1)*(i+1)/n;ya,yb=G+(U-G)*i/n,G+(U-G)*(i+1)/n;k.quad('panel',(sx1+.02,G,a),(sx1+.02,G,b),(sx1+.02,yb-.05,b),(sx1+.02,max(ya-.05,G),a),n=(1,0,0));k.quad('old_wood',(sx1-.02,G,a),(sx1-.02,G,b),(sx1-.02,yb-.05,b),(sx1-.02,max(ya-.05,G),a),n=(-1,0,0),col=False)
    k.wall('x',sz0-.06,.08,-2,sx1+.04,G,CG,[D(-1.48,G,.76,1.98)],'old_wood','panel')
    k.casing('x',sz0-.06,.08,-1.48,.76,G,1.98)
    for i in range(0,15):   # banister
        z=sz1-(i+.5)*(sz1-sz0)/15;y=G+(i+1)*(U-G)/15;k.box('trim',sx1-.03,y,z-.014,sx1,y+.86,z+.014,col=False)
    k.beam('stair',(sx1-.015,G+.98,sz1+.02),(sx1-.015,U+.9,sz0-.02),.06,.07);k.box('stair',sx1-.06,G,sz1-.02,sx1+.04,G+1.15,sz1+.08);k.box('stair',sx1-.055,U,sz1-.02,sx1+.035,U+1.05,sz1+.07);k.beam('stair',(sx1-.01,U+.95,sz0+.1),(sx1-.01,U+.95,sz1),.06,.06);k.beam('stair',(sx1,U+.95,sz1+.03),(sx0,U+.95,sz1+.03),.06,.06)
    for i in range(22): z=sz0+.16+i*.162;k.box('trim',sx1-.022,U,z-.012,sx1+.002,U+.93,z+.012,col=False)
    for i in range(5): x=sx0+.1+i*.17;k.box('trim',x-.012,U,sz1+.018,x+.012,U+.93,sz1+.042,col=False)
    k.col.append([np.array(p,float) for p in((sx1,U,sz0),(sx1,U,sz1),(sx1,U+1,sz1),(sx1,U+1,sz0))]);k.col.append([np.array(p,float) for p in((sx0,U,sz1),(sx1,U,sz1),(sx1,U+1,sz1),(sx0,U+1,sz1))])
    k.col.append([np.array(p,float) for p in((sx1,G,sz1),(sx1,U,sz0),(sx1,U+1,sz0),(sx1,G+1,sz1))])
    # skirting
    e=.46;b=k.base
    for y,g1,g2 in((G,[(3.25-e,3.25+e),(-2.6-e,-2.6+e)],[(-3.2,-2.0),(2.57,3.43)]),(U,[(3.25-e,3.25+e),(-2.6-e,-2.6+e)],[(-2.6-e,-2.6+e),(-.2,.6),(2.57,3.43)])):
        b('z',-2-I/2,zi0,-I/2,y,-1,g1[1:]);b('z',-2-I/2,I/2,zi1,y,-1,g1[:1]);b('z',xi0,zi0,-I/2,y,1);b('z',xi0,I/2,zi1,y,1);b('x',-I/2,xi0,-2,y,-1);b('x',I/2,xi0,-2,y,1);b('x',zi1,xi0,-2,y,-1);b('x',zi0,xi0,-2,y,1);b('z',.2-I/2,zi0,zi1,y,-1,g2);b('x',zi0,-2,.2,y,1);b('z',xi1,zi0,1.4-T,y,-1,[(-1.05,-.05)] if y==G else [(-3.1,-2.1)]);b('z',XM+T/2,zi0,1.4-T,y,1,[(-1.05,-.05)] if y==G else [(-3.1,-2.1)]);b('z',xe,zi0,1.4-T,y,-1);b('x',zi0,XM+T/2,xe,y,1);b('x',1.4-T,XM+T/2,xe,y,-1)
    b('x',zi1,-.4,.2,G,-1);b('x',zi1,-2,.2,U,-1);b('x',zi0,.3,xi1,U,1)
    # ---- cellar: a store room, the listening room, and a door out to the dark space under the porch
    st='stone_wall';h1=G-.2;S=.36
    k.wall('x',Z1-S/2,S,X0,.35,C,h1,[],None,st);k.wall('x',Z0+S/2,S,X0,XM,C,h1,[],st,None);k.wall('z',X0+S/2,S,Z0,Z1,C,h1,[],st,None);k.wall('z',XM-S/2,S,Z0,1.4,C,h1,[],None,st);k.wall('z',.2,.3,Z0,Z1,C,h1,[(-3.06,-2.14,C,C+2.0)],st,st,reveal='beam')
    k.wall('x',1.4-T-.01,.02,.35,XM-S,C,h1,[CD],None,st,reveal=st)
    k.quad('dirt_floor',(X0,C,Z0),(.2,C,Z0),(.2,C,Z1),(X0,C,Z1),n=(0,1,0));k.quad('concrete',(.2,C,Z0),(XM,C,Z0),(XM,C,1.4),(.2,C,1.4),n=(0,1,0));k.quad('dirt_floor',(.05,C+.004,-3.06),(.35,C+.004,-3.06),(.35,C+.004,-2.14),(.05,C+.004,-2.14),n=(0,1,0),col=False)
    for i in range(20):
        z=Z0+.3+i*.41
        for x0,x1 in(((X0+S,.05),)+(((.35,XM-S),) if z<1 else ()) if not sz0<z<sz1 else((X0+S,sx0-.02),(sx1+.02,.05))+(((.35,XM-S),) if z<1 else ())): k.box('beam',x0,h1-.19,z-.035,x1,h1,z+.035,col=False,skip='t')
    k.box('beam',X0+S,h1-.36,-.1,sx0-.02,h1-.18,.1,col=False);k.box('beam',-3.6,C,-.09,-3.42,h1-.2,.09);k.box('beam',.35,h1-.36,-.1,XM-S,h1-.18,.1,col=False)
    # under the porch
    e0,e1=2.0,X1-T;q0,q1,qz=3.7,4.9,2.55
    for a in((e0,1.4,q0,Z1+.1),(q1,1.4,e1,Z1+.1),(q0,qz,q1,Z1+.1)): k.quad('dirt_floor',(a[0],YP,a[1]),(a[2],YP,a[1]),(a[2],YP,a[3]),(a[0],YP,a[3]),n=(0,1,0),cut=.8)
    for i in range(4): y=C+(i+1)*(YP-C)/4;k.box('concrete',q0,C-.2,1.4+i*(qz-1.4)/4,q1,y,1.4+(i+1)*(qz-1.4)/4,col=False)
    k.col.append([np.array(p,float) for p in((q0,C,1.4),(q1,C,1.4),(q1,YP,qz),(q0,YP,qz))])
    for x,n in((q0,1),(q1,-1)): k.quad(st,(x,C,1.4),(x,C,qz),(x,YP,qz),(x,YP,1.4),n=(n,0,0))
    k.box('trim',2.0,G-.32,Z1-.12,X1,G-.16,Z1+.01,col=False)
    # ---- roof
    ry,ey,ov=8.75,6.02,.42;LX=X1-X0+.7
    for s_ in(1,-1):
        zE=s_*(4.2+ov);a,b_,c,d=(X0-.35,ey,zE),(X1+.35,ey,zE),(X1+.35,ry,0),(X0-.35,ry,0);L=math.hypot(4.2+ov,ry-ey);k.quad('roof',a,b_,c,d,n=(0,1,s_*.5),uv=[(0,0),(LX,0),(LX,L),(0,L)]);k.quad('soffit',tuple(np.array(a)-[0,.12,0]),tuple(np.array(b_)-[0,.12,0]),tuple(np.array(c)-[0,.12,0]),tuple(np.array(d)-[0,.12,0]),n=(0,-1,-s_*.5),col=False)
        nr=int(LX/.55)
        for i in range(nr+1): x=X0-.35+i*LX/nr;k.beam('roof',(x,ey+.012,zE),(x,ry+.012,0),.028,.03)
        k.box('trim',X0-.35,ey-.16,zE-.02,X1+.35,ey+.01,zE+.02,col=False);k.box('gutter',X0-.35,ey-.1,zE+s_*.02,X1+.35,ey,zE+s_*.14,col=False)
    for x,n in((X0,-1),(X1,1)):
        k.quad(EB,(x,6.0,Z0),(x,6.0,Z1),(x,ry-.1,.001),(x,ry-.1,-.001),n=(n,0,0),col=False)
        for s_ in(1,-1):
            k.beam('trim',(x+n*.36,ey-.02,s_*(4.2+ov)),(x+n*.36,ry-.02,0),.03,.2);z=s_*1.55;k.box('soot',x-.01,6.55,z-.24,x+n*.012,7.2,z+.24,col=False)   # the two small attic windows
            for q in((z-.3,z-.24,6.5,7.26),(z+.24,z+.3,6.5,7.26),(z-.3,z+.3,7.2,7.28),(z-.3,z+.3,6.48,6.55),(z-.015,z+.015,6.55,7.2)): k.box('trim',x,q[2],q[0],x+n*.035,q[3],q[1],col=False)
        for s_ in(1,-1): k.beam('roof',(x+n*.375,ey+.10,s_*(4.2+ov)),(x+n*.375,ry+.10,0),.035,.07);[k.box('trim',x+n*.012,6.55+j*.217,s_*1.55-.24,x+n*.026,6.56+j*.217,s_*1.55+.24,col=False) for j in(1,2)]
        if n<0: star(k,'star_red',(X0,5.78,0.),.19,.012,'x',-1,.05)
        c=x-n*.5;k.box('chimney',c-.42,7.6,-.72,c+.42,10.35,.72,col=False);k.box('chimney',c-.5,9.95,-.8,c+.5,10.12,.8,col=False);k.box('chimney',c-.47,10.35,-.77,c+.47,10.5,.77,col=False);k.box('soot',c-.26,10.5,-.55,c+.26,10.505,.55,col=False)
    for x in(X0-.075,1.93): k.box('gutter',x-.045,-.7,Z1+.02,x+.045,6.0,Z1+.1,col=False)
    # ---- awnings: three, evenly spaced, orange canvas
    for c in(-3.75,-.9,1.1):
        y1,y2=wu[1]+.26,wu[1]-.62;w1,w2=.56,.68
        for n_,d_ in((1,0),(-1,-.012)): k.quad('awning',(c-w1,y1+d_,Z1+.02),(c+w1,y1+d_,Z1+.02),(c+w2,y2+d_,Z1+.74),(c-w2,y2+d_,Z1+.74),n=(0,n_,.8*n_),col=False);k.quad('awning',(c-w2,y2,Z1+.74),(c+w2,y2,Z1+.74),(c+w2,y2-.17,Z1+.74),(c-w2,y2-.17,Z1+.74),n=(0,0,n_),col=False)
        for s_ in(1,-1):
            for n_ in(1,-1): k.quad('awning',(c+s_*w1,y1,Z1+.02),(c+s_*w2,y2,Z1+.74),(c+s_*w2,y2-.17,Z1+.74),(c+s_*w1,y2-.05,Z1+.02),n=(n_*s_,0,0),col=False)
    # ---- the double porch, as long as the rest of the front
    PX=(2.12,3.7,6.15)
    for y,yc in((G,CG+.1),(U,6.0)):
        k.box('porch_floor',2.0,y-.16,1.4,X1-T,y,Z1,along='z');k.quad('soffit',(2,yc,1.4),(X1-T,yc,1.4),(X1-T,yc,Z1),(2,yc,Z1),n=(0,-1,0),col=False);k.box('trim',2.0,yc-.2,Z1-.17,X1-T,yc,Z1-.03,col=False)
        for x in PX+(X1-T-.07,): k.box('trim',x-.065,y,Z1-.165,x+.065,yc,Z1-.035)
        gx=((3.77,6.08),(6.22,X1-T-.14)) if y==G else ((2.19,3.63),(3.77,6.08),(6.22,X1-T-.14))
        for a,b_ in gx:   # flat painted slats, close set
            k.box('trim',a,y+.86,Z1-.15,b_,y+.92,Z1-.05,col=False);k.box('trim',a,y+.09,Z1-.12,b_,y+.15,Z1-.08,col=False);k.col.append([np.array(p,float) for p in((a-.1,y,Z1-.1),(b_+.1,y,Z1-.1),(b_+.1,y+1,Z1-.1),(a-.1,y+1,Z1-.1))])
            for i in range(int((b_-a)/.125)): k.box('trim',a+.03+i*.125,y+.15,Z1-.108,a+.088+i*.125,y+.86,Z1-.09,col=False)
    for x in PX[1:]: k.box('trim',x-.08,YP,Z1-.18,x+.08,G-.16,Z1-.02)
    # ---- brick steps
    def flight(x0,x1,z,ytop,ybot,n,tr):
        r=(ytop-ybot)/n
        for i in range(1,n): k.box('brick_bond',x0,ybot-.5,z+(i-1)*tr,x1,ytop-r*i,z+i*tr,col=False,along='x',cut=.6)
        for i in range(n): zz=z+i*tr;k.quad('brick_bond',(x0,ytop-r*(i+1),zz+.002),(x1,ytop-r*(i+1),zz+.002),(x1,ytop-r*i,zz+.002),(x0,ytop-r*i,zz+.002),n=(0,0,1),col=False)
        ze=z+(n-1)*tr;k.col.append([np.array(p,float) for p in((x0,ytop,z-.02),(x1,ytop,z-.02),(x1,ybot-.02,ze+.12),(x0,ybot-.02,ze+.12))])
        for x in(x0,x1): k.col.append([np.array(p,float) for p in((x,ybot-.4,z),(x,ybot-.4,ze),(x,ybot,ze),(x,ytop,z))])
        return ze
    k.box('brick_weave',-2.0,-1.3,Z1,.2,G-.02,Z1+1.4,along='x',cut=.6);flight(-2.0,.2,Z1+1.4,G-.02,Y0,7,.31);ze=flight(2.28,3.55,Z1,G,Y0-.1,7,.30)
    k.box('mossy',2.09,Y0-.4,ze-.1,2.21,Y0+.98,ze+.02);k.beam('mossy',(2.15,Y0+.9,ze-.04),(2.15,G+.86,Z1-.02),.05,.11);k.col.append([np.array(p,float) for p in((2.15,Y0,ze),(2.15,G,Z1),(2.15,G+.9,Z1),(2.15,Y0+.9,ze))])
    k.box('iron',-1.95,G-.02,Z1+1.12,-1.7,G+.1,Z1+1.3,col=False)
    # ---- flagstones and the narrow walks, laid by eye
    r=np.random.default_rng(12)
    def flag(P,y=Y0+.035,m='flag'):
        c=np.mean(P,0);k.quad(m,*[(p[0],y,p[1]) for p in P],n=(0,1,0),cut=.7)
        for i in range(4): p,q=P[i],P[(i+1)%4];n=np.array([(p[0]+q[0])/2-c[0],0,(p[1]+q[1])/2-c[1]]);k.quad(m,(p[0],y-.12,p[1]),(q[0],y-.12,q[1]),(q[0],y,q[1]),(p[0],y,p[1]),n=n,col=False,cut=2)
    for row,(z0,z1) in enumerate(((7.52,8.35),(8.38,9.15))):
        x=-3.4+row*.3
        while x<5.4: w=r.uniform(.9,1.6);j=lambda:r.uniform(-.05,.05);flag([(x+j(),z0+j()),(x+w+j(),z0+j()),(x+w+j(),z1+j()),(x+j(),z1+j())]);x+=w+.045
    x=5.55
    while x<11.2: w=r.uniform(1.0,1.5);j=lambda:r.uniform(-.05,.05);flag([(x+j(),7.45+j()),(x+w+j(),7.45+j()),(x+w+j(),8.1+j()),(x+j(),8.1+j())]);x+=w+.05   # the slabs along the top of the bank
    def walk(a,b,w):
        a,b=np.array(a),np.array(b);L=np.linalg.norm(b-a);d=(b-a)/L;n=np.array([-d[1],d[0]]);t=0
        while t<L-.2: l=min(r.uniform(.9,1.5),L-t);p,q=a+d*t,a+d*(t+l-.04);flag([tuple(p-n*w/2),tuple(q-n*w/2),tuple(q+n*w/2),tuple(p+n*w/2)],Y0+.02);t+=l
    walk((2.6,9.2),(-5.6,13.6),.62);walk((-3.0,8.6),(-12.6,10.3),.62);k.box('rubber',.62,Y0+.036,7.72,1.32,Y0+.056,8.2,col=False)
    # ---- the back of the house: a low ell with a brick chimney, the walled patio, the woodpile
    ex0,ex1,ez0=4.5,8.75,-10.3
    k.wall('z',ex0+.12,.24,ez0,Z0,F0,3.05,[W(-7.2,.8,G+.6,G+1.9)],'soot',EB,ends=False);k.wall('z',ex1-.12,.24,ez0,Z0,F0,3.05,[W(-7.2,.8,G+.6,G+1.9)],EB,'soot',ends=False);k.wall('x',ez0+.12,.24,ex0,ex1,F0,3.05,[W(6.6,.9,G+.6,G+1.9)],'soot',EB,ends=False)
    for z in(-7.2,): k.window('z',ex0+.12,.24,z,.8,G+.6,G+1.9,out=-1);k.window('z',ex1-.12,.24,z,.8,G+.6,G+1.9)
    k.window('x',ez0+.12,.24,6.6,.9,G+.6,G+1.9,out=-1);xm=(ex0+ex1)/2;k.quad(EB,(ex0,3.04,ez0),(ex1,3.04,ez0),(xm+.001,4.95,ez0),(xm-.001,4.95,ez0),n=(0,0,-1),col=False)
    for s_ in(1,-1):
        xe_=xm+s_*(ex1-ex0+.6)/2;L=math.hypot(xe_-xm,2.2)
        for n_,d_,m in((1,.05,'roof'),(-1,0,'soffit')): k.quad(m,(xe_,2.86+d_,ez0-.3),(xe_,2.86+d_,Z0),(xm,5.05+d_,Z0),(xm,5.05+d_,ez0-.3),n=(s_*.5*n_,n_,0),uv=[(0,0),(6.4,0),(6.4,L),(0,L)],col=n_>0)
        for i in range(11): z=ez0-.3+i*.63;k.beam('roof',(xe_,2.92,z),(xm,5.12,z),.028,.03)
    k.box('chimney',xm-.42,4.2,-9.7,xm+.42,5.4,-9.1,col=False);k.box('brick_wall',xm-.33,5.4,-9.65,xm+.33,7.3,-9.15,col=False);k.box('brick_wall',xm-.4,7.1,-9.72,xm+.4,7.25,-9.08,col=False)
    k.box('concrete',X0-.2,-1.1,-9.3,ex0,Y0+.06,Z0,cut=1);k.box(EB,X0-.2,-1.1,-9.5,-1.75,Y0+.72,-9.28);k.box(EB,-.05,-1.1,-9.5,ex0,Y0+.72,-9.28);k.box('concrete',-1.75,-1.1,-9.5,-.05,Y0+.06,-9.28)   # the gap where the path goes out to the trees
    k.box('concrete',-1.7,Y0+.05,Z0-1.15,-.1,G-.02,Z0,cut=.8)   # the back stoop
    for i in range(5): k.box('concrete',-1.7,Y0+.05,Z0-1.15-.30*(i+1),-.1,G-.02-.205*(i+1),Z0-1.15-.30*i,cut=.8)
    for x in(-1.66,-.14): k.beam('iron',(x,G-.02,Z0-1.1),(x,G+.90,Z0-1.1),.035,.035);k.beam('iron',(x,Y0+.06,Z0-2.6),(x,Y0+.92,Z0-2.6),.035,.035);k.beam('iron',(x,G+.90,Z0-1.1),(x,Y0+.92,Z0-2.6),.035,.035);k.beam('iron',(x,G+.90,Z0-.03),(x,G+.90,Z0-1.1),.035,.035)
    k.box('iron',-.28,G+2.30,Z0-.16,-.14,G+2.56,Z0-.02,col=False);k.box('glass',-.26,G+2.33,Z0-.15,-.16,G+2.53,Z0-.04,col=False)   # a lamp over it
    k.box(EB,X0-.4,-1.1,-9.5,X0-.18,Y0+.72,-5.6)
    for i in range(6):
        for j in range(9-i%2): x=-5.0+j*.27+(i%2)*.13;k.beam('barn_wood',(x,Y0+.18+i*.2,-9.1),(x+r.uniform(-.03,.03),Y0+.18+i*.2,-8.55),.19,.18)
    k.col.append([np.array(p,float) for p in((-5.2,Y0,-8.5),(-2.5,Y0,-8.5),(-2.5,Y0+1.3,-8.5),(-5.2,Y0+1.3,-8.5))])
    # kitchen worktops
    for x0,x1,z0,z1 in((.75,2.25,zi0,zi0+.6),(3.05,xi1,zi0,zi0+.6),(xi1-.6,xi1,zi0+.6,-1.6)):
        sk=x0<1
        k.box('panel',x0,G+.09,z0,x1,G+.88,z1,skip='t' if sk else '')
        if sk:   # leave a gap for the sink under the window
            for q in((x0-.01,z0,1.2,z1+.03),(2.0,z0,x1+.01,z1+.03),(1.2,z1-.03,2.0,z1+.03),(1.2,z0,2.0,z0+.05)): k.box('counter',q[0],G+.88,q[1],q[2],G+.92,q[3],col=False)
        else: k.box('counter',x0-.01,G+.88,z0,x1+.01,G+.92,z1+.03 if z1<zi0+1 else z1,col=False)
        if x1-x0>.7:
            for i in range(int((x1-x0)/.48)): a=x0+.02+i*.48;k.box('trim',a,G+.14,z1,a+.44,G+.66,z1+.02,col=False);k.box('trim',a,G+.69,z1,a+.44,G+.86,z1+.02,col=False);k.box('iron',a+.17,G+.76,z1+.02,a+.27,G+.78,z1+.045,col=False)
        else:
            for i in range(3): a=z0+.05+i*.5;k.box('trim',x0-.02,G+.14,a,x0,G+.66,a+.46,col=False);k.box('trim',x0-.02,G+.69,a,x0,G+.86,a+.46,col=False)
    k.box('panel',2.55,G+1.5,zi0,2.95,G+2.4,zi0+.32);k.box('panel',4.3,G+1.5,zi0,xi1,G+2.4,zi0+.32)
    # hearth in the front room
    k.box('chimney',-4.55,G,I/2,-3.15,CG,.42);k.box('soot',-4.2,G+.02,.40,-3.5,G+.8,.425,col=False);k.box('stair',-4.7,G+1.18,I/2,-3.0,G+1.25,.62);k.box('stone_wall',-4.7,G,.42,-3.0,G+.04,.85,col=False)
    export(OUT+'house.glb',k.bake('House',OUT,cells=([-2.0,.2,5.5],[.31,3.3,6.05],[0.,4.21]),tag=lambda c,m:'' if c[1]>.31 or (m not in('ext_brick','trim','mossy','rubber') and c[1]<.31 and c[0]<5.5 and c[2]>-4.2 and (c[2]<1.39 or c[0]<2 and c[2]<4.2)) else 'Y'))
def leaf(n,w,h,m,panes=False,out='trim'):
    k=Kit();t=.042;k.box(m,0,0,-t/2,w,h,t/2,col=False,cut=5)
    for s_ in(1,-1):
        z=s_*t/2;Q=[(.12,.18,w-.12,h*.42),(.12,h*.5,w-.12,h-.14)]
        for a,b,c,d in Q:
            if panes and d>h*.6:
                k.quad('glass',(a,b,z+s_*.004),(c,b,z+s_*.004),(c,d,z+s_*.004),(a,d,z+s_*.004),n=(0,0,s_),col=False,cut=9);[k.box(m,x-.012,b,min(z,z+s_*.012),x+.012,d,max(z,z+s_*.012),col=False) for x in(a,(a+c)/2,c)];[k.box(m,a,y-.012,min(z,z+s_*.012),c,y+.012,max(z,z+s_*.012),col=False) for y in(b,(b+d)/2,d)];continue
            for q in((a,b,a+.025,d),(c-.025,b,c,d),(a,b,c,b+.025),(a,d-.025,c,d)): k.box(m,q[0],q[1],min(z,z+s_*.01),q[2],q[3],max(z,z+s_*.01),col=False)
        k.box('brass',w-.085,h*.47,min(z,z+s_*.05),w-.045,h*.47+.04,max(z,z+s_*.05),col=False);k.box('brass',w-.095,h*.44,min(z,z+s_*.006),w-.035,h*.53,max(z,z+s_*.006),col=False)
    return k.bake(n,OUT,ao=False)
def backdoor():
    """Half glass, so you can see what is standing on the stoop."""
    k=Kit();m='door_paint';t=.021;w,h=.99,2.11;y0,y1,x0,x1=1.00,1.97,.13,.86;B=lambda a,b,c,d,z0=-t,z1=t,q=m:k.box(q,a,b,z0,c,d,z1,col=False,cut=5)
    B(0,0,w,y0);B(0,y0,x0,h);B(x1,y0,w,h);B(x0,y1,x1,h)
    for s_ in(1,-1):
        z=s_*t
        for a,b,c,d in((.14,.18,.46,.84),(.53,.18,.85,.84)):
            for q in((a,b,a+.025,d),(c-.025,b,c,d),(a,b,c,b+.025),(a,d-.025,c,d)): B(q[0],q[1],q[2],q[3],min(z,z+s_*.01),max(z,z+s_*.01))
        for q in((x0-.02,y0-.02,x0+.012,y1+.02),(x1-.012,y0-.02,x1+.02,y1+.02),(x0,y0-.02,x1,y0+.012),(x0,y1-.012,x1,y1+.02)): B(q[0],q[1],q[2],q[3],min(z,z+s_*.012),max(z,z+s_*.012))
        k.box('brass',w-.085,.93,min(z,z+s_*.05),w-.045,.97,max(z,z+s_*.05),col=False);k.box('brass',w-.095,.86,min(z,z+s_*.006),w-.035,1.04,max(z,z+s_*.006),col=False)
    for i in(1,2): x=x0+(x1-x0)*i/3;B(x-.012,y0,x+.012,y1,-.014,.014)
    for i in(1,2): y=y0+(y1-y0)*i/3;B(x0,y-.012,x1,y+.012,-.014,.014)
    k.quad('pane',(x0,y0,0),(x1,y0,0),(x1,y1,0),(x0,y1,0),n=(0,0,1),col=False,cut=9)
    return k.bake('door_back',OUT,ao=False)
def doors():
    clear();o=[]
    o+=leaf('door_in',.91,2.05,'door_paint');o+=leaf('door_front',.99,2.11,'door_red',True);o+=backdoor();o+=leaf('door_cellar',.75,1.97,'old_wood')
    k=Kit()
    for i in range(6): k.box('barn_white',i*.2,0,-.02,i*.2+.19,2.3,.02,col=False,cut=5)
    for y in(.25,2.0): k.box('barn_white',0,y,.02,1.19,y+.14,.045,col=False)
    k.beam('barn_white',(.06,.4,.035),(1.12,1.98,.035),.13,.025);o+=k.bake('door_barn',OUT,ao=False)
    k=Kit()
    for i in range(3): k.box('green_paint',0,0,i*.165,2.72,.035,i*.165+.16,col=False,cut=5)
    for x in(.3,2.3): k.box('green_paint',x,.035,0,x+.12,.06,.49,col=False)
    o+=k.bake('door_hatch',OUT,ao=False);o+=leaf('door_plank',.99,1.98,'green_paint');export(OUT+'doors.glb',o)
if __name__=='__main__': house();doors()
