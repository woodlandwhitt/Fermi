"""Records every line. Kokoro designs each voice, Chatterbox-Turbo performs it, Whisper checks the words."""
import sys,os,re,json,numpy as np,soundfile as sf,librosa,onnxruntime as ort,difflib
from lines import L
M='/home/claude/art/voice';OUT=M+'/raw';os.makedirs(OUT,exist_ok=True)
CAST={'nell':({'af_heart':.62,'af_nicole':.18,'af_sarah':.2},.92),'whis':({'af_nicole':.82,'af_heart':.18},.9),'walt':({'am_santa':.45,'am_onyx':.35,'am_michael':.2},.84),
 'dale':({'am_eric':.5,'am_echo':.3,'am_santa':.2},.98),'ruth':({'af_nicole':.6,'af_sarah':.4},.82),'carol':({'af_kore':1.},1.02),'mach':({'af_alloy':1.},.95)}
REF={'nell':"I drove most of the night, and I kept thinking about the kitchen. The light over the sink. How he never fixed that step. You think you'll forget a house, and then you don't.",
 'whis':"Keep very still. I can hear it on the stairs, and it stops every time I do. Don't say anything. Just breathe slowly, and wait for the wind.",
 'walt':"I had a chair by the window up there, and a thermos, and the same view of the valley for thirty-one years. You get to know a place by what it sounds like. I expect you know that better than most.",
 'dale':"Well, I tell you, we had the whole back fence down after that storm, and your dad was out there with me till ten at night with a flashlight in his teeth. Good man. Quiet, but a good man.",
 'ruth':"Come in out of the cold, and take your shoes off, and don't wake your father. There's pie on the counter. I left the light on for you.",
 'carol':"Hi there, this is Carol, just calling with a quick message about your order. We're open until six tonight, and we're here all day Saturday.",
 'mach':"You have three messages. To listen to your messages, press one."}
k=None
def kok(txt,who):
    global k
    if k is None:
        from kokoro_onnx import Kokoro;k=Kokoro(M+'/kokoro-v1.0.onnx',M+'/voices-v1.0.bin')
    mix,sp=CAST[who];v=sum(k.get_voice_style(n)*w for n,w in mix.items());a,sr=k.create(txt,voice=v,speed=sp,lang='en-us');return a,sr
from huggingface_hub import hf_hub_download
ID="ResembleAI/chatterbox-turbo-ONNX"
def dm(n,t):
    f=f"{n}_{t}.onnx";g=hf_hub_download(ID,subfolder='onnx',filename=f,local_dir=M+'/cb');hf_hub_download(ID,subfolder='onnx',filename=f+'_data',local_dir=M+'/cb');return g
S=None
def load():
    global S,TK
    from tokenizers import Tokenizer
    TK=Tokenizer.from_file(hf_hub_download(ID,'tokenizer.json'))
    S={n:ort.InferenceSession(dm(n,t)) for n,t in dict(speech_encoder='quantized',embed_tokens='q4',language_model='q4',conditional_decoder='quantized').items()}
C={}
def cb(txt,who,seed,temp=.75,topk=400):
    rng=np.random.default_rng(seed)
    if who not in C:
        a,_=librosa.load(f'{M}/ref_{who}.wav',sr=24000);C[who]=S['speech_encoder'].run(None,{'audio_values':a[None].astype(np.float32)})
    cond,pt,se,sfx=C[who];ids=np.array([TK.encode(txt).ids],np.int64);gen=[6561];lm=S['language_model'];past=None
    for i in range(700):
        e=S['embed_tokens'].run(None,{'input_ids':ids})[0]
        if i==0:
            e=np.concatenate((cond,e),1);n=e.shape[1]
            past={q.name:np.zeros([1,16,0,64],np.float16 if 'float16' in q.type else np.float32) for q in lm.get_inputs() if 'past' in q.name}
            am=np.ones((1,n),np.int64);pos=np.arange(n)[None].astype(np.int64)
        r=lm.run(None,dict(inputs_embeds=e,attention_mask=am,position_ids=pos,**past));lg=r[0][0,-1].astype(np.float64)
        g=np.unique(gen);lg[g]=np.where(lg[g]<0,lg[g]*1.2,lg[g]/1.2)
        lg/=temp;ix=np.argpartition(-lg,topk)[:topk];p=np.exp(lg[ix]-lg[ix].max());p/=p.sum()
        o=np.argsort(-p);cs=np.cumsum(p[o]);keep=o[:np.searchsorted(cs,.95)+1];pp=p[keep]/p[keep].sum();t=int(ix[keep[rng.choice(len(keep),p=pp)]])
        gen.append(t)
        if t==6562:break
        ids=np.array([[t]],np.int64);am=np.concatenate([am,np.ones((1,1),np.int64)],1);pos=pos[:,-1:]+1
        for j,q in enumerate(past):past[q]=r[1+j]
    st=np.concatenate([pt,np.array([gen[1:-1]],np.int64),np.full((1,3),4299,np.int64)],1)
    return S['conditional_decoder'].run(None,dict(speech_tokens=st,speaker_embeddings=se,speaker_features=sfx))[0].squeeze(0)
W=None
def hear(f):
    global W
    if W is None:
        from faster_whisper import WhisperModel;W=WhisperModel('base.en',compute_type='int8')
    return ' '.join(s.text for s in W.transcribe(librosa.load(f,sr=16000)[0].astype(np.float32),beam_size=2)[0]).strip()
nz=lambda s:re.sub(r'[^a-z ]','',re.sub(r'\[.*?\]','',s.lower()).replace('-',' ')).split()
if __name__=='__main__':
    for w,t in REF.items():
        f=f'{M}/ref_{w}.wav'
        if not os.path.exists(f):
            a,sr=kok(t,w)
            if w=='walt': a=librosa.effects.pitch_shift(a,sr=sr,n_steps=-1.2)
            sf.write(f,a,sr)
    load();rep=json.load(open(OUT+'/rep.json')) if os.path.exists(OUT+'/rep.json') else {}
    ids=sys.argv[1:] or list(L)
    for i in ids:
        if i in rep and not sys.argv[1:]: continue
        who,sub,say=L[i];best=None
        for seed in range(4):
            a=cb(say or sub,who,seed*7+3,temp=.7+.05*(seed%3));a,_=librosa.effects.trim(a,top_db=42);f=f'{OUT}/{i}.tmp.wav';sf.write(f,a,24000)
            h=hear(f);sc=difflib.SequenceMatcher(None,nz(sub),nz(h)).ratio();d=len(a)/24000;w=len(nz(sub));bad=d>w*.75+2.2 or d<w*.16
            sc-=.4*bad
            if best is None or sc>best[0]: best=(sc,h,d,seed);os.replace(f,f'{OUT}/{i}.wav')
            if sc>.93: break
        rep[i]=best;json.dump(rep,open(OUT+'/rep.json','w'),indent=0);print(i,who,'%.2f %.1fs s%d'%(best[0],best[2],best[3]),best[1][:90],flush=True)
