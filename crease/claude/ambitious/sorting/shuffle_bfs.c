// Exhaustive search: minimum depth of a shuffle-based sorting network on n = 2^m wires
// (Plaxton-Suel / Knuth 5.3.4 model: every level = perfect shuffle of the registers, then
// on each register pair (2k,2k+1) one of the operations  + (min,max)  - (max,min)  0 (nothing)
// 1 (swap)).  State = set of 0-1 vectors still reachable (0-1 principle).  A network sorts
// (to SOME fixed arrangement of the outputs) iff the final image has exactly n+1 vectors.
// BFS by levels with de-duplication modulo the two symmetries of the model:
//   X: wire j -> j xor (n-1)   (commutes with the shuffle, maps pairs to pairs)
//   C: complement all bits     (exchanges + and -)
// Usage: shuffle_bfs m maxdepth
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
typedef struct { uint64_t w[4]; } S;   // subset of the 2^n vectors, n<=8
static int m,n,NV,P,NOPS;
static unsigned char *T;               // T[op*NV+v] = image vector
static unsigned char Xv[256],Cv[256];
static inline int has(const S*s,int v){return (s->w[v>>6]>>(v&63))&1;}
static inline void put(S*s,int v){s->w[v>>6]|=1ULL<<(v&63);}
static int popc(const S*s){return __builtin_popcountll(s->w[0])+__builtin_popcountll(s->w[1])+__builtin_popcountll(s->w[2])+__builtin_popcountll(s->w[3]);}
static int cmpS(const S*a,const S*b){return memcmp(a,b,sizeof(S));}
static void mapS(const S*s,const unsigned char*tab,S*o){memset(o,0,sizeof *o);for(int k=0;k<4;k++){uint64_t x=s->w[k];while(x){int b=__builtin_ctzll(x);x&=x-1;put(o,tab[k*64+b]);}}}
static void canon(S*s){S a,b,c;mapS(s,Xv,&a);mapS(s,Cv,&b);mapS(&a,Cv,&c);if(cmpS(&a,s)<0)*s=a;if(cmpS(&b,s)<0)*s=b;if(cmpS(&c,s)<0)*s=c;}
// hash set
static S *tab; static uint64_t cap,cnt;
static uint64_t hS(const S*s){uint64_t h=s->w[0]*0x9E3779B97F4A7C15ULL;h^=h>>29;h+=s->w[1]*0xBF58476D1CE4E5B9ULL;h^=h>>31;h+=s->w[2]*0x94D049BB133111EBULL;h^=h>>30;h+=s->w[3]*0xD6E8FEB86659FD93ULL;h^=h>>32;return h;}
static int isz(const S*s){return !(s->w[0]|s->w[1]|s->w[2]|s->w[3]);}
static int ins(const S*s){uint64_t i=hS(s)&(cap-1);while(!isz(&tab[i])){if(!cmpS(&tab[i],s))return 0;i=(i+1)&(cap-1);}tab[i]=*s;cnt++;return 1;}
int main(int argc,char**argv){
  m=atoi(argv[1]);int maxd=atoi(argv[2]);n=1<<m;NV=1<<n;P=n/2;NOPS=1<<(2*P);
  T=malloc((size_t)NOPS*NV);
  for(int op=0;op<NOPS;op++)for(int v=0;v<NV;v++){
    int s=0;for(int j=0;j<n;j++){int sj=((j<<1)|(j>>(m-1)))&(n-1); if((v>>j)&1)s|=1<<sj;} // content of register j moves to shuffle(j)
    int o=0;for(int k=0;k<P;k++){int a=(s>>(2*k))&1,b=(s>>(2*k+1))&1,c=(op>>(2*k))&3,x,y;
      if(c==0){x=a;y=b;}else if(c==1){x=b;y=a;}else if(c==2){x=a&b;y=a|b;}else{x=a|b;y=a&b;}
      o|=x<<(2*k);o|=y<<(2*k+1);}
    T[(size_t)op*NV+v]=o;}
  for(int v=0;v<NV;v++){int x=0;for(int j=0;j<n;j++)if((v>>j)&1)x|=1<<(j^(n-1));Xv[v]=x;Cv[v]=(~v)&(NV-1);}
  S *cur=malloc(sizeof(S));memset(cur,0,sizeof(S));for(int v=0;v<NV;v++)put(cur,v);uint64_t ncur=1;
  for(int d=1;d<=maxd;d++){
    cap=1ULL<<20;while(cap<ncur*NOPS/4+1024&&cap<(1ULL<<28))cap<<=1;
    tab=calloc(cap,sizeof(S));cnt=0;int best=1<<30;
    for(uint64_t i=0;i<ncur;i++)for(int op=0;op<NOPS;op++){
      S o;mapS(&cur[i],T+(size_t)op*NV,&o);int pc=popc(&o);if(pc<best)best=pc;canon(&o);
      if(cnt*2>cap){fprintf(stderr,"table full at depth %d\n",d);return 2;}
      ins(&o);}
    free(cur);cur=malloc(cnt*sizeof(S));uint64_t k=0;for(uint64_t i=0;i<cap;i++)if(!isz(&tab[i]))cur[k++]=tab[i];free(tab);ncur=k;
    printf("n=%d depth=%d distinct_states=%llu min_image=%d (sorted=%d)\n",n,d,(unsigned long long)ncur,best,n+1);fflush(stdout);
    if(best==n+1){printf("RESULT n=%d min shuffle-based sorting depth = %d\n",n,d);return 0;}
  }
  printf("RESULT n=%d no sorting network of depth <= %d\n",n,maxd);return 0;}
