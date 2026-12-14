// reads lines: q L x-string y-string (digits) ; prints T* (virtual start q-1). For cross-checking the C DP.
#include "common.h"
int main(void){
  int q,L; static char xs[100005],ys[100005];
  while(scanf("%d %d %s %s",&q,&L,xs,ys)==4){
    uint8_t *x=malloc(L+1),*y=malloc(L+1); int32_t *Fx=malloc(4*(L+1)),*Fy=malloc(4*(L+1)),*c=malloc(4*(L+1));
    for(int i=1;i<=L;i++){x[i]=xs[i-1]-'0';y[i]=ys[i-1]-'0';}
    printf("%d\n",tstar_dp(q,L,x,y,q-1,Fx,Fy,c));
    free(x);free(y);free(Fx);free(Fy);free(c);
  }
  return 0;
}
