"""Masters every sound in the game: voices through tape, telephone or air, field recordings into loops and one-shots, and synthesised effects."""
import numpy as np,soundfile as sf,librosa,os,sys,json
from scipy.signal import butter,sosfilt,sosfiltfilt,fftconvolve,resample_poly
sys.path.insert(0,'../voice');from lines import L
SR=44100;A='/home/claude/art/';O='/home/claude/fermi/game/assets/audio/';R=np.random.default_rng(11)
for d in('voice','sfx','loop'): os.makedirs(O+d,exist_ok=True)
def bp(x,lo,hi,o=3): return sosfiltfilt(butter(o,[lo,hi],'band',fs=SR,output='sos'),x,axis=0)
def lp(x,f,o=3): return sosfiltfilt(butter(o,f,'low',fs=SR,output='sos'),x,axis=0)
def hp(x,f,o=3): return sosfiltfilt(butter(o,f,'high',fs=SR,output='sos'),x,axis=0)
def rms(x): return np.sqrt((x**2).mean()+1e-12)
def nrm(x,db=-20,pk=.94): x=x*10**(db/20)/rms(x);m=np.abs(x).max();return x*min(1,pk/m)
def soft(x,k=1.): return np.tanh(x*k)/np.tanh(k)
def save(p,x,q=.5):
    x=np.clip(np.nan_to_num(x),-1,1).astype(np.float32)
    with sf.SoundFile(O+p+'.ogg','w',SR,1 if x.ndim==1 else x.shape[1],format='OGG',subtype='VORBIS',compression_level=1-q) as f:
        for i in range(0,len(x),SR): f.write(x[i:i+SR])
def load(n,mono=True,dur=None):
    x,_=librosa.load(A+f'fs/{n}.ogg',sr=SR,mono=mono,duration=dur);return x if mono else (x.T if x.ndim>1 else np.stack([x,x],1))
def fade(x,a=.005,b=.03):
    n=len(x);i,j=int(a*SR),int(b*SR);w=np.ones(n);w[:i]=np.linspace(0,1,i);w[n-j:]=np.linspace(1,0,j);return x*(w if x.ndim==1 else w[:,None])
def loop(x,cf=2.):
    c=int(cf*SR);c=min(c,len(x)//3);t=np.linspace(0,1,c);t=t[:,None] if x.ndim>1 else t;h=x[:c]*np.sqrt(t)+x[-c:]*np.sqrt(1-t);return np.concatenate([h,x[c:-c]])
def ir(sec,lpf,seed=1): r=np.random.default_rng(seed);n=int(sec*SR);h=r.normal(size=n)*np.exp(-np.arange(n)/SR*6.9/sec);h=lp(h,lpf);return h/np.sqrt((h**2).sum())
def verb(x,sec,mix,lpf=3500): return np.pad(x,(0,int(sec*SR)))+mix*np.pad(fftconvolve(x,ir(sec,lpf)),(0,1))
noise=lambda s:R.normal(size=int(s*SR));T=lambda s:np.arange(int(s*SR))/SR
def raw(i):   # this build's performance of a line, or the last one if there isn't one
    f=A+f'voice/z3/{i}.wav';return librosa.load(f if os.path.exists(f) else A+f'voice/raw/{i}.wav',sr=SR)[0]
def level(x,db,ratio=2.2,knee=-26):   # evens a performance out, so a murmur still carries on a phone
    e=np.sqrt(np.convolve(x**2,np.ones(int(.05*SR))/int(.05*SR),'same')+1e-10);d=20*np.log10(e/(rms(x)+1e-9));g=np.where(d>0,-d*(1-1/ratio),np.clip(-d*.25,0,4));g=np.convolve(g,np.ones(int(.03*SR))/int(.03*SR),'same');return nrm(x*10**(g/20),db)
def voices(only=None):
    for i,(who,_,_) in L.items():
        if only and i not in only: continue
        x=fade(hp(raw(i),70),.004,.05)
        if i[0]=='m' and i[1:].isdigit(): save('voice/'+i,mimic(nrm(x,-20),i),.45);continue
        if who=='walt' and i[0]=='p':   # the opening: in the room with him, with the machine running
            x=level(np.pad(x,(int(.1*SR),int(.3*SR))),-18);n=len(x);x=nrm(verb(x,.42,.07,5200)[:n],-18)+bp(noise(n/SR+.01)[:n],700,7000)*.0022
        elif i[0]=='w':   # through a cellar door and a floor
            x=level(np.pad(x,(int(.05*SR),int(.5*SR))),-17);n=len(x);x=nrm(verb(bp(x,110,820),.5,.22,900)[:n],-16)
        elif who=='radio':   # a small speaker on a kitchen counter. It stops dead
            x=nrm(bp(soft(nrm(x,-14),2.4),420,3300),-18)+bp(noise(len(x)/SR+.01)[:len(x)],500,4000)*.005;x[-int(.004*SR):]*=np.linspace(1,0,int(.004*SR))
        elif i[0]=='y': x=nrm(hp(x,80),-19.5)   # out of doors, in the sun, with nothing in between
        elif who=='kid': x=nrm(hp(x,130),-20)
        elif who=='walt':
            x=level(x,-18);n=len(x)+int(.35*SR);x=np.pad(x,(int(.12*SR),n-len(x)-int(.12*SR)));t=np.arange(n)/SR
            w=t+.0008*np.sin(2*np.pi*.7*t)+.00008*np.sin(2*np.pi*9.3*t+1);x=np.interp(w*SR,np.arange(n),x);x=bp(soft(x,1.5),95,7600)*(1-.07*np.clip(np.interp(t,np.arange(0,t[-1]+1,.13),R.normal(size=len(np.arange(0,t[-1]+1,.13)))),0,2))
            x=nrm(x,-18.5)+bp(noise(n/SR+.01)[:n],700,7000)*.0042
        elif who in('dale','carol','mach'): x=nrm(bp(soft(nrm(x,-16),2.2),300,3500),-19.5);x=x+bp(noise(len(x)/SR+.01)[:len(x)],400,3000)*.0035
        elif who=='nell': x=level(x,-19.5)
        elif who=='whis': x=level(hp(x,130),-22.5)
        elif who=='ruthday': x=nrm(hp(x,110),-20)
        elif who=='ruth':
            y=librosa.effects.pitch_shift(x,sr=SR,n_steps=-3);x=nrm(verb(lp(x+.55*np.pad(y,(300,0))[:len(x)],5200),2.4,.5,2400),-22)
        save('voice/'+i,x,.5)
def slices(src,name,k,db=-23,mind=.24,ln=.42):
    x=hp(load(src),45);e=librosa.onset.onset_detect(y=x,sr=SR,units='samples',backtrack=True,delta=.06,wait=int(mind*SR/512));c=[]
    for a in e:
        s=x[max(0,a-300):a+int(ln*SR)]
        if len(s)>.2*SR: c.append((rms(s),s))
    c.sort(key=lambda z:-z[0]);c=c[len(c)//8:len(c)//8+k*2]
    for i,(_,s) in enumerate(c[:k]): save(f'sfx/{name}_{i}',fade(nrm(s,db,.8),.002,.12))
    print(name,len(c[:k]),end=' ')
def one(src,name,db=-20,a=0,b=None,f=None):
    x=load(src);x=x[int(a*SR):int(b*SR) if b else None];x,_=librosa.effects.trim(x,top_db=45);x=f(x) if f else x;save('sfx/'+name,fade(nrm(x,db),.003,.08))
def bed(src,name,db=-24,dur=48,skip=1,f=None):
    x=load(src,False,dur+skip);x=x[int(skip*SR):];x=f(x) if f else x;save('loop/'+name,loop(nrm(x,db,.8)),.45)
def field():
    bed('wind_field_0','wind_low',f=lambda x:hp(x,40));bed('wind_howl_0','wind_high',f=lambda x:hp(x,60));bed('wind_trees_1','wind_trees',dur=50);bed('wind_field_1','wind_grass',f=lambda x:hp(x,90));bed('corn_0','corn_bed',-28,30);bed('crickets_0','crickets',-26);bed('crickets_1','crickets_far',-30);bed('day_amb_0','day',-26)
    for s,n,d in(('tape_hiss_0','tape',-34),('tv_static_0','static',-24),('fridge_0','fridge',-32),('drip_0','drip',-30),('clock_tick_0','clock',-28),('radio_0','radio',-24),('flies_0','flies',-28),('heart_0','heart',-20),('drone_0','drone_a',-24),('drone_1','drone_b',-22),('buzz_0','hum',-34),('breath_scared_1','breath',-26),('car_idle_0','car',-24)): bed(s,n,d,30,0 if s!='car_idle_0' else 15)
    slices('step_leaves_1','step_leaves',7);slices('step_grass_0','step_grass',6,-27);slices('step_wood_0','step_wood',7);slices('step_stone_0','step_stone',7);slices('step_leaves_0','step_gravel',7);slices('step_hay_0','step_hay',6,-25);slices('corn_1','corn',7,-24,.3,.7);slices('floor_creak_2','creak',6,-25,.8,1.3);slices('strings_1','scrape',4,-24,1.2,2.6);slices('bones_0','bone',6,-20,.2,.35)
    for a in(('floor_creak_0','creak_big',-22),('floor_creak_1','creak_long',-23),('barn_creak_0','barn_creak',-22),('door_creak_1','door_open',-26),('door_creak_2','door_open2',-26),('door_close_1','door_close',-20),('door_slam_0','door_slam',-14),('unlock_0','unlock',-22),('drawer_0','drawer',-24),('switch_0','switch',-24),('beep_0','beep',-24),('tape_click_0','tape_click',-22),('clock_chime_0','chime',-19),('alarm_0','alarm',-17),('gasp_0','gasp_a',-20),('gasp_1','gasp_b',-20),('scream_0','scream_a',-15),('scream_1','scream_b',-14),('exhale_0','hiss',-18),('stinger_0','hit_a',-15),('stinger_1','hit_b',-16),('stinger_2','boom',-16),('strings_0','strings',-20),('crank_0','crank',-18),('crank_1','crank_b',-18),('car_door_0','car_door',-20),('knock_0','knock',-20),('click_0','click',-26),('keys_0','keys',-24),('chain_0','chain',-24),('rope_0','rope',-26),('cloth_0','cloth',-28),('glass_0','glass',-18),('chair_0','chair',-22),('paper_0','paper',-26),('owl_0','owl',-24),('fox_1','fox',-20),('turkey_0','turkey',-22),('turkey_1','turkey_putt',-22),('breath_scared_0','breath_out',-24),('tap_0','tap',-26)): one(*a)
    one('door_lock_0','locked',-22,0,1.6);one('phone_0','phone',-16,0,3.4);one('ringing_0','tinnitus',-34,0,10)
def synth():
    e=lambda t,d:np.exp(-t/d)
    t=T(.16);save('sfx/shutter',nrm(bp(noise(.16)[:len(t)],900,8000)*(e(t,.008)+.8*(t>.07)*e(np.abs(t-.07),.01)),-16))
    t=T(.5);save('sfx/thud',nrm(np.sin(2*np.pi*(52+40*e(t,.03))*t)*e(t,.12)+.35*lp(noise(.5)[:len(t)],500)*e(t,.05),-15))
    for i,(f,d) in enumerate(((210,.05),(310,.04),(170,.07))): t=T(.4);x=sum(np.sin(2*np.pi*f*m*t+m)*e(t,d/m**.5) for m in(1,1.62,2.41,3.9))+.7*bp(noise(.4)[:len(t)],300,4000)*e(t,.012);x=x+.4*np.pad(x,(int(.11*SR),0))[:len(t)]+.2*np.pad(x,(int(.18*SR),0))[:len(t)];save(f'sfx/drop_wood_{i}',nrm(x,-18))
    for i,f in enumerate((640,910)): t=T(1.1);x=sum(np.sin(2*np.pi*f*m*t)*e(t,.22/m**.6) for m in(1,1.51,2.27,3.16,4.4))+.5*bp(noise(1.1)[:len(t)],1500,9000)*e(t,.01);x=x+.5*np.pad(x,(int(.16*SR),0))[:len(t)]+.3*np.pad(x,(int(.25*SR),0))[:len(t)];save(f'sfx/drop_metal_{i}',nrm(x,-19))
    t=T(.7);save('sfx/breaker',nrm(np.sin(2*np.pi*75*t)*e(t,.06)+bp(noise(.7)[:len(t)],200,3500)*e(t,.02)+.12*np.sign(np.sin(2*np.pi*120*t))*e(np.abs(t-.12),.1),-15))
    t=T(.12);save('sfx/pickup',nrm(bp(noise(.12)[:len(t)],400,5000)*e(np.abs(t-.03),.018),-26))
    t=T(.25);save('sfx/receiver',nrm(bp(noise(.25)[:len(t)],500,4000)*(e(t,.01)+.6*(t>.1)*e(np.abs(t-.1),.012)),-20))
    t=T(16);k=np.clip(1-np.abs(t-8)/8,0,1)**1.6;f=86*(1+.05*np.tanh((8-t)));ph=2*np.pi*np.cumsum(f)/SR;x=sum(np.sin(ph*m+m)/m**.9 for m in range(1,14))*(1+.3*np.sin(2*np.pi*11*t));x=lp(x,1500)*k;save('sfx/plane',nrm(np.stack([x*np.sqrt(np.clip(1-t/16,0,1)),x*np.sqrt(np.clip(t/16,0,1))],1),-20,.8))
    t=T(9);n=noise(9)[:len(t)];x=lp(n,140)*3*np.clip(t/1.5,0,1)*e(np.clip(t-4,0,9),1.8)
    for _ in range(90): a=R.uniform(.3,6.2);d=R.uniform(.05,.3);x+=R.uniform(.05,.3)*bp(n,R.uniform(90,400),R.uniform(700,2600))*np.where(t>a,e(t-a,d),0)
    save('sfx/collapse',nrm(x,-14))
    # the Quiet arriving: pressure you feel instead of hear
    t=T(20);x=np.sin(2*np.pi*31*t)*(.7+.3*np.sin(2*np.pi*.17*t))+.6*np.sin(2*np.pi*46.5*t+1)*(.5+.5*np.sin(2*np.pi*.11*t));z=.012*np.sin(2*np.pi*7900*t);save('loop/pressure',loop(nrm(np.stack([x+z,np.roll(x,900)+.7*z],1),-15,.85)),.6)
    b=load('breath_scared_0')[:int(6*SR)];b=librosa.effects.pitch_shift(b,sr=SR,n_steps=-9);b=np.stack([b,np.roll(b,500)],1);save('loop/hush_breath',loop(nrm(lp(b,1900),-24),.8))
    f=load('fox_0')[:int(9*SR)];for_=librosa.effects.pitch_shift(f,sr=SR,n_steps=-7);save('sfx/shriek_far',nrm(verb(lp(for_,2600),3.5,.8),-20))
    s1=load('scream_2')[:int(3.2*SR)];s2=load('fox_1')[:int(3.2*SR)];n=min(len(s1),len(s2));x=soft(nrm(librosa.effects.pitch_shift(s1[:n],sr=SR,n_steps=-5),-14)+nrm(librosa.effects.pitch_shift(s2[:n],sr=SR,n_steps=-11),-16),2);save('sfx/kill_hush',nrm(fade(verb(x,1.4,.35,5000),.001,.5),-11,.98))
    s1=load('scream_1')[:int(2.6*SR)];x=soft(nrm(librosa.effects.pitch_shift(s1,sr=SR,n_steps=4),-13)+np.pad(nrm(load('bones_0')[:int(1.5*SR)],-14),(0,len(s1)-int(1.5*SR))),1.6);save('sfx/kill_rafter',nrm(fade(verb(x,1.,.3,5000),.001,.4),-11,.98))
    w=[librosa.load(A+f'voice/raw/{i}.wav',sr=SR)[0] for i in('n203','r2','n202','r1','n116','n309')];n=int(5*SR);x=np.zeros((n,2))
    for k in range(34): y=w[k%6][::-1 if k%3==0 else 1];y=librosa.effects.pitch_shift(y,sr=SR,n_steps=float(R.uniform(-6,1)));a=R.integers(0,n-100);y=y[:n-a];p=R.uniform();x[a:a+len(y),0]+=y*p*R.uniform(.3,1);x[a:a+len(y),1]+=y*(1-p)*R.uniform(.3,1)
    save('loop/murmur',loop(nrm(hp(x,160),-27),1.))
    # Ruth, humming. An original lullaby, in 3/4, closed-mouth voice model
    Q=[(57,1),(60,1),(64,1),(62,2),(60,1),(59,1),(60,1),(62,1),(57,3),(57,1),(60,1),(64,1),(67,2),(64,1),(62,1),(60,1),(59,1),(57,3)];be=.74;t=T(sum(d for _,d in Q)*be+1);f0=np.zeros(len(t));am=np.zeros(len(t));a=0
    for m,d in Q: i,j=int(a*SR),int((a+d*be)*SR);f0[i:j]=440*2**((m-69+12)/12)*.5*2**.0;u=np.linspace(0,1,j-i);am[i:j]=np.minimum(1,u*9)*np.minimum(1,(1-u)*7)*(.8+.2*np.sin(np.pi*u));a+=d*be
    f0[f0==0]=f0[f0>0][-1];g=np.ones(int(.07*SR));f0=np.convolve(np.pad(f0,len(g),mode='edge'),g/len(g),'same')[len(g):-len(g)];vib=1+.009*np.sin(2*np.pi*5.1*t+np.sin(t))*np.clip(np.sin(t*.7)+.7,0,1);jit=1+.0025*lp(noise(len(t)/SR+.01)[:len(t)],12)*20;ph=2*np.pi*np.cumsum(f0*2*vib*jit)/SR
    x=sum(np.sin(ph*k+k*.3)*np.exp(-((k*440-280)/520)**2*.5)/k**1.1 for k in range(1,9))+.05*bp(noise(len(t)/SR+.01)[:len(t)],300,1800);x=x*lp(am,14);x=x+.25*bp(x,900,1500);h=nrm(x,-20);save('sfx/hum',h)
    y=verb(lp(h,2300),3.2,.9,2000);save('loop/hum_far',np.stack([y,np.roll(y,1300)],1)*.8,.5);z=bp(soft(nrm(h,-15),2.4),260,2600);save('loop/hum_radio',nrm(z+.10*bp(noise(len(z)/SR+.01)[:len(z)],300,5000)*rms(z)*4,-20))
    t=T(4.2);x=np.sum([np.sin(2*np.pi*f*t*(1+.0008*k))*e(np.abs(t-3.9),.9) for k,f in enumerate((92,97.5,138,146,277,293,415,440,622))],0);save('sfx/swell',nrm(np.stack([x,np.roll(x,700)],1)*np.clip(t/4,0,1)[:,None]**2,-16,.95))
def farm13():
    """Build 1.3: a dog that isn't one, a hearing aid that can hear itself, and a clock being wound."""
    x,_=librosa.load(A+'new/dogs/719810.ogg',sr=SR);x,_=librosa.effects.trim(x,top_db=38);x=fade(x,.002,.05);y=verb(x,1.5,.16,2600)   # one bark, and the yard it was let go in. Always the same one
    save('sfx/bark',nrm(y,-15,.94))
    t=T(2.6);k=np.clip(t/.5,0,1)**2*np.clip((2.6-t)/.3,0,1);f=2760+34*np.sin(2*np.pi*.9*t)+160*np.clip((t-1.3)/.4,0,1);ph=2*np.pi*np.cumsum(f)/SR;x=np.sin(ph)*k*(1+.16*np.sin(2*np.pi*6.3*t))+.16*np.sin(2*ph+1)*k+.05*bp(noise(2.61)[:len(t)],1500,6000)*k
    save('sfx/squeal',nrm(soft(x,1.4),-21,.8));one('wind_key_0','wind_key',-22,0,2.6)
def farm14():
    """The cat who waits at the porch door, and the one who only looks like her."""
    c=lambda n,a=0,b=None:(lambda x:x[int(a*SR):int(b*SR) if b else None])(librosa.load(A+f'new/cats/{n}.ogg',sr=SR)[0]);tr=lambda x:librosa.effects.trim(x,top_db=36)[0]
    for i,x in enumerate((c('meow2_0'),c('meow2_1'),c('meow2_2',.38,1.6))): save(f'sfx/meow_{i}',fade(nrm(tr(x),-20,.9),.003,.06))
    for i,(a,b) in enumerate(((.5,1.75),(2.25,3.45),(4.5,6.0))): save(f'sfx/scratch_{i}',fade(nrm(hp(c('meow_0',a,b),420),-21,.9),.01,.08))
    save('sfx/growl',fade(nrm(tr(c('growl_0',0,2.6)),-21,.9),.02,.25))
    x=tr(c('meow2_0'));n=len(x);k=int(.11*SR);a=int(n*.30);st=x[a:a+k]*np.hanning(k)**.25;y=np.concatenate([x[:a],st,st,st,st*.9,x[a:]]);y=librosa.effects.pitch_shift(y,sr=SR,n_steps=-3.4);t=np.arange(len(y))/SR
    w=np.cumsum(1-.34*np.clip((t-t[-1]*.45)/(t[-1]*.55),0,1));m=int(len(y)*1.22);z=np.interp(np.linspace(0,len(y)-1,m)**1.0*1.0,w,y);lo=librosa.effects.pitch_shift(z,sr=SR,n_steps=-12);z=z+.8*lp(lo,1900);save('sfx/meow_wrong',fade(nrm(verb(soft(nrm(z,-18),1.6),1.2,.12,2600),-18,.9),.004,.2))
def mimic(x,i):
    """A voice put together by something that has only heard it: each piece at its own pitch, a stuck syllable, and another throat underneath."""
    r=np.random.default_rng(sum(map(ord,i)));e=lp(np.abs(x),18);q=max(.02,np.quantile(e,.35));cuts=[0];k=int(.16*SR)
    for n in range(k,len(x)-k,200):
        if e[n]<q and e[n]==e[max(0,n-900):n+900].min() and n-cuts[-1]>k: cuts.append(n)
    cuts.append(len(x));out=[]
    for j,(a,b) in enumerate(zip(cuts[:-1],cuts[1:])):
        y=x[a:b]
        if len(y)>2400: y=librosa.effects.pitch_shift(y,sr=SR,n_steps=float(r.uniform(-1.5,1.1)-.5*(j%2)))
        y=fade(y,.004,.012)
        if j==1 and len(y)>.3*SR: st=fade(y[:int(.085*SR)],.003,.02);out+=[st,np.zeros(int(.05*SR)),st,np.zeros(int(.07*SR))]
        out+=[y,np.zeros(int(r.uniform(.02,.12)*SR))]
    y=librosa.effects.time_stretch(np.concatenate(out),rate=.90);lo=librosa.effects.pitch_shift(y,sr=SR,n_steps=-11);n=bp(noise(len(y)/SR+.01)[:len(y)],300,3600)*lp(np.abs(y),26)*2.2;t=np.arange(len(y))/SR;y=nrm(y,-20)+.34*nrm(lo,-20)*(1+.5*np.sin(2*np.pi*23*t))+.30*nrm(n,-22)
    if i in('m404','m405'): y=lp(y,1900)+.10*y   # through a door
    return nrm(verb(y,1.3 if i in('m404','m405') else 2.2,.16 if i!='m406' else .7,2600),-20 if i!='m406' else -24)
def woods():
    bed('fire_1','fire',-20,30,f=lambda x:np.tanh(hp(x,45)/(rms(x)+1e-9)*.9)*.5);slices('branch_break_0','twig',4,-20,.10,.30)
    for k in range(4): y,_=sf.read(O+f'sfx/twig_{k}.ogg');save(f'sfx/twig_{k}',np.pad(soft(y/np.abs(y).max(),2.)*.85,(0,int(.1*SR))));one('branch_break_1','branch',-18);one('cans_0','cans',-22);one('chair_wood_1','chair_wood',-22);one('knock_wood_1','knock_slow',-18,f=lambda x:verb(x,1.1,.18,1800))
    wood=load('step_wood_0');e=librosa.onset.onset_detect(y=hp(wood,45),sr=SR,units='samples',backtrack=True,delta=.06,wait=40)
    for k,a in enumerate(e[3:7]): y=librosa.effects.pitch_shift(wood[a:a+int(.5*SR)],sr=SR,n_steps=-4);y=lp(y,620)+.25*lp(noise(.5)[:len(y)],500)*np.exp(-np.arange(len(y))/SR*26);save(f'sfx/above_{k}',nrm(verb(fade(y,.003,.1),1.6,.30,900),-19,.95))   # somebody on the boards over your head
    def blow(d,f0,f1,w): t=T(d);return bp(noise(d+.01)[:len(t)],f0,f1)*np.clip(t/.012,0,1)*np.exp(-np.maximum(0,t-.05)/w)
    y=np.zeros(int(1.5*SR));p1=blow(.55,500,4800,.10)+.35*blow(.55,1400,2100,.14);y[:len(p1)]+=p1;q=blow(.4,500,3600,.07)*.5;y[int(.42*SR):int(.42*SR)+len(q)]+=q;save('sfx/snort',nrm(verb(y,2.4,.35,3200),-19,.95))   # a deer's alarm
    cl=np.zeros(int(1.3*SR));t0=.02
    for k in range(17): t=T(.06);f=R.uniform(1500,3300);h=(np.sin(2*np.pi*f*t)+.6*np.sin(2*np.pi*f*2.31*t))*np.exp(-t*R.uniform(70,130));a=int(t0*SR);cl[a:a+len(h)]+=h*R.uniform(.4,1);t0+=R.uniform(.024,.095)
    save('sfx/rattle',nrm(verb(cl,1.2,.16,4200),-21,.95))   # antler on antler
    tp=np.zeros(int(1.5*SR))
    for a in(.05,.40,.75,1.02): t=T(.10);h=sum(np.sin(2*np.pi*f*t)*np.exp(-t*d) for f,d in((3140,110),(5230,150),(7900,220),(880,90)));tp[int(a*SR):int(a*SR)+len(h)]+=h
    save('sfx/glass_tap',nrm(tp+.02*bp(noise(1.51)[:len(tp)],2000,8000)*lp(np.abs(tp),30),-24,.9))
    hd=load('door_lock_0');hd=librosa.effects.time_stretch(hd[:int(1.1*SR)],rate=.42);t=np.arange(len(hd))/SR;sq=np.sin(2*np.pi*np.cumsum(620+160*np.sin(t*2.1)+40*lp(noise(len(t)/SR+.01)[:len(t)],9)*20)/SR)*np.clip(t/1.0,0,1)*np.exp(-np.maximum(0,t-1.5)*3);save('sfx/handle',nrm(hp(hd,120)+.05*bp(sq,400,4000),-21,.95))   # a knob turned very slowly
    b=librosa.effects.pitch_shift(load('elk_1'),sr=SR,n_steps=-3);b2=librosa.effects.pitch_shift(load('squeal_0'),sr=SR,n_steps=-9);m=np.zeros(max(len(b),len(b2))+SR);m[:len(b)]+=nrm(b,-18);m[int(.1*SR):int(.1*SR)+len(b2)]+=nrm(b2,-20)*.8;m,_=librosa.effects.trim(m,top_db=40);save('sfx/bellow',nrm(verb(fade(soft(m,1.5),.01,.2),2.6,.30,2600),-15,.97))
    h=librosa.effects.pitch_shift(load('elk_0'),sr=SR,n_steps=-2);save('sfx/howl_far',nrm(verb(lp(h,1500),4.5,1.1,1300),-24))
    t=T(2.9);cu=sum(np.sign(np.sin(2*np.pi*np.cumsum(f*(1+.10*np.clip(t/2.4,0,1)+.012*np.sin(2*np.pi*(6+k*.7)*t+k)))/SR)) for k,f in enumerate((622,659,698,740,784,1318,1397)));cu=lp(hp(cu,500),6200)*np.clip(t/.006,0,1)*np.exp(-t*1.25)*(1+.5*np.sign(np.sin(2*np.pi*15*t)));sb=np.sin(2*np.pi*np.cumsum(66*np.exp(-t*1.1)+27)/SR)*np.exp(-t*1.5);st=load('stinger_2');z=nrm(cu,-19)+1.1*nrm(sb,-15);z[:min(len(z),len(st))]+=nrm(st,-17)[:len(z)];save('sfx/shock',nrm(fade(verb(soft(z,1.3),1.5,.15),.001,.4),-12.5,.98))
    ks=load('scream_1');n=int(1.5*SR);ks=librosa.effects.pitch_shift(ks[:n],sr=SR,n_steps=-5);z=np.zeros(n);z[:len(ks)]+=nrm(ks,-15);bb=nrm(b,-15)[:n];z[:len(bb)]+=bb;ck=nrm(cl,-17)[:n];z[:len(ck)]+=ck;save('sfx/kill_upright',nrm(fade(soft(z,1.7),.001,.12),-10.5,.98))
def drops(d,rate,lo,hi,seed,wet=.0):   # water is mostly bubbles: each one a short note that bends upwards
    r=np.random.default_rng(seed);x=np.zeros((int(d*SR),2));n=int(d*rate)
    for _ in range(n):
        t0=int(r.uniform(0,d)*SR);f=np.exp(r.uniform(np.log(lo),np.log(hi)));k=r.uniform(.006,.030)*(900/f)**.35;t=np.arange(int(min(.25,k*8)*SR))/SR;y=np.sin(2*np.pi*(f*t+f*r.uniform(.5,3.2)*t*t))*np.exp(-t/k)*np.clip(t/.0007,0,1)*r.pareto(2.6)*.25;p=r.uniform(.15,.85);e=min(len(y),len(x)-t0);x[t0:t0+e]+=np.c_[y*np.sqrt(1-p),y*np.sqrt(p)][:e]
    return x
def cave():
    """Chapter Six. Nothing down there but water, rock, and whatever has a pulse."""
    st=lambda d:np.stack([noise(d),noise(d)],1);V=lambda x,s,m,f=3000:np.stack([verb(x[:,c],s,m,f) for c in(0,1)],1)
    x=drops(26,150,420,4200,1)+.35*drops(26,40,180,700,2)+bp(st(26),900,7000)*.010;save('loop/trickle',nrm(soft(nrm(loop(x,2.),-19),2.2),-22))                          # a thread of water falling into a pool
    x=drops(30,5,160,620,3)*1.2+lp(st(30),95)*.9*(1+.5*np.sin(T(30)*2*np.pi/7.5))[:,None];save('loop/under',nrm(soft(nrm(loop(lp(x,700),2.),-17),1.8),-19))         # with your head under
    t=T(40);x=lp(st(40),60)*(1+.35*np.sin(2*np.pi*t/20))[:,None]+.55*bp(st(40),70,240);save('loop/cave',nrm(loop(x,3.),-30))
    for i in range(4):   # a foot into shallow water
        d=.55;t=T(d);r=np.random.default_rng(40+i);b=bp(r.normal(size=len(t)),500,6500)*np.clip(t/.006,0,1)*np.exp(-t/.055)+.35*bp(r.normal(size=len(t)),900,9000)*np.clip((t-.05)/.05,0,1)*np.exp(-np.clip(t-.05,0,9)/.09);save(f'sfx/step_water_{i}',fade(nrm(b+2.2*drops(d,90,300,2400,50+i).mean(1)*np.exp(-t/.18),-21,.8),.001,.1))
    d=2.6;t=T(d);r=np.random.default_rng(5);b=lp(r.normal(size=len(t)),420)*np.exp(-t/.10)*3+bp(r.normal(size=len(t)),300,7000)*np.clip(t/.01,0,1)*np.exp(-t/.22)+.5*bp(r.normal(size=len(t)),700,9000)*np.clip((t-.18)/.1,0,1)*np.exp(-np.clip(t-.18,0,9)/.38);x=np.stack([b,np.roll(b,90)],1)+3.*drops(d,170,160,2200,60)*np.exp(-t/.7)[:,None];save('sfx/splash',fade(nrm(V(x,1.6,.25),-16),.001,.5))
    for i in range(3):   # one drop, a long way off
        d=.5;t=T(d);f=[760,980,640][i];x=np.sin(2*np.pi*(f*t+f*2.2*t*t))*np.exp(-t/.022)*np.clip(t/.0008,0,1)+.5*np.sin(2*np.pi*(f*.5*np.clip(t-.045,0,9)+f*1.4*np.clip(t-.045,0,9)**2))*np.exp(-np.clip(t-.045,0,9)/.035)*(t>.045);save(f'sfx/drop_{i}',fade(nrm(verb(x,2.4,.32,4200),-27,.7),.001,.4))
    d=.9;t=T(d);b=lambda a,f,k,q:np.sin(2*np.pi*(f*np.clip(t-a,0,9)-18*np.clip(t-a,0,.09)**2*f/40))*np.exp(-np.clip(t-a,0,9)/k)*(t>a)*q;x=b(0,52,.07,1.)+b(.0,112,.035,.55)+b(.0,190,.022,.40)+b(.27,128,.03,.35)+b(.27,61,.055,.62);x=lp(x+.10*lp(R.normal(size=len(t)),130)*np.exp(-t/.05),420);save('sfx/beat',fade(nrm(soft(x,1.6),-15,.9),.003,.2))          # one heartbeat
    r=np.random.default_rng(9);d=.5;t=T(d);x=sum(np.sin(2*np.pi*f*t+p)*np.exp(-t/k)*a for f,k,a,p in((231,.05,1,0),(547,.03,.7,1),(1180,.02,.5,2),(2350,.012,.35,0),(3900,.006,.2,1)))+bp(r.normal(size=len(t)),1500,8000)*np.exp(-t/.003)*1.4;save('sfx/pat',fade(nrm(x,-18,.85),.0005,.1))                                     # a knuckle on the case of the recorder
    for i in range(3):   # they all turn at once
        d=.9;t=T(d);r=np.random.default_rng(70+i);x=np.zeros(len(t))
        for _ in range(34): a=r.beta(1.6,3.)*d*.75;k=r.uniform(.006,.022);w=(t>a)*np.exp(-np.clip(t-a,0,9)/k)*np.clip((t-a)/.002,0,1);f=r.uniform(260,1500);x+=bp(r.normal(size=len(t)),f*.7,f*1.8)*w*r.uniform(.3,1)
        save(f'sfx/ears_{i}',fade(nrm(x+.35*drops(d,40,500,2600,80+i).mean(1),-21,.8),.002,.15))
    d=3.2;t=T(d);r=np.random.default_rng(12);x=np.zeros(len(t))   # a plank that has been wet for ten years
    for a,g in((0,.35),(.32,.5),(.52,1.5),(.58,1.),(.66,.8)): e=np.clip(t-a,0,9);x+=g*(t>a)*(bp(r.normal(size=len(t)),180,5200)*np.exp(-e/.018)+bp(r.normal(size=len(t)),90,900)*np.exp(-e/.07)*1.4)
    cr=np.sin(2*np.pi*np.cumsum(210+90*np.sin(t*21)+40*r.normal(size=len(t)).cumsum()/900)/SR);x+=.10*soft(cr*4)*np.clip(t/.05,0,1)*(t<.5);save('sfx/plank',fade(nrm(verb(x,1.8,.18,3000),-15),.001,.6))
    d=7.;t=T(d);h=sum(np.sin(2*np.pi*f*t*(1+.00*i)+i)*a for i,(f,a) in enumerate(((60,1),(120,.7),(180,.35),(240,.3),(1030,.05),(2210,.035))));x=soft(h*np.clip(t/.05,0,1)*.7+bp(noise(d+.01)[:len(t)],200,6000)*.12*np.clip(t/1.5,0,1),2.);x=np.r_[x[:int(6.2*SR)]];x[:int(.01*SR)]+=R.normal(size=int(.01*SR));save('sfx/jack',fade(nrm(x,-15),.0005,.02))                    # the headphones come out of the socket
    save('loop/roar',nrm(loop(lp(st(18),900)*np.clip(1+.5*lp(R.normal(size=18*SR),3)[:,None]*60,.3,2)+.6*lp(st(18),110),2.),-17))
def answer():
    """Chapter Seven: a transmitter, a hammer, everything it ever took all playing at once, and what the sky says back."""
    st=lambda d:np.stack([noise(d),noise(d)],1);V=lambda x,sec,m,f=3000:np.stack([verb(x[:,c],sec,m,f) for c in(0,1)],1);ps=lambda x,n:librosa.effects.pitch_shift(x,sr=SR,n_steps=float(n));g=lambda n:librosa.load(O+n+'.ogg',sr=SR)[0]
    # one Shh, taken from the front of the one she says, and then everybody
    x=raw('r2');e=lp(np.abs(hp(x,1800)),22);i=int(np.argmax(e>e.max()*.22));j=i+int(np.argmax(e[i+int(.12*SR):]<e.max()*.10))+int(.12*SR);one_=fade(x[max(0,i-400):min(j+400,i+int(1.1*SR))],.02,.09);r=np.random.default_rng(5);t=T(1.05);n=.55*bp(r.normal(size=len(t)),2500,4300)+.30*bp(r.normal(size=len(t)),4300,8200)+.10*bp(r.normal(size=len(t)),1500,2500);n=n/np.abs(n).max()*np.clip(t/.09,0,1)**1.2*np.clip((1.05-t)/.62,0,1)**1.5;k=len(one_);n[:k]+=one_/np.abs(one_).max()*.55;one_=n
    def sh(r,long,f):   # the same breath, in a mouth of some other size
        t=T(long);n=bp(r.normal(size=len(t)),f*.62,min(f*2.6,15000))+.5*bp(r.normal(size=len(t)),f*.95,f*1.25);return n*np.clip(t/(.07+.1*r.uniform()),0,1)**1.3*np.clip((long-t)/(long*.55),0,1)**1.4
    save('sfx/shh',nrm(verb(one_,.8,.12,5000),-20,.9))
    D_=13.5;n=int(D_*SR);o=np.zeros((n+SR*6,2));r=np.random.default_rng(77)
    def put(y,at,p,v): k=int(at*SR);y=y[:len(o)-k];o[k:k+len(y),0]+=y*v*np.cos(p*np.pi/2);o[k:k+len(y),1]+=y*v*np.sin(p*np.pi/2)
    put(nrm(one_,-20),.0,.5,.8);at=1.7
    for k in range(420):
        u=k/420;at=1.7+10.6*u**.52+r.uniform(-.2,.2);y=sh(r,r.uniform(.7,2.4)*(1+1.2*u),2200*2**r.uniform(-1.9,1.1)) if k%4 else ps(one_,r.uniform(-11,5));put(nrm(y,-20),max(.9,at),r.uniform(0,1),.030+.085*u*r.uniform(.3,1))
    w=st(D_+6)[:len(o)]*(np.clip((np.arange(len(o))/SR-3.5)/9.,0,1)**2.2)[:,None];o+=bp(w,700,6000)*.030+lp(w,130)*.35
    o=V(o,6.5,.55,5200)[:n];o*=np.linspace(1,1,n)[:,None];o[-int(.006*SR):]*=np.linspace(1,0,int(.006*SR))[:,None];save('sfx/shh_all',soft(nrm(o,-13,.97),1.5)*.93,.7)          # it stops dead
    # something very big puts its foot down a very long way off
    d=6.;t=T(d);f=np.cumsum(17+26*np.exp(-t/.16))/SR;b=np.sin(2*np.pi*f)*np.exp(-t/1.5)*np.clip(t/.012,0,1)+.6*np.sin(2*np.pi*f*2.02+1)*np.exp(-t/.9)+.35*np.sin(2*np.pi*f*3.1)*np.exp(-t/.4);cr=lp(r.normal(size=len(t)),260)*np.exp(-t/.5)*2.4+bp(r.normal(size=len(t)),60,800)*np.exp(-np.clip(t-.3,0,9)/1.4)*np.clip(t/.3,0,1)*.35
    save('sfx/tread',fade(nrm(soft(verb(b*1.2+cr,4.5,.5,420)[:len(t)]*1.,1.6),-12,.97),.002,1.2))
    # what it kept. Everything, very small, one on top of another
    d=30.;K=np.zeros((int(d*SR),2));w=[g('loop/hum')[:int(13*SR)]]+[raw(q) for q in('u12','d1','a3','p07','n101','w02','u05','t73','x01','d4')]+[g('sfx/'+q) for q in('bark','owl','chime','turkey','meow_0','cans','phone','tap','drawer','cloth','car_door')];w=[nrm(x[:int(9*SR)],-22) for x in w]
    for k in range(64): y=w[k%len(w)];y=ps(y,r.choice([0,0,-.3,.2]));y=bp(y,260,3000);a=int(r.integers(0,len(K)-SR));y=y[:len(K)-a];p=r.uniform(.1,.9);K[a:a+len(y),0]+=y*(1-p);K[a:a+len(y),1]+=y*p
    for q,v in(('day',.5),('crickets',.35),('radio',.25),('clock',.5)): y=g('loop/'+q);y=np.tile(nrm(y,-24),int(np.ceil(len(K)/len(y))))[:len(K)];K+=np.stack([y,np.roll(y,900)],1)*v
    save('loop/kept',nrm(loop(V(K,1.4,.3,3200),3.),-23))
    # the transmitter warms up, and then it is on
    d=3.4;t=T(d);h=lambda t,c=1.:sum(np.sin(2*np.pi*f*t+i)*a for i,(f,a) in enumerate(((60,1),(120,.8),(180,.35),(300,.2),(420,.1))))*c;x=h(t)*np.clip(t/2.2,0,1)**2*.5+np.sin(2*np.pi*np.cumsum(300+2600*np.clip(t/2.6,0,1)**2.4)/SR)*.045*np.clip(t/1.,0,1)+bp(noise(d+.01)[:len(t)],300,5000)*np.exp(-t/.02)*1.6;save('sfx/tx_on',fade(nrm(x,-18),.001,.25))
    t=T(12.);save('loop/tx',nrm(loop(np.stack([h(t)*.5+np.sin(2*np.pi*2900*t)*.022*(1+.4*np.sin(2*np.pi*.5*t)),h(t+.003)*.5+np.sin(2*np.pi*2903*t)*.022],1)+bp(st(12.01)[:len(t)],500,5000)*.02,1.),-26))
    # a maul, on a dish
    for i in range(3):
        d=2.4;t=T(d);r=np.random.default_rng(20+i);f0=[172,151,133][i];x=sum(np.sin(2*np.pi*f0*m*(1+.004*np.sin(2*np.pi*7*t))*t+m)*np.exp(-t/(.55/m**.75))*a for m,a in((1,1),(1.47,.9),(2.09,.8),(2.56,.6),(3.4,.6),(4.6,.45),(6.7,.35),(9.1,.2)))
        x=x*.55+bp(r.normal(size=len(t)),900,9000)*np.exp(-t/.022)*1.5+lp(r.normal(size=len(t)),300)*np.exp(-t/.05)*3
        for _ in range(4+i*7): a=r.uniform(.08,1.1);k=r.uniform(700,4200);x+=(t>a)*np.sin(2*np.pi*k*(t-a))*np.exp(-np.clip(t-a,0,9)/r.uniform(.02,.09))*r.uniform(.05,.28)
        save(f'sfx/smash_{i}',fade(nrm(verb(soft(nrm(x,-12),1.8),1.6,.14,3600),-11.5,.97),.0005,.6))
    d=1.5;t=T(d);r=np.random.default_rng(3);x=bp(r.normal(size=len(t)),1800,14000)*np.exp(-t/.010)*2+lp(r.normal(size=len(t)),500)*np.exp(-t/.03)*2
    for _ in range(26): a=r.beta(1,3.5)*.8;k=r.uniform(2600,9800);x+=(t>a)*np.sin(2*np.pi*k*(t-a))*np.exp(-np.clip(t-a,0,9)/r.uniform(.01,.10))*r.uniform(.08,.4)
    save('sfx/crystal',fade(nrm(verb(x,1.1,.1,7000),-17,.95),.0005,.4))
    d=1.;t=T(d);save('sfx/unplug',fade(nrm(bp(noise(d+.01)[:len(t)],300,5000)*(np.exp(-t/.008)+.5*(t>.06)*np.exp(-np.abs(t-.06)/.01))+.5*np.sin(2*np.pi*60*t)*np.exp(-t/.12)*(t<.5),-20),.001,.2))
def purr():
    """25 Hz pulses through band-passed noise, breathing in and out every two seconds."""
    import numpy as np,soundfile as sf
    from scipy.signal import butter,sosfilt
    sr=32000;T=8.0;n=int(sr*T);t=np.arange(n)/sr;g=np.random.default_rng(3);f=25+1.6*np.sin(2*np.pi*t/T*3)+(np.sin(np.pi*t)>0)*2.2;ph=np.cumsum(f)/sr;pul=np.exp(-((ph%1)/.16)**1.2)*(1+.25*g.normal(size=n//400+1).repeat(400)[:n])
    x=g.normal(size=n);x=sosfilt(butter(2,[70,900],'band',fs=sr,output='sos'),x)*pul+.5*sosfilt(butter(2,[45,160],'band',fs=sr,output='sos'),pul-pul.mean())*3
    x*=.55+.45*np.clip(np.abs(np.sin(np.pi*t/2.0))*1.6,0,1);k=int(.25*sr);w=np.linspace(0,1,k);x[:k]=x[:k]*w+x[-k:]*(1-w);x=x[:-k];x/=np.abs(x).max()/.7;sf.write('/home/claude/fermi/game/assets/audio/loop/purr.ogg',x.astype(np.float32),sr,format='OGG',subtype='VORBIS')
def birds():
    """Big wings. A turkey vulture is a metre and three quarters across, and it gets off the ground by main force."""
    g=np.random.default_rng(21)
    def beat(d,f0,f1,k):   # the down stroke pushes the air, the up stroke rattles the feathers
        t=T(d);u=t/d;n=g.normal(size=len(t));a=np.sin(np.pi*np.clip(u/.55,0,1))**1.6;b=np.sin(np.pi*np.clip((u-.55)/.45,0,1))**2;return bp(n,90,f0)*a*1.3+lp(n,140)*a*1.2+bp(g.normal(size=len(t)),1400,f1)*(.16*a+.24*b)*k
    def bird(n,r0,r1,k): return np.concatenate([beat(1/(r0+(r1-r0)*i/max(1,n-1))*g.uniform(.94,1.06),g.uniform(620,900),g.uniform(4200,6500),k)*(1-.55*i/n) for i in range(n)])
    for i in range(3): x=bird(7+i,4.6,3.1,1.);save(f'sfx/wing_{i}',fade(nrm(verb(x,.5,.08,4000),-18,.9),.004,.2))
    d=4.2;x=np.zeros(int(d*SR))
    for i in range(7): y=bird(int(g.integers(6,11)),g.uniform(4.4,5.6),3.0,1.2);s=int(g.uniform(0,.75)*SR*(i>0));y=y[:len(x)-s];x[s:s+len(y)]+=y*g.uniform(.5,1.)
    save('sfx/wings',fade(nrm(verb(x,.8,.12,4200),-14,.96),.002,.6))
    t=T(1.5);h=bp(g.normal(size=len(t)),2300,7800)*np.clip(t/.25,0,1)*np.exp(-np.clip(t-.7,0,9)/.22)*(1+.35*np.sin(2*np.pi*31*t));save('sfx/vulture',fade(nrm(h+.5*bp(g.normal(size=len(t)),140,420)*np.clip(t/.3,0,1)*np.exp(-np.clip(t-.6,0,9)/.2)*(np.sin(2*np.pi*24*t)>0),-21),.01,.2))
if __name__=='__main__':
    if sys.argv[1:2]==['only']: voices(sys.argv[2:]);sys.exit()
    for f in (sys.argv[1:] or['voices','field','synth','woods','purr','cave','answer']): globals()[f]();print(f,'done',flush=True)
