// Heuristic planner (UPPER BOUNDS ONLY).  Greedy on potential drop per fold.
// For every centre c a small beam over hinge sequences (recentred model,
// running sum <= min(c-1,n-c)); the best phase by (Phi drop)/(turns) is applied;
// senses chosen turn by turn to maximise the best mirror-pair count afterwards.
// Output: one JSON line in the recentred plan format (replayed independently).
// usage: greedy n [beam] [seedless]
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#define MAXN 4200
#define MAXK 64
static int n; static unsigned char W[MAXN]; static double Phi[MAXN];
typedef struct{int k;int h[MAXK];int gain;int S;} Seq;
static int BEAM=4;
static int cmpSeq(const void*a,const void*b){return ((const Seq*)b)->gain-((const Seq*)a)->gain;}
// replay a hinge sequence for centre c, fill y; returns nothing
static void foldY(int c,int R,const Seq*s,int upto,int*y){for(int a=0;a<=R+1;a++)y[a]=a;for(int t=1;t<upto;t++){int h=s->h[t];for(int a=0;a<=R+1;a++){int v=y[a]-h;y[a]=v<0?-v:v;}}}
static double bestRatio; static int bestC; static Seq bestSeq;
static void tryCentre(int c,int L){
  int R=c-1<n-c?c-1:n-c;
  static int y[MAXN],g[MAXN];
  Seq beam[64],next[64*8];int nb=1;
  beam[0].k=1;beam[0].gain=W[c]?1:0;beam[0].S=0;
  for(int depth=1;depth<MAXK-1&&nb>0;depth++){
    for(int i=0;i<nb;i++){ // evaluate as complete phases
      Seq*s=&beam[i]; int d=s->gain; if(d<=0)continue; if(d>L)d=L;
      double r=(Phi[L]-Phi[L-d])/s->k;
      if(r>bestRatio+1e-12){bestRatio=r;bestC=c;bestSeq=*s;}
    }
    int nn=0;
    for(int i=0;i<nb;i++){
      Seq*s=&beam[i]; int reach=R-s->S; if(reach<1)continue;
      foldY(c,R,s,s->k,y);
      for(int h=0;h<=reach;h++)g[h]=-100000;
      for(int a=1;a<=R;a++){int h=y[a];if(h<1||h>reach||y[a-1]==y[a+1])continue;
        int wl=W[c-a],wr=W[c+a];int v=(wl&&wr)?1:((!wl&&!wr)?-1:0);
        if(g[h]==-100000)g[h]=0; g[h]+=v;}
      // take top few hinges
      for(int rep=0;rep<BEAM;rep++){int bh=-1,bg=-1;for(int h=1;h<=reach;h++)if(g[h]>bg){bg=g[h];bh=h;}
        if(bh<0||bg<0)break; if(bg==0&&rep>0)break;
        Seq*t=&next[nn++];*t=*s;t->h[t->k]=bh;t->k++;t->gain+=bg;t->S+=bh;g[bh]=-100000;}
    }
    qsort(next,nn,sizeof(Seq),cmpSeq);
    nb=nn<BEAM?nn:BEAM;memcpy(beam,next,nb*sizeof(Seq));
  }
}
static int mirrorScore(const unsigned char*V){ // max over centres of WW mirror pairs
  int best=0;for(int c=1;c<=n;c++){int R=c-1<n-c?c-1:n-c;int s=V[c]?1:0;for(int a=1;a<=R;a++)s+=(V[c-a]&V[c+a]);if(s>best)best=s;}return best;}
int main(int argc,char**argv){
  n=atoi(argv[1]); if(argc>2)BEAM=atoi(argv[2]);
  Phi[0]=0;for(int i=1;i<=n;i++){int s=0;while((2<<s)<=i)s++;Phi[i]=Phi[i-1]+(double)(s+1)/(1<<s);}
  for(int i=1;i<=n;i++)W[i]=1; W[0]=W[n+1]=0;
  int L=n,cost=0,first=1;
  printf("{\"n\":%d,\"plan\":[",n);
  static int y[MAXN];static unsigned char V[MAXN];
  while(L>0){
    bestRatio=-1;
    for(int c=1;c<=n;c++)tryCentre(c,L);
    Seq s=bestSeq;int c=bestC;int R=c-1<n-c?c-1:n-c;
    if(bestRatio<=0||s.k==1){ // singles for the rest
      for(int i=1;i<=n;i++)if(W[i]){printf("%s[[%d,\"M\"]]",first?"":",",i);first=0;cost++;W[i]=0;L--;}
      break;
    }
    // apply with sense choice
    printf("%s[[%d,\"M\"]",first?"":",",c);first=0;
    W[c]=0; for(int a=0;a<=R+1;a++)y[a]=a;
    for(int t=1;t<s.k;t++){int h=s.h[t];
      int best=-1,bs=0;
      for(int sense=0;sense<2;sense++){memcpy(V,W,n+2);
        for(int a=1;a<=R;a++){if(y[a]!=h||y[a-1]==y[a+1])continue;int rightUp=y[a-1]<h; // up gets M when sense==1
          int rM=(rightUp==(sense==1));V[c+a]=!rM;V[c-a]=rM;}
        int sc=mirrorScore(V);if(sc>best){best=sc;bs=sense;}}
      for(int a=1;a<=R;a++){if(y[a]!=h||y[a-1]==y[a+1])continue;int rightUp=y[a-1]<h;int rM=(rightUp==(bs==1));W[c+a]=!rM;W[c-a]=rM;}
      printf(",[%d,\"%s\"]",h,bs?"M":"V");
      for(int a=0;a<=R+1;a++){int v=y[a]-h;y[a]=v<0?-v:v;}
    }
    printf("]");cost+=s.k;
    L=0;for(int i=1;i<=n;i++)L+=W[i];
    fprintf(stderr,"c=%d k=%d gain=%d L=%d cost=%d\n",c,s.k,s.gain,L,cost);
  }
  printf("],\"cost\":%d}\n",cost);
  return 0;
}
