---
type: Project Plan
title: Study 015 · Contact rules and transfer audit
generated:
  by: openai/codex
  at: '2026-12-14T05:43:13.257Z'
superbee_updated_by: openai/codex
---
# Tip contact, lattice directions and what transfers

[Study 015](../study-015.md) · [Review procedure](../grooming.md) · [Previous source audit](../014/review.md) · [Prior grid](../014/grid.md) · [Checkpointing](../014/discovery.md)

## Protocol

Board reviewer for the active study. Source df9d6f7. On the infinite integer line, move an entire world half and pay one per hinge. Require fresh signs only at sites 1 through n and full resets, and forbid **every** older bend at a paid axis. Check uniform and alternating targets. My prediction is that changing only the filler rule of the proved-width schedule in 014 cannot remove coincident tips while retaining a quadratic number of turns in log n. First control is a strictly legal opening followed by a repeated gap that hits a tip. A proof must say exactly which sweep and preparation rules it uses. Stop with a verified obstruction or alternative, then challenge the replacement and distinguish the mathematical result from claimed applications. The lead owns integration, board sync and shared documents.

## Restricted obstruction for the dense grid

Take the first sweep of 014 at scale S. It must visit J desired addresses of one arithmetic progression of gap S in a window of length JS. A new phase may change its center, use either arm and include arbitrary off-grid fillers. Assume each phase still uses a single setup followed by a monotone sweep with nondecreasing gaps from zero. Forbid any earlier tip on the new axis. Consecutive equal gaps put the preceding tip on the new axis, so all gaps are strictly increasing. This argument concerns a larger class than choosing different fillers, but it still assumes the convex sweep rule.

Suppose k such phases with T total sweep stops visit the J classes. Each arm per phase addresses an arithmetic progression cut out of the radius interval, in either orientation. Give each class to just one incident stop on one arm. A stop may be counted for both arms. Use p≤2k nonempty rows indexed by phase and arm. For a row, list its assigned hits by increasing stop number j, with i the increasing index in that row's lattice. Take successive positive differences (Δj,Δi). Each slope Δi/Δj is the mean gap in units of S over an interval of stops. These slopes increase strictly within the row. Thus for thresholds A,B≥1 there are at most AB differences with Δj≤A, Δi≤B per row. Summed stop differences telescope to at most 2T and index differences to at most pJ. Including one initial hit per row gives

    J ≤ p + pAB + 2T/A + pJ/B.

Since T≥J/2, take A=8T/J and B=4p. If p≤J/4 this implies T≥J²/(128p²), hence T=Ω(J²/k²). If p>J/4 then k>J/8. When each setup costs Ω(m) with m=ceil(log₂ n), the first case costs Ω(km + J²/k²) and thus Ω((mJ)^(2/3)). The second case costs Ω(mJ). For the **guaranteed width** J=Θ(m^(3/5)) in 014 and Θ(m) middle levels with fresh setups, the resulting total price is Ω(m^(31/15)). One must charge the whole width, including changing axes and revisiting targets, only when the same per-level transfer is required. Independent singleton repair of interior classes repeated exponentially many times would cost more. The argument assumes each requested class has a sweep incidence. It does not cover arbitrary uses of setup bends, other moduli, releasing checkpoints, or an unrestricted folding program.

This is an elementary count of lattice directions in the spirit of [Jarník 1926](https://doi.org/10.1007/BF01216795). The paper is historical context for the counting idea only. The argument here uses no external theorem about integer curves. The [older slope argument](../014/discovery.md) instead compared a pair of successive inverse-tent stencils.

## Alternative without stale-tip coincidences

A variable-depth schedule plus an earlier convex cover gives O(m² log m / log log m) whole-side turns for uniform signs or pleats with the strict contact rule, for m=ceil(log₂ n) sufficiently large. This is a written alternative. It narrows the overhead of the 014 binary schedule by a factor of order log log m and leaves the quadratic target open by itself. It does not imply any speedup at measured sizes.

**Traversal and representatives.** Take b=max(2,ceil(√log₂ m)), h=ceil(log_b(m−1)), K=1+h(b−1), J=2K+1. Use the same [checkpoint traversal](../014/slots.md) with width b and depth h. Every subdivision uses at most b−1 extra simultaneous slots and fewer doublings than its length. Therefore at most K slots are live and O(mh) doublings are needed. As in the [014 grid proof](../014/grid.md) write S=2ˡ, P=JS, and use both signed representatives ±(i·2ᵐ+2ᵉ) modulo P for slot i at exponent e. This uses R=1. The initial sites, rules for creating slots, pivot c=P/4 and final odd classes work unchanged because J is odd. In particular an axis zS can reflect x to y whenever x+y is divisible by S. The only changes are in the two long sweeps at each level.

**Strict convex cover.** Use J bins [jS,(j+1)S) with one interior point in each. Set N=ceil √J. For each v=0,…,4N−1 take bins

    2i(i−1)+floor(iv/N),    i=1,2,…,    stopping before J.

For a fixed i≤N the bin numbers have no holes and range from 2i(i−1) through 2i(i+1)−1. The ranges cover 0 through J−1. Select the specified point in each listed bin. In units of S each point differs by strictly less than 1 from the real quadratic 2i(i−1)+iv/N. Its second difference equals 4, so the second difference of the addresses is strictly positive, including when they start with zero at i=0. This gives O(√J) paths and O(J) total visits with repetitions. Each strictly increasing gap sequence is safe. The previous packet extends no farther from the preceding hinge than the preceding gap, and the folded tips from dyadic packing lie at the origin or pitch P outside the sweep. The nearest untreated crossings on either side of a prepared center read opposite senses.

**First cover.** Use the unique d in each bin congruent to c modulo S. All sources c−d are known, so the newly gained classes c+d together with the previous grid give the grid of spacing S/2. As usual build the plan backwards. Old wrong writes must fall only on already covered sites, and every touched site must end correct even if later dropped from the list of records.

**Second cover.** Request all d=(c−x) modulo P where x runs over both signed surviving slots. Their ideal centers are congruent to c modulo S. The ideal ranks ±i·2^(m−l) are distinct modulo J because 2 is invertible and i≤K. Each point moves by at most S/8, and c mod S is S/4 or 3S/4. Hence no point leaves its bin and each bin contains at most one such request. Fill each empty bin with its first-cover point. This uses known sources and obtains the missing translates P/2−x. Both signs thereby survive the halving. Repeated visits use the same sign and no sweep relies on an earlier terminal in that sweep to repair a bad write.

**Price.** Full cells and up to three saved edge sites per radius work as in 014. A phase with one stop needs O(m) turns including clipping. Each cover costs O(m√J + J). In total,

    O(m²h + m²√J + mJ).

Since h=Θ(log m/log log m), J=O(h√log m) and √J=O(h), this is O(m² log m / log log m). The grid is deliberately narrower than the 014 proof width. Its own lattice directions obstruction remains compatible with this price. In ordinary n notation the overhead above log² n is O(log log n / log log log n).

## Checking the periodic alternatives

[The lower-bound argument](period-review.md) uses the period r=p/gcd(2,p) of the paired-site test. An update on sites x and 2c−x hits one target parity only. This explains the split between motifs with both parities mixed, exactly one mixed parity, and neither.

When both parities are mixed, every requested class x has an opposite-sign partner of the same parity. Distances d+jP and intervening stops congruent to d modulo p write both arms correctly. In the one-mixed-parity case some adjacent entries **along that parity** have opposite requests. Their midpoint r lies on the monochromatic parity and satisfies T(r−1)≠T(r+1). A final seed on r modulo p absorbs any previous mistakes at that class. In the accelerated head a different x of that parity can choose r as its partner even though its sign agrees. Deliberately write the wrong sign on the arm in the seed class. The other parity still has genuine opposite partners. A shifted dyadic setup may introduce new errors in either parity. The induction carries its center class onward or discharges it under the seed guarantee.

For the seed itself, lift a uniform grid by the affine map j→r+p(j−1). The dyadic setup remains clear and each mandatory sweep gap is pG for a positive integer G. Insert stops congruent to 1 relative to the lifted center modulo p. The two arms demand opposite signs by the seed choice. Splitting G into k positive, strictly increasing integer jumps of base floor(G/k)−k+1, step two and a unit tail adjustment, then multiplying by p and shifting the first by +1 and last by −1, preserves the total. For k=2t,…,t+1 across t mandatory stops, the next segment starts strictly above the previous final gap if the minimum G exceeds 100(t+1)³. Indeed the difference in mean jumps is at least G/(k(k−1))−1 before allowing O(k) for the ends of both progressions. Within one segment adjacent jumps differ by at least 2p−2>0. All fillers remain strictly inside the extreme original arms. Small cases can test these inequalities directly. On failure use the preparation once per original stop. This leaves the preceding suffix safe because setup marks are confined to the center class and no mandatory crossing is there.

The first original stop in either multi-address sweep is at least S/8. In the first it is S/4 or 3S/4. In the second, the same bound before perturbation loses at most S/8, or the first filler is S/4. The same reasoning covers a subsequence chosen on a smaller trial spacing. Consequently the repeated-preparation fallback is needed on at most O(log m) low levels. With seven subdivision depths, J=O(m^(3/7)) and t=O(J). Added filler work O(mt²) and fallback work O(mt log m) are O(m²). Counting only the number of mandatory stops would have missed a square in this calculation.

As an independent check I called the inverse column simulator with strict enabled. All 254 binary motifs of lengths one through seven passed at n=0,1,2,3,4,7,14,32,57,113,190,512. These 3,048 plans included 384 using a seed, 2,424 with both parities mixed and 240 with both constant. Six additional motifs MMVM, MMVV, MMMVVV, MMV, MMMMVMMM, MMMMMVVVM passed at 1,023, 16,383 and 65,537 sites. MMVM at 65,537 used 5,693 turns on the tested code. This checks exact signs, guard legality and lack of tip contact. It cannot certify an asymptotic price.

The periodic audit used Git blobs 0b961d64a811e8591a7683f9eac5b3008e02194f (periodic.mjs) and 32e145ea64879a6b0ded767287cf8f30bb40c34c (tips.mjs). To reproduce, call auditTips(n, periodic(n,motif), {strict:true}) on the input pairs above and compare its word to the first n letters of the repeated motif. The subset with both constant includes a separate strict construction.

## Questions from the first outside read

The [first-pass independent check](../claude/grid-review.md) of df9d6f7 only covers its tested sizes. The following answers concern [the earlier Grid theorem](../014/grid.md), whose proof is by hand.

1. The formula below uses the guaranteed width. At the sizes of the shortest runs that width often reduces the written program to single-site fixes. The default optimizer tries smaller values, verifies local path conditions and discards failures. Small successful spacings alone give no asymptotic guarantee. Each emitted transcript can be audited separately.
2. Let a=max(2,ceil log₂ n) and D=4(a+1)+7. A conservative whole-side price for the guaranteed spacing is

       3 + (8a+J) D + (a−1) [8(a+1)+7(3J+2K)].

   There are at most three initial repairs. Up to 5a doublings, a signed pairs and 2a pivot gains are single-stop calls. Terminal odd classes need at most J calls. Each of a−1 levels has two preparations, each costing at most 4(a+1). The first grid transfer uses J stops and the second uses at most 2J fillers and 2K requests, including clipping via the coefficient seven. The expression is 40a²+O(a^(8/5)). In a successful smaller trial up to four second paths share the same requests and only the last successful interpolation ever uses fillers. Thus add at most 12(a−1)(a+1), still using the guaranteed J as an upper bound. Neither constant is intended as a fit to measured data.
3. [The stack audit](tips.md) checks the first old-tip incidence at n=116 and gives a cyclic-order proof. It distinguishes whole-side motion, exposure on some face, exposure on the swing face and no contact. For n=1,023 the independent traversal yields 3,324 contacts on 119 turns. The first two rules accept that transcript. The last two reject it.
4. The matched bounds in 014 require full resets and an entire world half moving, with old tips carried. The lower bound permits any such contacts, so it remains valid under a stricter ban. A construction with contacts does not give a no-contact upper bound. [Arkin et al., model definitions, p. 6](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=6) and [the reduction, p. 11](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=11) describe layers and exposure. [Cardinal et al., p. 3](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=3) introduce the strip rules and [p. 5](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=5) gives the construction considered in [our model audit](../014/review.md). I found no explicit blanket no-old-tip rule in those passages. The stricter version here is an additional robustness test. The distinction matters even for zero thickness.

## What the two transfers establish

**Reverse replay.** The [controller experiment](adjoint.md) specifies an explicit stack budget. For ten states and three suspended slots, [Zhang and Constantinescu, §2.2 Eq. 4](https://arxiv.org/pdf/2106.13879#page=3) gives 15 conventional recomputations, hence 25 calls including the initial pass. An analytic pullback directly on the recovered primal avoids nine leaf replays, giving six recomputations and sixteen calls. Their Eq. 7 gives the same number with its own stage-saving convention. [Gruslys et al., §3.1](https://arxiv.org/pdf/1606.03401#page=4) charge leaf calls. These two PDFs were checked directly. [Revolve](https://doi.org/10.1145/347837.347846) was checked through bibliographic data and the former paper's restatement. The binomial baseline is exact within the stated split class by the Pascal recurrence. A finite unrestricted search through eight states does not prove an unrestricted optimum for all horizons. The ratio approaching one is a count of forward steps. It excludes controller metadata, workspace, saved traces and machine timings. A smaller count of exponent doublings can still produce more charged physical turns.

**Strided writes.** The [ordered-write checker](strides.md) verifies final scalar values and observes an unwritten location even if the bytes there happen to equal the desired value. Positive steps projected to their least common multiple with the output period must form a divisibility chain when nonsingleton progressions remain relevant. The first-mismatch query assumes a total write order. General dependence analysis already has extensive prior work, including the [isl dependence API](https://libisl.sourceforge.io/user.html#Dependence-Analysis) and [Feautrier's array dataflow work](https://doi.org/10.1007/BF01407931) (bibliographic lead). [NumPy strides](https://numpy.org/doc/stable/reference/generated/numpy.ndarray.strides.html) are byte offsets and [general memory overlap](https://numpy.org/doc/stable/reference/generated/numpy.shares_memory.html) is a different predicate. Neither general hardness nor generality transfers. The direct adversarial input of 5,999 two-element writes of stride 2 through 2^5999, all at offset one in a domain of size 2^6000, overflowed the original recursive checker. The explicit stack now passes that regression. This improvement concerns reliability on nested inputs.

I reran the eight Python controller tests and the nineteen Node checks for strides, tips and light paths. All passed. Use these commands at the repository root.

```sh
python3 -B crease/transfer/adjoint_test.py
node --test crease/transfer/{strides,tips,light}.test.mjs
```

## Recursive refinement audit

[The chunk construction](chunks.md) supersedes the variable-depth estimate above. The key point is that changing the *period of the description* consumes no physical turns when the new claim is a consequence of classes already known in full. Forgetting classes is always permitted by the stronger suffix invariant that every touched site ultimately ends correct. Changing periods without proving containment in the known union would be invalid.

Run the inner calculation at the end of a chunk with S=2^b u. The old S lattice is known everywhere. At any ternary step Q=4·3^a S with a>0, ±Q/3 are already known. The four reflections of ±u through either of these axes give ±u±Q/3 modulo Q. Together with the old classes these are precisely the three lifts of each of ±u modulo Q/3. At Q=4S reflect ±u in S to supply the two missing lifts modulo 2S. This gives ±u modulo 2S without needing to keep any larger family of ternary checkpoints.

Now take a recursive schedule of local dimension d=b with fundamental unit u, padded exponent M′≥d and its own L′,R′ and chunk length b′. The initial local grid spacing 2^M′u is a multiple of S. The new tag T′₁=R′2^(M′+1)u and initial period 4L′R′2^b′·2^M′u are both multiples of 2S. Consequently the two initial signed aliases ±(T′₁+u) lie in known classes. No inner initialization site is assumed free. Use the same physical strip and global clipping for every gain. A local period can exceed its parent's period without violating any constraint. At local completion the entire u lattice is known. The outer signed aliases remain known with their original period. For b=2, 0, 4u and ±u modulo 8u are available. Reflect zero in ±u to get ±2u, then ±u in 2u to get 3u and 5u. This covers all eight residues.

For each local dimension d, let b=max(2,⌊log₂(d)/12⌋) and C=ceil(d/b). The fixed-depth traversal does O(d) single gains or interpolated sweeps before child calls, including the O(log d) ternary lifts in each of C chunks. In the proved spacing, interpolation uses O(d^(2/3)) addresses per list, allowing large absolute constants. A full list costs O(m) turns including clipped arms, where m refers to the original strip throughout. Count calls to such lists, including all single gains, as T(d). Then for d large,

    T(d)/d ≤ A + (1+b/d) T(b)/b.

The factors from rounding multiply to a bounded constant independently of d. Along the descending sequence d₀,d₁,… with dᵢ₊₁=b(dᵢ), eventually stop the estimate at a fixed threshold. Above it dᵢ₊₁≤dᵢ/2 and dᵢ₊₁/dᵢ≤1/√dᵢ. Summing 1/√dᵢ in reverse gives a geometric bound. The product is bounded by the exponential of that sum. There are O(1+log* d) levels, where log* counts repeated base-two logarithms to reach one. Thus the resulting price is O(m²(1+log* m)). This is a written upper bound. Rounding up without bounding the accumulated product would leave a gap. The first frozen binary-recursion version cost O(m² log log m) and required no multiscale induction.

The replay at Git blob 6a75ef3eaf170af142dcb1551717c89b39e94780 used chunks(n,{chunkBits:[9,5,3,2]}) and auditTips with strict:true and visibility:'swing'. It returned the all-M word at n=16,384, 65,537 and 262,143, with 3,394, 5,864 and 9,501 paid turns on that revision. These widths force nested descent at small sizes. They are a check of the recursion rather than evidence of its asymptotic order. The counts include the four-gain simplification of the base case.

## Final check of the review draft

I checked pages 6–9 against the gain implementations, the full-cell clipping argument and the physical remainder of the recursive calls. A signed slot represents a pair. Each requested distance is interpreted as one full batch, possibly covered by four actual dyadic blocks. Repeated addresses across those blocks do not change the price estimate because its coefficient seven already includes four repetitions and three clipped positions.

I recomputed the comparison column without using the envelope formula for Pebble. The exact count of gain calls obeys H(1)=1 and H(s)=H(floor(s/2))+H(ceil(s/2))+2s. Each node charges two gains per left index for doubling and two per right index for the retained checkpoint. Clipping loses at most two sites since two arms are separated by less than two periods. The ceiling is 3+(4a+10)H(a−1). Combining it with the adaptive Grid ceiling reproduces all five rows rounded upward to thousandths. At a=20 and 50 I get 5,557 and 65,866 default Grid turns for n=2^a−1. For a>2^33 the crude Grid estimate gives

    A/a² ≤ 52 + 88/a + 25·70317/a^(2/5) + 84/a^(4/5) < 238.812.

The smaller ranges in the draft use the Pebble ceiling, which makes 269a² a valid uniform upper bound when tips are carried. It is a price for a choice between two particular plans. It says nothing about the leading constant of an optimum.

In the strict construction L≤9K gives G≤7√(KR2^b). The ratio R/(K²G) is at least 8192/7 before the unit loss. For at most 2K requests this leaves ample separation for D≥900K²G, q≥8K in the interpolation formula. The displayed recurrence counts every descendant's physical sweeps at the **root** price. In particular, a hypothetical inner run that required additional initial repairs at each real copy of a class would break the proof. The containment argument above rules this out.

## Why a tighter count cannot remove log* here

Consider the mathematical extension of the current recursive scheduler to unrestricted integer sizes, with its prescribed b(d), dyadic setup per halving and fallback limit on each R. Its cost is itself Ω(m² log* m) as m grows. This is a lower bound for this specific schedule only. It leaves the optimum under strict contact rules open.

Take the root's chunks indexed by j from zero through floor(C/2)−1. Their direct child instances each have size b and physical unit v=2^(jb). Thus their total size is at least m/2−b. For each, 2^b v is at most 2^(m/2+O(log m)). Descend through these instances. A call of size d and unit v creates children of size b′=b(d), each with 2^b′ times its unit bounded by 2^M v for the current rounded exponent M. Since M−d<b′ and the sizes at least halve on recursive steps, the sum of these padding exponents on a path is O(log m). Every descendant therefore retains 2^d v≤2^(m/2+O(log m)). At all spacings tried up to the cap, the largest local period is bounded by a polynomial in m times 2^d v, thus eventually by 2^(3m/4).

Each such call emits at least d halvings, including when b′=2 and the leaf is solved directly. Each halving has at least one live slot. Its perturbation lies strictly between zero and the grid spacing while the axis and period are grid multiples. Hence there is at least one nonzero request. With n>2^(m−1) and period at most 2^(3m/4), the full centers contain a dyadic block whose logarithmic size is Ω(m). The actual program pays those setup turns in every halving even if all other work were free.

At each depth the dimensions sum to at least the previous sum since ceil(d/b′)·b′≥d, and the local sizes are the same across that depth. For d≥2^128, b(d)≥log₂ log₂ d. A recursive transition therefore decreases log* d by at most two above this fixed threshold. There are Ω(log* m) layers of descendants, each with Ω(m) local dimension and Ω(m) physical cost per unit of dimension. This gives the stated lower bound. The executable has a 2^50 mark limit, so this claim concerns the unrestricted schedule only.

A faster strict construction must change the work, for example by reusing a preparation across scales or reducing the amount of material refinement required. The existing recurrence cannot supply that improvement by an arithmetic estimate alone.

## Separate follow-up on reverse unfolding

[Claude's model comparison](../claude/models.md) prompted a second question. If each latest fold can be reversed for free, preserving the signs written and the remaining folded geometry, a single preparation can serve many separate one-turn repairs. No contact with an older tip is needed in the forward turns. This assumption changes the game. The following price is unavailable by simply reinterpreting a program with full resets only.

I checked the lead's shifted construction on the infinite strip. For N=2^m, n=N−1, set t to the nearest integer to N/3. At stage j=1,…,m−1 put P=2^j, q=N/(2P), c=P/2+(t mod P). Use q centers c+2iP for 0≤i<q with the edge correction below. The live residues are t+A modulo P, with A containing zero and both signs of each power from 1 through P/4. The first stage additionally has the untreated parity. The dyadic stem writes only at c modulo P, hence t±P/2 modulo 2P. A terminal at distance d strictly between zero and P never meets a stem tip. Undo just that terminal before trying the next radius.

If c=t+P/2 modulo 2P, put d=P/2+a for a in A and write M on the right. Otherwise c=t−P/2, put d=P/2−a and write M on the left. Either way the target is t+P+a and the opposing V is at t−a modulo 2P. The latter belongs to t+A since A is symmetric. Thus the next live family adds only ±P/2. At P=2 these two new residues include the entire previously untreated parity. The other parity is covered by t and the right or left target. The stem and every one-terminal extension obey the old-tip ban. Reversal retraces the same motion. Replaying the stem from flat before each terminal preserves all signs because no terminal bends a stem site. That expanded replay is a valid oracle but has a different cost.

For P≥8, 3t=N±1 implies t mod P is within a third of either P/3 or 2P/3, hence lies strictly between P/4 and 3P/4. Every arm lies inside its own cell. For P=2 the center is 2 and the radius is 1. When P=4 and m≥3, t mod 8 is 5 for even m and 3 for odd m. In the even case c=3. Omit the first center, whose M targets are 0,1,2, and reserve only 1 and 2. In the odd case c=5. Omit the last center, whose M targets are N−2,N−1,N, and reserve only N−2,N−1. At q=1 no center remains. Otherwise cover q−1 centers from both ends with two blocks of size q/2, using just one if identical. Overlap repeats the same arms and any repeated preparation damage lies among the next live classes. One undivided preparation on q−1 centers need not be clear. For seven centers the successive jumps in pitches would be 3,2,1, hitting the first tip at the last hinge.

Ordinarily the stem costs m−j and the terminals cost 2j−1. At P=4 the original m+1 turns become at most 2m plus two singleton repairs. Final repairs need at most 2m−1 turns. The resulting bound is

    m(m−1)/2 + (m−1)² + (m+1) + (2m−1) = (3m²+m)/2 + 1.

The upper bound is exact for this generator for m≥5. Both exceptional blocks are used and the final 2m−1 sites are distinct and disjoint from the two exceptional repairs since t−N/4>2 and t+N/4<N−2. The cases m=1,2 omit the exceptional overhead. For arbitrary positive n, take m=floor(log₂(n+1)). Use windows starting at sites 1 and n+2−2^m, skipping a duplicate. They overlap or meet without a gap. Each avoids writing anywhere exterior to its own window. Change signs by global hinge parity for the alternating target. This gives at most 3m²+m+2 turns.

A rejected simplification tried keeping one lift per former class except the center and choosing the next center in its current class. For a symmetric pair at distances ±d modulo P, the retained pair would have to be symmetric about the same center modulo 2P. The two complementary lifts to be repaired would then themselves be a mirror pair. One terminal writes opposite signs at those two sites, and every repetition targets both together. Thus this argument for a smaller leading coefficient fails.

I reran both tests with `node --test crease/transfer/rewind.test.mjs`. Git blobs ffbfce0aeb50e744a09a67af2e8ac6652840e8f7 and 94afe99e1101a901c629d601408675bb634e5689 cover generator and tests respectively. Direct replay and the expanded stack audit agreed at all lengths through 256 for all four targets. At n=32,767 the uniform transcript took 346 paid turns. The reported 439 in the independent window construction is for the same length and target. Neither count is an optimum claim.
