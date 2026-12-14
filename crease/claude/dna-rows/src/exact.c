// Exact E[T*] over ALL q^(2L) pairs (x,y) of length L, by depth-first enumeration of y with
// incremental DP rows (cost O(L) per tree node).  For q=2 also the exact E[R_L] (max run transitions),
// using R_L = 4L-1 - min_v C_v where C_v is the min d-cost with virtual start symbol v.
// usage: exact q L [threads=8]     output: exact integer sums and the superadditivity bounds.
#include "common.h"
#include <pthread.h>
static int q,L,NT; static int D[16][16];
typedef struct { uint64_t a,b; unsigned __int128 sumT; uint64_t sumR; uint64_t hist[512]; } job_t;
typedef struct { int32_t Fx[2][40][40], Fy[2][40][40]; uint8_t x[40],y[40]; int nv; uint64_t sT,sR; uint64_t *hist; } ctx_t;
static void rec(ctx_t *c,int j){
  if(j==L){
    int best[2];
    for(int v=0;v<c->nv;v++){ int a=c->Fx[v][L][L],b=c->Fy[v][L][L]; best[v]=a<b?a:b; }
    c->sT+=best[0]; c->hist[best[0]]++;
    if(c->nv==2){ int m=best[0]<best[1]?best[0]:best[1]; c->sR+=4*L-1-m; }
    return;
  }
  for(int s=0;s<q;s++){
    c->y[j+1]=s;
    for(int v=0;v<c->nv;v++){
      int vs=(v==0)?q-1:0; int yp=(j==0)?vs:c->y[j]; int32_t (*Fx)[40]=c->Fx[v],(*Fy)[40]=c->Fy[v];
      // row j+1 (index: Fx[j][i])
      for(int i=0;i<=L;i++){
        int xi=(i==0)?vs:c->x[i];
        int a=Fy[j][i]+D[yp][s], b=Fx[j][i]+D[xi][s];
        Fy[j+1][i]=a<b?a:b;
        if(i==0) Fx[j+1][0]=INF32; else {
          int xp=(i==1)?vs:c->x[i-1];
          int e=Fx[j+1][i-1]+D[xp][xi], f=Fy[j+1][i-1]+D[s][xi];
          Fx[j+1][i]=e<f?e:f;
        }
      }
    }
    rec(c,j+1);
  }
}
static void *work(void *arg){ job_t *jb=arg; ctx_t *c=calloc(1,sizeof(ctx_t)); c->nv=(q==2)?2:1; c->hist=jb->hist;
  for(uint64_t xc=jb->a;xc<jb->b;xc++){
    uint64_t t=xc; for(int i=L;i>=1;i--){c->x[i]=t%q;t/=q;}
    for(int v=0;v<c->nv;v++){ int vs=(v==0)?q-1:0;
      c->Fx[v][0][0]=0; c->Fy[v][0][0]=0;
      for(int i=1;i<=L;i++){ int xp=(i==1)?vs:c->x[i-1]; int a=c->Fx[v][0][i-1]+D[xp][c->x[i]]; c->Fx[v][0][i]=a; c->Fy[v][0][i]=INF32; }
    }
    c->sT=0;c->sR=0; rec(c,0); jb->sumT+=c->sT; jb->sumR+=c->sR;
  }
  return 0; }
int main(int argc,char**argv){
  q=atoi(argv[1]); L=atoi(argv[2]); NT=argc>3?atoi(argv[3]):8;
  for(int a=0;a<q;a++)for(int b=0;b<q;b++)D[a][b]=dcost(a,b,q);
  uint64_t NX=1; for(int i=0;i<L;i++)NX*=q;
  pthread_t th[64]; static job_t jb[64];
  for(int t=0;t<NT;t++){jb[t].a=NX*t/NT;jb[t].b=NX*(t+1)/NT;pthread_create(&th[t],0,work,&jb[t]);}
  unsigned __int128 sT=0; uint64_t sR=0;
  for(int t=0;t<NT;t++){pthread_join(th[t],0);sT+=jb[t].sumT;sR+=jb[t].sumR;}
  long double pairs=(long double)NX*NX;
  printf("q=%d L=%d pairs=%.0Lf sumT=%.0Lf E[T*]=%.10Lf E[T*]/L=%.8Lf",q,L,pairs,(long double)sT,(long double)sT/pairs,(long double)sT/pairs/L);
  if(q==2){ long double aL=(long double)sR/pairs; printf("  sumR=%llu E[R_L]=%.10Lf  gamma>=(E[R_L]+1/2)/(2L)=%.8Lf  => lim E[T*]/L <= %.8Lf",(unsigned long long)sR,aL,(aL+0.5L)/(2*L),4-(aL+0.5L)/L); }
  else printf("  => lim E[T*]/L <= (E[T*]+q-1)/L = %.8Lf",((long double)sT/pairs+q-1)/L);
  printf("\n");
  return 0;
}
