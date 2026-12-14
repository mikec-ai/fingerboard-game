"""Enumerate all full-coverage phases: hinge distances 0<H1<...<Hm<=R such that every d in 1..R is creased.
Prints, per R, the number of such hinge sets (carried / strict) and the minimum number of hinges."""
import sys
def run(R, strict):
    res = []
    def dfs(p, cre, last, hs):
        if all(cre[1:R + 1]): res.append(tuple(hs)); return
        for H in range(last + 1, R + 1):
            hit = [d for d in range(1, R + 1) if p[d] == H]
            new = [d for d in hit if not cre[d]]
            if not new: continue
            if strict and (p[0] == H or len(new) != len(hit)): continue
            # every unwritten site must still be reachable: positions >= H always true
            q = [2 * H - x if x < H else x for x in p]
            c2 = cre[:]
            for d in new: c2[d] = True
            dfs(q, c2, H, hs + [H])
    dfs(list(range(R + 2)), [False] * (R + 2), 0, [])
    return res
if __name__ == '__main__':
    Rmax = int(sys.argv[1]) if len(sys.argv) > 1 else 14
    for R in range(1, Rmax + 1):
        c = run(R, False); s = run(R, True)
        mc = min(map(len, c)) if c else None; ms = min(map(len, s)) if s else None
        print(R, 'carried: sets', len(c), 'min hinges', mc, [h for h in c if len(h) == mc][:3], '| strict: sets', len(s), 'min', ms, [h for h in s if len(h) == ms][:2])
