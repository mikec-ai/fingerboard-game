// canon3: canon2 + restriction to TYPICAL pairs.  Let rep(W) = number of repeats x_i = x_{i+1} in the
// red subsequence plus the same for the blue subsequence.  For uniform (x,y), rep ~ Bin(2L-2, 1/q),
// so P(|rep - 2L/q| > eta*L) -> 0.  Hence, for any u in (0,1) and v > 0,
//   P(T* <= tau L) <= o(1) + q^(-2L) u^(-tau L) v^(-(2/q -+ eta)L) * sum_W u^cost(W) v^rep(W)
// over locally canonical W, and therefore
//   lim E[T*]/L >= [ 2 ln(q/Lambda_n(u,v)) + (2/q) ln v ] / ln(1/u).        (v = 1: canon2)
// General form used here: a weight v_delta for every within-strand difference
// delta = x_{i+1} - x_i mod q (each value has frequency 1/q in a typical strand), giving
//   lim E[T*]/L >= [ 2 ln(q/Lambda_n(u,v)) + (2/q) sum_delta ln v_delta ] / ln(1/u),  v_{q-1} := 1.
// Any u in (0,1) and any positive v give a valid bound; the search below only tries to find good ones.
// The transfer-matrix state is (last n-1 letters, e) where e = last symbol of the colour that is
// absent from the window (only needed for monochromatic windows).
// Sparse version of canon.c (same definition of forbidden windows; see canon.c header).
// Allowed words are enumerated level by level (a word of length m is allowed iff its prefix and
// suffix of length m-1 are allowed and it is not forbidden as a whole), so only ~2.3^n words are
// touched instead of (2q)^n.   usage: canon3 q n [threads=8] [iters=600] [rounds=3] [u v_0 .. v_{q-2}] [width=0.6]   (rounds=0: evaluate the given point only)
#include "common.h"
#include <math.h>
#include <pthread.h>
#include <fenv.h>
static int q,n,A,NT; static int D[16][16];
static int forbidden(const int *W,int m){
  int r[48],b[48],a=0,c=0; for(int k=0;k<m;k++){ if(W[k]>=q) r[a++]=W[k]-q; else b[c++]=W[k]; }
  int f=W[0]%q,e=W[m-1]%q; static __thread int g[2][42][42];
  for(int i=a;i>=0;i--)for(int j=c;j>=0;j--)for(int t=0;t<2;t++){
    if((i==0&&j==0)||(t==1&&i==0)||(t==0&&j==0)){g[t][i][j]=INF32;continue;}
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
    if(W[k]>=q){ if(j<c && (k>0 || b[j]==f)){ int v=pre+(k?D[last][b[j]]:0)+g[0][i][j+1]; if(v<=mc) return 1; } i++; } else j++;
    if(k) pre+=D[last][s];
    last=s;
  }
  return 0;
}
static uint64_t *S,*S2; static uint64_t nS; static int curm; static uint64_t Apow; // Apow=A^curm
static int64_t find(uint64_t code){ int64_t lo=0,hi=(int64_t)nS-1; while(lo<=hi){int64_t mid=(lo+hi)>>1; if(S[mid]==code)return mid; if(S[mid]<code)lo=mid+1; else hi=mid-1;} return -1; }
typedef struct { uint64_t a,b; uint8_t *flag; int32_t *pred; const double *v; double *nv; double rmax,rmin,sum; int bad; } job_t;
// flag[p*A+c]=1 if S[p].c allowed ; if pred!=NULL also record pred[suffixidx*A+firstletter]=p
static void *wext(void *arg){ job_t *jb=arg; int W[48];
  for(uint64_t p=jb->a;p<jb->b;p++){
    uint64_t code=S[p]; uint64_t t=code; for(int k=curm-1;k>=0;k--){W[k]=t%A;t/=A;}
    uint64_t sufbase=(code%(Apow/A))*A;
    for(int c=0;c<A;c++){
      int64_t si=find(sufbase+c); if(si<0) continue;
      W[curm]=c; if(forbidden(W,curm+1)) continue;
      if(jb->flag) jb->flag[p*A+c]=1;
      if(jb->pred) jb->pred[(uint64_t)si*A+W[0]]=(int32_t)p;
    }
  }
  return 0; }
static int CERT=0; // 1: all floating-point operations of the sweep round UPWARD (rigorous upper bound on Lambda)
static int32_t *pred; static double UP[16][16]; static uint8_t *mono; static int8_t *lastsame; static double VD[16]; static double VSUM;
// mono[s]: 0 not monochromatic, 1 all blue, 2 all red.  lastsame[s]: symbol of the last letter, among
// all but the final letter of word s, having the colour of the final letter (-1 if none).
static void *wstep(void *arg){ job_t *jb=arg; double rmax=0,rmin=1e300,sum=0; int bad=0;
  if(CERT) fesetround(FE_UPWARD);
  for(uint64_t s=jb->a;s<jb->b;s++){
    uint64_t code=S[s]; int c=code%A, pl=(code/A)%A; int col=c>=q, sy=c%q; int ls=lastsame[s]; int tm=mono[s];
    double acc[16]; for(int e=0;e<q;e++)acc[e]=0;
    for(int l=0;l<A;l++){ int32_t p=pred[s*A+l]; if(p<0) continue; int pm=mono[p]; int lcol=l>=q, lsy=l%q;
      const double *vp=jb->v+(uint64_t)p*q;
      if(tm){ // target monochromatic (colour col); ls>=0
        double w=VD[(sy-ls+q)%q];
        if(lcol==col){ for(int e=0;e<q;e++) acc[e]+=w*vp[e]; }      // P monochromatic too: e carried
        else acc[lsy]+=w*vp[0];                                       // dropped letter becomes the remembered one
      } else {
        if(ls>=0){ double w=VD[(sy-ls+q)%q]; if(pm){ for(int e=0;e<q;e++) acc[0]+=w*vp[e]; } else acc[0]+=w*vp[0]; }
        else if(lcol==col){ double w=VD[(sy-lsy+q)%q]; acc[0]+=w*vp[0]; }
        else { for(int e=0;e<q;e++) acc[0]+=VD[(sy-e+q)%q]*vp[e]; } // P monochromatic of the other colour
      }
    }
    for(int e=0;e<q;e++){ double x=acc[e]*UP[pl][c]; uint64_t id=s*q+e; jb->nv[id]=x; sum+=x;
      if(jb->v[id]>0){ double r=x/jb->v[id]; if(r>rmax)rmax=r; if(r<rmin)rmin=r; } else if(x>0) bad=1; }
  }
  jb->rmax=rmax;jb->rmin=rmin;jb->sum=sum;jb->bad=bad; return 0; }
static double *v,*nv; static int ITERS; static int used_iters;
static double lambda(double u,double *rlo){ uint64_t nV=nS*q;
  if(CERT) fesetround(FE_UPWARD);
  for(int a=0;a<A;a++)for(int b=0;b<A;b++){ volatile double w=1.0; for(int k=0;k<D[a%q][b%q];k++) w=w*u; UP[a][b]=w; } // u^d, rounded up if CERT
  if(CERT) fesetround(FE_TONEAREST);
  pthread_t thd[64]; job_t jb[64]; double rmax=0,rmin=0; int it;
  for(it=0;it<ITERS;it++){
    for(int t=0;t<NT;t++){ jb[t].a=nS*t/NT; jb[t].b=nS*(t+1)/NT; jb[t].v=v; jb[t].nv=nv; pthread_create(&thd[t],0,wstep,&jb[t]); }
    rmax=0;rmin=1e300; double sum=0; int bad=0;
    for(int t=0;t<NT;t++){ pthread_join(thd[t],0); if(jb[t].rmax>rmax)rmax=jb[t].rmax; if(jb[t].rmin<rmin)rmin=jb[t].rmin; sum+=jb[t].sum; bad|=jb[t].bad; }
    if(bad){fprintf(stderr,"support violation (underflow?)\n");exit(2);}
    double sc=(double)nV/sum; double mn=1e300;
    for(uint64_t s=0;s<nV;s++){ nv[s]*=sc; if(nv[s]>0&&nv[s]<mn)mn=nv[s]; }
    if(mn<1e-250){fprintf(stderr,"underflow risk\n");exit(2);}
    double *t=v;v=nv;nv=t;
    if(it>10 && rmax-rmin<1e-11*rmax) break;
  }
  used_iters=it; *rlo=rmin; return rmax*(1+1e-12);
}
static double taub(double u,double *lam,double *tlo){ double lo; double L=lambda(u,&lo); *lam=L; *tlo=(2*log(q/lo)+VSUM)/log(1/u); return (2*log(q/L)+VSUM)/log(1/u); }
int main(int argc,char**argv){
  if(argc<3){fprintf(stderr,"usage: canon3 q n [threads] [iters] [rounds] [u v_0..v_{q-2}] [width]\n");return 1;}
  q=atoi(argv[1]); n=atoi(argv[2]); NT=argc>3?atoi(argv[3]):8; ITERS=argc>4?atoi(argv[4]):600;
  A=2*q; for(int a=0;a<q;a++)for(int b=0;b<q;b++)D[a][b]=dcost(a,b,q);
  // level 1: all letters
  nS=A; S=malloc(8*nS); for(int c=0;c<A;c++)S[c]=c; curm=1; Apow=A;
  pthread_t thd[64]; job_t jb[64];
  while(curm<n-1){
    uint8_t *flag=calloc(nS*A,1);
    for(int t=0;t<NT;t++){jb[t].a=nS*t/NT;jb[t].b=nS*(t+1)/NT;jb[t].flag=flag;jb[t].pred=0;pthread_create(&thd[t],0,wext,&jb[t]);}
    for(int t=0;t<NT;t++)pthread_join(thd[t],0);
    uint64_t cnt=0; for(uint64_t i=0;i<nS*A;i++)cnt+=flag[i];
    S2=malloc(8*cnt); uint64_t k=0; for(uint64_t p=0;p<nS;p++)for(int c=0;c<A;c++) if(flag[p*A+c]) S2[k++]=S[p]*A+c;
    free(flag); free(S); S=S2; nS=cnt; curm++; Apow*=A;
    fprintf(stderr,"level %d: %llu allowed words\n",curm,(unsigned long long)nS);
  }
  // final level: edges only
  pred=malloc(4*nS*A); for(uint64_t i=0;i<nS*A;i++)pred[i]=-1;
  if(n>=2){ for(int t=0;t<NT;t++){jb[t].a=nS*t/NT;jb[t].b=nS*(t+1)/NT;jb[t].flag=0;jb[t].pred=pred;pthread_create(&thd[t],0,wext,&jb[t]);}
    for(int t=0;t<NT;t++)pthread_join(thd[t],0); }
  uint64_t ne=0; for(uint64_t i=0;i<nS*A;i++) ne+=pred[i]>=0;
  printf("q=%d n=%d: %llu allowed words of length n-1 (states), %llu of length n (edges)\n",q,n,(unsigned long long)nS,(unsigned long long)ne);
  // per-state flags
  mono=malloc(nS); lastsame=malloc(nS);
  for(uint64_t i=0;i<nS;i++){ uint64_t t=S[i]; int c=t%A; int col=c>=q; int nb=0,nr=0; if(col)nr++; else nb++; int ls=-1; t/=A;
    for(int k=1;k<n-1;k++){ int l=t%A; t/=A; if(l>=q)nr++; else nb++; if(ls<0&&(l>=q)==col) ls=l%q; }
    mono[i]=(nr==0)?1:(nb==0)?2:0; lastsame[i]=(int8_t)ls; }
  uint64_t nV=nS*q; v=malloc(8*nV); nv=malloc(8*nV);
  for(uint64_t i=0;i<nS;i++)for(int e=0;e<q;e++) v[i*q+e]=(mono[i]||e==0)?1.0:0.0;
  // parameters: par[0]=u, par[1..q-1]=v_0..v_{q-2}; v_{q-1}=1
  int rounds=argc>5?atoi(argv[5]):3; double par[16]; par[0]=argc>6?atof(argv[6]):0.3; for(int k=1;k<q;k++) par[k]=argc>6+k?atof(argv[6+k]):1.0;
  double wid=argc>6+q?atof(argv[6+q]):0.6; double gr=0.6180339887498949; double lam,tl,best;
  #define EVAL(res) { for(int k_=0;k_<q-1;k_++)VD[k_]=par[k_+1]; VD[q-1]=1.0; VSUM=0; for(int k_=0;k_<q;k_++)VSUM+=2.0/q*log(VD[k_]); res=taub(par[0],&lam,&tl); }
  EVAL(best);
  for(int r=0;r<rounds;r++){
    for(int k=0;k<q;k++){
      double x0=par[k], a=x0/(1+wid), b=x0*(1+wid); if(k==0&&b>0.98)b=0.98;
      double c1=b-gr*(b-a),c2=a+gr*(b-a),f1,f2; par[k]=c1; EVAL(f1); par[k]=c2; EVAL(f2);
      for(int it=0;it<7;it++){
        if(f1>f2){ b=c2;c2=c1;f2=f1;c1=b-gr*(b-a);par[k]=c1;EVAL(f1);} else { a=c1;c1=c2;f1=f2;c2=a+gr*(b-a);par[k]=c2;EVAL(f2);}
      }
      double fb=f1>f2?f1:f2, xb=f1>f2?c1:c2;
      if(fb>best){best=fb;par[k]=xb;} else par[k]=x0;
      fprintf(stderr,"round %d coord %d: par=",r,k); for(int z=0;z<q;z++)fprintf(stderr,"%.5f ",par[z]); fprintf(stderr," tau>=%.7f\n",best);
    }
    wid*=0.4;
  }
  ITERS*=5; double fb; EVAL(fb); CERT=1; EVAL(fb); fb-=1e-9; // certified pass: directed rounding; 1e-9 absorbs the three log() evaluations
  printf("  BOUND3 q=%d n=%d: u=%.6f v=(",q,n,par[0]); for(int k=1;k<q;k++)printf("%.6f,",par[k]); printf("1)  Lambda<=%.12f (iters %d, upward rounding) =>  lim E[T*]/L >= %.8f   [best possible for this window at these parameters: %.8f]\n",lam,used_iters,fb,tl);
  return 0;
}
