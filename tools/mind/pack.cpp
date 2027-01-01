// Trains the people in the field, and the deer.
//
// Each of them runs its own copy of one tiny neural network, four times a second. It gets what anybody standing there could see: where you are,
// which way you are facing, how fast you are going, who is standing next to it, and which directions you have a habit of not checking. It answers
// with one step. Nobody is in charge, and nobody tells them to surround you. They work that out.
//
// The people can only move while they aren't being looked at. The deer can only move when you do. Same network, different rule.
//
// Evolution strategies: a few dozen slightly different packs each hunt the same hundred simulated players, and the next pack leans towards
// whichever did well.
//
//   g++ -O3 -march=native -ffast-math -pthread tools/mind/pack.cpp -o /tmp/pack && /tmp/pack 12 game/assets/pack.json
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <random>
#include <thread>
#include <algorithm>
#include <numeric>
#include <chrono>
#include <string>
using namespace std; typedef float F; const F PI=3.14159265f,TAU=2*PI;
const int NI=19,NH=14,NO=3,NP=(NI+1)*NH+(NH+1)*NH+(NH+1)*NO+NI*NO;
struct Rng{unsigned long long s;Rng(unsigned long long a):s(a*0x9E3779B97F4A7C15ull+77){for(int i=0;i<4;i++)u();}F u(){s^=s<<13;s^=s>>7;s^=s<<17;return F((s*0x2545F4914F6CDD1Dull)>>40)/16777216.f;}};
static inline F wrap(F a){while(a>PI)a-=TAU;while(a<-PI)a+=TAU;return a;}
static inline F clampf(F v,F a,F b){return v<a?a:(v>b?b:v);}
static inline F th(F x){x=clampf(x,-4.9f,4.9f);F y=x*x;return clampf(x*(135135+y*(17325+y*(378+y)))/(135135+y*(62370+y*(3150+y*28))),-1,1);}
static void net(const F*w,const F*x,F*o){   // two small layers, and a direct line from what it sees to what it does
    F h[NH],g[NH];const F*a=w,*ab=w+NI*NH,*b=ab+NH,*bb=b+NH*NH,*c=bb+NH,*cb=c+NH*NO,*k=cb+NO;
    for(int j=0;j<NH;j++){F s=ab[j];for(int i=0;i<NI;i++)s+=a[j*NI+i]*x[i];h[j]=th(s);}
    for(int j=0;j<NH;j++){F s=bb[j];for(int i=0;i<NH;i++)s+=b[j*NH+i]*h[i];g[j]=th(s);}
    for(int j=0;j<NO;j++){F s=cb[j];for(int i=0;i<NH;i++)s+=c[j*NH+i]*g[i];for(int i=0;i<NI;i++)s+=k[j*NI+i]*x[i];o[j]=s;}}
struct Out{F won,surr,t;};
// One crossing. mode 0: twelve people who stop when they are seen. mode 1: five deer that move when you move.
static Out play(const F*w,unsigned long long seed,int mode,F check,bool straight){
    Rng r(seed);const F DT=.2f,T=46,FH=52*PI/180;if(mode<0)mode=r.u()<.12f;const int n=mode?5:12;F ax[12],az[12],s[12],since[12];bool lit[12];
    F L=mode?13+10*r.u():26+20*r.u(),px=0,pz=0,gx=8*(r.u()-.5f),gz=L;F ck=check>=0?check:.04f+.55f*powf(r.u(),2);F q=r.u();F bias=q<.33f?.1f:(q<.66f?.5f:.9f);F brave=r.u();bool runs=r.u()<.45f,stops=r.u()<.5f;F idle=r.u()*r.u()*.16f,rest=0;F sp0=2.35f*(.75f+.25f*r.u()),stam=6;
    for(int i=0;i<12;i++){F an=mode?(r.u()-.5f)*2.6f:(r.u()-.5f)*TAU,d=mode?6+8*r.u():7+24*powf(r.u(),.7f);s[i]=.8f+.45f*r.u();ax[i]=sinf(an)*d;az[i]=cosf(an)*d;since[i]=3;}
    F hd=atan2f(gx,gz),yaw=hd,off=0,hold=0,yr=0,v=0,low=0,watch[8],surr=0,life=0;for(F&x:watch)x=.25f;
    for(F t=0;t<T;t+=DT){
        F dn=99;int di=0;F vx=0,vz=0,nr=99;F R[12],tb[12];
        for(int i=0;i<n;i++){F dx=ax[i]-px,dz=az[i]-pz;R[i]=max(.05f,sqrtf(dx*dx+dz*dz));tb[i]=atan2f(dx,dz);F rel=wrap(tb[i]-yaw);lit[i]=(fabsf(rel)<FH&&R[i]<24)||R[i]<1.2f;since[i]=lit[i]?0:since[i]+DT;nr=min(nr,R[i]);if(!lit[i]&&R[i]<dn){dn=R[i];di=i;}if(lit[i]){F e=expf(-(R[i]-1.2f)/1.6f)*(1.5f-.7f*brave)/R[i];vx+=dx*e;vz+=dz*e;}}
        for(int k=0;k<8;k++){bool in=fabsf(wrap(k*PI/4+hd-yaw))<FH;watch[k]+=(in-watch[k])*DT/14;}
        if(hold<=0&&r.u()<ck*DT){off=(r.u()<bias?-1:1)*(1.5f+1.5f*r.u());hold=.5f+1.1f*r.u();}
        else if(hold<=0&&dn<4.5f&&r.u()<.55f*DT){off=wrap(tb[di]-hd);hold=.9f;} else hold-=DT;
        if(hold<=0)off=0;
        F dx=gx-px,dz=gz-pz,gl=max(.1f,sqrtf(dx*dx+dz*dz));if(gl<1.2f)break;
        hd=wrap(hd+clampf(wrap(atan2f(dx/gl-vx,dz/gl-vz)-hd),-3*DT,3*DT));if(mode&&nr<9&&low<=0&&r.u()<.5f*DT*(1.3f-brave))low=2+3*r.u();low-=DT;bool down=low>0;
        if(rest<=0&&r.u()<idle*DT)rest=.8f+6*r.u();rest-=DT;bool run=runs&&stam>0&&!down&&(dn<6||sinf(t*.5f+brave*9)>.3f);stam=run?stam-DT:min(6.f,stam+.6f*DT);v=(down?1.f:(run?4.7f:sp0))*(hold>0?(stops?0.f:.6f):1.f)*(rest>0?0.f:1.f);F st=clampf(wrap(hd+off-yaw),-5.5f*DT,5.5f*DT);yr=st/DT;yaw=wrap(yaw+st);px+=sinf(hd)*v*DT;pz+=cosf(hd)*v*DT;
        int close=0;for(int i=0;i<n;i++){F ex=ax[i]-px,ez=az[i]-pz;R[i]=max(.05f,sqrtf(ex*ex+ez*ez));tb[i]=atan2f(ex,ez);close+=R[i]<8;}
        F nx[12],nz[12];
        for(int i=0;i<n;i++){
            F ix=(px-ax[i])/R[i],iz=(pz-az[i])/R[i],rel=wrap(tb[i]-yaw),sd=rel>=0?1:-1,tx=-iz*sd,tz=ix*sd,mx=ix,mz=iz,go=1;
            bool seen=(fabsf(rel)<FH&&R[i]<24)||R[i]<1.2f;F cap=mode?((v>.35f&&!down)?v*(v>3.4f?1.5f:1.08f)*s[i]:0):(seen?0:1.05f*s[i]*(R[i]>16?2:1));nx[i]=ax[i];nz[i]=az[i];
            if(cap>0&&!straight){
                F bd=1e9,ox=0,oz=0,gp=PI,gm=PI;for(int j=0;j<n;j++)if(j!=i){F ex=ax[j]-ax[i],ez=az[j]-az[i],l=ex*ex+ez*ez;if(l<bd){bd=l;ox=ex;oz=ez;}if(R[j]<14){F g=wrap(tb[j]-tb[i])*sd;if(g>0)gp=min(gp,g);else gm=min(gm,-g);}}
                F ph=wrap(tb[i]-hd);int k=((int)lroundf(ph/(PI/4))+8)%8,ko=(k+(sd>0?1:7))%8;
                F x[NI]={cosf(rel),fabsf(sinf(rel)),R[i]/20,expf(-R[i]/3),v/5,cosf(ph),sinf(ph)*sd,yr*sd/4,(F)seen,th(since[i]/3),clampf((ox*ix+oz*iz)/5,-2,2),clampf((ox*tx+oz*tz)/5,-2,2),gp/PI,gm/PI,(F)close/n,(F)mode,watch[k],watch[ko],s[i]-1},o[NO];net(w,x,o);
                F in=th(o[1]),ta=th(o[0]);mx=ix*in+tx*ta;mz=iz*in+tz*ta;F l=max(.3f,sqrtf(mx*mx+mz*mz));mx/=l;mz/=l;go=1/(1+expf(-clampf(o[2]+2,-20,20)));}
            nx[i]+=mx*cap*go*DT;nz[i]+=mz*cap*go*DT;
            if(cap>0)for(int j=0;j<n;j++)if(j!=i){F ex=ax[i]-ax[j],ez=az[i]-az[j],l=sqrtf(ex*ex+ez*ez);if(l<.95f&&l>.01f){nx[i]+=ex/l*(.95f-l)*.5f;nz[i]+=ez/l*(.95f-l)*.5f;}}}
        F lim=mode?1.5f:1.05f;bool got=false;F a[12];int c=0;for(int i=0;i<n;i++){ax[i]=nx[i];az[i]=nz[i];F ex=ax[i]-px,ez=az[i]-pz,d=sqrtf(ex*ex+ez*ez);if(d<lim&&!(mode&&down))got=true;if(d<11)a[c++]=atan2f(ex,ez);}
        if(c>1){sort(a,a+c);F g=TAU-(a[c-1]-a[0]);for(int i=1;i<c;i++)g=max(g,a[i]-a[i-1]);surr+=(1-g/TAU)*DT;}
        life+=DT;if(got)return{1,surr/max(2.f,life),t};}
    return{0,surr/max(2.f,life),T};}
static void rep(const F*w,FILE*f){
    const char*who[3]={"careless","average","careful"};F ck[3]={.05f,.22f,.6f};bool first=true;if(f)fprintf(f,"\"trained\":{");
    for(int m=0;m<2;m++)for(int k=0;k<3;k++){F r[4]={0,0,0,0};const int E=6000;for(int st=0;st<2;st++)for(int e=0;e<E;e++){Out o=play(w,900000+e,m,ck[k],st==0);r[st*2]+=o.won*100/E;r[st*2+1]+=o.surr*100/E;}
        printf("%-7s %-9s straight at you: caught %5.1f%%, closed in %2.0f%%   trained: caught %5.1f%%, closed in %2.0f%%\n",m?"deer":"people",who[k],r[0],r[1],r[2],r[3]);if(f){fprintf(f,"%s\"%s %s\":[%.1f,%.0f,%.1f,%.0f]",first?"":",",m?"deer":"people",who[k],r[0],r[1],r[2],r[3]);first=false;}}
    if(f)fprintf(f,"}");fflush(stdout);}
int main(int c,char**v){
    F mins=c>1?atof(v[1]):12;const char*out=c>2?v[2]:"/tmp/pack.json";const int N=48,E=90;mt19937 g(3);normal_distribution<F> nd;vector<F> w(NP),m1(NP,0),m2(NP,0);for(F&x:w)x=nd(g)*.05f;int cb=NP-NI*NO-NO;w[cb+1]=1.2f;w[cb+2]=1;   // born knowing one thing: go towards it
    auto t0=chrono::steady_clock::now();auto el=[&]{return chrono::duration<F>(chrono::steady_clock::now()-t0).count()/60;};unsigned long long base=1;int gen=0;
    while(el()<mins){
        gen++;F fr=el()/mins,sg=.08f*(1-.5f*fr);vector<vector<F>> e(N,vector<F>(NP));for(auto&q:e)for(F&x:q)x=nd(g);vector<F> f(2*N);base+=E;
        auto run=[&](int a){vector<F> q(NP);for(int i=a;i<2*N;i+=2){int k=i<N?i:i-N;F sn=i<N?1:-1;for(int j=0;j<NP;j++)q[j]=w[j]+sn*sg*e[k][j];F s=0;for(int z=0;z<E;z++){Out o=play(q.data(),base+z,-1,-1,false);s+=o.won*(1+.5f*(1-o.t/46))+.8f*o.surr;}f[i]=s/E;}};
        thread a(run,0),b(run,1);a.join();b.join();vector<int> ix(2*N);iota(ix.begin(),ix.end(),0);sort(ix.begin(),ix.end(),[&](int x,int y){return f[x]<f[y];});vector<F> rk(2*N);for(int i=0;i<2*N;i++)rk[ix[i]]=(F)i/(2*N-1)-.5f;
        F b1=1-powf(.93f,gen),b2=1-powf(.99f,gen);for(int j=0;j<NP;j++){F gr=0;for(int k=0;k<N;k++)gr+=(rk[k]-rk[k+N])*e[k][j];gr=gr/N/sg-.002f*w[j];m1[j]=.93f*m1[j]+.07f*gr;m2[j]=.99f*m2[j]+.01f*gr*gr;w[j]+=.014f*(1-.75f*fr)*(m1[j]/b1)/(sqrtf(m2[j]/b2)+1e-8f);}
        if(gen%20==0){F h=0,q=0;for(int z=0;z<1500;z++){Out o=play(w.data(),700000+z,0,-1,false);h+=o.won/15;q+=o.surr/15;}printf("%4.1f min  pack %4d  score %.3f   on 1,500 people it never trained on: caught %.1f%%, closed in %.1f%%\n",el(),gen,accumulate(f.begin(),f.end(),0.f)/(2*N),h,q);fflush(stdout);}}
    FILE*f=fopen(out,"w");int z[7]={NI*NH,NH,NH*NH,NH,NH*NO,NO,NI*NO};fprintf(f,"{\"i\":%d,\"h\":%d,\"w\":[",NI,NH);int p=0;for(int k=0;k<7;k++){fprintf(f,"%s[",k?",":"");for(int i=0;i<z[k];i++)fprintf(f,"%s%.4f",i?",":"",w[p++]);fprintf(f,"]");}fprintf(f,"],");rep(w.data(),f);fprintf(f,"}");fclose(f);printf("%d weights, %d packs\n",NP,gen);}
