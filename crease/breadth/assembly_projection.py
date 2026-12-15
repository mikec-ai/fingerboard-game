"""Separate finite check of the lane deletion lemma in Price.tex.

Each mask marks positions in order, with position zero the least significant
bit. Test every full ordered tree, not only the ones giving minimum cost.
No grammar compiler, depth solver, or source model is used.
"""
from functools import lru_cache

N = 8
ROOT = (1 << N) - 1
LANES = tuple(sum(3 << (2*i) for i in range(4) if group >> i & 1)
              for group in range(1, 16))


@lru_cache(None)
def splits(start, stop):
    if start + 1 == stop:
        return ((),)
    trees = []
    for middle in range(start+1, stop):
        a = (1 << middle) - (1 << start)
        b = (1 << stop) - (1 << middle)
        for l in splits(start, middle):
            for r in splits(middle, stop):
                trees.append(((a, b),) + l + r)
    return tuple(trees)


def check(ok):
    if not ok:
        raise AssertionError("lane deletion failed")


@lru_cache(None)
def projections(heavy):
    # An over-budget gate is never reused. Its two children are still
    # separate whenever both subtrees meet the selected lane positions.
    internal = {a | b for a, b in heavy}
    pieces = [child for pair in heavy for child in pair if child not in internal]
    if not heavy:
        pieces = [ROOT]
    check(len(pieces) == len(heavy) + 1)
    out = []
    for requested in LANES:
        kept = sum(leaf for leaf in pieces if leaf & requested)
        deleted = sum(not (leaf & requested) for leaf in pieces)
        remaining = sum(bool(a & requested) and bool(b & requested)
                        for a, b in heavy)
        check(remaining == len(heavy) - deleted)
        check(kept & requested == requested)
        boundaries = ((requested ^ (requested >> 1)) & (ROOT >> 1)).bit_count()
        out.append((requested, kept ^ requested, deleted, boundaries))
    return tuple(out)


def main():
    total = reduced = no_spill_failure = 0
    trees = splits(0, N)
    check(len(trees) == 429)
    for cap in (1, 2):
        for ones in range(ROOT+1):
            for tree in trees:
                heavy = tuple((a, b) for a, b in tree if ((a | b) & ones).bit_count() > cap)
                for want, extra, deleted, crossings in projections(heavy):
                    unseen_ones = (ones & ~want).bit_count()
                    spill = (ones & extra).bit_count()
                    check(spill <= cap * crossings)
                    check(unseen_ones <= cap * deleted + spill)
                    total += 1
                    reduced += deleted > 0
                    no_spill_failure += unseen_ones > cap * deleted
    print(total, "projections checked,", reduced, "delete at least one gate")
    print(no_spill_failure, "fail if all boundary spill is ignored")
    check(no_spill_failure > 0)


if __name__ == "__main__":
    main()
