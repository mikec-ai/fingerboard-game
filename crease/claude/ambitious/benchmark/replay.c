/* Model-A referee (integer line, sites 1..n, whole-side all-layer turns, free complete resets,
   last write wins).  Written from the model statement in CONTEXT.md; cross-checked against the
   dense Python referee replay_py() in foldgen.py (test_all.py).
   A program is a list of phases; a turn (H, s) reflects everything strictly left of world
   position H.  window=1 restricts the simulated sites of a normal-form phase (first hinge c,
   all later hinges > c) to [2c-Hmax-2, Hmax+2]; sites outside can never sit on a hinge
   (after the first turn they are at world positions > Hmax+1).  Rays are tracked exactly.
   return: 0 ok, 1 left ray on hinge, 2 right ray on hinge, 3 old tip on hinge (strict), 4 turn creases nothing */
#include <stdint.h>
#include <stdlib.h>
int replay(int n, int nph, const int32_t *phlen, const int64_t *H, const int8_t *S, int8_t *ink,
           int strict, int window, int64_t *nwrites) {
  int32_t *p = (int32_t *)malloc((size_t)(n + 2) * sizeof(int32_t));
  int64_t pos = 0, writes = 0; int rc = 0;
  for (int ph = 0; ph < nph && !rc; ph++) {
    int len = phlen[ph]; const int64_t *h = H + pos; const int8_t *s = S + pos; pos += len;
    if (len == 0) continue;
    int L = 0, R = n + 1;
    if (window) {
      int64_t c = h[0], mx = h[0]; int ok = (c >= 1 && c <= n);
      for (int k = 1; k < len; k++) { if (h[k] <= c) ok = 0; if (h[k] > mx) mx = h[k]; }
      if (ok) { int64_t l = 2 * c - mx - 2, r = mx + 2; if (l > 0) L = (int)l; if (r < n + 1) R = (int)r; }
    }
    for (int i = L; i <= R; i++) p[i] = i;
    int64_t a0 = 0, a1 = 1, b0 = n + 1, b1 = n;
    int lo = L + 1 > 1 ? L + 1 : 1, hi = R - 1 < n ? R - 1 : n;
    if (L == 0) lo = 1; if (R == n + 1) hi = n;
    for (int t = 0; t < len; t++) {
      int64_t Hh = h[t];
      if ((Hh - a0) * (a0 - a1) >= 0) { rc = 1; break; }
      if ((Hh - b0) * (b0 - b1) >= 0) { rc = 2; break; }
      int any = 0;
      if (Hh >= -2147483647LL && Hh <= 2147483647LL) {
        int32_t h32 = (int32_t)Hh;
        for (int i = lo; i <= hi; i++) if (p[i] == h32) {
          if (p[i - 1] != p[i + 1]) { ink[i] = (p[i - 1] < p[i]) ? s[t] : (int8_t)(-s[t]); any = 1; writes++; }
          else if (strict) { rc = 3; break; }
        }
        if (rc) break;
        if (!any) { rc = 4; break; }
        for (int i = L; i <= R; i++) if (p[i] < h32) p[i] = 2 * h32 - p[i];
      } else { rc = 4; break; }
      if (a0 < Hh) a0 = 2 * Hh - a0; if (a1 < Hh) a1 = 2 * Hh - a1;
      if (b0 < Hh) b0 = 2 * Hh - b0; if (b1 < Hh) b1 = 2 * Hh - b1;
    }
  }
  free(p); *nwrites = writes; return rc;
}
