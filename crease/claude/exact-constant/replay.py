#!/usr/bin/env python3
"""Independent replay checker (strict model: infinite line, sites 1..n only,
all-layers simple folds, complete unfold between phases, last write wins).

Plan format ("named-site"): list of phases; a phase is a list of [site, sign]
with sign 'M' or 'V'.  Meaning: fold ALL layers at the current world location
of material site `site`; that site receives `sign`.  Every other material
point that is bent by the fold gets the sign forced by its layer orientation.
World coordinates, no recentring, padded material standing in for the rays.
Rejects: bending any non-site point (incl. padding / rays), a fold at a site
already bent in this phase (not a transverse crossing).
Returns number of folds; asserts final state all 'M' (or the given target).
"""
import sys, json
def replay(n, plan, target=None):
    total = sum(len(p) for p in plan)
    state = [None]*(n+2)           # last sign written at site 1..n
    folds = 0
    for phase in plan:
        pad = sum(1 for _ in phase)  # placeholder, real pad below
        # the folded image of a point at material distance d from the sites stays
        # within the hull only if d is small; a pad of span is always enough:
        pad = n + 2
        size = n + 2*pad + 1
        pos = list(range(-pad, n+pad+1))          # world position of material point j-pad
        idx = lambda site: site + pad
        for site, sign in phase:
            assert 1 <= site <= n, "named point is not a site"
            j0 = idx(site); H = pos[j0]
            assert pos[j0-1] != pos[j0+1], f"site {site} is already bent in this phase"
            o0 = 1 if pos[j0+1] > pos[j0-1] else -1
            # rays: beyond the padding the strip continues monotonically
            dl = pos[0]-pos[1]; dr = pos[-1]-pos[-2]
            assert (H-pos[0])*dl < 0, "hinge meets the left ray"
            assert (H-pos[-1])*dr < 0, "hinge meets the right ray"
            for j in range(1, size-1):
                if pos[j] != H or pos[j-1] == pos[j+1]: continue
                s = j - pad
                assert 1 <= s <= n, f"exterior crease at material point {s}"
                o = 1 if pos[j+1] > pos[j-1] else -1
                state[s] = sign if o == o0 else ('V' if sign == 'M' else 'M')
            for j in range(size):
                if pos[j] > H: pos[j] = 2*H - pos[j]
            folds += 1
    want = target or ['M']*n
    bad = [i for i in range(1, n+1) if state[i] != want[i-1]]
    assert not bad, f"wrong sites at the end: {bad[:10]}"
    return folds
if __name__ == '__main__':
    ok = 0
    for line in open(sys.argv[1]):
        line = line.strip()
        if not line: continue
        r = json.loads(line)
        if r.get('named') is None: continue
        f = replay(r['n'], r['named'])
        assert f == r['cost'], (r['n'], f, r['cost'])
        if 'alt' in r:
            tgt = ['M' if i % 2 else 'V' for i in range(1, r['n']+1)]
            assert replay(r['n'], r['alt'], tgt) == r['cost']
        ok += 1
    print(f"replayed {ok} plans from {sys.argv[1]}: all legal, all-mountain, costs match")
