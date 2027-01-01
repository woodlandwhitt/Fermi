"""GDScript lets you write  if a: x; if b: y  on one line. If the next line says elif or else, it belongs to the SECOND if, not the first.
That has hidden four bugs in this game so far, so this looks for it everywhere. Exits with 1 if it finds one."""
import re,glob,os,sys
R=os.path.dirname(os.path.abspath(__file__))+"/../game/"
def strip(s):
    o='';q=None;i=0
    while i<len(s):
        c=s[i]
        if q:
            if c=='\\': i+=2;continue
            if c==q:q=None
            i+=1;continue
        if c in '"\'': q=c;o+='""';i+=1;continue
        if c=='#':break
        o+=c;i+=1
    return o.rstrip()
n=0
for p in sorted(glob.glob(R+'scripts/*.gd')+glob.glob(R+'tests/*.gd')):
    L=[strip(x.rstrip('\n')) for x in open(p)]
    for i,l in enumerate(L):
        m=re.match(r'^(\t*)(if|elif|else|for|while)\b',l)
        if not m: continue
        ind=m.group(1)
        # inline body?
        d=0;k=-1
        for j,c in enumerate(l):
            if c in '([{':d+=1
            elif c in ')]}':d-=1
            elif c==':' and d==0 and j+1<len(l): k=j;break
        if k<0: continue
        body=l[k+1:]
        # statements at depth 0
        d=0;st=[];cur=''
        for c in body:
            if c in '([{':d+=1
            elif c in ')]}':d-=1
            if c==';' and d==0: st.append(cur);cur=''
            else: cur+=c
        st.append(cur)
        inner=any(re.match(r'^\s*if\b',s) for s in st) or any(re.search(r':\s*if\b',s) for s in st)
        if not inner: continue
        j=i+1
        while j<len(L) and L[j].strip()=='' : j+=1
        if j<len(L) and re.match('^'+ind+r'(elif|else)\b',L[j]): n+=1;print(p.split('/')[-1],i+1,l.strip()[:210],'\n      ->',L[j].strip()[:140])
sys.exit(1 if n else 0)
