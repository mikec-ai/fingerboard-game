"""Replay Codex's compile_word output under the referee's simulator."""
import sys, random, itertools, hashlib
sys.dont_write_bytecode = True
sys.path.insert(0, "/Users/collier/projects/fingerboard-game-signals/crease/signals")
from allfold import compile_word
from strict import replay

cnt = 0
for n in range(1, 12):
    for w in itertools.product("MV", repeat=n):
        w = "".join(w)
        for pol in ("base", "fast", "cube", "proof", "auto"):
            p = compile_word(w, policy=pol)
            assert replay(w, p) == sum(map(len, p))
            cnt += 1
print("exhaustive n<=11, 5 policies: programs strict-legal and exact:", cnt)
rng = random.Random(20261214)
for n, reps in ((97, 20), (1000, 6), (5000, 3), (30000, 1)):
    for _ in range(reps):
        for kind in ("uniform", "sparse", "runs"):
            if kind == "uniform":
                w = "".join(rng.choice("MV") for _ in range(n))
            elif kind == "sparse":
                w = "".join("V" if rng.random() < 0.08 else "M" for _ in range(n))
            else:
                w = "".join(("M" if (i // 7) % 2 else "V") if rng.random() < .9 else rng.choice("MV") for i in range(n))
            for pol in ("base", "fast", "cube", "proof"):
                st = {}
                p = compile_word(w, policy=pol, stats=st)
                t = replay(w, p)
                assert t == sum(map(len, p))
                if n >= 30000:
                    print(f"  n={n} {kind:7s} {pol:5s} turns={t} turns/n={t/n:.3f} batches={st.get('batches')} max_depth={st.get('max_depth')} max_tails={st.get('max_tails')} singles={st.get('singles')}")
print("random replays ok")
