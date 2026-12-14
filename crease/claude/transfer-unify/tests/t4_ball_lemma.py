"""T4. Surrounded points (Lemmas 6-7 of unified.md), in R^2 and R^3.
E is delta-separated. z in E is 'surrounded (radius B*delta)' if for every unit e there is w in E with
0<|w-z|<=B*delta and (w-z).e >= |w-z|/2.
(a) Ball lemma: z surrounded, |y-z|<=delta/8, y in closed ball B(c,r), r>=6 B^2 delta  =>  open B(c,r) meets E.
    Adversarial search: y on the sphere of B(c,r), random directions, r = 6B^2 delta exactly.
    Controls: non-surrounded points; and r = delta (too small).
(b) Counting: for a fixed direction e_j, points with no neighbour in the 30-degree cone about +e_j within B*delta:
    any two of them at distance <= B*delta have projections to e_j^perp more than delta/2 apart
    (so at most (4B+1)^(d-1) per ball of diameter B*delta).  Control: a 4-degree cone only gives sin(4deg)*delta."""
import numpy as np, math
rng = np.random.default_rng(11)

def sep_sample(n, d, delta, tries=40000):
    pts = []
    for _ in range(tries):
        p = rng.random(d)
        if all(np.linalg.norm(p - q) >= delta for q in pts): pts.append(p)
        if len(pts) == n: break
    return np.array(pts)

def unit(d, m):
    v = rng.normal(size=(m, d)); return v / np.linalg.norm(v, axis=1, keepdims=True)

def surrounded(E, i, B, delta, dirs):
    z = E[i]; W = np.delete(E, i, 0) - z; r = np.linalg.norm(W, axis=1)
    W = W[r <= B * delta]; r = r[r <= B * delta]
    if len(W) == 0: return False
    cosang = (W @ dirs.T) / r[:, None]
    return bool((cosang.max(axis=0) >= 0.5 + 0.02).all())   # margin 0.02 covers directions between test directions

for d in (2, 3):
    delta = 0.06 if d == 2 else 0.12; B = 3.0
    viol = ctrl_ns = ctrl_small = tests = n_s = n_ns = 0
    for rep in range(6):
        E = sep_sample(400, d, delta)
        dirs = unit(d, 4000)
        for i in range(len(E)):
            s = surrounded(E, i, B, delta, dirs)
            n_s += s; n_ns += (not s)
            es = unit(d, 60)
            for e in es:
                y = E[i] + (delta / 8) * unit(d, 1)[0] * rng.random()
                for r, kind in ((6 * B * B * delta, "big"), (delta, "small")):
                    c = y + r * e                                  # y on the boundary sphere: worst case
                    hit = bool((np.linalg.norm(E - c, axis=1) < r).any())
                    if kind == "big":
                        if s: tests += 1; viol += (not hit)
                        else: ctrl_ns += (not hit)
                    elif s: ctrl_small += (not hit)
    print(f"T4(a) d={d}: surrounded points {n_s}, non-surrounded {n_ns}; ball lemma tests {tests}, violations {viol}; "
          f"controls: empty balls at non-surrounded points {ctrl_ns}, at radius delta {ctrl_small}")
    # (b)
    for ang, name in ((30, "30deg"), (4, "4deg control")):
        bad = pairs = 0
        for rep in range(6):
            E = sep_sample(400, d, delta); e = unit(d, 1)[0]; ca = math.cos(math.radians(ang))
            F = []
            for i in range(len(E)):
                W = np.delete(E, i, 0) - E[i]; r = np.linalg.norm(W, axis=1); m = r <= B * delta
                if not ((W[m] @ e) / r[m] >= ca).any(): F.append(E[i])
            F = np.array(F)
            for a in range(len(F)):
                for b in range(a + 1, len(F)):
                    v = F[b] - F[a]
                    if np.linalg.norm(v) <= B * delta:
                        pairs += 1
                        perp = v - (v @ e) * e
                        bad += np.linalg.norm(perp) <= delta / 2
        print(f"T4(b) d={d}, cone {name}: close pairs of cone-free points {pairs}, with perpendicular separation <= delta/2: {bad}")
