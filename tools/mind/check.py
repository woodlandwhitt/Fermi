"""Writes a few situations and what the trained nets make of them, so the game's own sums can be checked against these."""
import json,torch,sys,os
sys.argv=['x'];import train as T
J=json.load(open(T.OUT))
def put(m,w):
    for p,v in zip([m.a.weight,m.a.bias,m.b.weight,m.b.bias,m.c.weight,m.c.bias],w): p.data=torch.tensor(v).reshape(p.shape)
put(T.belief,J['b']['w']);put(T.will,J['w']['w']);T.pace.weight.data=torch.tensor(J['p'][0]).reshape(T.pace.weight.shape);T.pace.bias.data=torch.tensor(J['p'][1]);T.lean.data=torch.tensor(J['lean'])
e=T.Hunt(4);cs=[]
with torch.no_grad():
    for i in range(61):
        if i%2==0:
            if i in(20,40,60):   # keep what went in and what came out
                pre=[dict(b=e.b0[k].tolist(),ev=e.ev[k].tolist(),mem=e.mem[k].tolist(),seen=e.seen[k].tolist(),habit=e.habit[k].tolist(),since=float(e.since[k]),cover=float(e.cover[k]),now=float(e.now[k]),here=int(e.near(e.hu,e.hv,e.hs)[k]),tgt=int(e.tgt[k]),there=bool(e.there()[k]),b2=e.b[k].tolist()) for k in range(4)]
                f=e.feats_w();h=T.will.body(f);v=T.will.c(h)[...,0]+f@T.lean;pl=T.pace(torch.cat([h.mean(1),(torch.softmax(v,1)[...,None]*h).sum(1)],-1))
                for k in range(4): pre[k]['v']=v[k].tolist();pre[k]['pl']=pl[k].tolist()
                cs+=pre
            _,t,c,_=T.act(e)
        e.step(t,c);e.b0=e.b.clone();e.think()
json.dump({'cases':cs},open('/tmp/mind_test.json','w'));print(len(cs),'cases')
