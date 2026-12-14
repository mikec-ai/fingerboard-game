// K-CAPPED exact fold complexity F_K(w) of EVERY word w in {M,V}^n in model A (infinite line,
// all layers, complete resets, last write wins).  Derived from ../../fold-compress/exact.c; the
// only changes are the two caps in dfs():
//   crease cap K   : a turn may crease at most K straight layers (the first turn of a phase
//                    creases 1; a later turn creasing j distances d creases 2j layers);
//   thickness cap T: after every turn no unit interval carries more than T layers (0 = off).
// Usage: exactK <n> <carried|strict> <K> <T> <out.bin> [threads]
//
// Phase enumeration uses the half-line normal form (REPORT, Lemma 1): a phase is a centre c,
// then strictly increasing hinge distances 0 < H_1 < ... < H_m <= min(c-1, n-c) measured from c,
// each with a free sense.  The half-line (material distance d >= 0 from c, both arms glued) is
// simulated densely; a point d at the hinge is creased iff its neighbours d-1, d+1 lie on
// opposite sides; site c+d gets the sense (flipped on a reversed layer), site c-d the opposite.
// strict: a hinge that meets a tip (d = 0 or an already creased d) is illegal.
// The optimum over programs is a shortest path over partial assignments (3^n states), run in
// reversed time ("first write wins"), which is equivalent to last-write-wins forward.
// bit i of a mask = site i+1.  Word encoding in the output: bit set = V, clear = M.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <pthread.h>
#include <stdatomic.h>
#define MAXN 24
static int n, strict, CAPK, CAPT;
typedef struct { uint32_t S, V; uint8_t k; } Eff;
static Eff *eff; static size_t neff = 0, capeff = 0;
static uint64_t *hkey; static uint32_t *hval; static size_t hcap;
static unsigned long long rawPhases = 0, rawSeq = 0;
static void addEff(uint32_t S, uint32_t V, int k) {
  uint64_t key = ((uint64_t)S << 32) | V; size_t h = (key * 0x9E3779B97F4A7C15ull) >> 40; h %= hcap;
  while (hkey[h] != UINT64_MAX && hkey[h] != key) h = (h + 1) % hcap;
  if (hkey[h] == key) { if (eff[hval[h]].k > k) eff[hval[h]].k = k; return; }
  if (neff == capeff) { capeff = capeff ? capeff * 2 : 1024; eff = realloc(eff, capeff * sizeof(Eff)); }
  hkey[h] = key; hval[h] = neff; eff[neff++] = (Eff){S, V, (uint8_t)k};
}
static int c0, R;
static void dfs(int *p, int last, uint32_t S, uint32_t V, int turns, int canon) {
  // record: centre sign both ways
  uint32_t cb = 1u << (c0 - 1);
  addEff(S | cb, V, turns); addEff(S | cb, V | cb, turns); rawPhases += 2; if (canon) rawSeq++;
  for (int H = last + 1; H <= R; H++) {
    uint32_t rise = 0, fall = 0; int legal = 1, any = 0;   // masks over d (bit d)
    if (strict && p[0] == H) legal = 0;
    for (int d = 1; d <= R && legal; d++) if (p[d] == H) {
      if (p[d - 1] == p[d + 1]) { if (strict) legal = 0; continue; }
      any = 1; if (p[d - 1] < p[d]) rise |= 1u << d; else fall |= 1u << d;
    }
    if (!legal || !any) continue;
    if (2 * __builtin_popcount(rise | fall) > CAPK) continue;          // crease cap
    int q[MAXN + 3];
    for (int d = 0; d <= R + 1; d++) q[d] = p[d] < H ? 2 * H - p[d] : p[d];
    if (CAPT) {                                                         // thickness cap
      int th[2 * MAXN + 8]; memset(th, 0, sizeof th); int bad = 0;
      for (int d = 0; d <= R; d++) { int lo = q[d] < q[d + 1] ? q[d] : q[d + 1]; th[lo] += 2; }
      for (int x = 0; x <= 2 * R + 2; x++) if (th[x] + (x >= R + 1 ? 2 : 0) > CAPT) bad = 1;
      if (bad) continue;
    }
    for (int s = 0; s < 2; s++) {       // s=0: rising layers get M on the right arm
      uint32_t nS = S, nV = V;
      for (int d = 1; d <= R; d++) {
        int isr = (rise >> d) & 1, isf = (fall >> d) & 1; if (!isr && !isf) continue;
        int rightIsV = isr ? s : !s;      // sign of site c+d
        uint32_t br = 1u << (c0 + d - 1), bl = 1u << (c0 - d - 1);
        nS |= br | bl; if (rightIsV) nV |= br; else nV |= bl;
      }
      dfs(q, H, nS, nV, turns + 1, canon && s == 0);
    }
  }
}
static uint8_t *dist; static uint32_t *P3; static int level, T; static _Atomic int progress;
static void *worker(void *arg) {
  long id = (long)arg; uint32_t full = (1u << n) - 1;
  for (uint32_t U = id; U <= full; U += T) {
    if (U == full) continue;
    uint32_t val = U;
    for (;;) {                             // all val subsets of U
      uint32_t idx = P3[U] + P3[val];
      if (dist[idx] == level) {
        for (size_t e = 0; e < neff; e++) {
          uint32_t S = eff[e].S; if (!(S & ~U)) continue;
          uint32_t nU = U | S, nv = val | (eff[e].V & ~U); uint32_t j = P3[nU] + P3[nv];
          uint8_t nd = level + eff[e].k; _Atomic uint8_t *a = (_Atomic uint8_t *)&dist[j];
          uint8_t old = atomic_load_explicit(a, memory_order_relaxed);
          while (old > nd && !atomic_compare_exchange_weak_explicit(a, &old, nd, memory_order_relaxed, memory_order_relaxed)) {}
        }
        atomic_store(&progress, 1);
      }
      if (!val) break; val = (val - 1) & U;
    }
  }
  return 0;
}
int main(int argc, char **argv) {
  if (argc < 6) { fprintf(stderr, "usage: exactK n carried|strict K T out.bin [threads]\n"); return 2; }
  n = atoi(argv[1]); strict = !strcmp(argv[2], "strict"); CAPK = atoi(argv[3]); CAPT = atoi(argv[4]);
  if (CAPT && CAPT < 2) { fprintf(stderr, "T must be 0 or >= 2\n"); return 2; }
  argv += 2; argc -= 2; T = argc > 4 ? atoi(argv[4]) : 8;
  hcap = 1u << 22; hkey = malloc(hcap * 8); hval = malloc(hcap * 4); memset(hkey, 0xff, hcap * 8);
  for (c0 = 1; c0 <= n; c0++) {
    R = c0 - 1 < n - c0 ? c0 - 1 : n - c0; int p[MAXN + 3]; for (int d = 0; d <= R + 1; d++) p[d] = d;
    dfs(p, 0, 0, 0, 1, 1);
  }
  P3 = malloc(sizeof(uint32_t) << n); P3[0] = 0;
  for (uint32_t m = 1; m < (1u << n); m++) { int b = __builtin_ctz(m); uint32_t pw = 1; for (int i = 0; i < b; i++) pw *= 3; P3[m] = P3[m & (m - 1)] + pw; }
  size_t tot = 1; for (int i = 0; i < n; i++) tot *= 3;
  dist = malloc(tot); memset(dist, 255, tot); dist[0] = 0;
  pthread_t th[64];
  for (level = 0; level <= n; level++) {
    atomic_store(&progress, 0);
    for (long i = 0; i < T; i++) pthread_create(&th[i], 0, worker, (void *)i);
    for (int i = 0; i < T; i++) pthread_join(th[i], 0);
  }
  uint32_t full = (1u << n) - 1; uint8_t *out = malloc(full + 1); int mx = 0; unsigned long long hist[64] = {0}; double sum = 0;
  for (uint32_t v = 0; v <= full; v++) { out[v] = dist[P3[full] + P3[v]]; hist[out[v]]++; sum += out[v]; if (out[v] > mx) mx = out[v]; }
  FILE *f = fopen(argv[3], "wb"); fwrite(out, 1, full + 1, f); fclose(f);
  printf("{\"n\":%d,\"variant\":\"%s\",\"K\":%d,\"T\":%d,\"hingeSequences\":%llu,\"distinctEffects\":%zu,\"uniform\":%d,\"pleat\":%d,\"max\":%d,\"mean\":%.4f,\"hist\":{", n, argv[0], CAPK, CAPT, rawSeq, neff, out[0], out[0x55555555u & full], mx, sum / (full + 1.0));
  int first = 1; for (int k = 0; k < 64; k++) if (hist[k]) { printf("%s\"%d\":%llu", first ? "" : ",", k, hist[k]); first = 0; }
  printf("}}\n");
  return 0;
}
