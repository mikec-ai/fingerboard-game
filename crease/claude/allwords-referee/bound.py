"""Pure arithmetic: what all-words.tex actually guarantees at finite n = 2^L.

Parameters exactly as in the tex / allfold.py 'proof' policy:
  L=floor(lg n), s=floor(lg L)+1, C=L^4, P=L-floor(L/floor(sqrt s)), tails>=s^2,
  recursion to the first b0 with (2/3)^b0 <= L^-2, density cut-off L^-2.

For a lane with N indices and minority density 2^-a (1 <= a <= 2 lg L), d=floor(lg(P/a)).
Section 3/4 give (with the O()s made explicit; c = lg(s/(s-1)) + 2 lg(1+2/C)):
  each pairing:   a' <= 2a + c,   lg m' >= lg m - a - lg C - c
  each concentration: loses <= lg(19 s) bits of count, and the potential 2^(d-i) a
                      drops by >= lg(C/(38 s)); potential total <= 2^d (a0 + c)
  => lg|A| >= mu := lg N - a0 - (2^d-1)(a0+c) - d lg C - [#conc * lg(19 s)]
'literal'  keeps the bracket with #conc = floor(2^d (a0+c) / lg(C/(38 s)))      (as in the tex)
'refined'  drops it (referee's observation: a concentration before a pairing lowers the
           bound on all later losses by more than it costs, so the worst case has none)
Offsets guaranteed by the fan argument: r >= 1 + ceil(ceil(ceil(mu)/2)/3).
The code abandons the lane unless r >= s^2, so the guarantee at density 2^-a is:
  mu >= 2 lg C  (so that all intermediate M >= C^2, used in the rounding)  and  r >= s^2.
Where the guarantee fails the only proved cost is one turn per remaining minority site.
"""
import math, sys

lg = math.log2


def params(L):
    s = int(L).bit_length()            # = floor(lg L)+1
    q = math.isqrt(s)
    P = L - L // q
    b0 = 0
    while (2 / 3) ** b0 > 1.0 / (L * L):
        b0 += 1
    return s, q, P, b0


def guaranteed(a, d, lgN, L, s, mode):
    lgC = 4 * lg(L)
    c = lg(s / (s - 1)) + 2 * lg(1 + 2 / L ** 4)
    loss = (2.0 ** d - 1) * (a + c) + d * lgC
    if mode == "literal":
        den = lgC - lg(38 * s)
        if den <= 0:
            return False
        loss += math.floor(2.0 ** d * (a + c) / den) * lg(19 * s)
    mu = lgN - a - loss
    if mu < 2 * lgC:
        return False
    r = 1 + math.ceil(math.ceil(math.ceil(mu) / 2) / 3)
    return r >= s * s


def lane_cost(lgN, L, s, P, mode):
    """sup over starting densities of (proved turns)/N for the minority corrections."""
    amax = 2 * lg(L)
    pieces = []           # (a_lo, a_hi, d, holds) for a ascending
    dtop = int(math.floor(lg(P)))
    for d in range(dtop, 0, -1):
        lo = max(1.0, P / 2.0 ** (d + 1))
        hi = min(amax, P / 2.0 ** d)
        if hi <= lo and not (d == dtop and hi >= 1.0):
            continue
        if d == dtop:
            lo = 1.0
        if guaranteed(hi, d, lgN, L, s, mode):
            pieces.append((lo, hi, d, True))
        elif not guaranteed(lo + 1e-12, d, lgN, L, s, mode):
            pieces.append((lo, hi, d, False))
        else:
            x, y = lo, hi
            for _ in range(80):
                mid = (x + y) / 2
                if guaranteed(mid, d, lgN, L, s, mode):
                    x = mid
                else:
                    y = mid
            pieces.append((lo, x, d, True))
            pieces.append((x, hi, d, False))
    if not pieces or pieces[-1][1] < amax:
        pieces.append((pieces[-1][1] if pieces else 1.0, amax, 0, False))   # d<1: no batch
    worst = 0.0
    i = 0
    factor = 1 + (s + 1) / (s * s)
    while i < len(pieces):
        lo, hi, d, ok = pieces[i]
        if not ok:
            worst = max(worst, 2.0 ** -lo)       # start inside a failing piece: all singles
            i += 1
            continue
        tot = 0.0
        j = i
        while j < len(pieces) and pieces[j][3]:
            l2, h2, d2, _ = pieces[j]
            tot += factor * 2.0 ** -d2 * (2.0 ** -l2 - 2.0 ** -h2)
            j += 1
        tot += 2.0 ** -pieces[j - 1][1]          # what is left when the run of guarantees ends
        worst = max(worst, tot)
        i = j
    return worst, pieces


def total(L, mode):
    s, q, P, b0 = params(L)
    tot = 0.0
    lvl_ok = 0
    for b in range(b0):
        lgN = L - lg(6) - b * lg(3) - 1
        frac = (2 / 3) ** b / 3
        if mode == "ideal":
            z = P / 2.0 ** math.floor(lg(P))
            I = z / 2 + sum((2 ** j * z) * 2.0 ** -(2 ** j * z) for j in range(8))
            w = (1 + (s + 1) / (s * s)) * I / P + 1.0 / (L * L)
        else:
            w, pieces = lane_cost(lgN, L, s, P, mode)
            if all(p[3] for p in pieces if p[2] >= 1):
                lvl_ok += 1
        tot += frac * w
    extras = 4.0 / L ** 4 + (2 / 3) ** b0
    e = b0 + 1 + lg(7 + (L + 2) ** 2 / 2) - L       # lg of (2*2^b0 lanes * (init+clip+margin const))/n
    extras += 2.0 ** e if e > -1000 else 0.0
    return tot + extras, lvl_ok, b0


def fire_thresholds():
    """Necessary conditions for the *code's* proof policy to select one batch."""
    out = {}
    for name in ("any word (sparsest eligible lane)", "lane with minority density 1/2"):
        for L in range(8, 4000):
            s, q, P, b0 = params(L)
            amax = 2 * lg(L)
            if name.startswith("any"):
                ds = [d for d in range(1, 64) if P / 2.0 ** (d + 1) < amax and P / 2.0 ** d >= 1]
                if not ds:
                    continue
                d = min(ds)
            else:
                d = int(math.floor(lg(P)))
                if d < 1:
                    continue
            need = (s * s) * (s * s - 1) // 2 + 1     # final interval must hold s^2 offsets with strictly growing jumps
            if (2 ** L) // 6 >= (L ** 4) ** d * need:
                out[name] = (L, d, s, P)
                break
    return out


if __name__ == "__main__":
    print("== coefficient of the integral (Section 5/6) ==")
    g = lambda x: x * 2.0 ** -x
    G = lambda z: z / 2 + sum(g(2 ** j * z) for j in range(12))
    zs = [1 + k / 100000 for k in range(100001)]
    vals = [G(z) for z in zs]
    print(f"sup_z G = {max(vals):.6f} at z={zs[vals.index(max(vals))]:.5f}; min = {min(vals):.6f} at z={zs[vals.index(min(vals))]:.5f}")
    # direct numerical integral check for a sample P
    for P in (200, 1366, 5000):
        N_ = 400000
        acc = 0.0
        for k in range(N_):
            u = (k + 0.5) / N_ * 0.5
            acc += P * 2.0 ** -math.floor(lg(P / lg(1 / u))) * 0.5 / N_
        z = P / 2 ** math.floor(lg(P))
        print(f"   P={P}: midpoint-rule integral={acc:.5f}  closed form z/2+sum g(2^j z)={G(z):.5f}")
    print()
    print("== when can the code's proof policy select a batch at all (necessary conditions) ==")
    for k, v in fire_thresholds().items():
        print(f"   {k}: first L = {v[0]} (n = 2^{v[0]}), depth d={v[1]}, s={v[2]}, P={v[3]}, cells L^4={v[0]**4}")
    print()
    print("== proved worst-case bound, B(n)/n and B(n) lg n / n ==")
    print(f"{'L=lg n':>12} {'s':>3} {'q':>2} {'P/L':>6} {'b0':>4} | {'literal B/n':>11} {'B lg n/n':>10} {'lvls':>5} | {'refined B/n':>11} {'B lg n/n':>10} {'lvls':>5} | {'if no fallback: B lg n/n':>24}")
    Ls = [16, 20, 30, 64, 128, 256, 300, 512, 1024, 1536, 2048, 3000, 4096, 6000, 8192, 12000, 16384, 32767, 32768, 65536,
          2 ** 18, 2 ** 20, 2 ** 24, 2 ** 30, 2 ** 35, 2 ** 40, 2 ** 48, 2 ** 63, 2 ** 80, 2 ** 99, 2 ** 120]
    for L in Ls:
        s, q, P, b0 = params(L)
        lit, lo1, _ = total(L, "literal")
        ref, lo2, _ = total(L, "refined")
        idl, _, _ = total(L, "ideal")
        name = str(L) if L < 10 ** 7 else f"2^{int(lg(L))}"
        print(f"{name:>12} {s:>3} {q:>2} {P/L:>6.3f} {b0:>4} | {lit:>11.3e} {lit*L:>10.3f} {lo1:>2}/{b0:<3}| {ref:>11.3e} {ref*L:>10.3f} {lo2:>2}/{b0:<3}| {idl*L:>24.3f}")
    print()
    for mode in ("literal", "refined"):
        first = {}
        L = 64
        while L < 2 ** 22 and len(first) < 4:
            t, _, _ = total(L, mode)
            for key, test in (("B < 0.4999 n", t < 0.4999), ("B < 0.45 n", t < 0.45), ("B < 0.25 n", t < 0.25), ("B lg n/n < 4", t * L < 4)):
                if test and key not in first:
                    first[key] = L
            L = L + max(1, L // 200)
        print(f"   {mode}: first L (scan step 0.5%) with " + "; ".join(f"{k}: L={v}" for k, v in first.items()))
        last = {"B >= 0.4999 n": None, "B lg n/n >= 4": None}
        L = 64
        while L < 2 ** 17:
            t, _, _ = total(L, mode)
            if t >= 0.4999:
                last["B >= 0.4999 n"] = L
            if t * L >= 4:
                last["B lg n/n >= 4"] = L
            L = L + max(1, L // 200)
        print(f"   {mode}: last scanned L < 2^17 with " + "; ".join(f"{k}: L={v}" for k, v in last.items()))
