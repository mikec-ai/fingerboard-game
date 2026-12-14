// Three strands in one row (the case the paper defers): exact O(L^3) DP for
// T*(x1,x2,x3) = min over interleavings z of the three words of T(z), plus Monte Carlo, plus the
// natural no-look-ahead rule "advance a strand that can go now, laggard first" (LF3).
// usage: three q L nsamples seed      (nsamples = 0: read triples of digit strings of length L from stdin, print T*)
#include "common.h"
#include <math.h>
int main(int argc,char**argv){
  int q=atoi(argv[1]),L=atoi(argv[2]),n=atoi(argv[3]); uint64_t seed=strtoull(argv[4],0,10);
  rng_t r={seed*7919+L*31+q}; int M=L+1; int D[16][16]; for(int a=0;a<q;a++)for(int b=0;b<q;b++)D[a][b]=dcost(a,b,q);
  uint8_t *s[3]; for(int k=0;k<3;k++)s[k]=malloc(L+1);
  // F[c][i][j][k], rolling in i: two layers
  int32_t *F[2]; for(int t=0;t<2;t++)F[t]=malloc((size_t)3*M*M*4);
  #define IDX(c,j,k) (((size_t)(c)*M+(j))*M+(k))
  double sT=0,sT2=0,sG=0,sG2=0;
  int check=(n==0); static char buf[3][4096];
  for(int it=0;check||it<n;it++){
    if(check){ if(scanf("%s %s %s",buf[0],buf[1],buf[2])!=3) return 0; for(int k=0;k<3;k++){ s[k][0]=q-1; for(int i=1;i<=L;i++)s[k][i]=buf[k][i-1]-'0'; } }
    else for(int k=0;k<3;k++){ s[k][0]=q-1; for(int i=1;i<=L;i++)s[k][i]=rng_sym(&r,q); }
    for(int i=0;i<=L;i++){ int32_t *cur=F[i&1],*prv=F[(i-1)&1];
      for(int j=0;j<=L;j++)for(int k=0;k<=L;k++){
        int pos[3]={i,j,k};
        for(int c=0;c<3;c++){
          int best=INF32;
          if(i==0&&j==0&&k==0){ cur[IDX(c,j,k)]=0; continue; }
          if(pos[c]==0){ cur[IDX(c,j,k)]=INF32; continue; }
          int sym=s[c][pos[c]];
          // predecessor state: pos[c]-1, last strand c2
          int pi=i-(c==0),pj=j-(c==1),pk=k-(c==2); int pp[3]={pi,pj,pk};
          const int32_t *src=(c==0)?prv:cur;
          for(int c2=0;c2<3;c2++){
            int v=src[IDX(c2,pj,pk)]; if(v>=INF32) continue;
            int lastsym=(pi==0&&pj==0&&pk==0)?q-1:s[c2][pp[c2]];
            if(pp[c2]==0 && !(pi==0&&pj==0&&pk==0)) continue;
            v+=D[lastsym][sym]; if(v<best)best=v;
          }
          cur[IDX(c,j,k)]=best;
        }
      }
    }
    int32_t *fin=F[L&1]; int T=INF32; for(int c=0;c<3;c++) if(fin[IDX(c,L,L)]<T)T=fin[IDX(c,L,L)];
    if(check){ printf("%d\n",T); continue; }
    sT+=T; sT2+=(double)T*T;
    // LF3 greedy without look-ahead
    int pos[3]={0,0,0},last=q-1; long G=0;
    while(pos[0]<L||pos[1]<L||pos[2]<L){
      int bc=-1,bcost=99;
      for(int c=0;c<3;c++) if(pos[c]<L){ int cst=D[last][s[c][pos[c]+1]]; if(cst<bcost||(cst==bcost&&pos[c]<pos[bc])){bcost=cst;bc=c;} }
      G+=bcost; last=s[bc][pos[bc]+1]; pos[bc]++;
    }
    sG+=G; sG2+=(double)G*G;
  }
  double m=sT/n, g=sG/n;
  printf("three strands q=%d L=%d n=%d: E[T*]/L = %.5f +- %.5f ;  LF3 (no look-ahead) E[T]/L = %.5f +- %.5f\n",q,L,n,m/L,sqrt(fmax(0,sT2/n-m*m)/n)/L,g/L,sqrt(fmax(0,sG2/n-g*g)/n)/L);
  return 0;
}
