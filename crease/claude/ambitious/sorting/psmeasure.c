// The Plaxton-Suel quantity for shuffle-based comparator networks on n = 2^m wires (m = 2, 3).
//   A_t(N) = max over all n! inputs of the largest set of CONSECUTIVE values no two of which
//            have been compared in the first t levels of N   (a "special set").
// Fact (proved in the report): N is a sorting network  <=>  A = 1 at the end.
// Modes:
//   psmeasure profile m OPS...      print A_t for t = 1..depth (OPS like  ++++ 0000 -++- ...),
//                                   and check sorting independently on all n! inputs
//   psmeasure block m               min over ALL one-block designs (m levels; WLOG level 1 = all
//                                   comparators, signs free) of A_m  -- tests the "halving law"
//                                   A >= n/2 after one shuffle block
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int m,n,P; static int NP; static unsigned char *perms;
static int sh(int j){return ((j<<1)|(j>>(m-1)))&(n-1);}
static void gen(void){int f=1;for(int i=2;i<=n;i++)f*=i;NP=f;perms=malloc((size_t)NP*n);
  int a[8];for(int i=0;i<n;i++)a[i]=i;int idx=0;
  for(;;){memcpy(perms+(size_t)idx*n,(unsigned char[]){a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]},n);idx++;
    int i=n-2;while(i>=0&&a[i]>a[i+1])i--;if(i<0)break;int j=n-1;while(a[j]<a[i])j--;int t=a[i];a[i]=a[j];a[j]=t;
    for(int l=i+1,r=n-1;l<r;l++,r--){t=a[l];a[l]=a[r];a[r]=t;}}
  unsigned long long s=88172645463325252ULL; // fixed-seed shuffle so early exits are quick
  for(int i=NP-1;i>0;i--){s^=s<<13;s^=s>>7;s^=s<<17;int j=s%(i+1);unsigned char t[8];memcpy(t,perms+(size_t)i*n,n);memcpy(perms+(size_t)i*n,perms+(size_t)j*n,n);memcpy(perms+(size_t)j*n,t,n);}}
static inline void level(unsigned char*r,int op,unsigned char*cmp){unsigned char s[8];for(int j=0;j<n;j++)s[sh(j)]=r[j];
  for(int k=0;k<P;k++){int c=(op>>(2*k))&3;unsigned char a=s[2*k],b=s[2*k+1];
    if(c>=2){cmp[a]|=1<<b;cmp[b]|=1<<a;unsigned char lo=a<b?a:b,hi=a<b?b:a;if(c==2){a=lo;b=hi;}else{a=hi;b=lo;}}
    else if(c==1){unsigned char t=a;a=b;b=t;}
    s[2*k]=a;s[2*k+1]=b;}
  memcpy(r,s,n);}
static inline int special(const unsigned char*cmp){int best=1;for(int a=0;a<n;a++){int mask=1<<a,len=1;for(int b=a+1;b<n;b++){if(cmp[b]&mask)break;mask|=1<<b;len++;}if(len>best)best=len;}return best;}
static int parse(const char*s){int op=0;for(int k=0;k<P;k++){int c=s[k]=='0'?0:s[k]=='1'?1:s[k]=='+'?2:3;op|=c<<(2*k);}return op;}
int main(int argc,char**argv){
  m=atoi(argv[2]);n=1<<m;P=n/2;gen();
  if(!strcmp(argv[1],"profile")){int d=argc-3,ops[64],A[64];for(int t=0;t<d;t++){ops[t]=parse(argv[3+t]);A[t]=0;}
    unsigned char out0[8];int sorts=1;
    for(int i=0;i<NP;i++){unsigned char r[8],cmp[8]={0};memcpy(r,perms+(size_t)i*n,n);
      for(int t=0;t<d;t++){level(r,ops[t],cmp);int s=special(cmp);if(s>A[t])A[t]=s;}
      if(i==0)memcpy(out0,r,n);else if(memcmp(out0,r,n))sorts=0;}
    printf("n=%d depth=%d  A_t:",n,d);for(int t=0;t<d;t++)printf(" %d",A[t]);
    printf("   same output arrangement on all %d inputs: %s\n",NP,sorts?"YES (sorting network)":"NO");
    return 0;}
  if(!strcmp(argv[1],"block")){ // exhaustive over one-block designs
    int NO=1<<(2*P);long designs=0;int minA=n;long hist[9]={0};int arg[8];
    int tot=1;for(int t=1;t<m;t++)tot*=NO;
    for(int l1=0;l1<(1<<P);l1++){int op1=0;for(int k=0;k<P;k++)op1|=(2|((l1>>k)&1))<<(2*k);
      for(int rest=0;rest<tot;rest++){int ops[8];ops[0]=op1;int x=rest;for(int t=1;t<m;t++){ops[t]=x%NO;x/=NO;}
        int A=0;for(int i=0;i<NP&&A<n/2;i++){unsigned char r[8],cmp[8]={0};memcpy(r,perms+(size_t)i*n,n);
          for(int t=0;t<m;t++)level(r,ops[t],cmp);int s=special(cmp);if(s>A)A=s;}
        // A is exact if < n/2, otherwise only known to be >= n/2 (early exit)
        designs++;hist[A]++;if(A<minA){minA=A;memcpy(arg,ops,sizeof arg);}}}
    printf("n=%d one shuffle block (%d levels): %ld designs; min over designs of A_%d = %s%d\n",n,m,designs,m,minA>=n/2?">= ":"",minA);
    printf("  histogram (entry n/2=%d means 'at least n/2'):",n/2);for(int a=1;a<=n/2;a++)printf(" A=%d:%ld",a,hist[a]);printf("\n");
    if(minA<n/2){printf("  minimiser:");for(int t=0;t<m;t++){putchar(' ');for(int k=0;k<P;k++)putchar("01+-"[(arg[t]>>(2*k))&3]);}printf("\n");}
    return 0;}
  return 1;}
