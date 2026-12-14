// Direct simulation of Reset.lean on an explicit strip (material 0..n+1, rays handled exactly),
// multi-threaded over phases.  Same semantics as direct.mjs; no symbolic reasoning at all.
// A one-turn phase from the flat state creases exactly material h (by definition), so it is O(1).
// cc -O3 -o direct direct.c -lpthread ;  ./direct transcript.bin [threads]
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <pthread.h>
#include <string.h>
static int64_t n, nph, nturns, goal; static int64_t *data; static int64_t **start;
typedef struct { int64_t site; int8_t s; } W;
static W **wr; static int64_t *wn; static int *bad; static int64_t *tipTurns;
static pthread_mutex_t mu = PTHREAD_MUTEX_INITIALIZER; static int64_t next_phase = 0;
static void *work(void *arg) {
  int32_t *p = malloc((n + 2) * sizeof(int32_t));
  for (;;) {
    pthread_mutex_lock(&mu); int64_t q = next_phase++; pthread_mutex_unlock(&mu);
    if (q >= nph) break;
    int64_t len = start[q][0]; const int64_t *t = start[q] + 1;
    if (len == 0) continue;
    if (len == 1) { int64_t h = t[0] >> 2; wr[q] = malloc(sizeof(W)); wn[q] = 0;
      if (h < 1 || h > n) { if (h >= 0 || 1) { /* crossing at material h */ bad[q] = 1; } continue; }
      wr[q][0].site = h; wr[q][0].s = (t[0] & 1) ? 1 : -1; wn[q] = 1; continue; }
    int64_t cap = 1024; wr[q] = malloc(cap * sizeof(W)); wn[q] = 0;
    for (int64_t j = 0; j <= n + 1; j++) p[j] = (int32_t)j;
    for (int64_t k = 0; k < len && !bad[q]; k++) {
      int64_t H64 = t[k] >> 2; int left = (t[k] >> 1) & 1, senseM = t[k] & 1;
      if (H64 > 2000000000 || H64 < -2000000000) { /* nothing can be there */ continue; }
      int32_t H = (int32_t)H64;
      if (p[0] == H || (int64_t)(H - p[0]) * (p[0] - p[1]) > 0) { bad[q] = 1; break; }
      if (p[n + 1] == H || (int64_t)(H - p[n + 1]) * (p[n + 1] - p[n]) > 0) { bad[q] = 1; break; }
      int64_t cnt = 0; for (int64_t j = 1; j <= n; j++) cnt += (p[j] == H);
      if (cnt) { int tip = 0;
        for (int64_t j = 1; j <= n; j++) if (p[j] == H) {
          if (p[j - 1] == p[j + 1]) { tip = 1; continue; }
          if (wn[q] == cap) { cap *= 2; wr[q] = realloc(wr[q], cap * sizeof(W)); }
          wr[q][wn[q]].site = j; wr[q][wn[q]].s = (senseM == (p[j - 1] < p[j])) ? 1 : -1; wn[q]++;
        }
        tipTurns[q] += tip; }
      int32_t H2 = 2 * H;
      if (left) for (int64_t j = 0; j <= n + 1; j++) p[j] = p[j] < H ? H2 - p[j] : p[j];
      else for (int64_t j = 0; j <= n + 1; j++) p[j] = p[j] > H ? H2 - p[j] : p[j];
    }
  }
  free(p); return 0;
}
int main(int argc, char **argv) {
  FILE *f = fopen(argv[1], "rb"); int64_t hd[4]; if (!f || fread(hd, 8, 4, f) != 4) return 2;
  n = hd[0]; nph = hd[1]; nturns = hd[2]; goal = hd[3];
  data = malloc((nph + nturns) * 8); if (fread(data, 8, nph + nturns, f) != (size_t)(nph + nturns)) return 2;
  start = malloc(nph * sizeof(*start)); int64_t o = 0; for (int64_t q = 0; q < nph; q++) { start[q] = data + o; o += 1 + data[o]; }
  wr = calloc(nph, sizeof(*wr)); wn = calloc(nph, 8); bad = calloc(nph, sizeof(int)); tipTurns = calloc(nph, 8);
  int nt = argc > 2 ? atoi(argv[2]) : 16; pthread_t th[64];
  for (int i = 0; i < nt; i++) pthread_create(&th[i], 0, work, 0);
  for (int i = 0; i < nt; i++) pthread_join(th[i], 0);
  int8_t *ink = calloc(n + 2, 1); int64_t tt = 0;
  for (int64_t q = 0; q < nph; q++) { if (bad[q]) { printf("direct:   n=%lld verdict=REJECT (illegal exterior crease in phase %lld)\n", (long long)n, (long long)q); return 0; }
    tt += tipTurns[q]; for (int64_t i = 0; i < wn[q]; i++) ink[wr[q][i].site] = wr[q][i].s; }
  for (int64_t j = 1; j <= n; j++) { int wantM = (goal & 2) ? (((goal & 1) != 0) == (j % 2 == 1)) : (goal & 1);
    if (ink[j] != (wantM ? 1 : -1)) { printf("direct:   n=%lld verdict=REJECT (site %lld %s)\n", (long long)n, (long long)j, ink[j] ? "wrong" : "blank"); return 0; } }
  printf("direct:   n=%lld turns=%lld verdict=ACCEPT (turns with an old tip at the hinge: %lld)\n", (long long)n, (long long)nturns, (long long)tt);
  return 0;
}
