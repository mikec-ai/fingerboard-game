// First-moment LOWER bound on lim E[T*]/L via locally canonical interleavings (transfer matrix).
//
// A coloured word is a sequence of letters (colour in {B,R}, symbol in [q]); reds spell x, blues
// spell y.  cost = sum of d(z_i,z_{i+1}).  For every pair (x,y) take G(x,y) := among minimum-cost
// interleavings, the one whose colour string is lexicographically least (B < R).  G contains no
// "forbidden" window: a factor W for which some rearrangement W' with the same red subsequence, the
// same blue subsequence, the same first symbol and the same last symbol has smaller cost, or equal
// cost and a lexicographically smaller colour string.  (Replacing W by W' inside G would give an
// interleaving of the same pair that is cheaper, or equally cheap and lex-smaller.)
// Hence  #{(x,y): T* <= tau*L} <= u^(-tau*L) * sum over words of length 2L without forbidden
// windows of length n of u^cost  <= C * u^(-tau L) * Lambda_n(u)^(2L),  for every 0<u<1, so
//      lim E[T*]/L >= 2*ln(q/Lambda_n(u)) / ln(1/u).
// Lambda_n(u) is bounded above by the Collatz-Wielandt ratio max_s (Mv)_s/v_s on v = M^k 1.
// usage: canon q n [threads=8] [iters=400] [u_lo u_hi]      (golden-section search over u)
#include "common.h"
#include <math.h>
#include <pthread.h>
static int q,n,A,NT; static uint64_t NW,NSt; static uint8_t *allowed; // bitmap over windows
static int D[16][16];
static int forbidden(const int *W,int m){
  int r[40],b[40],a=0,c=0; for(int k=0;k<m;k++){ if(W[k]>=q) r[a++]=W[k]-q; else b[c++]=W[k]; }
  int f=W[0]%q,e=W[m-1]%q; int g[2][34][34];
  for(int i=a;i>=0;i--)for(int j=c;j>=0;j--)for(int t=0;t<2;t++){
    if(i==0&&j==0){g[t][i][j]=INF32;continue;}
    if((t==1&&i==0)||(t==0&&j==0)){g[t][i][j]=INF32;continue;}
    int last=t?r[i-1]:b[j-1];
    if(i==a&&j==c){g[t][i][j]=(last==e)?0:INF32;continue;}
    int best=INF32;
    if(i<a){int v=D[last][r[i]]+g[1][i+1][j]; if(v<best)best=v;}
    if(j<c){int v=D[last][b[j]]+g[0][i][j+1]; if(v<best)best=v;}
    g[t][i][j]=best;
  }
  int cost=0; for(int k=0;k+1<m;k++) cost+=D[W[k]%q][W[k+1]%q];
  int mc=INF32;
  if(a>=1&&r[0]==f&&g[1][1][0]<mc) mc=g[1][1][0];
  if(c>=1&&b[0]==f&&g[0][0][1]<mc) mc=g[0][0][1];
  if(cost>mc) return 1;
  int i=0,j=0,pre=0,last=-1;
  for(int k=0;k<m;k++){
    int s=W[k]%q;
    if(W[k]>=q){ // red here: would blue also reach the minimum?
      if(j<c && (k>0 || b[j]==f)){
        int v=pre+(k?D[last][b[j]]:0)+g[0][i][j+1];
        if(v<=mc) return 1;
      }
      i++;
    } else j++;
    if(k) pre+=D[last][s];
    last=s;
  }
  return 0;
}
typedef struct { uint64_t a,b; double u,th; double *v,*nv; double rmax,rmin,sum; int bad; } job_t;
static void *wallowed(void *arg){ job_t *jb=arg; int W[40];
  for(uint64_t w=jb->a;w<jb->b;w++){ uint64_t t=w; for(int k=n-1;k>=0;k--){W[k]=t%A;t/=A;}
    if(!forbidden(W,n)) __sync_fetch_and_or(&allowed[w>>3],(uint8_t)(1u<<(w&7))); }
  return 0; }
static double UP[16][16];
static void *wstep(void *arg){ job_t *jb=arg; double rmax=0,rmin=1e300,sum=0; int bad=0; uint64_t top=NSt/A;
  for(uint64_t s=jb->a;s<jb->b;s++){
    int c=s%A, p=(n>=3)?(int)((s/A)%A):-1; double acc=0; uint64_t pre=s/A;
    for(int l=0;l<A;l++){
      if(!(allowed[((uint64_t)l*NSt+s)>>3]>>(((uint64_t)l*NSt+s)&7)&1)) continue;
      uint64_t ps=(uint64_t)l*top+pre; int pl=(n>=3)?p:l; // letter preceding c
      acc+=UP[pl][c]*jb->v[ps];
    }
    jb->nv[s]=acc; sum+=acc;
    if(jb->v[s]>0){ double r=acc/jb->v[s]; if(r>rmax)rmax=r; if(r<rmin)rmin=r; } else if(acc>0) bad=1;
  }
  jb->rmax=rmax;jb->rmin=rmin;jb->sum=sum;jb->bad=bad; return 0; }
static double *v,*nv; static int ITERS;
// returns rigorous-in-exact-arithmetic upper bound on Lambda(u) (Collatz-Wielandt), also lower estimate
static double lambda(double u,double th,double *rlo){
  for(int a=0;a<A;a++)for(int b=0;b<A;b++) UP[a][b]=pow(u,D[a%q][b%q])*(b>=q?th:1.0/th);
  pthread_t thd[64]; job_t jb[64]; double rmax=0,rmin=0;
  for(uint64_t s=0;s<NSt;s++) v[s]=1.0;
  for(int it=0;it<ITERS;it++){
    for(int t=0;t<NT;t++){ jb[t].a=NSt*t/NT; jb[t].b=NSt*(t+1)/NT; jb[t].v=v; jb[t].nv=nv; pthread_create(&thd[t],0,wstep,&jb[t]); }
    rmax=0;rmin=1e300; double sum=0; int bad=0;
    for(int t=0;t<NT;t++){ pthread_join(thd[t],0); if(jb[t].rmax>rmax)rmax=jb[t].rmax; if(jb[t].rmin<rmin)rmin=jb[t].rmin; sum+=jb[t].sum; bad|=jb[t].bad; }
    if(bad){fprintf(stderr,"support violation (underflow?)\n");exit(2);}
    double sc=(double)NSt/sum; double mn=1e300;
    for(uint64_t s=0;s<NSt;s++){ nv[s]*=sc; if(nv[s]>0&&nv[s]<mn)mn=nv[s]; }
    if(mn<1e-250){fprintf(stderr,"underflow risk\n");exit(2);}
    double *t=v;v=nv;nv=t;
    if(it>20 && rmax-rmin<1e-12*rmax) break;
  }
  *rlo=rmin; return rmax*(1+1e-12);
}
static double TH=1.0;
static double taub(double u,double *lam){ double lo; double L=lambda(u,TH,&lo); *lam=L; return 2*log(q/L)/log(1/u); }
int main(int argc,char**argv){
  if(argc<3){fprintf(stderr,"usage: canon q n [threads] [iters] [u_lo u_hi] [theta]\n");return 1;}
  q=atoi(argv[1]); n=atoi(argv[2]); NT=argc>3?atoi(argv[3]):8; ITERS=argc>4?atoi(argv[4]):400;
  double ulo=argc>6?atof(argv[5]):0.02, uhi=argc>6?atof(argv[6]):0.6; if(argc>7) TH=atof(argv[7]);
  A=2*q; NW=1; for(int k=0;k<n;k++) NW*=A; NSt=NW/A;
  for(int a=0;a<q;a++)for(int b=0;b<q;b++)D[a][b]=dcost(a,b,q);
  allowed=calloc((NW>>3)+1,1);
  { pthread_t thd[64]; job_t jb[64]; for(int t=0;t<NT;t++){jb[t].a=NW*t/NT;jb[t].b=NW*(t+1)/NT;pthread_create(&thd[t],0,wallowed,&jb[t]);} for(int t=0;t<NT;t++)pthread_join(thd[t],0); }
  uint64_t na=0; for(uint64_t w=0;w<NW;w++) na+=allowed[w>>3]>>(w&7)&1;
  printf("q=%d n=%d: %llu of %llu windows allowed\n",q,n,(unsigned long long)na,(unsigned long long)NW);
  v=malloc(8*NSt); nv=malloc(8*NSt);
  // golden-section search for u maximising tau(u)
  double gr=0.6180339887498949, a=ulo,b=uhi, c1=b-gr*(b-a), c2=a+gr*(b-a), l1,l2; double f1=taub(c1,&l1), f2=taub(c2,&l2);
  for(int k=0;k<18;k++){
    if(f1>f2){ b=c2;c2=c1;f2=f1;l2=l1;c1=b-gr*(b-a);f1=taub(c1,&l1);} else { a=c1;c1=c2;f1=f2;l1=l2;c2=a+gr*(b-a);f2=taub(c2,&l2);}
  }
  double ub=f1>f2?c1:c2, fb=f1>f2?f1:f2, lb=f1>f2?l1:l2;
  printf("  BOUND q=%d n=%d theta=%.4f: u=%.6f  Lambda<=%.12f  =>  lim E[T*]/L >= %.8f\n",q,n,TH,ub,lb,fb);
  return 0;
}
