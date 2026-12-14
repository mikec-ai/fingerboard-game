# Sharing one setup across three groups of folds

For 100,000 identical signs, a 32-bend hinge limit and a 256-layer global limit, [the planner](plan.py) uses **9,248 turns**, down 2,202 (19.2%) from the [strictfit](../strictfit.md) witness at 6132651. It uses 574 phases and 225,090 individual bend writes. Its maximum hinge load is 32 and maximum height is 256. The same counts pass on alternating VM. This supplies a feasible program for these targets. The optimum and any physical interpretation remain open.

## Layout

Work on the whole integer line. A left-side fold at h maps x to h + |x−h|. Every hinge must meet straight material, miss all previous tips of the phase and avoid bending any site outside 1 through n. A full reset is free. The last sign written at each site persists. K limits bends on a turn and R limits layers above any open unit interval after any turn.

Fix B = 2ᵈ ≤ K, d ≥ 2. The single-group option uses the original strictfit geometry. For g = 2 or 3, repeat a pitch of m cells ν = B/4 times. Each cell has width w = ⌊n/(mν)⌋ ≥ 3. Use zero-based cell indices within a pitch. Each table row gives one phase per listed base a for each run of offsets.

| g | m | Bases a | Radii in cells |
|--:|--:|:---|:---|
| 2 | 8 | 3, 4 | 1, 3 |
| 3 | 36 | 7, 8, 27, 28 | 1, 3, 7 |
| 3 | 36 | 17, 18 | 1, 5, 15 |

For each g, the indices a ± r over all listed pairs tile the m cells exactly. The radius increments, counting from zero, strictly increase.

Partition offsets 2 through w−1 into increasing runs. A run starting at x ends by 2x−2 and has strictly increasing successive gaps starting above 1. Try the earlier partitions and a variant of the latest-eligible greedy rule that retires full runs immediately. Use the fewest runs found. Process them by **decreasing first offset**. Set c = x−1. Each requested offset y gives a tail distance t = y−c. The first is 1, and the largest T satisfies T ≤ c and T+c < w, hence 2T < w.

1. Use [packet](../allfold.py) for d−1 left-side setup turns. The first material center is aw+c. Use descending independent gaps νmw/2, νmw/4, …, mw (none if ν = 1). The centers are aw+c in every pitch. Setup bends have offset c modulo w.
2. Call the last setup hinge H. For each listed radius r in order, turn at H+rw and then at H+rw+t for each t of the run. Every radius is measured from **the same H**.
3. Recurse separately on the two seed progressions at offsets 0 and 1 and the clipped end. A scaled phase preserves incidence because reflection about any site on the progression preserves both that progression and its complement. Use the target sign at each global hinge. Reflections about integer hinges preserve parity.

## Why the peaks can coexist

Use coordinates relative to H. By the separated packet geometry, immediately after setup the strip lies to the right of 0. Height is at most B/2, with exactly B/2 straight branches throughout (0, mw/2). Indeed the half-gaps exceed the sums of smaller half-gaps by mw/2, and the ν centers each contribute a reversed left branch and a forward right branch there.

Write zⱼ = rⱼw and z₀ = 0. When the jth radius starts, both sides of zⱼ within distance w still belong to this untouched band. The outer edge zⱼ+w never exceeds mw/2. For the inner edge, the preceding radius turn moved only material from [zⱼ₋₂, zⱼ₋₁] or a subset, landing by 2zⱼ₋₁−zⱼ₋₂ ≤ zⱼ−w. Its tails landed by zⱼ₋₁+2T < zⱼ−w. These landing bounds increase with the radii, so earlier changes are clear as well. For the first radius use z₁ ≥ w directly.

The new radius turn therefore sees B/2 straight crossings. Near this hinge, B undisturbed branches now extend to the right. Each tail meets B straight crossings because its jump strictly exceeds the previous jump, clearing the previous landing. In each pitch, the two cells a ± r have forward bends at c+t and reversed bends at c−t. This follows by composing the setup branches with the reflection at the radius. The negative branch reverses again on its way to the forward write in cell a−r. All setup, radius and mirror bends have valid offsets strictly below x. Later runs cannot disturb a solved offset.

A radius turn adds at most B/2 layers at any inherited peak because its stationary side is untouched. Its tails move material entirely within distance w of that radius. There the starting height is B. Each tail adds at most B to the local peak because the earlier tail landings have cleared the stationary side. Thus for at most u tails per group the whole phase has height at most

    (1 + u)B + (g−1)B/2.

The code conservatively rounds R down to a multiple of B before applying this test. A per-group test alone fails. With B = 32, pitch 4,000, radii 200, 600, 1,400 and seven triangular tails per group, a peak of 256 at the first group grows to **288**. Equal radius jumps can also hit an old tip. Both failures are in the tests.

## Costs and checks

A dynamic program compares these options, dyadic loads and singleton fallback by length, including both seed columns and the end. For grouped layouts, each phase costs d−1+g+gu turns for a run of length u. At the primary setting, B = 32, g = 3, w = 347 and ν = 8. The 65 runs of at most six tails cover 345 offsets. The main cost is 6 × (65 × 7 + 345 × 3) = 8,940. Two seed columns of length 288 and the end of length 64 add 308.

[Full results](plan.csv) are development cases with n = 100,000 and K = 32. The first four cost columns cumulatively admit earlier retirement, pairs and triples. The last three describe the final program.

| R | strictfit | retire | pairs | triples | writes | hinge | peak |
|--:|--:|--:|--:|--:|--:|--:|--:|
| 32 | 50638 | 50020 | 50020 | 45940 | 262528 | 16 | 32 |
| 64 | 29776 | 29216 | 28186 | 25208 | 264992 | 16 | 64 |
| 96 | 22280 | 21940 | 20416 | 19088 | 233372 | 16 | 96 |
| 128 | 17180 | 16750 | 15760 | 13826 | 266292 | 32 | 128 |
| 256 | 11450 | 10860 | 9580 | 9248 | 225090 | 32 | 256 |
| 512 | 9040 | 8600 | 7948 | 7948 | 212338 | 32 | 482 |
| 1024 | 7990 | 7840 | 7600 | 7600 | 209612 | 32 | 930 |

The final planner uses 2,750 and 344 more writes than strictfit at R = 32 and 64 respectively. Allowing triples adds no savings at 512 and 1,024. At 256, selecting the pair policy instead saves 30 layers but costs 332 extra turns.

Run from this directory with Python 3.10+.

```sh
python3 -B plan-check.py
python3 -B plan-check.py --full | diff -u plan.csv -
```

[Checks](plan-check.py) cover 2,305 signed replays, 1,440 partitions, both layout tilings, negative controls and all 28 table programs. Each program goes to the [material path](../all-audit.py), [profile](../load-check.py) and [inverse](../inverse.py) checks. Baseline counts and compact JSON SHA-256 must match the [frozen file](../strictfit-stacks.csv).

## Architecture

The only planner dependencies are packet construction and the baseline partitioner. Length alone keys a subproblem because stride, translation and choice of period-two word preserve the feasible geometries. The caches live inside one call with fixed caps. All checks receive ordinary triples. The new retirement rule closely follows strictfit's heap loop. Keep the comparison source frozen until integration, then consider adding an optional limit to its greedy helper under the digest regressions. The separate tree construction and this planner share a geometric observation about untouched bands. Their spacing, branching and requested outputs differ. A shared scheduler would need a second planner that consumes the same layout contract.
