// Layout freedom: n = 2m random strands of length L must be placed in m rows of two.  Compare
//   (a) random pairing,  (b) pairing minimising the SUM of row times (min-cost perfect matching),
//   (c) pairing minimising the MAX row time (bottleneck matching)  [array finishes with its slowest row].
// Exact matchings by bitmask DP (n <= 24).  usage: layout q L n trials seed
#include "common.h"
#include <math.h>
int main(int argc,char**argv){
  int q=atoi(argv[1]),L=atoi(argv[2]),n=atoi(argv[3]),tr=atoi(argv[4]); uint64_t seed=strtoull(argv[5],0,10);
  rng_t r={seed*1315423911ULL+L+n*977+q}; uint8_t **s=malloc(sizeof(void*)*n); for(int i=0;i<n;i++)s[i]=malloc(L+1);
  int32_t *Fx=malloc(4*(L+1)),*Fy=malloc(4*(L+1)),*cyy=malloc(4*(L+1)); static int T[24][24];
  uint32_t NM=1u<<n; int32_t *f=malloc(4*(size_t)NM),*g=malloc(4*(size_t)NM);
  double a_rs=0,a_os=0,a_rm=0,a_om=0,a_osm=0,a_bs=0, a_rs2=0,a_os2=0,a_rm2=0,a_om2=0; double sumall=0,sumall2=0; long cnt=0; double vrow=0;
  for(int t=0;t<tr;t++){
    for(int i=0;i<n;i++)for(int k=1;k<=L;k++)s[i][k]=rng_sym(&r,q);
    for(int i=0;i<n;i++)for(int j=i+1;j<n;j++){ T[i][j]=T[j][i]=tstar_dp(q,L,s[i],s[j],q-1,Fx,Fy,cyy); sumall+=T[i][j]; sumall2+=(double)T[i][j]*T[i][j]; cnt++; }
    // additive (strand-effect) part of the T* matrix: variance of row means
    { double gm=0, rm[24]; for(int i=0;i<n;i++){rm[i]=0;for(int j=0;j<n;j++)if(j!=i)rm[i]+=T[i][j];rm[i]/=(n-1);gm+=rm[i];} gm/=n; double v=0; for(int i=0;i<n;i++)v+=(rm[i]-gm)*(rm[i]-gm); vrow+=v/(n-1); }
    int rs=0,rmx=0; for(int i=0;i<n;i+=2){ rs+=T[i][i+1]; if(T[i][i+1]>rmx)rmx=T[i][i+1]; }
    f[NM-1]=0; g[NM-1]=0;
    for(int64_t m=NM-2;m>=0;m--){ if(__builtin_popcount((uint32_t)m)&1){continue;}
      int i=__builtin_ctz(~(uint32_t)m); int bf=INF32,bg=INF32;
      for(int j=i+1;j<n;j++) if(!((m>>j)&1)){ uint32_t m2=(uint32_t)m|(1u<<i)|(1u<<j); int v=f[m2]+T[i][j]; if(v<bf)bf=v; int w=g[m2]>T[i][j]?g[m2]:T[i][j]; if(w<bg)bg=w; }
      f[m]=bf; g[m]=bg; }
    int os=f[0],om=g[0];
    a_rs+=rs;a_os+=os;a_rm+=rmx;a_om+=om; a_rs2+=(double)rs*rs;a_os2+=(double)os*os;a_rm2+=(double)rmx*rmx;a_om2+=(double)om*om;
  }
  double m=n/2.0, mu=sumall/cnt, sd=sqrt(sumall2/cnt-mu*mu);
  #define SE(s1,s2) (sqrt(fmax(0,(s2)/tr-((s1)/tr)*((s1)/tr))/tr))
  printf("q=%d L=%d strands=%d trials=%d | pair T*: mean %.2f sd %.2f (strand-effect sd %.2f) | mean row time/L: random %.4f(+-%.4f) -> min-sum matching %.4f(+-%.4f) | slowest row/L: random %.4f(+-%.4f) -> bottleneck matching %.4f(+-%.4f)\n",
    q,L,n,tr,mu,sd,sqrt(vrow/tr),a_rs/tr/m/L,SE(a_rs,a_rs2)/m/L,a_os/tr/m/L,SE(a_os,a_os2)/m/L,a_rm/tr/L,SE(a_rm,a_rm2)/L,a_om/tr/L,SE(a_om,a_om2)/L);
  (void)a_osm;(void)a_bs;
  return 0;
}
