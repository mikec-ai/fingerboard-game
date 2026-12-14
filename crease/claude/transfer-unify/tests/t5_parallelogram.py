"""T5. The parallelogram-free set of Proposition 12 (exact arithmetic).
Stage n: N intervals [L_i, L_i+l], i=1..N.  p = l/m, l' = p*4^-(N+2); children of I_i: [L_i + j p + p 4^-i, ... + l'], j<m.
Claim: if x_a lies in a child of I_{i_a} (a=1..4) with i_1 != i_2 and i_1 != i_3 then x_1 - x_2 - x_3 + x_4 != 0.
Checked exhaustively by interval arithmetic over all quadruples of children.  Control: offsets p*i/(4N+4) (not Sidon)."""
from fractions import Fraction as Fr
import itertools

def refine(ints, l, m, sidon=True):
    N = len(ints); p = l / m; lp = p * Fr(1, 4 ** (N + 2)); out = []
    for i, Li in enumerate(ints, start=1):
        off = p * Fr(1, 4 ** i) if sidon else p * Fr(i, 4 * N + 4)
        for j in range(m): out.append((Li + j * p + off, i))
    return out, lp

def violations(children, lp):
    bad = tot = 0
    for (a1, i1), (a2, i2), (a3, i3), (a4, i4) in itertools.product(children, repeat=4):
        if i1 != i2 and i1 != i3:
            tot += 1
            s = a1 - a2 - a3 + a4
            bad += (-2 * lp <= s <= 2 * lp)
    return bad, tot

for sidon in (True, False):
    ints = [Fr(0)]; l = Fr(1); rep = []
    for m in (3, 3, 2):
        ch, lp = refine(ints, l, m, sidon)
        # disjointness and nesting
        srt = sorted(a for a, _ in ch)
        assert all(srt[k] + lp < srt[k + 1] for k in range(len(srt) - 1))
        assert all(ints[i - 1] < a and a + lp < ints[i - 1] + l for a, i in ch)
        rep.append(violations(ch, lp))
        ints = [a for a, _ in ch]; l = lp
    print(f"T5 {'Sidon offsets 4^-i' if sidon else 'control: linear offsets'}: (violations, quadruples tested) per stage = {rep}")

# zero-sum-subset remark (Proposition 10(c)): for x1+x4=x2+x3, any two cells b != b' carry a solution with 4 distinct points
b, bp = Fr(0), Fr(7)
x1, x3, x2, x4 = b + Fr(1, 3), b + Fr(2, 3), bp + Fr(1, 5), bp + Fr(1, 5) + Fr(1, 3)
assert x1 - x2 == x3 - x4 and len({x1, x2, x3, x4}) == 4
print("T5 remark: cells {0,7} contain the nontrivial parallelogram", [str(v) for v in (x1, x2, x3, x4)])
