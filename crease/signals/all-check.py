"""Check the dyadic cost certificate and small combinatorial subroutines."""

from itertools import accumulate
from pathlib import Path
from runpy import run_path

from allfold import cube_depth, fan, localize, packet


# Exact thousandth ceiling of (k/4)*2^(-k/4) using fourth powers.
def upper(k):
    m = 0
    while (4 * m) ** 4 * 2**k < (1000 * k) ** 4:
        m += 1
    return m


def main():
    amounts = [125 * k + sum(upper(k << i) for i in range(4)) for k in range(4, 9)]
    assert amounts == [1782, 1760, 1753, 1762, 1783]
    # 1.783 + interpolation error + residual tail < 1.792.
    assert 1783 * 128 + 1000 + 32 < 1792 * 128
    print("Dyadic price upper bounds (thousandths)", amounts)
    tested = paired = depths = 0
    for n in range(1, 17):
        for b in range(1, 1 << n):
            idx, side = fan(b)
            assert all((b >> i) & 1 for i in idx)
            shift = 2 if side == 1 else 1
            ts = [shift + side * 6 * (idx[0] - i) for i in idx]
            jumps = [t - p for t, p in zip(ts, [0] + ts)]
            assert jumps[0] > 0 and all(x < y for x, y in zip(jumps, jumps[1:]))
            assert len(idx) >= max(1, (b.bit_count().bit_length() - 1) // 6)
            tested += 1
            result = localize(b, n, 1, 24, 6)
            if result is not None:
                pos, mask, (gap,) = result
                total = (mask | (mask << gap)) << pos
                assert total & b == total and total.bit_count() == 2 * mask.bit_count()
                paired += 1
    for n in range(2, 130):
        for m in range(1, n // 2 + 1):
            for P in range(1, 51):
                d = cube_depth(n, m, P)
                assert d == 0 or n ** (1 << d) <= m ** (1 << d) << P
                assert n ** (2 << d) > m ** (2 << d) << P
                depths += 1
    print("Fans, one-shift intersections, depth choices", tested, paired, depths)
    apply = run_path(str(Path(__file__).with_name("all-audit.py")))["_apply"]
    p = packet(25, [96, 48], [2, 8, 20], 1, "V")
    assert [x for x, _, _ in p] == [97, 49, 25, 23, 17, 5]
    centers = [25, 73, 121, 169]
    stamps = [(97,), (49, 145), tuple(centers)]
    for t in (2, 8, 20):
        stamps.append(tuple(sorted(v for c in centers for v in (c - t, c + t))))
    for i, sites in enumerate(accumulate(stamps), 1):
        sign, turns, writes = apply(191, [p[:i]])
        assert {j + 1 for j, c in enumerate(sign) if c != "?"} == set(sites)
        assert (turns, writes) == (i, len(sites))
        if i >= 4:
            for c in centers:
                for t in (2, 8, 20)[: i - 3]:
                    assert sign[c - t - 1] == "V" and sign[c + t - 1] == "M"
    print("Six-turn illustration replayed, all prefixes correct")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without -O")
    main()
