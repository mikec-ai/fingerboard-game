---
type: Research Note
title: Study 019 · Exact prices and counting for reset programs
generated:
  by: openai/codex
  at: '2026-12-14T17:42:38.186Z'
superbee_updated_by: openai/codex
---
# Exact prices for varying batches

[Study 019](../study-019.md) · [Study 018](../study-018.md) · [Previous price analysis](../018/price.md) · [Frozen proof](https://github.com/mikec-ai/fingerboard-game/blob/dc32e06/crease/referee/proof.tex)

## Two finite results

The lower bound uses actual reset programs. The upper bound here uses certified batch records. Both use only integers. See `crease/credits/Price*.lean`.

**Counting.** For every n > 0 let l = floor(log₂ n). Under the exterior rule with at least one straight crossing on each paid turn, some n-bit word requires more than floor((n−1)/(l+4)) turns. The fraction achievable in floor((n−1−l)/(l+4)) turns is strictly below 2/n. This allows old tip contacts, so the conclusions also apply with stricter contact rules.

`PriceReset.lean` proves this for `Crease.Reset.Program` using `crossing_inside` from Geometry. One original crossing label determines the axis from the current frame. Three bits specify side, sense and a reset after the move. Empty phases add no bits. `Lower.encode` covers every productive legal program, including those with multiple choices of label. `Lower.exact_count` bounds any duplicate-free list of full outputs by the geometric sum through degree k at 8n, via the generic enumerator in `PriceLower.lean`. Illegal descriptions and undefined final signs can only enlarge the enumerated list. `Lower.almost_all` and `Lower.worst_case` give the bounds above.

**Pricing.** In `Price.lean`, `Price.cancel` and `Price.rank` identify paths(a,m) with C(a+m,m) and each successive ratio with (a+m)/m. Put a=N−q for q initial interior minority requests. A batch reduces pending requests from m to i=m−b. For either type of batch a common integer potential pays for its h offsets.

    V(m) = paths(a,m)^(J+2B+17) · paths(N,min(m,floor(N/J)))^(2J)
    2^(PJh) · V(i) ≤ V(m)

`Price.spend` uses only failure of the next integer capacity test, the hit range J ≤ j < 2J and b ≥ hj·2^d for colored batches. Binary batches require mJ ≤ N, failed next depth and b ≥ h·2^d. No charge attaches to reuse. Taking the minimum inside the second binomial handles a batch crossing the threshold. `Price.sparse_entropy` proves C(N+t,t) ≤ (16J)^t for t=floor(N/J) by a weighted Pascal recurrence and an integer power inequality. This removes the integral and any special asymptotic argument about tiny t from the charging proof.

## Explicit strip cost

`Price.Run` records the exact residual, offsets and cost of a sequence, with variable h ≥ s², k ≤ 8J² and d ≤ s. Each step costs 1+k+d+h. `Price.Lane` charges the final residual r as singles, requiring rL² ≤ N and 2q ≤ N. The decreasing list of initialization exponents e ≤ L covers N and costs the sum of e+2. At most one clipped endpoint and at most 4 ceil(N/L⁴)+2 margin repairs are charged.

`PriceInit.lean` computes the blocks for every N < 2^(L+1). `init` proves the three lane fields. `disjoint_cover` proves concatenating all computed block intervals gives exactly [0,N) without duplicates. `inside` and `offsets_sorted` supply per-block bounds and separation.

`Price.Tree` adds two lanes at each split and charges all leaves as singles. Children x,y must obey 3(x+y) ≤ 2n+1 and fit with their lanes in n. `split_fits` verifies these inequalities for the actual divisions. With J ≥ 8, L > 0, 256J⁶ ≤ 2^B, 16J ≤ 2^D and depth b satisfying 2^b L² ≤ 3^b, `Price.total` proves the following for the combined turn count F.

    S = s²JP
    A = (s²+1+8J²+s)(J+2B+17+2D)
    SL² F ≤ (AL²+6S)n + 2^b SL²(2((L+1)(L+2)+7)+1)

The inequality is informative for S > 0. Its leading factor after division is A/S + 6/L². Depth selection supplies the next-test interface under its own feasibility assumptions. The geometry, construction of a tree and substitution of the asymptotic schedule are separate proof obligations. Consult the [study record](../study-019.md) for their current status.

## Same model for upper and lower bounds

`PriceHard.lean` proves that every certified turn is productive and that every length-n word is recovered as the restriction of its decoded target. This connects the lower bound directly to the upper bound's `Certified` and `Complete` hypotheses. `Lower.hard_target` gives n ≤ (l+4) cost for every successful program on a common hard target, for each n > 0. For any integer e ≥ 2 with 4e ≤ l, `Lower.hard_ratio` gives (e−1)n ≤ e·l·cost.

The stronger `Lower.almost_ratio` shows that a fraction strictly below 2/n can achieve e·l·cost ≤ (e−1)n, including equality. The calculation reserves l+1 bits by using e(l+4) ≤ (e+1)l and (e+1)(e−1)=e²−1. The spare n/e² bits suffice because l²(l+1) ≤ 16·2^l for l ≥ 8. No further growth assumption on n is required.

## Embedding recursive programs

`Lift.lean` proves `Crease.Credits.lift` for any offset a with 1 ≤ 3+a and 3m+a ≤ n. Embed each axis h as 3h+a, leaving the side and sense unchanged. This preserves cost, exterior legality, existence of a crossing at every turn and absence of old tips there. The embedded program writes the requested word at exactly the sites 3z+a for 1 ≤ z ≤ m, leaving every other incoming sign unchanged. Thus offsets 0 and −2 support the two child programs in `Whole.lean`.

The key observation is that three unit edges whose endpoints are separated by three must point in the same direction. As a result, positions on the sparse grid recover both immediate neighbors of a crossing. The existing `transfer/AffineLift.lean` supports arbitrary strides and tests absence of old tips. The dedicated stride-three lemma also proves the crossing exists at each paid turn and depends on `Script` alone. Generalizing it would be useful if the subdivision changes.

## Reproduction

Use Lean 4.19.0 and `python3 crease/credits/verify.py` for the integrated audit. In an isolated build I checked Geometry, Counts, Potential, Scores, Full, followed by Price, PriceInit, PriceLower, PriceReset, pinned AllPacket, Script, PriceHard and Lift. The 36 printed dependency checks in the five price files and Lift used only standard Lean axioms.
