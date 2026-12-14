"""E1. Fold complexity = minimum size of a fold network (decision list of reflection chains).

Network side, written from the circuit definition only (no fold simulator, no normal form):
  input   one integer x (extended to the real line)
  chain   stream g_0(x) = x ; unit i has an integer threshold H_i and a sign s_i ;
          g_i = H_i + |g_{i-1} - H_i|          (one abs unit; a chain has fan-in 1 and fan-out 1)
  test    unit i FIRES at x iff g_{i-1}(x) = H_i and g_{i-1} crosses H_i there (not a local extremum);
          when it fires it OUTPUTS s_i * g_{i-1}'(x)  (= jump direction of sgn(g_{i-1} - H_i))
  legal   every unit fires at >= 1 point, and no pre-activation equals its threshold at any real
          x outside {1..n}; "strict": additionally no pre-activation TOUCHES its threshold at an extremum
  readout a fold network is an ordered list of chains (a decision list by chain priority):
          value(x) = output of the firing unit in the highest-priority chain that has one.
          (Within a chain at most one unit fires at a given x.)
  size    number of abs units.
  The network COMPUTES w in {+1,-1}^n iff value(x) = w_x for every x in 1..n (so every x must fire).
Claim: min size = F(w), exactly, for both tip rules.  Checked against fold-compress/data for all words.
"""
import sys, os, numpy as np, time
here = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(here, '..', '..', 'fold-compress', 'data')

def chains(n, strict):
    """All legal chains (all prefixes included). Returns dict (S, V) -> min #units, masks over sites
    (bit x-1), V = sites whose output is -1."""
    X = np.arange(-n - 2, 2 * n + 4, dtype=np.int64); site = (X >= 1) & (X <= n)
    eff = {}; count = [0]
    def rec(g, S, V, k, fired):
        # g: stream values on X. fired: mask of X-indices that already fired in this chain
        for H in range(1, n + 1):
            hit = np.nonzero(g == H)[0]
            if len(hit) == 0: continue
            if (~site[hit]).any(): continue                  # threshold met outside the sites
            lo = g[hit - 1]; hi = g[hit + 1]
            cross = (lo - H) * (hi - H) < 0
            if strict and not cross.all(): continue          # touches at an extremum
            if not cross.any(): continue                     # unit never fires
            h = hit[cross]; slope = np.sign(hi[cross] - lo[cross])
            g2 = H + np.abs(g - H)
            for s in (1, -1):
                S2, V2 = S, V
                for xi, sl in zip(h, slope):
                    b = 1 << int(X[xi] - 1)
                    assert not (S2 & b)                       # at most one unit of a chain fires at x
                    S2 |= b
                    if s * sl < 0: V2 |= b
                key = (S2, V2)
                if eff.get(key, 99) > k + 1: eff[key] = k + 1
                count[0] += 1
                rec(g2, S2, V2, k + 1, None)
    rec(X.copy(), 0, 0, 0, None)
    return eff, count[0]

def min_size_all_words(n, strict):
    eff, cnt = chains(n, strict)
    N = 1 << n; full = N - 1
    dist = np.full(N * N, 99, dtype=np.int8)                 # state S*N + V, lowest-priority chains added last
    dist[0] = 0
    E = [(S, V, k) for (S, V), k in eff.items()]
    L = 0
    while True:
        idx = np.nonzero(dist == L)[0]
        if L > 3 * n: break
        if len(idx):
            S = idx >> n; V = idx & full
            for (Se, Ve, k) in E:
                new = ((S | Se) << n) | (V | (Ve & ~S))
                dist[new] = np.minimum(dist[new], L + k)
        elif (dist[(full << n):] < 99).all() and L > dist[(full << n):].max(): break
        L += 1
    return dist[(full << n):].astype(np.uint8), len(E), cnt

if __name__ == '__main__':
    nmax = int(sys.argv[1]) if len(sys.argv) > 1 else 9
    print('n variant  chains(with signs)  distinct-effects  words  mismatches-vs-exact-table  max  seconds')
    for n in range(1, nmax + 1):
        for variant in ('carried', 'strict'):
            t = time.time()
            mine, ne, cnt = min_size_all_words(n, variant == 'strict')
            ref = np.fromfile(os.path.join(DATA, 'F_%s_%d.bin' % (variant, n)), dtype=np.uint8)
            # table encoding: bit set = V
            bad = int((mine != ref).sum())
            print(n, variant, cnt, ne, 1 << n, bad, int(mine.max()), round(time.time() - t, 1), flush=True)
            assert bad == 0
    print('E1 ok: minimum fold-network size equals F(w) for every word, n <= %d, both tip rules' % nmax)
