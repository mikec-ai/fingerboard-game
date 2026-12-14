// Exact search for f(n): minimum folds to make n sites all-mountain,
// end-free, all-layers, all-unfold (phase model).  IDA* over wrong-sets W.
// Heuristic: abstract count-only bound A(L) (pairing+capacity), admissible.
// Reduction: single-fold phases are WLOG last (cost |W| at the end).
// usage: ida n [maxBudget] [startBudget]
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
typedef uint64_t u64;
static int n; static u64 FULL;
static int A[70];            // abstract lower bound by count
static u64 nodes=0, phasesTried=0;
// transposition table
static u64 *tkey; static int8_t *tval; static u64 tmask; static u64 tcount=0;
static inline u64 hash64(u64 x){x^=x>>33;x*=0xff51afd7ed558ccdULL;x^=x>>33;x*=0xc4ceb9fe1a85ec53ULL;x^=x>>33;return x;}
static inline u64 rev(u64 w){u64 r=0;for(int i=0;i<n;i++) if(w>>i&1) r|=1ULL<<(n-1-i);return r;}
static inline u64 canon(u64 w){u64 r=rev(w);return r<w?r:w;}
static int8_t *tfind(u64 k){u64 i=hash64(k)&tmask;while(tkey[i]&&tkey[i]!=k)i=(i+1)&tmask;if(!tkey[i]){tkey[i]=k;tval[i]=-1;tcount++;if(tcount*10>tmask*7){fprintf(stderr,"table full\n");exit(2);}}return &tval[i];}
// plan recording
typedef struct{int c;int k;int h[40];int s[40];} Phase;
static Phase plan[200]; static int plen=0;
static int search(u64 W,int rem);
typedef struct{u64 W;int rem;int c;int R;int y[40];int h[40];u64 up[40],down[40];int remWW;} Ctx;
static int rootMod=1,rootRes=0,depthG=0;static u64 rootCounter=0;
// returns 1 if solved
static int shape(Ctx*X,int j,int reach,int Lcur,u64 T){
  // try all next hinges
  int ynew[40];
  for(int h=1;h<=reach;h++){
    u64 up=0,down=0;int ww=0,rr=0,cnt=0;
    for(int a=1;a<=X->R;a++){
      if(X->y[a]!=h||X->y[a-1]==X->y[a+1])continue;
      u64 r=1ULL<<(X->c+a-1), l=1ULL<<(X->c-a-1);
      if(X->y[a-1]<h){up|=r;down|=l;}else{up|=l;down|=r;}
      int wl=(X->W&l)!=0, wr=(X->W&r)!=0;
      if(wl&&wr)ww++; else if(!wl&&!wr)rr++;
      cnt++;
    }
    if(!cnt)continue; // cannot happen for h<=reach? keep safe
    phasesTried++;
    int L2=Lcur-ww+rr; int k=j+1;
    if(depthG==0&&k==2){ if((rootCounter++)%rootMod!=rootRes) continue; }
    X->remWW-=ww;
    X->h[j]=h;X->up[j]=up;X->down[j]=down;
    u64 T2=T|up|down;
    // admissible as complete phase?
    if(k+A[L2]<=X->rem){
      for(u64 s=0;s<(1ULL<<(k-1));s++){
        u64 wrong=0;
        for(int t=1;t<k;t++) wrong|=(s>>(t-1)&1)?X->up[t]:X->down[t];
        u64 W2=(X->W&~T2)|wrong;
        depthG++;int rs=search(W2,X->rem-k);depthG--;
        if(rs){
          Phase*P=&plan[plen++];P->c=X->c;P->k=k;
          for(int t=1;t<k;t++){P->h[t]=X->h[t];P->s[t]=(s>>(t-1)&1)?0:1;} // s bit0: up wrong => sense V(0)... store 1=M means 'up' gets M
          return 1;
        }
      }
    }
    // can deeper phases be admissible?
    int ok=0;
    for(int t=1;t<=8&&!ok;t++){
      long gainmax=(1L<<(k+t-1))-(1L<<(k-1)); if(gainmax>X->remWW)gainmax=X->remWW;
      long Lb=L2-gainmax; if(Lb<0)Lb=0;
      // also at least pairs remain... ignore
      if(k+t+A[Lb]<=X->rem)ok=1;
      if(Lb==0)break;
    }
    if(ok&&reach-h>=1){
      int save[40];memcpy(save,X->y,sizeof(save));
      for(int a=0;a<=X->R+1;a++){int v=X->y[a]-h;X->y[a]=v<0?-v:v;}
      int r=shape(X,k,reach-h,L2,T2);
      memcpy(X->y,save,sizeof(save));
      if(r)return 1;
    }
    X->remWW+=ww;
  }
  return 0;
}
static int search(u64 W,int rem){
  int L=__builtin_popcountll(W);
  if(L<=rem){ // finish with singles
    for(int i=0;i<n;i++) if(W>>i&1){Phase*P=&plan[plen++];P->c=i+1;P->k=1;}
    return 1;
  }
  if(A[L]>rem)return 0;
  u64 key=canon(W);
  int8_t*v=tfind(key);
  if(*v>=rem)return 0;
  nodes++;
  Ctx X;X.W=W;X.rem=rem;
  int sym=(rev(W)==W);
  for(int c=1;c<=n;c++){
    if(sym&&c>(n+1)/2)break;
    int R=c-1<n-c?c-1:n-c; if(R<1)continue;
    X.c=c;X.R=R;
    for(int a=0;a<=R+1;a++)X.y[a]=a;
    int L1=L-((W>>(c-1))&1);
    int G=0;for(int a=1;a<=R;a++) if((W>>(c+a-1)&1)&&(W>>(c-a-1)&1))G++;
    X.remWW=G;
    {int ok=0;for(int k=2;k<=9&&!ok;k++){long g=(1L<<(k-1))-1;if(g>G)g=G;long Lb=L1-g;if(Lb<0)Lb=0;if(k+A[Lb]<=rem)ok=1;}
     if(!ok)continue;}
    u64 T=1ULL<<(c-1);
    if(shape(&X,1,R,L1,T))return 1;
  }
  v=tfind(key); *v=rem;
  return 0;
}
int main(int argc,char**argv){
  n=atoi(argv[1]); int maxB=argc>2?atoi(argv[2]):100; int startB=argc>3?atoi(argv[3]):0;
  int logsz=argc>4?atoi(argv[4]):24;
  if(argc>6){rootMod=atoi(argv[5]);rootRes=atoi(argv[6]);}
  FULL=n==64?~0ULL:((1ULL<<n)-1);
  A[0]=0;
  for(int L=1;L<=n;L++){int best=L;for(int k=1;k<=8;k++)for(int d=1;d<=(1<<(k-1))&&d<=L;d++){if(L-d<d-1)break;int v=k+A[L-d];if(v<best)best=v;}A[L]=best;}
  tmask=(1ULL<<logsz)-1;tkey=calloc(tmask+1,8);tval=malloc(tmask+1);
  int B=A[n]>startB?A[n]:startB;
  for(;B<=maxB;B++){
    clock_t t0=clock();
    memset(tkey,0,(tmask+1)*8);tcount=0; // fresh table each iteration (values are rem-relative so could keep; keep simple)
    plen=0;rootCounter=0;
    int r=search(FULL,B);
    fprintf(stderr,"n=%d budget=%d %s nodes=%llu phases=%llu table=%llu time=%.2fs\n",n,B,r?"SOLVED":"infeasible",(unsigned long long)nodes,(unsigned long long)phasesTried,(unsigned long long)tcount,(double)(clock()-t0)/CLOCKS_PER_SEC);
    if(r){
      printf("{\"n\":%d,\"cost\":%d,\"abstract\":%d,\"plan\":[",n,B,A[n]);
      for(int i=plen-1;i>=0;i--){Phase*P=&plan[i];printf("[[%d,\"M\"]",P->c);for(int t=1;t<P->k;t++)printf(",[%d,\"%s\"]",P->h[t],P->s[t]?"M":"V");printf("]%s",i?",":"");}
      printf("]}\n");
      return 0;
    }
  }
  printf("{\"n\":%d,\"cost\":null,\"exhausted\":%d}\n",n,maxB);
  return 0;
}
