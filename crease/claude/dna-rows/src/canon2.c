// Sparse version of canon.c (same bound, same definition of forbidden windows; see canon.c header).
// Allowed words are enumerated level by level (a word of length m is allowed iff its prefix and
// suffix of length m-1 are allowed and it is not forbidden as a whole), so only ~2.3^n words are
// touched instead of (2q)^n.   usage: canon2 q n [threads=8] [iters=600] [u_lo u_hi]
#include "common.h"
#include <math.h>
#include <pthread.h>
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
static int32_t *pred; static double UP[16][16];
static void *wstep(void *arg){ job_t *jb=arg; double rmax=0,rmin=1e300,sum=0; int bad=0;
  for(uint64_t s=jb->a;s<jb->b;s++){
    uint64_t code=S[s]; int c=code%A, pl=(code/A)%A; double acc=0;
    for(int l=0;l<A;l++){ int32_t p=pred[s*A+l]; if(p>=0) acc+=jb->v[p]; }
    acc*=UP[pl][c];
    jb->nv[s]=acc; sum+=acc;
    if(jb->v[s]>0){ double r=acc/jb->v[s]; if(r>rmax)rmax=r; if(r<rmin)rmin=r; } else if(acc>0) bad=1;
  }
  jb->rmax=rmax;jb->rmin=rmin;jb->sum=sum;jb->bad=bad; return 0; }
static double *v,*nv; static int ITERS; static int used_iters;
static double lambda(double u,double *rlo){
  for(int a=0;a<A;a++)for(int b=0;b<A;b++) UP[a][b]=pow(u,D[a%q][b%q]);
  pthread_t thd[64]; job_t jb[64]; double rmax=0,rmin=0; int it;
  for(it=0;it<ITERS;it++){
    for(int t=0;t<NT;t++){ jb[t].a=nS*t/NT; jb[t].b=nS*(t+1)/NT; jb[t].v=v; jb[t].nv=nv; pthread_create(&thd[t],0,wstep,&jb[t]); }
    rmax=0;rmin=1e300; double sum=0; int bad=0;
    for(int t=0;t<NT;t++){ pthread_join(thd[t],0); if(jb[t].rmax>rmax)rmax=jb[t].rmax; if(jb[t].rmin<rmin)rmin=jb[t].rmin; sum+=jb[t].sum; bad|=jb[t].bad; }
    if(bad){fprintf(stderr,"support violation (underflow?)\n");exit(2);}
    double sc=(double)nS/sum; double mn=1e300;
    for(uint64_t s=0;s<nS;s++){ nv[s]*=sc; if(nv[s]>0&&nv[s]<mn)mn=nv[s]; }
    if(mn<1e-250){fprintf(stderr,"underflow risk\n");exit(2);}
    double *t=v;v=nv;nv=t;
    if(it>10 && rmax-rmin<1e-11*rmax) break;
  }
  used_iters=it; *rlo=rmin; return rmax*(1+1e-12);
}
static double taub(double u,double *lam,double *tlo){ double lo; double L=lambda(u,&lo); *lam=L; *tlo=2*log(q/lo)/log(1/u); return 2*log(q/L)/log(1/u); }
int main(int argc,char**argv){
  if(argc<3){fprintf(stderr,"usage: canon2 q n [threads] [iters] [u_lo u_hi]\n");return 1;}
  q=atoi(argv[1]); n=atoi(argv[2]); NT=argc>3?atoi(argv[3]):8; ITERS=argc>4?atoi(argv[4]):600;
  double ulo=argc>6?atof(argv[5]):0.02, uhi=argc>6?atof(argv[6]):0.6;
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
  v=malloc(8*nS); nv=malloc(8*nS); for(uint64_t s=0;s<nS;s++)v[s]=1.0;
  double gr=0.6180339887498949, a=ulo,b=uhi, c1=b-gr*(b-a), c2=a+gr*(b-a), l1,l2,t1,t2; double f1=taub(c1,&l1,&t1), f2=taub(c2,&l2,&t2);
  for(int k=0;k<14;k++){
    if(f1>f2){ b=c2;c2=c1;f2=f1;l2=l1;t2=t1;c1=b-gr*(b-a);f1=taub(c1,&l1,&t1);} else { a=c1;c1=c2;f1=f2;l1=l2;t1=t2;c2=a+gr*(b-a);f2=taub(c2,&l2,&t2);}
  }
  double ub=f1>f2?c1:c2; ITERS*=5; double lb,tl; double fb=taub(ub,&lb,&tl);
  printf("  BOUND q=%d n=%d: u=%.6f  Lambda<=%.12f (iters %d) =>  lim E[T*]/L >= %.8f   [not a bound: value this window could give at best at this u: %.8f]\n",q,n,ub,lb,used_iters,fb,tl);
  return 0;
}
