"""Trains the thing in the house.

It is blind, so all it ever gets is what it can hear. Two very small neural networks turn that into a hunt:

  belief  For every room, door and hiding place on the floor plan: how likely is it that somebody is there right now?
          Trained to match where the (simulated) player really was.
  will    Given that belief: where to go next, and whether to stand and listen, walk, or run.
          Trained by reinforcement: it is rewarded for finding people, and for nothing else.

Both run the same little sum at every place on the plan and let neighbouring places talk to each other, so they fit in a few kilobytes
and cost a phone next to nothing. Nothing here, and nothing in the game, tells either of them where you are.

  python3 tools/mind/train.py            trains, checks it against the old hand-written hunter, and writes game/assets/mind.json
"""
import json,math,sys,time,os,re
import numpy as np,torch,torch.nn as nn,torch.nn.functional as F
torch.manual_seed(5);np.random.seed(5);torch.set_num_threads(2)
HERE=os.path.dirname(os.path.abspath(__file__))+'/';OUT=HERE+'../../game/assets/mind.json'
g=json.load(open(HERE+'graph.json'))
names=list(g['n']);X=[g['n'][k] for k in names];hid=[]
E=[];ew=g['e'].split()
for a,b in zip(ew[::2],ew[1::2]): E.append((names.index(a),names.index(b)))
n0=len(names);outs={}
for n,eye,out in g['h']:   # a hiding place hangs off the nearest spot you can stand in
    d=[math.dist(out,X[i])+(6 if abs(out[1]-X[i][1])>1 else 0) for i in range(n0)];j=int(np.argmin(d));names.append('hide:'+n);X.append([eye[0],out[1],eye[2]]);E.append((len(X)-1,j));hid.append(len(X)-1);outs[len(X)-1]=j
N=len(X);X=torch.tensor(X,dtype=torch.float32);A=torch.zeros(N,N);D=torch.full((N,N),1e6);NH=torch.zeros(N,N,dtype=torch.long)
for a,b in E: A[a,b]=A[b,a]=1;D[a,b]=D[b,a]=max(.3,float((X[a]-X[b]).norm()))
L=D.clone();D.fill_diagonal_(0);NH[:]=torch.arange(N)[None]
for k in range(N):
    alt=D[:,k:k+1]+D[k:k+1,:];m=alt<D-1e-6;D=torch.where(m,alt,D);NH=torch.where(m,NH[:,k:k+1].expand(N,N),NH)
assert D.max()<1e5;deg=A.sum(1,keepdim=True);MEAN=A/deg;DIF=.70*torch.eye(N)+.30*MEAN.T   # where somebody could have got to by the next tick
H=torch.zeros(N);H[hid]=1;FLOOR=torch.round((X[:,1]+2.1)/2.7);DOOR=torch.tensor([float(n.endswith('D')) for n in names]);STAND=torch.tensor([i for i in range(n0)]);hid_t=torch.tensor(hid);DT=.5;OUT_=torch.tensor([outs.get(i,i) for i in range(N)])
EU=(X[:,None]-X[None]).norm(dim=-1)+3.5*(FLOOR[:,None]!=FLOOR[None]).float()
NB,NW,HB,HW=11,12,12,14   # inputs and hidden size of each net
class Net(nn.Module):
    """One sum per place, once alone and once with what the neighbours made of it."""
    def __init__(s,i,h,o): super().__init__();s.a=nn.Linear(i,h);s.b=nn.Linear(2*h,h);s.c=nn.Linear(h,o)
    def body(s,x): h=torch.tanh(s.a(x));return torch.tanh(s.b(torch.cat([h,torch.einsum('ij,bjk->bik',MEAN,h)],-1)))
    def forward(s,x): return s.c(s.body(x))
belief=Net(NB,HB,1);will=Net(NW,HW,1);pace=nn.Linear(2*HW,3);lean=nn.Parameter(torch.tensor([0.,2.5,-.8,-.5,0.,0.,0.,0.,3.5,0.,0.,0.]));critic=nn.Sequential(nn.Linear(6,48),nn.Tanh(),nn.Linear(48,1))
# lean: its first instincts, before any training: go where it's likeliest, and don't dither
nn.init.zeros_(will.c.weight);nn.init.zeros_(belief.c.weight);nn.init.zeros_(belief.c.bias)
class Hunt:
    """Many hunts at once. The player is a crowd of different people: creepers, runners, hiders, throwers, people who freeze."""
    def __init__(s,B): s.B=B;s.reset()
    def reset(s):
        B=s.B;r=torch.rand;s.pu=torch.randint(0,n0,(B,));s.pv=s.pu.clone();s.ps=torch.zeros(B);s.hu=torch.randint(0,n0,(B,));s.hv=s.hu.clone();s.hs=torch.zeros(B)
        s.crouch=r(B)*.9;s.runp=r(B);s.care=r(B);s.noisy=r(B)*.12;s.hold=.35+.6*r(B);s.nerve=3.+6*r(B);s.pref=torch.softmax(torch.randn(B,len(hid))*2.2,1);s.throw=r(B)*.02;s.patience=3+9*r(B)
        k=torch.randint(0,9,(B,));c=torch.zeros(B,len(hid))
        for i in range(8): z=torch.multinomial(s.pref,1)[:,0];c[torch.arange(B),z]+=(i<k).float()
        s.habit=torch.zeros(B,N);s.habit[:,hid_t]=torch.clamp(c/3,0,1)
        s.goal=torch.randint(0,n0,(B,));s.pgo=torch.zeros(B);s.hiding=torch.zeros(B,dtype=torch.bool);s.hidden=torch.zeros(B,dtype=torch.bool);s.out_t=torch.zeros(B);s.safe=torch.zeros(B);s.stance=torch.zeros(B,dtype=torch.long)
        s.gust=torch.rand(B)*12;s.blow=torch.rand(B)<.5;s.cover=torch.where(s.blow,.8,.1)
        s.b=torch.full((B,N),1./N);s.mem=torch.zeros(B,N);s.ev=torch.zeros(B,N);s.seen=torch.zeros(B,N);s.since=torch.full((B,),20.);s.now=torch.zeros(B);s.tgt=s.hu.clone();s.pc=torch.zeros(B,dtype=torch.long);s.still=torch.zeros(B);s.done=torch.zeros(B,dtype=torch.bool);s.t=torch.zeros(B);s.checked=torch.zeros(B,dtype=torch.bool)
    def pos(s,u,v,q): l=L[u,v].clamp(max=1e3);f=torch.where(u==v,torch.zeros_like(q),q/l)[:,None];return X[u]+(X[v]-X[u])*f
    def go(s,u,v,q,g,sp):
        """Walks along the plan towards g. Turns round in the middle of a corridor if that is shorter."""
        on=u!=v;l=torch.where(on,L[u,v],torch.ones_like(q));d1=l-q+D[v,g];d2=q+D[u,g];fl=on&(d2<d1);u,v,q=torch.where(fl,v,u),torch.where(fl,u,v),torch.where(fl,l-q,q)
        v=torch.where(on|(u==g),v,NH[u,g]);q=q+sp*DT*(u!=v).float()
        for _ in range(6):
            on=u!=v;l=torch.where(on,L[u,v],torch.full_like(q,1e9));ar=on&(q>=l)
            if not ar.any(): break
            q=torch.where(ar,q-l,q);u=torch.where(ar,v,u);e=ar&(u==g);q=torch.where(e,torch.zeros_like(q),q);v=torch.where(ar,torch.where(u==g,u,NH[u,g]),v)
        return u,v,q
    def near(s,u,v,q): return torch.where((u!=v)&(q>.5*L[u,v].clamp(max=1e3)),v,u)
    def where(s): return s.near(s.pu,s.pv,s.ps)
    def feats_b(s):
        lb=torch.log(s.b+1e-4);ld=torch.log(s.b@DIF.T+1e-4);hn=s.near(s.hu,s.hv,s.hs);o=torch.ones(s.B,N)
        return torch.stack([ld/9+1,lb/9+1,s.ev,s.mem,s.seen,H.expand(s.B,N),s.habit,torch.tanh(D[hn]/10),torch.tanh(s.since/10)[:,None]*o,s.cover[:,None]*o,s.now[:,None]*o],-1),ld
    def think(s):
        f,ld=s.feats_b();z=ld+belief(f)[...,0];s.b=torch.softmax(z,1);return z
    def feats_w(s):
        hn=s.near(s.hu,s.hv,s.hs);o=torch.ones(s.B,N);b=s.b.detach()
        return torch.stack([torch.sqrt(b),torch.log(b+1e-4)/9+1,torch.tanh(D[hn]/10),s.seen,H.expand(s.B,N),s.habit,s.mem,torch.tanh(s.since/10)[:,None]*o,F.one_hot(s.tgt,N).float()*(~s.there())[:,None],F.one_hot(hn,N).float(),s.cover[:,None]*o,(FLOOR[hn][:,None]==FLOOR[None]).float()],-1)
    def there(s): gg=OUT_[s.tgt];return (s.hu==gg)&(s.hu==s.hv)&((s.tgt<n0)|(s.still>=1.5))   # it has got where it was going, and heard all it will hear
    def feats_c(s): hn=s.near(s.hu,s.hv,s.hs);pn=s.where();return torch.stack([torch.tanh(D[hn,pn]/10),torch.tanh(D[hn,pn]/3),s.b.detach()[torch.arange(s.B),pn],s.hidden.float(),torch.tanh(s.since/10),s.t/90],-1)
    def step(s,tgt,pc):
        """Half a second. Returns the reward."""
        B=s.B;ar=torch.arange(B);r=torch.rand;live=~s.done;s.tgt=torch.where(live,tgt,s.tgt);s.pc=torch.where(live,pc,s.pc);hn0=s.near(s.hu,s.hv,s.hs);d0=D[hn0,s.where()]
        # the wind
        s.gust-=DT;f=s.gust<0;s.blow=s.blow^f;s.gust=torch.where(f,torch.where(s.blow,8+6*r(B),6.5+4.5*r(B)),s.gust);s.cover+=(torch.where(s.blow,.80,.08)-s.cover)*.22
        # what it does. It can't get inside a hiding place, it can only stand in front of one
        sp=torch.tensor([0.,1.7,4.2])[s.pc]*live;gg=OUT_[s.tgt];s.hu,s.hv,s.hs=s.go(s.hu,s.hv,s.hs,gg,sp);hp=s.pos(s.hu,s.hv,s.hs);hn=s.near(s.hu,s.hv,s.hs);s.still=torch.where(s.pc==0,s.still+DT,torch.zeros(B))
        # what you do
        pp=s.pos(s.pu,s.pv,s.ps);pn=s.where();dist=(hp-pp).norm(dim=1)+3.5*((hp[:,1]-pp[:,1]).abs()>1.8);afraid=dist<s.nerve+3*(s.pc==2)
        start=afraid&~s.hiding&~s.hidden&(r(B)<.5)
        cost=D[pn][:,hid_t]+4*(D[hn][:,hid_t]<D[pn][:,hid_t]).float()-3.*torch.log(s.pref+.02);s.goal=torch.where(start,hid_t[cost.argmin(1)],s.goal);s.hiding=s.hiding|start;s.pgo=torch.where(start,torch.zeros(B),s.pgo)
        arr=(s.pu==s.goal)&(s.pu==s.pv);inn=s.hiding&arr;s.hidden=s.hidden|inn;s.hiding=s.hiding&~inn;s.safe=torch.where(s.hidden&(dist>s.nerve+1.5),s.safe+DT,torch.zeros(B))
        leave=s.hidden&(s.safe>s.patience);s.hidden=s.hidden&~leave;new=(arr&~s.hidden&~s.hiding&(s.pgo<=0))|leave;s.goal=torch.where(new,torch.randint(0,n0,(B,)),s.goal);s.pgo=torch.where(new,1+5*r(B)**2,s.pgo-DT)
        wait=(s.pgo>0)&~s.hiding|(s.care>.6)&(s.cover<.3)&(dist<11)&~s.hiding;run=(s.hiding&(s.runp>.35))|(~s.hiding&(s.runp>.8));cr=~run&((s.crouch>r(B)*.5+.35)|(dist<8)&(s.care>.4))
        sp=torch.where(run,4.5,torch.where(cr,1.15,2.35))*(~wait&~s.hidden).float()*live;ou=s.pu;s.pu,s.pv,s.ps=s.go(s.pu,s.pv,s.ps,s.goal,sp);mv=sp>0
        # the noise you make, exactly as the game scores it
        reach=torch.where(mv,torch.where(run,13.,torch.where(cr,1.7,5.2)),1.15);reach=torch.where(mv&(r(B)<.06),reach.clamp(min=7.),reach);reach=torch.where((s.pu!=ou)&(DOOR[s.pu]>0)&~cr,reach.clamp(min=8.),reach);reach=torch.where(~mv&~s.hidden&(r(B)<s.noisy),torch.full((B,),6.),reach);reach=torch.where(s.hidden,torch.where(r(B)<s.hold,0.,.55),reach)
        src=s.pos(s.pu,s.pv,s.ps);th=(r(B)<s.throw)&~s.hidden;far=torch.randint(0,n0,(B,));th=th&(EU[s.where(),far]<9);src=torch.where(th[:,None],X[far],src);reach=torch.where(th,12.,reach)
        re=reach*(1-.7*s.cover)*torch.tensor([1.45,1.,.6])[s.pc];dd=(hp-src).norm(dim=1)+3.5*((hp[:,1]-src[:,1]).abs()>1.8);hear=(dd<=re)&live;loud=torch.where(hear,1-dd/re.clamp(min=.1),torch.zeros(B)).clamp(0,1)
        hx=src+torch.randn(B,3)*torch.tensor([1.,.15,1.])*(.10*dd)[:,None];q=((X[None]-hx[:,None])**2).sum(-1);s.ev=torch.where(hear[:,None],torch.exp(-q/(2*1.3**2))*(.35+.65*loud)[:,None],torch.zeros(B,N));s.mem=torch.maximum(s.mem*.93,s.ev);s.since=torch.where(hear,torch.zeros(B),s.since+DT);s.now=hear.float()
        # the places it has just stood in and found empty
        s.seen*=math.exp(-DT/14);s.seen=torch.where((EU[hn]<2.1)&(H[None]<.5),torch.ones(1),s.seen);front=(s.tgt>=n0)&(s.hu==gg)&(s.hu==s.hv)&(s.pc==0)&(s.still>=1.5)
        # caught: walked into, or given away behind the door
        open_=(dist<1.0)&~s.hidden;leak=front&s.hidden&(s.pu==s.tgt)&~s.checked&(r(B)>s.hold);s.checked=(s.checked|front)&(s.tgt==s.tgt)&front;s.seen[ar[front],s.tgt[front]]=1.
        got=(open_|leak)&live;s.done=s.done|got;s.t+=DT;d1=D[s.near(s.hu,s.hv,s.hs),s.where()]
        return got.float()*1.5+live.float()*(-.012+.03*(torch.tanh(d0/8)-torch.tanh(d1/8)))
def old(e,st):
    """The hunter the game had before: walks at random, goes to noises, stops to listen."""
    B=e.B;r=torch.rand(B);here=(e.hu==e.hv);at=here&(e.hu==torch.where(e.tgt>=n0,torch.tensor([outs.get(i,i) for i in range(N)])[e.tgt],e.tgt));hp=e.pos(e.hu,e.hv,e.hs)
    hot=e.ev.argmax(1);h=e.now>0;t=torch.where(h,hot,e.tgt);st['run']=torch.where(h&(e.ev.max(1)[0]>.6),torch.full((B,),7.),st['run']-DT);st['ls']=torch.where(at&~h&(st['ls']<=-2)&(r<.45),torch.full((B,),4.2),st['ls']-DT)
    pn=e.where();d=D[pn][:,:n0]+torch.rand(B,n0)*.1;five=d.topk(5,largest=False)[1];pick=torch.where(torch.rand(B)<.4,five[torch.arange(B),torch.randint(0,5,(B,))],torch.randint(0,n0,(B,)))
    t=torch.where(at&~h&(st['ls']<=0),pick,t);return t,torch.where(st['ls']>0,0,torch.where(st['run']>0,2,1)).long()
def act(e,greedy=False,heat=1.):
    f=e.feats_w();h=will.body(f);v=will.c(h)[...,0]+f@lean;pl=pace(torch.cat([h.mean(1),(torch.softmax(v,1)[...,None]*h).sum(1)],-1))
    a=torch.distributions.Categorical(logits=v/heat);p=torch.distributions.Categorical(logits=pl/heat);t=v.argmax(1) if greedy else a.sample();c=pl.argmax(1) if greedy else p.sample();return f,t,c,a.log_prob(t)+p.log_prob(c)
@torch.no_grad()
def trial(kind,B=1500,T=180,heat=.5):
    e=Hunt(B);st={'run':torch.zeros(B),'ls':torch.zeros(B)};top=[];first=torch.full((B,),90.);ll=[]
    for i in range(T):
        if kind=='old': t,c=old(e,st)
        elif i%2==0: _,t,c,_=act(e,heat=heat)
        was=e.done.clone();e.step(t,c);e.think();first=torch.where(e.done&~was,e.t,first);pn=e.where();m=~e.done
        if m.any(): bb=e.b[m];top.append((bb.topk(3,1)[1]==pn[m][:,None]).any(1).float().mean().item());ll.append((bb[torch.arange(len(bb)),pn[m]]+1e-6).log().mean().item())
    return dict(found_in_30s=round((first<=30).float().mean().item(),3),found_in_90s=round(e.done.float().mean().item(),3),median_s=round(first.median().item(),1),careful=round(e.done[(e.care>.6)&(e.hold>.7)].float().mean().item(),3),careless=round(e.done[(e.runp>.7)&(e.care<.5)].float().mean().item(),3),belief_top3=round(float(np.mean(top)),3),logp=round(float(np.mean(ll)),3))
def train(mins):
    B=384;ob=torch.optim.Adam(belief.parameters(),3e-3);ow=torch.optim.Adam([*will.parameters(),*pace.parameters(),*critic.parameters(),lean],2.5e-3);t0=time.time();it=0;e=Hunt(B);print('places',N,'hiding',len(hid),'weights',sum(p.numel() for m in(belief,will,pace) for p in m.parameters()),flush=True)
    print('before',trial('old'),flush=True)
    while time.time()-t0<mins*60:
        e.reset();rl=[];K=20;bl=0.;nb=0
        buf=[]
        for i in range(180):
            if i%2==0:
                with torch.no_grad(): f,t,c,lp=act(e);cf=e.feats_c();vc=critic(cf)[:,0]
                buf.append([f,t,c,lp,vc,~e.done,torch.zeros(B),cf])
            with torch.no_grad(): rw=e.step(t,c)
            buf[-1][6]=buf[-1][6]+rw;z=e.think();m=(~e.done).float();bl=bl+(F.cross_entropy(z,e.where(),reduction='none')*m).sum()/m.sum().clamp(min=1);nb+=1
            if nb==K:   # learn from the last ten seconds, then carry the belief on
                ob.zero_grad();(bl/nb).backward();nn.utils.clip_grad_norm_(belief.parameters(),1.);ob.step();e.b=e.b.detach();bl=0.;nb=0
                if e.done.float().mean()>.97: break
        with torch.no_grad():   # advantages
            nv=critic(e.feats_c())[:,0]*(~e.done).float();G=[];adv=torch.zeros(B)
            for f,t,c,lp,vc,lv,rw,_ in reversed(buf): de=rw+.985*nv-vc;adv=de+.985*.95*adv*lv.float();adv=adv*lv.float();G.append(adv);nv=vc*lv.float()
            G=G[::-1];lv=torch.cat([x[5] for x in buf]);ix0=lv.nonzero()[:,0];Ff=torch.cat([x[0] for x in buf]);T_=torch.cat([x[1] for x in buf]);C_=torch.cat([x[2] for x in buf]);LP=torch.cat([x[3] for x in buf]);V_=torch.cat([x[4] for x in buf]);AD=torch.cat(G);RT=AD+V_
        CF=torch.cat([x[7] for x in buf])
        for ep in range(3):
            pm=ix0[torch.randperm(len(ix0))]
            for j in range(0,len(pm),3072):
                k=pm[j:j+3072];h=will.body(Ff[k]);v=will.c(h)[...,0]+Ff[k]@lean;pl=pace(torch.cat([h.mean(1),(torch.softmax(v,1)[...,None]*h).sum(1)],-1));a=torch.distributions.Categorical(logits=v);p=torch.distributions.Categorical(logits=pl);nlp=a.log_prob(T_[k])+p.log_prob(C_[k]);ad=AD[k];ad=(ad-ad.mean())/(ad.std()+1e-6);ra=(nlp-LP[k]).exp()
                loss=-torch.min(ra*ad,ra.clamp(.8,1.2)*ad).mean()-.004*a.entropy().mean()-.006*p.entropy().mean()+.5*((critic(CF[k])[:,0]-RT[k])**2).mean();ow.zero_grad();loss.backward();nn.utils.clip_grad_norm_([*will.parameters(),*pace.parameters(),lean],.7);ow.step()
        it+=1
        if it%10==0: print(f'{it} {time.time()-t0:.0f}s',trial('new',600),flush=True);save()
    save();print('old',trial('old',3000));print('new',trial('new',3000),flush=True)
def save():
    r=lambda t:[round(float(x),4) for x in t.detach().flatten()];J={'about':'belief and will of the Hush, trained by tools/mind/train.py','b':{'i':NB,'h':HB,'w':[r(belief.a.weight),r(belief.a.bias),r(belief.b.weight),r(belief.b.bias),r(belief.c.weight),r(belief.c.bias)]},'w':{'i':NW,'h':HW,'w':[r(will.a.weight),r(will.a.bias),r(will.b.weight),r(will.b.bias),r(will.c.weight),r(will.c.bias)]},'p':[r(pace.weight),r(pace.bias)],'lean':r(lean)};json.dump(J,open(OUT,'w'),separators=(',',':'))
if __name__=='__main__': train(float(sys.argv[1]) if len(sys.argv)>1 else 25)
