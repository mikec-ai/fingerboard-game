---
type: Research Note
title: Study 018 · Surviving mass and the shortest window
generated:
  by: openai/codex
  at: '2026-12-14T17:08:52.722Z'
superbee_updated_by: openai/codex
---
# Surviving mass and the shortest window

[Signals draft](../signals/all.md) · [Frozen argument](https://github.com/mikec-ai/fingerboard-game/blob/345f0e377b729ca39ffd2ac99aefe4f2331d1237/crease/signals/all-words.tex) · [Recipe](../project.md)

## Referee verdict

I found no blocking error in Sections 3–4 of 345f0e3. The proof below replaces the first-drop argument by one invariant with explicit constants. It also checks a simpler alternative proposed by the Study 018 lead. Neither calculation establishes optimality, physical legality, or the rest of the universal claim independently. All bounds here are hand proofs. Logarithms are binary.

## A potential that already pays for concentration

Write M for the current interval's number of integer positions, m for the current number of bases and r for the number of pairings still required. At every prefix use

    a = lg(M/m)
    V = lg M − 2^r a = lg m − (2^r−1) a ≤ lg m.

Initially V ≥ lg N − P by the choice of d. Let C=L⁴ and use a general neighborhood cutoff m/K. The frozen internal draft uses K=s. Assume M≥C², C≥(38K)², K≥64, r≥1. Put w=ceil(M/C).

- If the neighborhood exceeds m/K, the fullest cell has more than m/(19K) bases. Its padded width is at most 2M/C, even when the final cell was clipped. Thus a decreases by at least lg(C/(38K)), and V changes by at least −lg C + 2 lg(C/(38K)) ≥ 0. No separate count of such operations is needed.
- Otherwise at most M+w signed differences account for v(m−near) pairs. This uses the short source interval and the full destination interval. Counting differences over two independent length-M intervals would lose a factor approaching two. Here v≥m/C and the number of matches is at least v(m−near)/(M+w). The new density is at least the old density squared times (1−1/K)/((1+C/M)(1+w/M)). Hence a′≤2a+3/K, since lg(1+x)≤2x for x≥0 and 2/(K−1)+6/C≤3/K. Consequently V′≥V−lg C−2^(r−1)·3/K.

There are at most s pairings with 2^d≤L. Every prefix thus satisfies V≥lg N−P−4s²−3L/K. The current width strictly shrinks whenever an operation runs.

For the initial lane, the recursion depth b₀≤4s follows from (2/3)^4<1/4. At depth b, the local length is at least n/3^b−1 from integer rounding, and after removing a clipped endpoint N≥n/(6·3^b)−3. In particular lg N≥L−8s−4 for s≥12. For the frozen K=s, P=L−floor(L/floor(√s)), and s≥64, each prefix satisfies

    V ≥ L/√s − 3L/s − 4s² − 8s − 5 ≥ L/(2√s) > 6s².

For the second inequality use 3/√s≤3/8 and 4s²+8s+5≤2^(s−1)/(8√s) for s≥64, immediate at 64 and then by growth. This bound already holds at the start. As lg M≥lg m≥V>8s≥lg(C²), the hypotheses needed for the next step follow inductively. Therefore no early exit is possible and all d pairings occur.

For a separate variant take K=L and P=L−12s², s≥12. We have P≥4s, hence d≥1 whenever the search applies. The same bound gives V≥8s²−8s−7>6s². The discarded budget is only O((lg L)²). This is a sufficient finite threshold, still enormous. It does not describe the frozen Python parameters.

## Alignment, clipping and enough offsets

For a signed difference h, keep the smaller original endpoint x+min(0,h) for each match x,x+h. Translate the interval origin by the same amount. Relative origins can be negative when a cell straddles the clipped boundary. Only actual survivors propagate, so padding cannot create points. Each future survivor plus any subset of future shifts is an actual survivor of this step. This proves nesting for the points even when the padded intervals themselves are not nested. The two translated copies are disjoint since the gap is at least 8w. Induction gives distinct addresses for all bases and subset choices. If allowing extra pairs at an early stopping shift, their first endpoint must still lie in J.

At each median-of-span bisection the kept count is at least half and the integer span (maximum minus minimum) at most half. More than 6s² bits of count therefore give over 6s² discarded extremes and over 3s² on one side. Their distances from the final pivot rise by a factor of at least four every three same-side candidates in reverse order. The first jump is legal since it is at least six after scaling. From any accepted positive distance the third subsequent candidate has jump greater than its predecessor if the two intervening candidates failed. Thus at least s² positive jumps are available, in addition to the pivot.

## Independent check of the proposed shortest-window alternative

Let k=ceil(m/C), J the shortest integer interval containing k points and w its number of positions. The fixed partition gives w≤ceil(M/C). Any w-window with k+1 points would contain k points after dropping its last integer, contradicting minimality. For J=[a,a+w−1], at most 17k points lie in [a−8w,a+9w−1]. Count pairs from J to points outside this neighborhood. Some shift of magnitude ≥8w has at least k(m−17k)/(M+w) matches.

When m≥C, M≥C² and C>37, k≤2m/C and w/M≤2/C. Thus m′≥(1−36/C)m²/(CM) and m′/w≥(1−37/C)(m/M)². For the potential use the two bounds directly in V=lg m−(2^r−1)a. Since both multiplicative losses cost at most 80/C bits for C≥128, V′≥V−lg C−2^(r−1)·80/C. This handles arbitrarily short windows. It would be invalid simply to deduct lg C as the width loss when w is much smaller than M/C. The same initial argument with P=L−12s² and s≥12 works since 80L/C<1. No concentration step remains.

**Control.** At M=4096, C=64, the 128 legal interior sites {129} ∪ {192,…,318} give k=2. The first two points occupy 64 positions, satisfying the width upper bound. No shift ≥512 exists there. A shortest window has width two and has distant partners. Choosing any interval which happens to meet the width upper bound fails.

## Reproduction

Run `python3 -B crease/referee/density.py` on the research-lab branch. This stand-alone checker uses integer sets, histograms and rational powers of the potential. It imports neither implementation nor reference verifier.

- The frozen-rule checks exercise all 4,095 nonempty subsets of a 12-site grid, one dense set and a deliberate three-step path. Totals include 432 clipped winning cells, 1,042 concentrations, 18,233 negative and 29,933 positive qualifying shifts. Of these shifts 1,748 require left padding, and 773 have a threshold above one. The path concentrates, pairs twice with negative shifts, and recovers 324599, 324850, 330671 and 330922. Keeping the upper endpoint or silently clamping the negative local origin breaks membership.
- For the alternative, all shortest intervals on another 12-site grid at five cell counts and selected larger tests gave 68,976 intervals and 303,303 maximizing shifts. The larger tests check both mass inequalities. Separate scalar boundary checks cover the two ends of each L bin through s=512.
- The small set tests deliberately rescale parameters to challenge local arithmetic. They do not exercise the full asymptotic construction at its sufficient threshold. No independently replayed fold sequence or Lean certificate is claimed by this note.

## Separate experiment · more than a power of two

The explorer and lead proposed aligning k balanced pairs of addresses together before the binary search. I checked the existence and selection of the k radii, independently of whether such a pattern is geometrically realizable as a strict fold. The arithmetic below does not modify the frozen proof.

Let t=floor(s^(3/4)), Wⱼ=floor(N/t^(2j)) for 1≤j≤t. Draw a uniform j then set r=|U−V| for independent uniform integers U,V in [1,Wⱼ]. Define A(c)=Pr[c−r and c+r both belong to S]. Evaluate c over the whole lane, including sites outside S. Write δ=|S|/N. For each fixed width W define p(x)=Pr[x+2U belongs to S] on the integers. For fixed U,V change variables x=c−U−V. Both endpoints of a successful pair imply their midpoint c lies in [0,N−1]. Consequently

    sum over c of A(c) conditional on W = sum over x of p(x)²
      ≥ |S|²/(N+2W).

The inequality uses Cauchy, since the p sum to |S| on at most N+2W indices. Jensen over c now gives average A(c)^k ≥ δ^(2k)/(1+2/t²)^k.

At step i=0,…,k−1, retain the eligible centers from previous selections. Their current potential is the sum of A(c)^(k−i) divided by N. The expected next potential equals this quantity for the original draw law. Exclude used scales and r<Wⱼ/t. Those events have total probability at most i/t+3/t since Pr[|U−V|<W/t]≤2/t+1/W and W≥t for sufficiently large n. Every next potential is at most one. Choosing an allowed pair (j,r) that maximizes the next potential loses at most this excluded probability. Keep A fixed throughout. Exact integer scores use common denominator D=t times the product of the Wⱼ². Raising to the kth power needs O(kt lg N) bits, so direct scans are polynomial.

For K=floor(√lg s), K≤k≤2K and δ≥1/K, the final density of centers is at least

    δ^(2k) / (1+2/t²)^k − [k(k−1)/2+3k]/t
      ≥ δ^(2k) · (1 − o(1/√s)).

Indeed k² K^(2k)=s^o(1). Distinct selected scales give a radius ratio at least t, and the smallest allowed radius is at least Wₜ/t = N·L^(−o(1)), much larger than N/L. Localize centers once to a fullest cell of width ceil(N/C), costing at most a factor 1+C/N in density. Its log width is at least L−12s−4. The 2k address translates of the selected centers are disjoint because their spacing dominates this width.

For 2k·2^d lg(1/δ)≤P, the new V starts at least L−12s−4−P−o(L/√s). The same pairing bound then supplies more than 6s² log mass with the **original** P. The alternative P=L−12s² above has less slack and this argument does not justify it for this extension. At low density δ<1/K one must switch to a separately priced method.

The independent `moment_trial` in density.py uses integer-midpoint enumeration of endpoint pairs, exact weights and an explicit conditional potential check at each choice. Trial widths (2,32,512) with minimum radius W/2, three choices and N=1,601 include a set of all even sites. The selected radii 1,17,257 left 544 centers, every one odd. Restricting centers to S would erase them. Conversely at N=64, S consisting of residues 0 and 1 modulo four, and W=2, excluding r=0 leaves no centers at all. Thus the loss term cannot simply be dropped at small sizes. These tests deliberately rescale widths. They check selection, not fold validity.
