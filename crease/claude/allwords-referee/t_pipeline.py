"""End-to-end: referee's compiler (tex Sections 2-5, scaled parameters) replayed on the
referee's strict simulator, with the residue claims checked turn by turn."""
import sys, random, time
import numpy as np
from strict import Strip, Illegal
from cube import Compiler


def verify(word, comp):
    S = Strip(len(word))
    prog, meta = comp.program, comp.meta
    for ph, me in zip(prog, meta):
        o, sc = me["origin"], me["scale"]
        if me["kind"] == "single":
            (h, side, face), = ph
            if not 1 <= h <= S.n:
                raise Illegal("single outside strip")
            S.sign[h] = 1 if face == "M" else 2      # flat strip: only site h is on the hinge
            S.turns += 1
            continue
        res = S.phase_windowed(ph)
        d_setup = len(ph) - (1 if me["kind"] == "background" else me["r"])
        fwd_all = []
        for k, (fw, rv) in enumerate(res):
            for arr, is_fwd in ((fw, True), (rv, False)):
                loc, rem = np.divmod(arr - o, sc)
                assert (rem == 0).all(), "crease off the node lattice"
                if k >= d_setup and is_fwd:
                    assert (loc % 6 == me["lane"]).all(), "forward tail crease outside its lane"
                    fwd_all.append(loc)
                else:
                    assert (loc % 3 != 2).all(), "setup/mirror crease in class 2 mod 3"
        got = np.sort(np.concatenate(fwd_all))
        assert np.array_equal(got, np.sort(np.array(me["fwd"]))), "forward set != requested set"
    assert S.word() == word, "final word wrong"
    assert S.turns == sum(map(len, prog))
    return S.turns


def mk(n, kind, rng, p=0.5):
    if kind == "bern":
        return "".join("V" if rng.random() < p else "M" for _ in range(n))
    if kind == "rightheavy":   # minority concentrated at the right end -> negative shifts, clipped cells
        return "".join("V" if rng.random() < p * (i / n) ** 3 * 2 else "M" for i in range(n))
    if kind == "clusters":     # forces concentration steps
        w = ["M"] * n
        for _ in range(6):
            c = rng.randrange(n); L = max(50, n // 400)
            for i in range(max(0, c - L), min(n, c + L)):
                if rng.random() < 0.45:
                    w[i] = "V"
        return "".join(w)
    if kind == "edges":        # minority hugging both ends of every lane
        return "".join("V" if (min(i, n - i) < n // 30 and rng.random() < .49) else "M" for i in range(n))
    if kind == "blocks":       # density-1/2 minority with deep self-similarity: deep cubes at small N
        return "".join("V" if ((i // 6) % 16 < 8 and rng.random() < 0.97) else "M" for i in range(n))
    raise ValueError


rng = random.Random(1234)
cases = [
    # (n, kind, p, C, s, R, depth, tails, levels, pick, max_batches)
    (120000, "bern", 0.5, 64, 3, 9, 1, 2, 2, "max", None),
    (120000, "bern", 0.5, 64, 3, 9, 1, 2, 2, "neg", None),
    (120000, "rightheavy", 0.5, 64, 3, 9, 1, 2, 2, "near", None),
    (120000, "clusters", 0.5, 64, 3, 9, 1, 2, 2, "rand", None),
    (120000, "edges", 0.5, 64, 3, 9, 1, 2, 2, "rand", None),
    (3000000, "bern", 0.5, 40, 3, 3, 2, 2, 1, "max", 300),
    (3000000, "bern", 0.5, 40, 3, 3, 2, 2, 1, "neg", 300),
    (3000000, "rightheavy", 0.5, 40, 3, 3, 2, 2, 1, "rand", 300),
    (3000000, "clusters", 0.5, 40, 3, 3, 2, 2, 1, "rand", 300),
    (600000, "blocks", 0.5, 10, 1.25, 3, 3, 3, 1, "max", 400),
    (600000, "blocks", 0.5, 10, 1.25, 3, 3, 3, 1, "neg", 400),
    (2400000, "blocks", 0.5, 10, 1.25, 3, 4, 3, 1, "max", 150),
    (2400000, "blocks", 0.5, 10, 1.25, 3, 4, 3, 1, "rand", 150),
    (6000000, "bern", 0.5, 64, 3, 9, 2, 3, 1, "max", 150),
    (6000000, "bern", 0.5, 64, 3, 9, 2, 3, 1, "neg", 150),
]
if len(sys.argv) > 1 and sys.argv[1] == "long":
    cases = [(24000000, "blocks", 0.5, 10, 1.25, 3, 5, 2, 1, "max", 8)]
if len(sys.argv) > 1 and sys.argv[1] == "quick":
    cases = cases[:5] + cases[9:11]
for n, kind, p, C, s, R, depth, tails, levels, pick, mb in cases:
    t0 = time.time()
    word = mk(n, kind, rng, p)
    comp = Compiler(word, C=C, s=s, R=R, depth=depth, tails=tails, levels=levels, pick=pick, seed=n, max_batches=mb)
    comp.compile()
    turns = verify(word, comp)
    st = comp.stats
    print(f"n={n:8d} {kind:10s} C={C:3d} s={s} R={R} d={depth} tails>={tails} lvls={levels} pick={pick:4s} | "
          f"STRICT-LEGAL, EXACT, residues ok | turns={turns} ({turns/n:.3f} n) batches={st['batches']} "
          f"(r2l {st['r2l']}, l2r {st['l2r']}) negative shifts={st['negshift']} conc={st['conc']} "
          f"max r={st['maxr']} sites via batches={st['sites_by_batch']} singles={st['singles']} "
          f"depth histogram={st['hist']} cube-fail={st['fail_cube']} tails-fail={st['fail_tails']} [{time.time()-t0:.0f}s]", flush=True)
