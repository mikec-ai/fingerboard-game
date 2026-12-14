/* Lead reviewer's independent check for the row-constrained two-strand synthesis problem
   (Moav, Gabrys, Yaakobi, arXiv 2601.07968): two strands x, y of length L over {0..q-1};
   slot t emits (t-1) mod q; in each slot at most ONE strand may append, and only if its next
   symbol equals the emitted symbol; T* = fewest slots to finish both.
   Written from the model statement; shares nothing with crease/claude/dna-rows.
   (1) exact T* by DP over (i, j, phase); (2) cross-check against brute-force BFS for tiny L;
   (3) Monte Carlo of E[T*]/L; (4) simulation of the no-look-ahead laggard-first rule and of
   the one-symbol look-ahead rule LF1 (binary).  Usage: ./dna-rows-check q L samples seed */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
static uint64_t s; static uint32_t rnd(void){ s ^= s<<13; s ^= s>>7; s ^= s<<17; return (uint32_t)(s>>11); }
static int q, L; static int *x, *y; static int32_t *f;
#define F(i,j,r) f[((size_t)(i)*(L+1)+(j))*q+(r)]
static int tstar(void){
  for(int i=L;i>=0;i--) for(int j=L;j>=0;j--){
    if(i==L&&j==L){ for(int r=0;r<q;r++) F(i,j,r)=0; continue; }
    /* phases where some strand can move are resolved first; idle phases chain forward */
    int any=-1;
    for(int r=0;r<q;r++){
      int best=1<<30;
      if(i<L&&x[i]==r){ int v=1+F(i+1,j,(r+1)%q); if(v<best)best=v; }
      if(j<L&&y[j]==r){ int v=1+F(i,j+1,(r+1)%q); if(v<best)best=v; }
      F(i,j,r)=best; if(best<(1<<30)) any=r;
    }
    /* walk backwards from a resolved phase so idling costs one slot per step; also allow
       idling at a resolved phase if that is cheaper (it never is, but do not assume it) */
    for(int k=0;k<2*q;k++){ int r=((any-1-k)%q+q)%q; int v=1+F(i,j,(r+1)%q); if(v<F(i,j,r)) F(i,j,r)=v; }
  }
  return F(0,0,0);
}
static int brute(void){ /* BFS over (i,j) by slots, tiny L only */
  static unsigned char cur[32][32], nxt[32][32]; memset(cur,0,sizeof cur); cur[0][0]=1;
  for(int t=0;;t++){ if(cur[L][L]) return t; int r=t%q; memset(nxt,0,sizeof nxt);
    for(int i=0;i<=L;i++) for(int j=0;j<=L;j++) if(cur[i][j]){ nxt[i][j]=1;
      if(i<L&&x[i]==r) nxt[i+1][j]=1; if(j<L&&y[j]==r) nxt[i][j+1]=1; }
    memcpy(cur,nxt,sizeof cur); } }
static int policy(int lookahead){ int i=0,j=0,t=0;
  while(i<L||j<L){ int r=t%q; int cx=(i<L&&x[i]==r), cy=(j<L&&y[j]==r);
    if(cx&&cy){ int pick=-1;
      if(lookahead){ int c=(i+1<L)?((x[i+1]-r)%q+q)%q:-1, d=(j+1<L)?((y[j+1]-r)%q+q)%q:-1;
        /* binary LF1: prefer the strand whose NEXT symbol will match the next slot (offset 1) */
        if(c==1&&d!=1) pick=0; else if(d==1&&c!=1) pick=1; }
      if(pick<0) pick=(i<=j)?0:1;
      if(pick==0)i++; else j++; }
    else if(cx)i++; else if(cy)j++;
    t++; }
  return t; }
int main(int argc,char**argv){ q=atoi(argv[1]); L=atoi(argv[2]); int n=atoi(argv[3]); s=strtoull(argv[4],0,10)*0x9E3779B97F4A7C15ULL+1;
  x=malloc(sizeof(int)*L); y=malloc(sizeof(int)*L); f=malloc(sizeof(int32_t)*(size_t)(L+1)*(L+1)*q);
  double a=0,a2=0,lf=0,lf1=0; int bad=0;
  for(int k=0;k<n;k++){ for(int i=0;i<L;i++){ x[i]=rnd()%q; y[i]=rnd()%q; }
    int t=tstar(); if(L<=12 && t!=brute()) bad++;
    a+=t; a2+=(double)t*t; lf+=policy(0); if(q==2) lf1+=policy(1); }
  double m=a/n, sd=sqrt(a2/n-m*m);
  printf("q=%d L=%d samples=%d: E[T*]/L = %.5f +- %.5f", q,L,n,m/L,2*sd/sqrt(n)/L);
  if(L<=12) printf("; DP vs brute-force BFS mismatches: %d", bad);
  printf("; laggard-first %.4f", lf/n/L); if(q==2) printf("; LF1 %.4f", lf1/n/L); printf("\n"); return 0; }
