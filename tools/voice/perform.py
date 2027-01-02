"""Performs every line with ZONOS3-Mini (Zyphra, Apache 2.0), on the processor, no internet.
Each part is one of the model's own voices, aged and roughened with its steering controls. Each line gets its own direction: how fast, how frightened, where to pause.
Several takes of each; a listener (Whisper) checks the words, a judge (UTMOS) marks how natural it sounds, and the best take is kept."""
import subprocess,sys,os,json,re,difflib,numpy as np,librosa,soundfile as sf
sys.path.insert(0,'/home/claude/art/mos');sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)));import score as Q;from lines import L
G='/home/claude/zyphra/zonos3-mini/servers/ggml/';V=G+'gguf/voices/English/';OUT='/home/claude/art/voice/z3/';os.makedirs(OUT,exist_ok=True)
WY,TH,SA=(V+n+'.embedding.npy' for n in('Wyatt_en-American_M_1','Thaddeus_en-announcervoice_M_1','Savannah_en-American_F_1'))
CAST={'walt':(TH,{'identity.age':2,'texture.raspy':2,'delivery.conversational':2.5,'delivery.tempo':-.25}),
 'nell':(SA,{'identity.age':.8,'texture.husky':2,'texture.soft':1.5,'delivery.conversational':3,'emotions.sad':1.5}),
 'whis':(SA,{'identity.age':.6,'texture.soft':2,'delivery.whisper':1.2,'emotions.scared':2,'pitch.pitch':-1}),
 'dale':(WY,{'identity.age':1.2,'pitch.pitch':1,'delivery.conversational':4,'texture.husky':1}),
 'ruth':(SA,{'identity.age':1.3,'texture.soft':2.5,'delivery.tempo':-.5,'emotions.serene':3}),
 'ruthday':(SA,{'identity.age':1.0,'texture.soft':1,'delivery.conversational':2}),
 'radio':(TH,{'delivery.conversational':1,'mood.valence':1,'delivery.tempo':.2}),
 'kid':(SA,{'identity.age':-1.6,'pitch.pitch':1.5,'delivery.conversational':3}),
 'carol':(SA,{'pitch.pitch':1,'identity.age':-.3,'delivery.conversational':2,'emotions.happy':1.5})}
sad=lambda d=3:{'emotions.sad':d,'delivery.conversational':1};fear=lambda d=5:{'emotions.scared':d};slow=lambda d=-.6:{'delivery.tempo':d};low={'texture.soft':2.0,'delivery.whisper':.5};warm={'mood.valence':1.2,'delivery.conversational':3.5};panic={'emotions.scared':8,'mood.arousal':1.5,'delivery.tempo':.4}
# |1 to |4 are silences of a quarter, a half, one and two seconds
D={'t91':(sad(4),"If you've got the crystal,|1 then you've been down there,|1 and you've seen me.|3 I'm sorry about that."),'t92':({**sad(3),**slow(-.3)},"It had gone by us, Nell.|2 That's the part I never told anybody.|3 It had gone right by,|2 and I called after it."),
 't93':(warm,"There's three things a person could do now.|3 I've had ten years,|1 and I couldn't pick one."),'t94':(None,"You could put the crystal back,|1 and turn those dishes up,|1 and warn whoever's left.|3 You'd have to be louder than anybody's ever been.|2 And it would come to you first."),
 't95':({**sad(2)},"You could break the dishes,|1 and then never make another sound.|3 I don't say it's a life.|2 But it would leave you be."),'t96':({**sad(4),**slow(-.4)},"Or you could go|1 and stand with your mother.|3 I think it would trade.|2 One for one."),'t97':({**sad(6),**slow(-.5)},"I'd have liked to hear your voice.|3 I've got you on tape,|1 but it isn't the same."),
 'n701':({'emotions.sad':2,'texture.husky':3,**slow(-.4)},None),'n702':({'emotions.sad':2},"I'm in my father's cellar.|3 There are thirteen people standing in our yard,|2 and two of them are my parents."),'n703':({'emotions.sad':4,**slow(-.3)},"There's Ruth.|2 There's Walter.|2 There's Dale, from across the way.|3 I don't know the rest of their names,|1 and I'm sorry."),
 'n704':({'emotions.scared':2,'mood.arousal':.5},"If you can hear this,|1 don't answer.|3 It goes to whoever's talking.|2 So let it be me."),'n705':({'emotions.sad':4,**slow(-.3)},"There's a light over our kitchen sink that buzzes.|2 She used to hum along with it.|3 That's all it ever was."),'n706':({'emotions.sad':7,**slow(-.3)},"There was pie that day.|3 I had my headphones on."),
 'n707':({'emotions.sad':3,'emotions.scared':2},"Somebody asked once|1 where everybody was.|3 You're all right there, aren't you?|3 You're just being quiet."),'n708':(fear(6),"It's here now.|3 Good night."),'n710':({'emotions.sad':3,**fear(2)},"That's everybody.|3 It kept everybody."),'n711':({**slow(-.4),**fear(3)},None),'n712':({**slow(-.5),**fear(6)},None),
 'u20':({'emotions.happy':2},"There you are.|2 I've been calling and calling."),'u21':(slow(-.4),None),'y10':({'emotions.serene':3,**slow(-.3)},None),'y11':({'mood.valence':.5},None),'k01':({'delivery.loud':.5},None),'k02':(None,"I think my car's dead.|3 Is anybody home?"),'k03':({'emotions.scared':2,**slow(-.3)},None),
 'n501':(slow(-.3),"I went out through the cellar.|2 I didn't run."),'n502':(None,"One light.|2 In the whole valley,|1 one light."),'n504':(fear(3),None),'n505':(fear(6),"Those are from knuckles.|2 In threes.|3 All that knocking|1 was from in here."),'n507':(fear(5),None),
 'n508':({'emotions.sad':4},"November eighth.|2 That's the washing.|3 That's Mom's washing."),'n509':({'emotions.sad':4},None),'n510':({'emotions.sad':7},"She came up to my door.|3 I had my headphones on."),'n511':(fear(6),None),
 'u01':({'emotions.happy':1.5},"There.|1 Pie, and then the wash,|1 and then I'm sitting down."),'u02':(warm,"I don't know.|1 I don't know where I got it.|2 I've always hummed it."),'u03':({'emotions.happy':2},None),'u05':({'delivery.loud':1,'mood.arousal':1},None),'u06':(sad(1.5),None),'u08':(slow(-.3),None),'u10':(fear(2),"Walt?|2 That's me.|2 Why have you got me on?"),'u11':(fear(3),None),'u12':(None,"Nell?|2 Honey?|2 There's pie."),'u14':({**fear(4),**low},None),'u15':({**fear(7),**low},None),
 'w01':(warm,None),'w02':(warm,None),'w03':({**fear(6),**sad(3)},"Don't stop.|2 Ruthie, please.|1 Whatever you do, don't stop.|3 It's answering."),
 'p01':(warm,"Summer of nineteen fifty.|2 Four men are walking to lunch at Los Alamos.|2 One of them's got a cartoon out of the paper. Flying saucers.|1 They have a laugh about it."),
 'p02':(warm,"They sit down.|2 They order.|2 They're onto something else entirely.|2 And then one of them puts down his fork and says, out of nowhere..."),
 'p03':({**slow(-.9),**low},None),'p04':({'mood.valence':.6},"That was Enrico Fermi.|2 And everyone at the table laughed, because they knew just what he meant.|3 All those stars.|2 All that time.|2 Somebody should have said something by now."),
 'p05':(sad(),"I listened for thirty-one years.|3 I want you to know that.|2 Thirty-one years, and I never heard a thing."),'p06':({**slow(),**low,**fear(3)},"And then it came to me to wonder|1 what they were all being so quiet about."),
 'p08':({'emotions.sad':1.5},"Nell, it's Dale Krouse, from across the way.|2 I don't want to scare you.|1 Your dad's truck is still there, and the lights have been off nine days now.|2 @REST"),
 'n101':({'delivery.loud':.6,'mood.arousal':.5,'emotions.sad':0},None),'n311':({'emotions.scared':5,'texture.soft':2.5,'emotions.sad':3},None),'n410':({'emotions.scared':4,'emotions.sad':3},"Dad?|3 Dad, it's me."),
 'n102':(sad(2.5),"Nine days.|2 And not one light on."),'n114':({'emotions.scared':6,'emotions.sad':0},"No.|2 It was by the fence.|2 It was all the way back by the fence."),'n108':(None,"There's somebody in the field.|2 There was always somebody in the field.|2 Dad would never say who."),
 'n123':({'mood.valence':1.5,'emotions.sad':2.5},None),'n120':(fear(2),"Not one light on,|1 except the cottage.|2 Nobody's lived in the cottage since I was six."),'n122':(fear(6),"I knocked three times.|3 So did it."),'f15':(fear(6),"She's right here.|2 She's right here.|3 So who threw it back?"),
 'n202':(panic,None),'n208':(fear(5),"Twelve.|3 Me."),'n207':(fear(4),"Eleven names.|1 Hunters.|1 A meter reader.|3 And number one|1 is Mom."),'n302':(fear(6),None),'n303':({'emotions.sad':3,'emotions.scared':4},"Oh, no.|2 Dale."),'n308':(panic,None),'n309':({'emotions.sad':4},"That's humming.|3 That's Mom."),
 'n402':(fear(5),None),'n406':(fear(8),"No.|2 No, it isn't."),'n409':(panic,None),'n412':(panic,None),'n413':(panic,None),'n414':(fear(7),None),'n403':(fear(4),"It put me with them.|2 It stood me in the line."),'n408':(slow(-.5),"That's it.|2 Go on.|2 Be a deer."),'n411':(fear(5),None),'n141':(panic,None),'n133':(panic,"There was a face.|1 There was a face in that window."),
 't11':(sad(),None),'t12':(None,"It can't see you.|1 It hasn't got anything to see with.|2 It goes by sound,|1 and it doesn't like any of it."),'t13':({**slow(-.4),**low},None),'t22':(fear(3),"Next night,|2 it was one star over."),'t23':({**slow(),**fear(4),**low},"It wasn't hiding, Nell.|3 It was going house to house."),
 't31':({**sad(4)},None),'t32':({**slow(),**sad(5)},None),'t33':({**slow(-.9),**sad(6)},None),'t41':(fear(3),None),'t51':(sad(2),None),'t62':({**slow(-.9),**low,**fear(6)},None),'t63':(fear(3),None),'t64':({**fear(4),**low},None),'t65':(fear(4),None),'a4':({'emotions.serene':4,**slow(-.8)},None),
 't71':(warm,None),'t72':({**slow(-.5),**low},"There's the clock.|3 There's the refrigerator.|3 There's somebody breathing in the kitchen,|2 and there's somebody breathing next to them."),'t73':({**slow(-.9),**low,**fear(5)},None),'t81':(warm,None),'t82':({**fear(3)},"Then she started up again.|2 Same bark.|2 I mean the very same one, like a record.|2 I timed it."),'t83':({**slow(-.8),**sad(3)},None),
 'd1':({'mood.arousal':1.2,'emotions.sad':1},None),'d3':(None,"The people, hon.|2 In your field.|2 I count twelve of them.|2 They've been standing out there since it got dark."),'d4':({**slow(-.4)},"Now, that's funny.|3 My clock's stopped."),'d5':({**slow(-.5),**fear(4),'delivery.conversational':2},"Nell?|3 It's gone awful quiet over here."),
 'm401':({'emotions.serene':4,**slow(-.6)},"Nellie.|2 Come and sit down, now."),'m402':({'emotions.serene':5,**slow(-.9)},None),'m403':({**slow(-1.0)},None),'m404':({**slow(-.9)},None),'m405':({**slow(-.9)},None),'m406':({**slow(-.7)},None),'m407':({**slow(-1.0),**low},None),
 'r1':({**slow(-.9)},None),'r2':({**slow(-.9),'delivery.whisper':.6},"Shh.|3 Stand still, baby."),'r5':({**slow(-1.0),'delivery.whisper':1.0},None),'n160':(fear(6),"That was me.|2 That was my voice."),'n161':({'emotions.sad':3,**fear(4)},None),'n158':(fear(5),"He never calls.|2 He wrote it down.|3 He never calls."),'n171':(fear(5),"It put its head against the door.|3 It was just listening."),'n170':(fear(4),"It looked there first.|2 It remembered."),'n151':(fear(3),"It's pointed down.|3 It's pointed at us."),'n154':(fear(7),None)}
def run(text,out,emb,ctl,seed):
    c=[G+'build/zonos3-cli',G+'gguf/backbone-ptq.gguf','--tts',text,out,'--speaker-embedding',emb,'--seed',str(seed)]
    for k,v in ctl.items():
        if v: c+=['--control',f'{k}={v}']
    return subprocess.run(c,capture_output=True,text=True,cwd=G).returncode==0
def cut(x,sr):   # the one-word lines are said with something after them, and then cut off at the gap
    e=librosa.feature.rms(y=x,frame_length=1024,hop_length=256)[0];on=e>e.max()*.045;i=int(np.argmax(on));q=0
    for j in range(i,len(on)):
        q=0 if on[j] else q+1
        if q*256/sr>.27: return x[max(0,i*256-int(.04*sr)):(j-q)*256+int(.14*sr)]
    return None
def pauses(x,sr,y,text):
    """Opens up the gaps where the direction asks for one. The silence goes in at the quietest instant between the two words."""
    want={};w=[]
    for t in re.split(r'(\|[1-4])',text):
        if re.fullmatch(r'\|[1-4]',t): want[len(w)-1]=[.28,.55,1.0,1.9][int(t[1])-1]
        else: w+=Q.nz(t)
    if not want: return x
    segs,_=Q.W.transcribe(y.astype(np.float32),beam_size=3,word_timestamps=True,condition_on_previous_text=False);h=[(z,a.start,a.end) for g in segs for a in g.words for z in Q.nz(a.word)[:1]]
    m={b.a+k:b.b+k for b in difflib.SequenceMatcher(None,w,[a[0] for a in h]).get_matching_blocks() for k in range(b.size)};ins=[];e=librosa.feature.rms(y=x,frame_length=512,hop_length=128)[0]
    for k,g in want.items():
        if k not in m or m[k]+1>=len(h): continue
        a=int(max(h[m[k]][2]-.18,h[m[k]][1]+.05)*sr/128);b=int((h[m[k]+1][1]+.16)*sr/128);z=e[a:b]
        if len(z)<4: continue
        c=a+int(np.argmin(np.convolve(z,np.ones(5)/5,'same')));q=e<e.max()*.05;l=r=c
        while l>0 and q[l-1]: l-=1
        while r<len(q)-1 and q[r+1]: r+=1
        have=(r-l)*128/sr if q[c] else 0.0
        if g>have+.03: ins.append((c*128,g-have))
    o=[];p0=0
    for c,g in sorted(ins):
        s1=x[p0:c].copy();n=min(len(s1),int(.012*sr));s1[-n:]*=np.linspace(1,0,n);o+=[s1,np.zeros(int(g*sr))];p0=c
    s1=x[p0:].copy();n=min(len(s1),int(.008*sr));s1[:n]*=np.linspace(0,1,n) if ins else 1;return np.concatenate(o+[s1])
AFTER={'kid':' Is there anybody in there?','nell':' Is anybody there? I let myself in.','whis':' I can hear it, right outside.','walt':' I made you something to eat.','ruth':' Come in and sit down with me.','ruthday':' Is that you, over there?','dale':' Are you still on the line?'}
def take(i,who,sub,seed):
    emb,base=CAST[who];o,t=D.get(i,(None,None));ctl={**base,**(o or {})};t=t or sub
    if '@REST' in t: t=t.replace('@REST',sub[sub.index('Sheriff'):])
    short=len(Q.nz(t))<=2 and '|' not in t;f=OUT+f'{i}.{seed}.wav';plain=re.sub(r'\|[1-4]','',t)
    if not run(plain+(AFTER[who] if short else ''),f,emb,ctl,seed): return None
    x,sr=sf.read(f)
    if short:
        x=cut(x,sr)
        if x is None or len(x)<.15*sr: os.remove(f);return None
    else: x=librosa.effects.trim(x,top_db=44)[0]
    y=librosa.resample(x,orig_sr=sr,target_sr=16000);pad=np.pad(y,(4000,8000));h=Q.hear(pad);same=Q.same(sub,h);m=Q.utmos(pad if len(y)<16000 else y)
    if '|' in t: x=pauses(x,sr,y,t)
    d=len(x)/sr;w=len(Q.nz(sub));sf.write(f,x,sr);bad=d>w*.62+5.5 or d<w*.15+.05;return (1.3*same+m/5-.5*bad,same,m,d,h,seed)
if __name__=='__main__':
    R=json.load(open(OUT+'rep.json')) if os.path.exists(OUT+'rep.json') else {};ids=sys.argv[1:] or list(L)
    for i in ids:
        who,sub,_=L[i]
        if who=='mach' or (i in R and not sys.argv[1:]): continue
        best=None;k0=int(R[i][5]) if sys.argv[1:] and R.get(i) else 0
        for seed in range(k0+1,k0+8):
            r=take(i,who,sub,seed)
            if r and (best is None or r[0]>best[0]): best=r;os.replace(OUT+f'{i}.{seed}.wav',OUT+f'{i}.wav')
            elif r: os.remove(OUT+f'{i}.{seed}.wav')
            if best and seed-k0>=(3 if i[0] in 'pt' else 2) and best[1]>.94 and best[2]>(3.5 if who in('whis','ruth') else 3.8): break
        R[i]=best;json.dump(R,open(OUT+'rep.json','w'),indent=0);print(i,who,'words %.2f natural %.2f  %.1fs take %d | %s'%(best[1],best[2],best[3],best[5],best[4][:80]) if best else (i,'NONE'),flush=True)
