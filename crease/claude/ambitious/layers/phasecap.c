// How much can ONE phase write under a thickness cap?  Exhaustive over all carried-legal hinge
// sequences 0 < H_1 < ... < H_m <= R on the half-line (normal form of a phase with R sites on
// each side of the centre).  For every thickness cap T prints the largest number of sites written
// (W, counting the centre) by a phase whose stack never exceeds T layers, the fewest turns that
// achieve it, and the best ratio (W-1)/2 / turns ("owned sites per turn" for a uniform target).
// usage: phasecap R
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#define MAXR 40
static int R; static int bestW[4 * MAXR + 8], bestTurns[4 * MAXR + 8]; static double bestRate[4 * MAXR + 8];
static void rec(int *p, int last, int W, int turns, int peak) {
  if (peak <= 4 * MAXR) {
    if (W > bestW[peak] || (W == bestW[peak] && turns < bestTurns[peak])) { bestW[peak] = W; bestTurns[peak] = turns; }
    double rate = ((W - 1) / 2.0 + 1) / turns; if (rate > bestRate[peak]) bestRate[peak] = rate;
  }
  for (int H = last + 1; H <= R; H++) {
    int cnt = 0;
    for (int d = 1; d <= R; d++) if (p[d] == H && p[d - 1] != p[d + 1]) cnt++;
    if (!cnt) continue;
    int q[MAXR + 3], th[3 * MAXR + 8]; memset(th, 0, sizeof th);
    for (int d = 0; d <= R + 1; d++) q[d] = p[d] < H ? 2 * H - p[d] : p[d];
    int pk = peak;
    for (int d = 0; d <= R; d++) { int lo = q[d] < q[d + 1] ? q[d] : q[d + 1]; th[lo] += 2; }
    for (int x = 0; x <= 2 * R + 2; x++) { int t = th[x] + (x >= R + 1 ? 2 : 0); if (t > pk) pk = t; }
    rec(q, H, W + 2 * cnt, turns + 1, pk);
  }
}
int main(int argc, char **argv) {
  R = atoi(argv[1]); int p[MAXR + 3]; for (int d = 0; d <= R + 1; d++) p[d] = d;
  rec(p, 0, 1, 1, 2);
  printf("R=%d  (cap T: max sites written W by a phase with peak thickness <= T; turns; W/T; best owned-per-turn)\n", R);
  int W = 0, tu = 0; double rate = 0;
  for (int T = 2; T <= 4 * R; T += 2) {
    if (bestW[T] > W || (bestW[T] == W && bestTurns[T] && bestTurns[T] < tu)) { W = bestW[T]; tu = bestTurns[T]; }
    if (bestRate[T] > rate) rate = bestRate[T];
    if (T <= 40) printf("  T=%2d: W=%3d turns=%2d W/T=%.2f rate=%.2f\n", T, W, tu, (double)W / T, rate);
  }
  return 0;
}
