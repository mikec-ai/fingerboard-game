# How much of the answer must the machine write?

The output contract changes the result. [Strict.lean](Strict.lean) proves a direct bound for every original site. [Code.lean](Code.lean) proves a general transfer to a machine that either writes representatives or stores their indices. Both use Study 019, the complete-reset semantics and the finite [Hamming distance](../stack/readout/Lossy.lean). The Hamming argument itself uses only binary lists.

## Full output on the original sites

For every integer e ≥ 2, every sufficiently large n and **every** prefix length 0 ≤ m ≤ n, `Crease.Approx.strict_upper` takes any n-bit target x to a complete, certified n-site program p writing y from arbitrary starting memory, with

    2 distance(x,y) ≤ n − m
    e floor(log₂ n) cost(p) ≤ e m + 5 n.

The threshold `cutoff e` depends only on e. Put m = n − 2r to tolerate r errors, for 2r ≤ n. The leading upper coefficient is at most 1 − 2D at error fraction D. For example, allowing one error per seven sites in aggregate gives 5/7. The theorem places no separate cap on the number of errors per block. `grid_lossy` proves the same bound in shared integer cells on all n sites via [Grid.lean](../stack/readout/Grid.lean). Positive and negative signs are strict. There is no bound here on bit precision, physical thickness or training cost.

1. Write the majority sign of the suffix across the whole strip. To write a uniform sign cheaply, `first_layer` uses the existing initializer on two lanes of spacing six and handles up to four edge sites directly. The initialized residue 2 modulo 3 is now correct. Recurse on the two remaining residue classes with Study 019's strict lift. The lift preserves the completed sites.
2. With L = floor(log₂ n) and f = 2((L+1)(L+2)+7)+1, `background` gives a price B satisfying 3^h(B+f) ≤ 2^h(n+3^h f) at any integer depth h ≥ 0. The extra unit in f covers rounding in the subproblem lengths. The proof chooses h = 4(floor(log₂ L)+1) for large n, so e L B ≤ 2n.
3. Rewrite the exact prefix using the cheaper of the available exact constructions. A program legal on m sites leaves the suffix untouched. The suffix-majority rule spends at most half the suffix length in errors. For tiny prefixes direct writes suffice. For the rest, `large_prefix` transfers the logarithm from m to n and Study 019 gives e L A ≤ (e+3)m for the prefix price A. This proves the uniform bound. `tradeoff` also applies below the very large asymptotic threshold.

The direct construction is weaker than the earlier [hand argument](../stack/readout/distortion.md) at intermediate distortion. It avoids the interleaved tuple lemma. At D = 1/2 the leading coefficient is zero, and the zero-cost conclusion applies only after normalization.

## Representatives and compressed storage

With m blocks of k bits and b residual bits, `choose_blocks` replaces each block by a radius-r representative, retains the tail exactly and certifies at most mr errors. The `Layout` may rearrange the long word if it preserves length and distance and is onto at that length. Use `straight` for consecutive blocks. A layout intended for a universal guarantee must be fixed before the target. A variable layout would need separate accounting.

* **Full output.** `transfer` works for any correctness and price predicate P. The required writer must establish P on every concatenation of representatives and residual bits under the layout. `strict_from_writer` makes this a concrete certified n-site synthesis obligation with a budget T including every turn. A generic exact writer suffices at the old cost. To derive the sharp lossy coefficient one still needs an improved price on **this restricted class**. The strict upper theorem above takes a separate route.
* **Short storage.** For a book of size at most 2^d, `reduce` packs the representatives into m d + b bits. The fixed `unpack` uses little-endian addresses and appends the residual bits. `stored` invokes the exact writer on the short strip. The caller reads a fixed table entry per block. This counts the cost of producing the short strip. It excludes decoder work and does not print the expanded word on the long strip.
* **Uniform choice.** `universal` combines [Cover.lean](Cover.lean) with storage under the sufficient condition 2(k+1)2^k ≤ 2^d V(k,r). The book precedes all targets. [Engine.lean](Engine.lean) uses `reduce` without tying a second exact device to the fold semantics.
* **Seven bits.** `seven_cover` checks the Hamming parity construction on all 128 inputs by kernel reduction. `seven_tight` proves any radius-one cover needs at least 16 entries. `seven_stored` writes 4m+b bits to represent 7m+b with at most m errors. At b = 0 the rate is 4/7 before the cost of reading. A 4/7 **full-output** coefficient via this code would require a matching writer of its 16 representatives.

The two routes share the same distance, exact compiler, and charge for boundary sites. Keeping the layout separate from `InBook` lets a geometry proof choose its partition without changing the cover argument. No additional device abstraction is needed for the strict lift or the independent classifier compiler.

## Checks

From this directory with Lean 4.19.0 objects through `Grid`, `Lossy` and `Cover` on LEAN_PATH, the following checks both files and prints the axiom dependencies. The printed theorems use only a subset of `propext`, `Classical.choice`, `Quot.sound`.

```sh
set -e
build=$(mktemp -d)
export LEAN_PATH="$build:$LEAN_PATH"
for file in Code Strict
do
  lean +leanprover/lean4:v4.19.0 -o "$build/$file.olean" "$file.lean"
done
```

An independent zero-syndrome test, 98,305 target and prefix pairs and 509 checks of the two-lane arithmetic give `16 98305 509`. These checks cover the combinatorics. Legality and complete output follow from the Lean proof.

```python
from itertools import product

def bits(k):
    return product((0, 1), repeat=k)

def syndrome(x):
    h = 0
    for i, bit in enumerate(x, start=1):
        if bit:
            h ^= i
    return h

centers = [x for x in bits(7) if syndrome(x) == 0]
assert len(centers) == 16
assert len({(x[2], x[4], x[5], x[6]) for x in centers}) == 16
for x in bits(7):
    assert sum(sum(a != b for a, b in zip(x, y)) <= 1 for y in centers) == 1

cases = 0
for n in range(13):
    for x in bits(n):
        for m in range(n + 1):
            ones = sum(x[m:])
            assert 2 * min(ones, n - m - ones) <= n - m
            cases += 1

for n in range(4, 513):
    lane = set()
    for a, size in ((2, n // 6), (5, (n - 3) // 6)):
        assert a + 6 * (size - 1) + 4 <= n
        lane.update(a + 6 * j for j in range(size))
    assert lane | {i for i in range(n - 3, n + 1) if i % 3 == 2} == set(range(2, n + 1, 3))
    assert 3 * (n // 3 + (n + 2) // 3) <= 2 * n + 1

print(len(centers), cases, 513 - 4)
```
