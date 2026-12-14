# Strict folds for constant and alternating words

At 100,000 sites and at most 32 straight bends per turn, [the planner](strictfit.py) uses **7,800 turns**, down from 16,716 for [the earlier strict selector](CAPS.md). Both reopen completely between phases at zero cost. The new program reaches 1,280 layers somewhere on the strip. A separate limit of 256 layers increases the cost to 11,450 turns. These are feasible programs. The optimum remains open.

The model is the entire integer line, whole-side folds at integer hinges and a final sign at every site 1 through n. A fresh crossing writes a sign according to its orientation. Any old tip on the hinge or any bend outside the target invalidates the phase. The last sign survives each reset. Count paid turns. This calculation says nothing about material clearance, wear or speed.

## Why a 6,406-turn comparison needs different rules

In the provisional carried-tip example for 100,000 identical signs and K = 32, the first seven hinges are 52,049, 77,049, 89,549, 95,799, 98,924, 98,925 and 98,926. Each turn moves the left side. The first six bend 1, 2, 4, 8, 16 and 32 straight layers. Turn six reflects the previous tip at 98,924 to 98,926. Turn seven lands on that tip. [The inverse checker](inverse.py) rejects this prefix regardless of sign. The reference count describes an earlier snapshot under looser rules. All paired improvements below compare strict programs with strict programs.

## From cells to strict phases

The starting idea comes from Claude's carried-tip cell scheduling work. Its unit-spaced consecutive hinges can hit old tips. Replace consecutive rolls with interlaced sequences of **strictly increasing jumps**. The whole-side geometry here uses the existing [packet](allfold.py) and the [strict separated-phase lemma](all-words.tex).

Choose B = 2ᵇ ≤ K with b ≥ 2. Lay out B cells of width P = ⌊n/B⌋ ≥ 3 and keep the short end for separate work. Number offsets from 0 in each cell. Partition 2 through P−1 into increasing runs. Each run starting at x must end at or before 2x−2. Its successive gaps must strictly increase, starting above 1.

Process runs in **decreasing order of their first offsets**. For each run set c = x−1. Make one phase for the even cells and one for the odd cells. In each phase set centers at offset c in the chosen cells and use world turns moving the left side. The centers have spacing 2P. For each y in the run the corresponding tail is at distance y−c to the right of the last center.

* Setup takes b turns with loads 1, 2, …, B/2. The independent center gaps in packet order are BP/2, BP/4, …, 2P. Every half-gap exceeds the sum of the smaller half-gaps by P, strictly above the largest tail distance. All setup bends are at offset c in cells of either parity.
* Each tail sees B crossings, a forward bend at y and a reversed one at 2c−y in each selected cell. In particular, the mirror offset is between 0 and x−2 inclusive. The first jump is 1. Each later jump clears the preceding landing because the jump lengths strictly increase. These inequalities give the separated-phase hypotheses, including the two outer cells.
* A run can disturb only offsets smaller than its first and its own requests. No later run can disturb it. The remaining seed columns 0 and 1 are solved independently as progressions of step P. An affine rescaling of hinges preserves incidence and the moving side. Reflections about points of the progression preserve its complement. The short end is disjoint. For an alternating target every integer reflection preserves parity, so choosing the requested face at each global hinge gives the correct forward signs.

For example, at width 14 one run is 8, 10, 13. The center is 7. Its mirror writes at 6, 4, 1 are all repaired later. Splitting after 10 requires moving the 13 run ahead of 12 and 9. Keeping it beside 8, 10 spoils site 12 on the 112-site regression.

## A guaranteed partition

Write Tⱼ = j(j+1)/2. For each dyadic r ≥ 2, start a stage at Aᵣ = 1 + r(r+2)/2. Use A₁ = 2. Stop just before A₂ᵣ or P, whichever comes first. The r=1 stage uses singletons. In each other stage intersect the interval with all translates by multiples of r of

    T₁, T₂, …, Tᵣ₋₁, Tᵣ + r/2.

These are complete representatives modulo r. For 0 ≤ i < j < r the factors j−i and i+j+1 in twice the triangular difference have opposite parity and both are less than 2r. Thus the product cannot be divisible by 2r. The last displayed entry replaces T₀ with the same residue zero. This replacement avoids an initial tied unit gap. The resulting gaps increase strictly from at least two, and clipping retains a contiguous subsequence. The full span is Aᵣ−2, so every run beginning at x ends by 2x−2. A stage of length O(r²) meets O(r) translates. The geometric sum gives O(√P) runs.

The executable also tries the previous modulus within a stage, and a greedy partition over the full width. At each offset the greedy rule appends to the most recently used run satisfying the gap and endpoint bounds, starting a new run if necessary. Choose the partition with fewer runs. With J runs the core price is exactly 2(P−2) + 2bJ. The compiler compares dyadic cell counts and singletons, recursively pricing the two seed columns and the remainder. This minimizes over its candidates only.

**Written consequence for the hinge cap alone.** The [Study 017 strict construction](https://github.com/mikec-ai/fingerboard-game/tree/7a16d17bc4947d787af4f253b10ca85c4164d29e/crease/strict) gives O(log²(B+1)) turns per seed column or end of length ≤ B. It automatically respects the hinge cap because only those B sites can bend. Substituting this mathematical option gives

    2n/B + O(log B · √(n/B) + log²(B+1)).

The measured implementation uses recursive cell plans in place of Study 017. Taking B = K for dyadic K ≥ 4 matches the [2n/K lower bound](CAPS.md) to leading order whenever n/K grows faster than log² K. For general K choose a dyadic B within a factor of two of min(K, n/3) when possible. Singletons cover the small cases. The product term is bounded by the sum of the squares. Together with the uncapped lower bound from Study 017 and n/K, this gives order Θ(n/K + log²(n+1)) for these targets. This deduction uses the written Study 017 result and has no new machine proof.

## Global stack option

For a global limit R ≥ 2 also require 2B ≤ R. Split each run after every ⌊R/B⌋−1 tails and sort **all** pieces by first offset again. Each piece satisfies the same gap and endpoint bounds with its new center. Setup at most doubles height b times. Before each tail the stationary side has height at most B because all earlier tail landings lie strictly on the moving side. The new peak is therefore at most the preceding peak plus B. A phase with u tails stays at or below (u+1)B layers. Apply the same restriction recursively. A singleton needs only two layers.

## Replay

[Paired results](strictfit.csv) use the auto policy at revision f19af7a as the baseline. All 32 rows improved on paid turns. Uniform and alternating cases have identical counts and distinct signs. The columns below use K = 4, 8, 16, 32 in that order.

| Sites | Baseline turns | New turns | New peak layers |
|---:|---|---|---|
| 1,000 | 788 / 626 / 530 / 472 | 652 / 418 / 296 / 250 | 52 / 80 / 112 / 160 |
| 10,000 | 6,610 / 4,544 / 3,364 / 2,782 | 5,528 / 3,052 / 1,766 / 1,110 | 144 / 200 / 320 / 448 |
| 65,536 | 38,746 / 23,586 / 15,683 / 11,320 | 34,244 / 17,890 / 9,580 / 5,326 | 320 / 480 / 736 / 1,056 |
| 100,000 | 58,402 / 35,196 / 22,870 / 16,716 | 51,856 / 26,896 / 14,256 / 7,800 | 516 / 592 / 928 / 1,280 |

At 100,000 and K = 4, writes rise from 197,238 to 202,770 and peak layers rise from 260 to 516. At K = 32, writes fall from 209,858 to 209,174 and layers fall from 1,474 to 1,280. [Stack-limited runs](strictfit-stacks.csv) show the separate tradeoff. At 127 uniform sites the baseline wins 109 to 117 at K = 7, loses 94 to 91 at K = 8 and 15, and wins 83 to 89 at K = 16. The planner is an optional specialist.

Run from this directory with Python 3.10+.

```sh
python3 -B strictfit-check.py
python3 -B strictfit-check.py --full | diff -u strictfit.csv -
python3 -B strictfit-check.py --stacks | diff -u strictfit-stacks.csv -
```

[Checks](strictfit-check.py) include 5,160 small replays, 1,037 partition widths, tied-jump and split-order failures, signed corruption and stack thresholds. The [material-path oracle](all-audit.py) and [layer profiler](load-check.py) receive only actual triples. SHA-256 uses compact JSON of the new program. These are development and regression cases, without timing or external priority claims.
