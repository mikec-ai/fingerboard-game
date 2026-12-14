// Optimal "window" (look-ahead) policies for two strands, alphabet q, as an average-cost MDP.
// The controller sees the next w symbols of each strand (w = 1: no look-ahead; w = 2: the paper's
// one-symbol look-ahead class).  State = (window of x, window of y), all symbols taken relative to
// the last synthesised symbol.  Action X/Y appends the head of that strand at cost d = head (if
// head != 0) or q (if head == 0) slots, then a fresh uniform symbol enters that window.
//
// Output: relative value iteration, then an EXACT integer certificate: with H = round(S*h),
//   v(s) = min_a [ q*S*cost(s,a) + sum_c H(next(s,a,c)) ] - q*H(s)     (all int64, no rounding)
//   tau_hi = max_s v(s)/(q*S),  tau_lo = min_s v(s)/(q*S).
// tau_hi is achieved by the H-greedy policy up to an additive span(H)/S (supermartingale argument),
// tau_lo is a lower bound for EVERY non-anticipating w-window policy.
// usage: mdp q w [iters=2000] [tol=1e-12] [threads=8] [simL=0] [simN=0] [scale_bits=30] [alpha=0.5]
// Simulation (optional): the two-phase policy "greedy until L symbols in total are done, then the
// mirror image (roles of x and y swapped) of greedy", run to completion on finite strands.
#include "common.h"
#include <math.h>
#include <pthread.h>
static int q,w,NT; static uint64_t N; static uint32_t *shiftsub,*sub[16]; static int *headof;
static double *h,*Th; static int64_t *H;
typedef struct { uint64_t a,b; double lo,hi; int64_t ilo,ihi; int mode; } job_t;
static inline int cst(int a){ return a?a:q; }
static double g_alpha,g_base;
static void *work(void *arg){
  job_t *jb=arg; double lo=1e300,hi=-1e300; int64_t ilo=INT64_MAX,ihi=INT64_MIN;
  if(jb->mode==-1){ for(uint64_t s=jb->a*N;s<jb->b*N;s++) h[s]=(1-g_alpha)*h[s]+g_alpha*Th[s]-g_base; return 0; }
  if(jb->mode==-2){ double S=ldexp(1.0,(int)jb->lo); int64_t mn=INT64_MAX,mx=INT64_MIN;
    for(uint64_t s=jb->a*N;s<jb->b*N;s++){ int64_t v=(int64_t)llround(h[s]*S); H[s]=v; if(v<mn)mn=v; if(v>mx)mx=v; }
    jb->ilo=mn; jb->ihi=mx; return 0; }
  for(uint64_t Wx=jb->a;Wx<jb->b;Wx++){
    int a=headof[Wx]; uint64_t sx=(uint64_t)shiftsub[Wx]; const uint32_t *suba=sub[a];
    for(uint64_t Wy=0;Wy<N;Wy++){
      int b=headof[Wy]; uint64_t s=Wx*N+Wy;
      uint64_t bx=sx*N+suba[Wy];            // + c*N
      uint64_t by=(uint64_t)sub[b][Wx]*N+shiftsub[Wy]; // + c
      if(jb->mode==0){
        double ex=0,ey=0;
        for(int c=0;c<q;c++){ ex+=h[bx+(uint64_t)c*N]; ey+=h[by+c]; }
        double vx=cst(a)+ex/q, vy=cst(b)+ey/q; double v=vx<vy?vx:vy;
        Th[s]=v; double dlt=v-h[s]; if(dlt<lo)lo=dlt; if(dlt>hi)hi=dlt;
      } else {
        int64_t ex=0,ey=0;
        for(int c=0;c<q;c++){ ex+=H[bx+(uint64_t)c*N]; ey+=H[by+c]; }
        int64_t S=(int64_t)1<<jb->mode;
        int64_t vx=(int64_t)q*S*cst(a)+ex, vy=(int64_t)q*S*cst(b)+ey; int64_t v=(vx<vy?vx:vy)-(int64_t)q*H[s];
        if(v<ilo)ilo=v; if(v>ihi)ihi=v;
      }
    }
  }
  jb->lo=lo;jb->hi=hi;jb->ilo=ilo;jb->ihi=ihi; return 0;
}
static void sweep(int mode,double *lo,double *hi,int64_t *ilo,int64_t *ihi){
  pthread_t th[64]; job_t jb[64];
  for(int t=0;t<NT;t++){ jb[t].a=N*t/NT; jb[t].b=N*(t+1)/NT; jb[t].mode=mode; jb[t].lo=*lo; jb[t].hi=1e300; jb[t].ilo=INT64_MAX; jb[t].ihi=INT64_MIN; if(mode>=0){jb[t].lo=1e300;jb[t].hi=-1e300;} pthread_create(&th[t],0,work,&jb[t]); }
  *lo=1e300;*hi=-1e300;*ilo=INT64_MAX;*ihi=INT64_MIN;
  for(int t=0;t<NT;t++){ pthread_join(th[t],0); if(mode<0){ if(jb[t].ilo<*ilo)*ilo=jb[t].ilo; if(jb[t].ihi>*ihi)*ihi=jb[t].ihi; continue; } if(jb[t].lo<*lo)*lo=jb[t].lo; if(jb[t].hi>*hi)*hi=jb[t].hi; if(jb[t].ilo<*ilo)*ilo=jb[t].ilo; if(jb[t].ihi>*ihi)*ihi=jb[t].ihi; }
}
static uint64_t winidx(const uint8_t *z,int last){ uint64_t W=0; for(int k=0;k<w;k++) W=W*q+(uint64_t)(((z[k]-last)%q+q)%q); return W; }
int main(int argc,char**argv){
  if(argc<3){fprintf(stderr,"usage: mdp q w [iters] [tol] [threads] [simL] [simN] [scale_bits]\n");return 1;}
  q=atoi(argv[1]); w=atoi(argv[2]); int iters=argc>3?atoi(argv[3]):2000; double tol=argc>4?atof(argv[4]):1e-12;
  NT=argc>5?atoi(argv[5]):8; int simL=argc>6?atoi(argv[6]):0, simN=argc>7?atoi(argv[7]):0; int sb=argc>8?atoi(argv[8]):30; double alpha=argc>9?atof(argv[9]):0.5;
  N=1; for(int k=0;k<w;k++) N*=q; uint64_t top=N/q;
  shiftsub=malloc(4*N); headof=malloc(sizeof(int)*N); for(int a=0;a<q;a++) sub[a]=malloc(4*N);
  for(uint64_t W=0;W<N;W++){
    int dg[32]; uint64_t t=W; for(int k=w-1;k>=0;k--){dg[k]=t%q;t/=q;}
    headof[W]=dg[0];
    for(int a=0;a<q;a++){ uint64_t v=0; for(int k=0;k<w;k++) v=v*q+(uint64_t)((dg[k]-a+q)%q); sub[a][W]=(uint32_t)v; }
    uint64_t v=0; for(int k=1;k<w;k++) v=v*q+(uint64_t)((dg[k]-dg[0]+q)%q); shiftsub[W]=(uint32_t)(v*q);
  }
  (void)top;
  uint64_t NS=N*N; h=calloc(NS,8); Th=malloc(NS*8); if(!h||!Th){fprintf(stderr,"alloc failed\n");return 1;}
  double lo=0,hi=0; int64_t ilo,ihi; int it;
  for(it=1;it<=iters;it++){
    sweep(0,&lo,&hi,&ilo,&ihi);
    // damped update (aperiodicity): h <- (h + Th)/2 - const
    g_alpha=alpha; g_base=(1-alpha)*h[0]+alpha*Th[0];
    { double l2=0,h2=0; int64_t a2,b2; sweep(-1,&l2,&h2,&a2,&b2); }
    if(hi-lo<tol) break;
    if(it%100==0) fprintf(stderr,"it %d: tau in [%.12f, %.12f]\n",it,lo,hi);
  }
  printf("q=%d w=%d states=%llu iters=%d float bracket for optimal cost/symbol: [%.13f, %.13f]\n",q,w,(unsigned long long)NS,it,lo,hi);
  // simulation of the greedy policy on finite strands (uses float h), laggard tie-break
  if(simL>0&&simN>0){
    rng_t r={12345+q*7+w}; uint8_t *x=malloc(simL+w+1),*y=malloc(simL+w+1); double sT=0,sT2=0,sI=0,sP=0,sP2=0;
    for(int n=0;n<simN;n++){
      for(int i=0;i<simL+w;i++){x[i]=rng_sym(&r,q);y[i]=rng_sym(&r,q);}
      int i=0,j=0,last=q-1; long T=0,T1=0; int i1=-1;
      while(i<simL||j<simL){
        if(i+j==simL&&i1<0){ i1=i; T1=T; }
        int ax=((x[i]-last)%q+q)%q, ay=((y[j]-last)%q+q)%q; int act;
        if(i>=simL) act=1; else if(j>=simL) act=0; else {
          int ph2=(i+j>=simL);                       // phase 2: mirrored policy
          uint64_t Wx=winidx(x+i,last),Wy=winidx(y+j,last);
          if(ph2){uint64_t t=Wx;Wx=Wy;Wy=t;}
          int a=ph2?ay:ax, b=ph2?ax:ay;
          uint64_t bx=(uint64_t)shiftsub[Wx]*N+sub[a][Wy], by=(uint64_t)sub[b][Wx]*N+shiftsub[Wy];
          double ex=0,ey=0; for(int c=0;c<q;c++){ex+=h[bx+(uint64_t)c*N];ey+=h[by+c];}
          double vx=cst(a)+ex/q, vy=cst(b)+ey/q;
          act=(vx<=vy)?0:1; if(ph2) act=1-act;
        }
        if(act==0){T+=cst(ax);last=x[i];i++;} else {T+=cst(ay);last=y[j];j++;}
      }
      sT+=T; sT2+=(double)T*T; sI+=(double)i1/simL; sP+=(double)T1/simL; sP2+=((double)T1/simL)*((double)T1/simL);
    }
    double m=sT/simN, sd=sqrt(fmax(0,sT2/simN-m*m)), mp=sP/simN, sdp=sqrt(fmax(0,sP2/simN-mp*mp));
    printf("  SIM two-phase greedy/mirror policy: L=%d n=%d  E[T]/L = %.5f +- %.5f ; phase-1 slots per symbol = %.5f +- %.5f (tau = %.5f); fraction of x-advances in phase 1 = %.4f\n",simL,simN,m/simL,sd/sqrt(simN)/simL,mp,sdp/sqrt(simN),(lo+hi)/2,sI/simN);
  }
  // exact integer certificate
  H=(int64_t*)Th; double S=ldexp(1.0,sb); int64_t hmin,hmax;
  { double l2=sb,h2=0; sweep(-2,&l2,&h2,&hmin,&hmax); }
  sweep(sb,&lo,&hi,&ilo,&ihi);
  long double den=(long double)q*S;
  printf("  CERT q=%d w=%d: tau_lo = %lld/(%d*2^%d) = %.12Lf ; tau_hi = %lld/(%d*2^%d) = %.12Lf ; span(H)/S = %.6f\n",q,w,(long long)ilo,q,sb,(long double)ilo/den,(long long)ihi,q,sb,(long double)ihi/den,(double)(hmax-hmin)/S);
  printf("  => every %d-window policy needs >= %.10Lf*L slots asymptotically; lim E[T*]/L <= %.10Lf\n",w,2*(long double)ilo/den,2*(long double)ihi/den);
  return 0;
}
