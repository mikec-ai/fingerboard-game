// Monte Carlo for T*(x,y)/L, two strands, alphabet q.  usage: mc q L nsamples seed
#include "common.h"
#include <math.h>
int main(int argc,char**argv){
  if(argc<5){fprintf(stderr,"usage: mc q L n seed\n");return 1;}
  int q=atoi(argv[1]), L=atoi(argv[2]), n=atoi(argv[3]); uint64_t seed=strtoull(argv[4],0,10);
  rng_t r={seed*0x1234567ULL+ (uint64_t)q*1000003ULL + (uint64_t)L};
  uint8_t *x=malloc(L+1),*y=malloc(L+1);
  int32_t *Fx=malloc(4*(L+1)),*Fy=malloc(4*(L+1)),*cyy=malloc(4*(L+1));
  double s=0,s2=0;
  for(int k=0;k<n;k++){
    for(int i=1;i<=L;i++){x[i]=rng_sym(&r,q);y[i]=rng_sym(&r,q);}
    int T=tstar_dp(q,L,x,y,q-1,Fx,Fy,cyy);
    s+=T; s2+=(double)T*T;
  }
  // output: q L n seed sumT sumT2
  printf("%d %d %d %llu %.0f %.0f\n",q,L,n,(unsigned long long)seed,s,s2);
  return 0;
}
