// Minimum depth of a shuffle-based sorting network on n = 2^m wires (m <= 3), exhaustive.
// Model (Knuth 5.3.4 / Plaxton-Suel 1994): each level = perfect shuffle of the registers, then on
// every register pair (2k,2k+1) one of  0 (nothing) 1 (swap) + (min,max) - (max,min).
// A network "sorts" if every input goes to the same output arrangement; by the 0-1 principle and
// monotonicity this holds iff the image of the 2^n 0-1 vectors has exactly n+1 elements.
//
// Method: BFS with de-duplication (mod the symmetries X: j -> j xor (n-1), C: complement) for the
// first L0 levels, then DFS for the remaining levels with an exact one-level-to-go test:
//   S is sortable by ONE more level  iff  for every weight w all vectors of S of weight w have,
//   after the shuffle, the same pair-type signature (each pair 00 / 11 / mixed).
// WLOG level 1 uses only + and - (prepending comparators to a sorting network keeps it sorting).
// Usage: shuffle_min m D L0 [nproc]     -> decides whether depth D is achievable, prints a witness.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <unistd.h>
#include <sys/wait.h>
#include <signal.h>
typedef struct { uint64_t w[4]; } S;
typedef struct { uint32_t par; uint16_t op; uint8_t g; } Meta;
static int m,n,NV,P,NOPS;
static unsigned char *T, Xv[256],Cv[256],wt[256]; static uint16_t sig[256];
static inline void put(S*s,int v){s->w[v>>6]|=1ULL<<(v&63);}
static int popc(const S*s){return __builtin_popcountll(s->w[0])+__builtin_popcountll(s->w[1])+__builtin_popcountll(s->w[2])+__builtin_popcountll(s->w[3]);}
static int cmpS(const S*a,const S*b){return memcmp(a,b,sizeof(S));}
static void mapS(const S*s,const unsigned char*tab,S*o){memset(o,0,sizeof *o);for(int k=0;k<4;k++){uint64_t x=s->w[k];while(x){int b=__builtin_ctzll(x);x&=x-1;put(o,tab[k*64+b]);}}}
static int canon(S*s){S a,b,c;int g=0;S best=*s;mapS(s,Xv,&a);mapS(s,Cv,&b);mapS(&a,Cv,&c);
  if(cmpS(&a,&best)<0){best=a;g=1;}if(cmpS(&b,&best)<0){best=b;g=2;}if(cmpS(&c,&best)<0){best=c;g=3;}*s=best;return g;}
static int conj_op(int op,int g){ // conjugate an op-vector by symmetry g (bit0 = X, bit1 = C)
  int o=0;for(int k=0;k<P;k++){int c=(op>>(2*k))&3,kk=k;
    if(g&1){kk=P-1-k;if(c>=2)c^=1;} if(g&2){if(c>=2)c^=1;} o|=c<<(2*kk);} return o;}
static S *tab; static uint32_t *tid; static uint64_t cap,cnt;
static uint64_t hS(const S*s){uint64_t h=s->w[0]*0x9E3779B97F4A7C15ULL;h^=h>>29;h+=s->w[1]*0xBF58476D1CE4E5B9ULL;h^=h>>31;h+=s->w[2]*0x94D049BB133111EBULL;h^=h>>30;h+=s->w[3]*0xD6E8FEB86659FD93ULL;h^=h>>32;return h;}
static int isz(const S*s){return !(s->w[0]|s->w[1]|s->w[2]|s->w[3]);}
// one level to go: exact test; returns 1 if sortable
static int last_ok(const S*s){uint16_t sg[9];unsigned seen=0;for(int k=0;k<4;k++){uint64_t x=s->w[k];while(x){int v=k*64+__builtin_ctzll(x);x&=x-1;int w=wt[v];
  if(!((seen>>w)&1)){seen|=1u<<w;sg[w]=sig[v];}else if(sg[w]!=sig[v])return 0;}}return 1;}
static int path[16];
static int dfs(const S*s,int r){ // r levels to go, r>=1
  if(r==1)return last_ok(s);
  for(int op=0;op<NOPS;op++){
    const unsigned char*tb=T+(size_t)op*NV;S o;
    if(r==2){ // early-exit: image must have constant signature per weight
      uint16_t sg[9];unsigned seen=0;int ok=1;
      for(int k=0;k<4&&ok;k++){uint64_t x=s->w[k];while(x){int v=tb[k*64+__builtin_ctzll(x)];x&=x-1;int w=wt[v];
        if(!((seen>>w)&1)){seen|=1u<<w;sg[w]=sig[v];}else if(sg[w]!=sig[v]){ok=0;break;}}}
      if(ok){path[r]=op;return 1;}
    } else { mapS(s,tb,&o); if(dfs(&o,r-1)){path[r]=op;return 1;} }
  }
  return 0;}
static void show(int op){for(int k=0;k<P;k++)putchar("01+-"[(op>>(2*k))&3]);}
int main(int argc,char**argv){
  m=atoi(argv[1]);int D=atoi(argv[2]),L0=atoi(argv[3]);int np=argc>4?atoi(argv[4]):1;
  n=1<<m;NV=1<<n;P=n/2;NOPS=1<<(2*P);if(L0>=D)L0=D-1;
  T=malloc((size_t)NOPS*NV);
  for(int v=0;v<NV;v++){int s=0;for(int j=0;j<n;j++){int sj=((j<<1)|(j>>(m-1)))&(n-1);if((v>>j)&1)s|=1<<sj;}
    int sg=0;for(int k=0;k<P;k++){int a=(s>>(2*k))&1,b=(s>>(2*k+1))&1;sg|=(a==b?(a?1:0):2)<<(2*k);}sig[v]=sg;wt[v]=__builtin_popcount(v);
    for(int op=0;op<NOPS;op++){int o=0;for(int k=0;k<P;k++){int a=(s>>(2*k))&1,b=(s>>(2*k+1))&1,c=(op>>(2*k))&3,x,y;
      if(c==0){x=a;y=b;}else if(c==1){x=b;y=a;}else if(c==2){x=a&b;y=a|b;}else{x=a|b;y=a&b;}
      o|=x<<(2*k);o|=y<<(2*k+1);}T[(size_t)op*NV+v]=o;}
    int x=0;for(int j=0;j<n;j++)if((v>>j)&1)x|=1<<(j^(n-1));Xv[v]=x;Cv[v]=(~v)&(NV-1);}
  // BFS levels 1..L0 with parent pointers
  S **lev=calloc(L0+1,sizeof(S*));Meta **meta=calloc(L0+1,sizeof(Meta*));uint64_t *nl=calloc(L0+1,sizeof(uint64_t));
  lev[0]=calloc(1,sizeof(S));for(int v=0;v<NV;v++)put(lev[0],v);nl[0]=1;
  for(int d=1;d<=L0;d++){
    cap=1ULL<<16;while(cap<nl[d-1]*NOPS*2+1024&&cap<(1ULL<<26))cap<<=1;
    tab=calloc(cap,sizeof(S));tid=malloc(cap*sizeof(uint32_t));cnt=0;
    uint64_t room=1024;lev[d]=malloc(room*sizeof(S));meta[d]=malloc(room*sizeof(Meta));
    for(uint64_t i=0;i<nl[d-1];i++)for(int op=0;op<NOPS;op++){
      if(d==1){int bad=0;for(int k=0;k<P;k++)if(((op>>(2*k))&3)<2)bad=1;if(bad)continue;}
      S o;mapS(&lev[d-1][i],T+(size_t)op*NV,&o);int g=canon(&o);
      uint64_t h=hS(&o)&(cap-1);int found=0;while(!isz(&tab[h])){if(!cmpS(&tab[h],&o)){found=1;break;}h=(h+1)&(cap-1);}
      if(found)continue; if(cnt*2>cap){fprintf(stderr,"table full\n");return 2;}
      tab[h]=o;tid[h]=cnt;if(cnt==room){room*=2;lev[d]=realloc(lev[d],room*sizeof(S));meta[d]=realloc(meta[d],room*sizeof(Meta));}
      lev[d][cnt]=o;meta[d][cnt].par=i;meta[d][cnt].op=op;meta[d][cnt].g=g;cnt++;}
    free(tab);free(tid);nl[d]=cnt;fprintf(stderr,"level %d: %llu states\n",d,(unsigned long long)cnt);}
  // self-test of the one-level-to-go criterion against brute force (every 997th state, all ops)
  { long tested=0,bad=0; for(uint64_t i=0;i<nl[L0];i+=997) for(int op=0;op<NOPS;op+=7){ S o,o2; mapS(&lev[L0][i],T+(size_t)op*NV,&o);
      int brute=0; for(int op2=0;op2<NOPS&&!brute;op2++){mapS(&o,T+(size_t)op2*NV,&o2); if(popc(&o2)==n+1)brute=1;}
      tested++; if(brute!=last_ok(&o))bad++; }
    fprintf(stderr,"self-test last-level criterion: %ld cases, %ld disagreements\n",tested,bad); if(bad)return 3; }
  // DFS remaining D-L0 levels from every level-L0 state, in np processes
  int r=D-L0;int fd[2];pipe(fd);pid_t pids[64];
  for(int p=0;p<np;p++){ if((pids[p]=fork())==0){close(fd[0]);
      for(uint64_t i=p;i<nl[L0];i+=np) if(dfs(&lev[L0][i],r)){
        // reconstruct real network
        int ops[32],gs[32];uint64_t idx=i;for(int d=L0;d>=1;d--){ops[d]=meta[d][idx].op;gs[d]=meta[d][idx].g;idx=meta[d][idx].par;}
        int G=0;char buf[512];int len=0;len+=sprintf(buf+len,"WITNESS m=%d D=%d :",m,D);
        { S cur=lev[L0][i],nx; for(int rr=r;rr>=2;rr--){mapS(&cur,T+(size_t)path[rr]*NV,&nx);cur=nx;}
          int fin=0; for(int k=0;k<4;k++){uint64_t x=cur.w[k];while(x){int v=k*64+__builtin_ctzll(x);x&=x-1;
            for(int q=0;q<P;q++) if(((sig[v]>>(2*q))&3)==2) fin|=2<<(2*q);}} path[1]=fin; }
        for(int d=1;d<=D;d++){int op=d<=L0?ops[d]:path[D-d+1];int real=conj_op(op,G);if(d<=L0)G^=gs[d];
          buf[len++]=' ';for(int k=0;k<P;k++)buf[len++]="01+-"[(real>>(2*k))&3];}
        buf[len++]='\n';write(fd[1],buf,len);_exit(0);}
      _exit(1);} }
  close(fd[1]);char buf[512];int got=read(fd[0],buf,511);int st,any=0;
  if(got>0){buf[got]=0;any=1;char*e=strchr(buf,'\n');if(e)e[1]=0;fputs(buf,stdout);}
  if(any){for(int p=0;p<np;p++)kill(pids[p],SIGTERM);} while(wait(&st)>0);
  printf("RESULT n=%d depth %d: %s\n",n,D,any?"ACHIEVABLE":"IMPOSSIBLE (exhaustive)");return 0;}
