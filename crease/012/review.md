---
type: Project Plan
title: Study 012 · Shortest mixed turns and binary overpartitions
generated:
  by: openai/codex
  at: '2026-12-14T03:33:21.901Z'
superbee_updated_by: openai/codex
---
# Study 012 · Shortest mixed turns and binary overpartitions

[Study](../study-012.md) · [Previous review](../011/review.md) · [Earlier shortest-program search](../009/prior.md) · [Recipe](../project.md)

14 December 2026. Internal adversarial review of the model and priority claim. The question is whether **at most k** all-layer turns suffice on a 1D strip with N positive-width panels. All N−1 interior hinges must eventually bend. Some have a prescribed mountain or valley sense, the rest are free. No unfolding, splitting a stack at a turn, extra bends, final order, thickness or motion-clearance condition.

**Assessment.** The strongest case for a contribution is the precise correspondence between near-halving histories and a classical counting problem, together with propagation of partial signs on those histories. The basic lower bound, a free unit-strip construction, the perfectly balanced signed words and the entire number-theoretic count have prior art. The capacity bound was already part of [Study 011](../study-011.md). I found no matching optimization theorem for arbitrary widths and partial signs in the sources checked. An exact priority claim remains unverified.

## How far earlier work gets

- [Arkin et al., §4 p. 11](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=11) describe the local reflection and endpoint test. [§8 p. 22](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=22) credits Jeff Erickson for minimizing turns by a substring DP on assigned strips. On mixed inputs an interval can have more than one projected pin state. Reuse the two histories for M????VM from 011. After two turns each has four panels, two pins, the same interval and the same remaining budget, yet one can finish in two turns and the other needs three. Capacity cannot replace pin positions.
- [Akitaya et al., §3, Fig. 3, Lemma 3.1 and Theorem 3.2](https://thaijmath.com/index.php/thaijmath/article/download/1563/1523#page=10) address mixed all-layers feasibility, including how one immediately possible choice can strand the search. Their end rule supplies a witness. The [optimization remark on p. 1036](https://thaijmath.com/index.php/thaijmath/article/download/1563/1523#page=12) concerns faster decision. The same distinction applies to our common scan. A scan witness meeting a proved lower bound certifies optimality. Otherwise its length is just a ceiling.
- [Cardinal et al., pp. 2–4, §2 Lemma 1](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=4) give the logarithmic lower bound and an unassigned construction. For N=2ˢ+r with 0<r<2ˢ, fold r panels over the rest and halve s times. This spends the entire deficit at the first turn. Their end-free condition accounts for an extra preliminary fold in the lemma. Their broader precreasing model allows unfolding and repeated folds. Their pleat complexity does not transfer to our model.
- A fixed set of p pins leaves at most p propagated pins, hence at most the sum over j≤p of binomial(N−1,j)·2ʲ labelings per interval. With polynomial local work this gives XP in p. The exponent still depends on p. Conversely, if [Study 008](../study-008.md) leaves c free sign choices after imposing the pins, enumerate its 2ᶜ complete words and apply [Study 009](../study-009.md) to each. The cheapest assigned answer is the mixed optimum. This elementary fixed-parameter algorithm in c can be an excellent baseline when c is small. The number of prescribed pins alone does not bound c.
- Nearby parameterized results have different targets. [Demaine et al., §4 Theorem 4](https://arxiv.org/pdf/1411.6371#page=8) test achievable stack height. [Eppstein, Theorem 6](https://arxiv.org/pdf/2306.11939#page=5) tests flat foldability parameterized by ply and cell-adjacency treewidth. [Jia, Mitani and Uehara, Theorem 1.1](https://www.jstage.jst.go.jp/article/ipsjjip/28/0/28_816/_pdf#page=2) test a prescribed square order. None of these tests returns a shortest mixed all-layer program.

## Can we reduce the entire problem to known paperfolding words?

If N=2ᵏ and we insist on k turns, every turn has to halve. The exact finite recursions and alternation within each 2-adic valuation class are classical. See [Shallit, §1 Eq. 1.1](https://doi.org/10.1017/S0004972725100440) and [Kamiya and Murata, Lemma 3.4 p. 158](https://jtnb.centre-mersenne.org/item/10.5802/jtnb.896.pdf#page=11). For unit panels each pin at index 2ᵃ(2j+1) specifies the sign of class a up to the multiplier (−1)ʲ. A class conflict excludes a perfect history.

A tempting extension pads the strip to 2ᵏ panels and tests all offsets against those words. Restriction of an assigned history makes this sufficient on unit strips. Here is why it is incomplete.

**Nine panels, MMMMVVVM.** Turn the left flap at 4, then the right flap at 7, then the left flap at 5, then finish at 6. The successive retained words are VVVM, VV, V and the empty word. The capacity bound proves four turns optimal. But the initial MMMM violates alternation on both index parities. Every contiguous factor of any generalized paperfolding word alternates on at least one parity.

I checked the first discrepancy with an independent short reverse enumeration. Start from the singleton empty word on one panel. For each N and each possible first hinge h, take every survivor on max(h,N−h) panels one budget lower. Insert either pivot sense and reconstruct the shorter side from the reversed complemented adjacent run of min(h,N−h)−1 signs. Union identical full words. Separately take all length N−1 factors of the perfect words on 2ᵏ panels with k the least integer satisfying 2ᵏ≥N. For N=3 through 8 both sets agreed, with 4, 4, 12, 16, 16 and 8 words. For N=9 the full construction gave 92 words and the factor test just 48. This is a bounded check of the reduction, separate from the project's independent vertex oracle.

## Why the candidate count is classical

Count ordered choices of flap size and side. Ignore pivot senses. When panel counts tie, choose the side with the shorter outer panel if the interior matches. When the ends physically tie, keep one representative. For matched halves, keeping the opposite side yields a reflected survivor with all signs complemented. Reflect later turns too. This preserves feasibility and length. It need not preserve identifiers in a concrete plan. For unequal panel counts, reflectability must still be tested.

Let nᵢ denote the panel count before turn i starting at zero, with n₀=N and nₖ=1. Put dᵢ=2nᵢ₊₁−nᵢ≥0. The deficit D=2ᵏ−N is the sum of 2ⁱdᵢ. An unbalanced turn has two possible sides, a balanced turn just one under the convention. Encode dᵢ copies of 2ⁱ, overlining the first copy for one side. At most one copy of a given size can carry that mark. This is exactly a **binary overpartition** of D.

- [Rødseth and Sellers, On m-ary Overpartitions, Annals of Combinatorics 9 (2005), 345–353](https://doi.org/10.1007/s00026-005-0262-6). Their [§1 p. 2](https://www.d.umn.edu/~jsellers/mary_overpars_jan17.pdf#page=2) defines these objects and gives the generating product. Their [§2 pp. 4–5](https://www.d.umn.edu/~jsellers/mary_overpars_jan17.pdf#page=5) proves the exact count p₂(2D) and gives a direct bijection. Here p₂(t) counts ordinary partitions of t into powers of two. Double every part and replace the marked parts by their value in ones. The binary expansion of the resulting even number of ones recovers the marked parts. [Dilcher and Ericksen, §1 Eq. 1.1](https://arxiv.org/pdf/2405.12024v1#page=1) gives another source for the unrestricted product. Their following restriction changes the problem.
- [Colthurst and Kleber, Eq. 1](https://arxiv.org/pdf/0907.3873v1#page=1) give the recurrence. Start with p₂(0)=1. For positive t copy p₂(t−1), adding p₂(t/2) exactly when t is even. Their Theorem 1 supplies a Gray ordering. It is not immediate that a small partition edit retains a long fold prefix or that visiting that order would beat pruning by capacity.
- [de Bruijn, On Mahler's partition problem, §1 Eqs. 1.1 and 1.3](https://www.dwc.knaw.nl/DL/publications/PU00018536.pdf#page=1) recalls Mahler's estimate and refines it. Set r=2, h=D. The leading term of log₂ p₂(2D) is ½(log₂ D)² as D grows. The recurrence, identity, bijection and asymptotic are prior art.

### What the folding argument must add

An at-most-k history embeds by padding after the first singleton with nᵢ=1 and a fixed dummy side, hence dᵢ=1. Recover the first singleton and discard the padding. No null turn belongs to the emitted program. The encoding is injective on normalized size and side histories for a fixed geometry. Larger budgets can admit overpartitions that start with a null or negative flap. The partition count then gives an upper bound.

For k=⌈log₂ N⌉ and k≥1, D<2ᵏ⁻¹. Decode an arbitrary overpartition in reverse from nₖ=1. Write rᵢ for the sum of 2^(j−i) dⱼ over j≥i. Then nᵢ=2^(k−i)−rᵢ and rᵢ≤D/2ⁱ<2^(k−i−1). The flap nᵢ−nᵢ₊₁ equals 2^(k−i−1)−rᵢ+rᵢ₊₁, strictly positive. It consumes at most half by dᵢ≥0. For unit widths and free signs every decoded turn is available. Projection never introduces a conflict and the history lifts by choosing pivot senses and reconstructing reflected signs. Thus **exactly p₂(2D)** normalized histories meet this budget on that family. N=1 has one empty history. Arbitrary widths and pins can rule out candidates even at the tight budget.

A direct upper bound for budget search follows. Every prefix tested within the remaining capacity has a continuation on free unit panels by successive approximately equal halves, even if the real geometry or pins reject that prefix. Charge a trial to such a full normalized unit history and its depth. Each history has at most N−1 real turns and its flap sizes sum to N−1. Thus a depth-first search testing each child once, using constant-time geometry after preprocessing and rollback proportional to the projected flap, has O(N p₂(2D)) total work in the word model. Copying entire survivors or materializing a partition table of size 2D needs its own accounting. This argument requires a proof of actual branching and rollback behavior. It does not make this count a measured number of visited states.

D is an absolute panel deficit. It can be Θ(N) at the first possible budget, and an extra turn increases it by 2ᵏ. Fixed-parameter tractability in D does not imply the same result in k−⌈log₂ N⌉, in prescribed pins or in the number of unassigned signs. For a shortest-plan algorithm first handle infeasibility with a decision test. Sum the costs over attempted budgets through the true optimum K. For the pure search there is no extra budget multiplier. If D(b)=2ᵇ−N then D(b+1)=2D(b)+N. Double the size of every overpartition part, preserving marks, then append N ones with the first optionally overlined. Since N≥1 this injects two copies into the next set. The sum of the p₂(2D(b)) over all tried budgets is therefore less than twice p₂(2D(K)). This is an injection on the upper bounds only. The prepended ones would represent a null turn. A switch to memo search requires separate accounting. If the first budget fails on a feasible strip then 2ᴷ−N≥N, enough to absorb a general exponential fallback into some function of the parameter. That alone does not establish the same quasipolynomial function.

## Independent counts and negative controls

I used a cached Python integer recurrence counting the hinges themselves. C(1,k)=1. For N>2ᵏ set C(N,k)=0. Otherwise sum C(max(h,N−h),k−1) for h=1 through N−1. Use the ordinary binary partition recurrence separately. At the tight budget the counts agreed for **every N from 1 to 2048**. The following entries diagnose powers of two and the discontinuity just above them.

| N | k | D | Histories |
|---:|---:|---:|---:|
| 15 | 4 | 1 | 2 |
| 16 | 4 | 0 | 1 |
| 17 | 5 | 15 | 166 |
| 33 | 6 | 31 | 1,626 |
| 65 | 7 | 63 | 25,510 |
| 129 | 8 | 127 | 664,666 |
| 257 | 9 | 255 | 29,559,718 |
| 513 | 10 | 511 | 2,290,267,226 |
| 1025 | 11 | 1023 | 314,039,061,414 |

In increasing N append the four plain decimal integers N,k,D,C separated by commas, no header or spaces, each row terminated by LF. SHA-256 was `fa4057b72b77b5001c3492415719a5b57d72dc07207b2e939164a0fcf647be95`. This agrees with the digest recorded for the separate JavaScript implementation.

- At N=4, k=3 there are five normalized histories finishing **within** three turns, four using **exactly** three turns and p₂(8)=10 candidate overpartitions. For every N from 1 through 64 and each budget above the tight one through 8 the upper bound was strict. The first-flap obstruction proves strictness generally. When D≥2ᵏ⁻¹ the all-ones partition with a noncanonical side cannot be a proper first turn or prescribed padding.
- At N=5, k=3 the six normalized histories each generate eight assignments by choosing senses. They cover only twelve distinct full words. Counting history–sense pairs with multiplicity overcounts the words fourfold here.
- At N=4 and k=2, free unit signs allow one normalized history. MVM excludes this history by the reflected pair, requiring three turns. Changing widths to 1,1,2,1 excludes the balanced turn even with all signs free. Each such test needs an independent check of the actual geometry and pins.

## Search limits and handoff

I screened titles in OpenAlex for strip folding, folding strip, simple foldability, simple folding, parameterized folding, minimizing folds, folding sequence, origami sequence, mandatory crease and partial crease. I also queried OpenAlex, DataCite and zbMATH for binary partitions, binary overpartitions, m-ary overpartitions, m-ary partitions, partial paperfolding, generalized paperfolding sequence, inverse string folding and minimum number of folds. These were first-page checks of up to 100 records per query. I checked citation lists for the [2020 simple folding paper](https://api.openalex.org/works?filter=cites:W2980782952&per_page=100&select=id,title,doi,publication_year,open_access), the [mixed journal paper](https://api.openalex.org/works?filter=cites:W7217441664&per_page=100&select=id,title,doi,publication_year,open_access) and [Rødseth and Sellers](https://api.openalex.org/works?filter=cites:W2098459985&per_page=100&select=id,title,doi,publication_year,open_access). The mixed-paper query returned zero indexed records, weak coverage for a priority check.

The [2015 Origami⁶ chapter](https://doi.org/10.1090/mbk/095.1/09) was a title-level lead. Attempts to retrieve the text through AMS failed. [Uehara's 2026 chapter](https://doi.org/10.1007/978-981-96-6561-7_26) remains an abstract-level comparison on fold-and-cut. The [earlier review](../011/review.md) describes these model boundaries and other gaps. Unindexed work, unpublished notes, inaccessible proofs, source code under unrelated terminology and external replication remain open. This is a targeted literature search with no outside endorsement.

**Proposed recipe change.** Before timing a solver or showing a large counter, specify the objects counted, the tie convention, the budget quantifier, the domain where equality holds and one strict negative control. Independently count by a different recurrence on a bounded range. Keep a count of unrestricted possibilities separate from the number rejected by a demonstrated contradiction, actual solver trials and unique accepted outputs. These distinctions change the answer even at four and five panels. For a parameterized benchmark report D, N, pin density, number of unfixed signs, fallback frequency and direct certificate hits. Include a losing control and charge the exact same output and replay obligations. Any 100× result must name the frozen population, comparator, aggregation and exclusions.

The lead owns the shared notes and sync.

## Integration review

**[Sparse pins](pins.md).** A first draft incorrectly required the padding origin z<36F. For p=3, m=12, F=64, take digits (1,0,1) to reject and (0,0,0) to accept at the one-based edge (1,3). The reflected offset is 44F+16 and z=36F+16. The corrected proof gives 32F<z<37F<h, still sufficient for containment. I reran the check with proof blob eea65a6f92 and checker 464c62fb2e. All 173 comparisons passed. Of them, 36 exceed 36F. This lower bound counts inequivalent optimal continuation languages for explicit states. The constructed prefixes share a common optimum, so it leaves the single-optimum parameter question open.

**Registered tight-budget decision.** For T the least power of two above D and W=2ᵏ/T, consider W≥T. Reverse reconstruction leaves omitted marks only in runs at the ends of W-blocks. Mirroring preserves this property and a trim cannot delete even one grid anchor because that would require at least W omissions. In one block let q count all earlier and leading omissions and t its trailing ones. For jW<x<(j+1)W−D, q+t≤D implies x+q is inside the retained marks. The shift is constant there. Off these interiors, direct registration costs O(T(D+1)) per history. The class masks fit a word with Θ(log N) bits. Count geometry comparisons separately for unbounded widths.

Write A=p₂(2D). The summary cost O(N+T² log T) and O(T²+log N) per normalized history fit O(N+A(D+1)²). Indeed A≥D+1 using ones and twos, log₂ A≤2D from counting compositions, and A log N≤A log A+O(N) by bounding log(N/A). When W<T the direct search also fits because N<T². This argument covers the least possible deadline, not general optimization after a miss. Registration was outside the frozen timing comparison.

I challenged register.mjs blob 27193084e9 on all normalized unit paths for ascending (k,D) in (6,0…7), (8,0…15), (10,0…31), (12,31). Try local hinges in increasing order, left moving on ties, discarding a child only if it exceeds the remaining capacity. At each leaf reflect each original mark until its first pivot and track its orientation. Separately skip the omitted positions to find its predicted perfect index. Its low bit must equal the pivot's low bit on the retained perfect interval. The parity of reflections must agree with the change in the bit immediately above that low bit. All 19,537,029 comparisons on 15,277 paths agreed. This checks the class and orientation of each image. It is a bounded diagnostic separate from the full register and [formal](proof.md) tests.

**Other checks.** I checked the [explorer's](exploration.md) Mütze §3.1 and Kamiya–Murata §1 references, the five [viewer](demo.md) count rows by hinge recursion, and the formal test universe of 222,966 budget queries by summing the stated ranges. The Lean statement accepts exactly when one signing has a history within budget. Neither the bit masks nor the cost proof follows mechanically from that statement.

**[Timings](benchmark.md).** I recomputed ratios from the raw median samples. Primary and distributed geometric means were 56.82× and 8.06× over the previous solver. The extra untimed power-of-two probe solved six and zero respectively. The prespecified 100× target was missed. The separately declared six larger cases gave 348.47× over the previous solver, 1.09× over plain, with that probe timed and unsuccessful on all six. Keep this separate from the original score. These adversarial planted inputs do not estimate typical speed. One previous-method timeout in the original scale group prevents a complete group ratio there.
