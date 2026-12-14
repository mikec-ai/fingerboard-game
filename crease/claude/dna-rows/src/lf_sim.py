"""Slot-level simulation of the paper's LF and LF1 policies exactly as defined there (Definition 4
and Section IV-A), on finite random strands.  Independent of every other script."""
import random, sys, math
def run(x, y, q, lookahead):
    L = len(x); i = j = 0; t = 0
    while i < L or j < L:
        r = t % q; t += 1                       # slot t+1 emits r
        cx = i < L and x[i] == r; cy = j < L and y[j] == r
        if cx and cy:
            pick = None
            if lookahead and q == 2:
                nx = (i + 1 < L and x[i + 1] == 1 - r); ny = (j + 1 < L and y[j + 1] == 1 - r)
                if nx != ny: pick = 0 if nx else 1
            if pick is None: pick = 0 if i <= j else 1   # laggard first
            if pick == 0: i += 1
            else: j += 1
        elif cx: i += 1
        elif cy: j += 1
    return t
if __name__ == "__main__":
    L = int(sys.argv[1]) if len(sys.argv) > 1 else 2000; n = int(sys.argv[2]) if len(sys.argv) > 2 else 400
    rnd = random.Random(2026)
    for q, la, name, pred in ((2, False, "LF ", 2.5), (2, True, "LF1", 7 / 3), (3, False, "LF ", 3.0), (4, False, "LF ", 3.5)):
        v = []
        for _ in range(n):
            x = [rnd.randrange(q) for _ in range(L)]; y = [rnd.randrange(q) for _ in range(L)]; v.append(run(x, y, q, la) / L)
        m = sum(v) / n; se = math.sqrt(sum((a - m) ** 2 for a in v) / (n - 1) / n)
        print(f"{name} q={q} L={L} n={n}: E[T]/L = {m:.4f} +- {se:.4f}   (paper: {pred:.4f})")
