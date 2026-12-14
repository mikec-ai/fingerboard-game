// Shared helpers: RNG, cost table, exact O(L^2) DP for T*(x,y), general q.
// Model: slot t emits (t-1) mod q.  A word z synthesised alone costs
//   T(z) = (z_1+1) + sum_i d(z_i,z_{i+1}),  d(a,b) = ((b-a-1) mod q)+1 in {1..q}.
// T*(x,y) = min over interleavings z of x and y of T(z) (idling never helps; paper Lemma 1).
#ifndef COMMON_H
#define COMMON_H
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { uint64_t s; } rng_t;
static inline uint64_t rng_next(rng_t *r){ // splitmix64
  uint64_t z = (r->s += 0x9E3779B97F4A7C15ULL);
  z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
  z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
  return z ^ (z >> 31);
}
static inline int rng_sym(rng_t *r, int q){ return (int)((rng_next(r) >> 11) % (uint64_t)q); }
static inline int dcost(int a, int b, int q){ return ((b - a - 1) % q + q) % q + 1; }
#define INF32 (1<<29)
// x[1..L], y[1..L]; x[0], y[0] are overwritten with the virtual start symbol v (q-1 for the real model).
// Returns min over interleavings of sum of d-costs starting from virtual symbol v.
static int tstar_dp(int q, int L, uint8_t *x, uint8_t *y, int v, int32_t *Fx, int32_t *Fy, int32_t *cyy){
  int d[16][16];
  for(int a=0;a<q;a++) for(int b=0;b<q;b++) d[a][b]=dcost(a,b,q);
  x[0]=y[0]=(uint8_t)v;
  for(int j=1;j<=L;j++) cyy[j]=d[y[j-1]][y[j]];
  // row i=0
  Fx[0]=0; Fy[0]=0;
  for(int j=1;j<=L;j++){ Fx[j]=INF32; int a=Fy[j-1]+cyy[j]; int b=Fx[j-1]+d[x[0]][y[j]]; Fy[j]=a<b?a:b; }
  for(int i=1;i<=L;i++){
    int xi=x[i]; int cxx=d[x[i-1]][xi];
    int dyx[16], dxy[16];
    for(int a=0;a<q;a++){ dyx[a]=d[a][xi]; dxy[a]=d[xi][a]; }
    // j=0
    { int a=Fx[0]+cxx; int b=Fy[0]+dyx[y[0]]; Fx[0]=a<b?a:b; Fy[0]=INF32; }
    int fxl=Fx[0], fyl=Fy[0];
    for(int j=1;j<=L;j++){
      int yj=y[j];
      int a=Fx[j]+cxx, b=Fy[j]+dyx[yj];
      int fx=a<b?a:b;
      int c=fyl+cyy[j], e=fxl+dxy[yj];
      int fy=c<e?c:e;
      Fx[j]=fx; Fy[j]=fy; fxl=fx; fyl=fy;
    }
  }
  return Fx[L]<Fy[L]?Fx[L]:Fy[L];
}
#endif
