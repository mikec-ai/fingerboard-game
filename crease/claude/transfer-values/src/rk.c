// exact r_k(eps,N), eps=p/q, closed criterion. k=3 or 4 (general k via pairwise test).
// usage: rk k p q Nmax [strict]
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef unsigned __int128 u128;
static int K,P,Q,NMAX,STRICT;
static int f[400];
static int cur[400], best[400], m, target, N;
static long long nodes;
static int hit(const int*b){ // b[0..K-1] increasing
  for(int i=0;i<K;i++)for(int j=i+1;j<K;j++)for(int i2=0;i2<K;i2++)for(int j2=i2+1;j2<K;j2++){
    long long l=(long long)(b[j]-b[i])*((long long)Q*(j2-i2)-2*P);
    long long r=(long long)(b[j2]-b[i2])*((long long)Q*(j-i)+2*P);
    if(STRICT? l>=r && !(i==i2&&j==j2) : l>r) return 0;
  }
  return 1;
}
// forb[d] : bitmask of forbidden positions at depth d (positions 1..N), 2x128 bits
typedef struct {u128 a[2];} mask;
static mask forb[400];
static inline int tst(const mask*M,int z){return (M->a[z>>7]>>(z&127))&1;}
static inline void setb(mask*M,int z){M->a[z>>7]|=((u128)1)<<(z&127);}
static int found;
static void dfs(int last){
  nodes++;
  if(found) return;
  if(m==target){found=1;memcpy(best,cur,sizeof(int)*m);return;}
  // need target-m more elements in (last, N], and N must be included
  int need=target-m;
  for(int y=last+1;y<=N;y++){
    // bound: elements in [y,N] at most f[N-y+1]
    if(f[N-y+1]<need) break;
    if(tst(&forb[m],y)) continue;
    if(need==1 && y!=N){ y=N-1; continue; }
    // add y
    forb[m+1]=forb[m];
    cur[m]=y;
    if(K==3){
      for(int a=0;a<m;a++){int x=cur[a];
        // z>y forbidden if Q|x-2y+z| <= 2P(z-x)
        for(int z=y+1;z<=N;z++){ long long w=x-2*y+z; if(w<0)w=-w; long long l=(long long)Q*w, r=2LL*P*(z-x);
          if(STRICT? l<r : l<=r) setb(&forb[m+1],z); else if(x-2*y+z>0) break; }
      }
    } else {
      int b[8];
      // tuples: choose K-2 from cur[0..m-1], then y, then z
      if(K==4){
        for(int a=0;a<m;a++)for(int c=a+1;c<m;c++){ b[0]=cur[a];b[1]=cur[c];b[2]=y;
          for(int z=y+1;z<=N;z++){ if(tst(&forb[m+1],z))continue; b[3]=z; if(hit(b)) setb(&forb[m+1],z);} }
      } else if(K==5){
        for(int a=0;a<m;a++)for(int c=a+1;c<m;c++)for(int d=c+1;d<m;d++){ b[0]=cur[a];b[1]=cur[c];b[2]=cur[d];b[3]=y;
          for(int z=y+1;z<=N;z++){ if(tst(&forb[m+1],z))continue; b[4]=z; if(hit(b)) setb(&forb[m+1],z);} }
      }
    }
    m++;
    dfs(y);
    m--;
    if(found) return;
  }
}
int main(int argc,char**argv){
  K=atoi(argv[1]);P=atoi(argv[2]);Q=atoi(argv[3]);NMAX=atoi(argv[4]);STRICT=argc>5?atoi(argv[5]):0;
  f[0]=0;f[1]=1;
  printf("# k=%d eps=%d/%d %s\n",K,P,Q,STRICT?"open":"closed");
  printf("1 1 : 1\n");
  for(N=2;N<=NMAX;N++){
    target=f[N-1]+1; found=0; m=1; cur[0]=1; memset(&forb[1],0,sizeof(mask)); nodes=0;
    dfs(1);
    f[N]=found?target:f[N-1];
    if(found){printf("%d %d :",N,f[N]);for(int i=0;i<target;i++)printf(" %d",best[i]);printf("   [%lld]\n",nodes);fflush(stdout);}
  }
  printf("# final:");for(int n=1;n<=NMAX;n++)printf(" %d",f[n]);printf("\n");
  return 0;
}
