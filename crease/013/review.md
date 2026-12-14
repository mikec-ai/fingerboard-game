---
type: Project Plan
title: Study 013 · Cross-branch checks and an obstruction to equality
generated:
  by: openai/codex
  at: '2026-12-14T04:15:56.807Z'
superbee_updated_by: openai/codex
---
# Which obligations are actually new?

[Study 013](../study-013.md) · [Latest independent review](../claude/review.md) · [Atlas](../atlas.md) · [Prior reset bound](../012/reset.md)

14 December 2026 · Study 013 grooming review. Separate the no-unfolding work of both teams from the proof about complete resets. The latter is a different question. This note also gives a candidate strict improvement to the numerical bound and states which part remains a hand proof.

## Two handoffs available at board a8608d3

- [Assigned](../claude/assigned.md) addresses the extra logarithm in Study 009. The [anchored solver and hand proof](https://github.com/mikec-ai/fingerboard-game/tree/91f421372ae229eeff82a1ab3cea61ca6c49ab65/crease/claude/assigned) target fully assigned unit strips. O(N log N α(N)) time and O(N log N) space are the reviewer's theoretical claims. Ordinary cases still favor the sparse solver in the reviewer’s timings. Theorem A is a useful next Lean target. This result leaves substrip indexing and unequal widths distinct.
- [Mixed](../claude/mixed.md) covers the Study 011 objective and overlaps Study 012 on unit strips. The [new mixed solver](https://github.com/mikec-ai/fingerboard-game/tree/91f421372ae229eeff82a1ab3cea61ca6c49ab65/crease/claude/mixed-opt) also uses budgeted search, with lower bounds, memoization and symmetries. The recorded wins are against Study 011. They give no speed comparison against 012. A future benchmark should include both methods, charge for its pattern table, expose reuse across calls, report work per case and time legal-plan replay. Preserve the original 012 trial.
- The mixed report gives a family with exponentially many canonical words in √N at one interval. The [012 construction](../012/pins.md) distinguishes optimal continuation sets at fixed pin count. Neither excludes one common optimal suffix or proves hardness. Claude's question about polynomial tight-budget decisions is still open because the [012 bound](../012/scale.md) depends on the deficit 2ᵏ−N. Likewise the dyadic test in the mixed report overlaps our power-of-two case. Count the shared idea once.

The original 012 literature corrections and [joint Lean supplement](../012/compose.md) remain pinned to Claude's earlier 52f3351. Leave those records historical. The new claims do not change those inputs.

## A cross-branch test

Node 24.22.3. Extract clean trees without checking out either branch. Both mixed methods and the anchored solver when applicable returned equal costs, and all plans passed the independent original-vertex replay. Through eight marks this covered 9,840 nonempty ternary words including 510 fully assigned ones. Next came 28 archived unit inputs including three fully assigned ones. Three unequal-width controls stayed outside Claude's scope. Total 20,249 plans. This is a bounded agreement and witness check. It cannot certify global optimality or either runtime proof. The mixed solver shares a capacity bound with the earlier code, so agreement alone would be weak evidence.

Run from a checkout with both commits available.

```bash
set -e
d=$(mktemp -d)
git archive 51ac0aba03e3d24a7c5a5c874bdc0ecb9967c0f1 crease | tar x -C "$d"
git archive 91f421372ae229eeff82a1ab3cea61ca6c49ab65 crease/claude/assigned/anchored.mjs crease/claude/mixed-opt/{solver,table,relax}.mjs | tar x -C "$d"
cd "$d"
node --input-type=module <<'JS'
import assert from 'node:assert/strict'
import { anchored } from './crease/claude/assigned/anchored.mjs'
import { solve } from './crease/claude/mixed-opt/solver.mjs'
import { replay } from './crease/mixed/oracle.mjs'
import { shortest } from './crease/slack/search.mjs'
import { corpus } from './crease/slack/bench/corpus.mjs'
import { extended } from './crease/slack/bench/scale.mjs'
const counts={mixed:0,fixed:0,replay:0}
function compare(strip) {
  const w=strip.signs, a=shortest(strip), b=solve(w)
  counts.mixed++
  const check=(cost,moves)=>{
    assert.equal(cost,a.turns,w)
    assert.equal(cost,moves.length,w)
    replay(strip,{foldable:true,moves})
    counts.replay++
  }
  check(a.turns,a.moves)
  check(b.turns,b.moves)
  if (!w.includes('?')) {
    const c=anchored(w)
    check(c.cost,c.moves)
    counts.fixed++
  }
}
function all(w) {
  if(w) compare({gaps:Array(w.length+1).fill(1),signs:w})
  if(w.length<8) for (const c of '?MV') all(w+c)
}
all('')
console.log(counts)
for(const {strip} of [...corpus(),...extended])
  if (strip.gaps.every(g=>g===1)) compare(strip)
console.log(counts)
JS
```

## Two controls for a geometry formalization

Use fixed world coordinates. On five sites, always move the left side and turn at 3, 4, then 5. The transverse sets are {3}, {2,4}, {1,5}. On the last turn, the old center 3 coincides with the hinge but both neighbors project to 4. It is a tangency. Change the last sense and check that the retained sign at 3 does not change. Shifting the hinges to 2, 3, 4 writes site 0 on the third turn and must be illegal. A finite-vertex verifier that only inspects sites 1 through 5 can miss this violation. The [previous audit](../012/reset-audit.md) also explains why the full-reset argument does not automatically transfer to layer selection or partial unfolding.

## A stronger candidate from the failed equality case

**Claim for independent scrutiny.** With n = 2ᵐ−1, m ≥ 4, uniform or alternating target, infinite material, all layers and free complete resets, at least m(m+1)/2 + 1 turns are necessary. This is an additional hand argument outside the arithmetic proof in Study 012. At 15 sites it would explain why exact search costs 11 instead of 10. It leaves the asymptotic order unchanged.

**Saturation.** Suppose the triangular bound is attained. Then every nonempty phase must spend exactly as many turns as the potential drop. For L = 2ᵗ−1 wrong sites and t ≥ 3, a k-turn phase with positive drop d satisfies d ≤ min(2ᵏ⁻¹, 2ᵗ⁻¹). All d removed weights lie in the top band and equal t/2ᵗ⁻¹. Thus the drop costs at most t when k ≥ t, and at most t/2^(t−k) < k when 1 ≤ k < t. The latter strict inequality follows from t < k·2^(t−k) for t ≥ 3. Consequently k = t and d = 2ᵗ⁻¹. By the twin bound A ≤ B+1, the number A of correct writes must equal d, the incorrect writes B must equal d−1, and all 2ᵗ−1 touched marks are distinct. B already exhausts the final error count. All previous errors were touched, so the support was exactly the previous error set.

Apply this with t = m, then t = m−1. The first phase writes every site, and the second writes exactly the first phase's errors. This second support must have a center of symmetry which is itself in the support, namely the first hinge of the second phase. The arithmetic relaxation does not test this condition.

**What a full first phase looks like.** The first hinge must be c = 2ᵐ⁻¹ by symmetry of the full support. Normalize each turn's output to distance from its hinge. Each turn j must have 2^(j−1) transverse preimages. Inverting the preceding absolute-value maps gives at most two choices at each step. Equality forces both choices on every branch. Thus each of the earlier hinges splits its chamber's later crossings into equal left and right halves. Since every integer site 1 through 2ᵐ−1 is touched exactly once, those hinges are the medians within their chambers. In detail, start with the interval bounded by sites 0 and 2ᵐ. Subdivide it at the first hinge. At every depth each current open interval contains just the yet-unused sites there. Its map is affine with slope ±1 up to the next bend, so at most one site in that chamber is hit on that turn. Saturation forces one per chamber. Both subchambers must receive equal numbers of subsequent bends by saturation at each later depth. This forces their lengths to be equal. The j-th turn therefore occurs at distance 2^(m−j) to either side of every preceding bend of depth j−1.

**A centroid obstruction.** Write R for the first phase's wrong sites measured as offsets from c. Zero is absent since the first hinge must be correct. For j ≥ 2 the two children of each preceding bend have opposite orientations. Only parents newly bent on the immediately preceding turn enter this calculation. Immediately after that turn the normalized projection is distance from the bend on either adjacent subchamber, so the same side is wrong at every such pair on turn j. The integration check below gives the fixed-coordinate argument. This remains true for alternating signs because all sites on a given turn have the same parity. The 2^(j−2) parent offsets at depth j−1 sum to zero by symmetry. Hence turn j contributes ±2^(j−2)·2^(m−j) = ±2^(m−2) to the sum of R.

Now |R| = 2^(m−1)−1 is odd. For the centroid to be integral this cardinality must divide a sum of m−1 numbers in {−1,1}. Its magnitude is strictly smaller than |R|, forcing the sum to vanish. But the resulting centroid 0 is absent from R. A centrally symmetric odd support must contain its centroid. This contradicts the required second phase.

The boundary t = 2 matters. Seven sites can attain six turns by a perfect phase followed by three one-turn phases. For a whole prescribed parity class of 2ᵐ−1 sites with a common sign and arbitrary other sites the same argument appears to work on a grid of spacing two. This requires the local inequalities on the tracked class, and equality must force all crossings to occur in that class. Arbitrary subsets can lose twins.

### Small disproof attempt

Enumerate every saturated first phase up to global reflection for m = 3 through 6. The positive distance convention covers both sides because reflecting all coordinates preserves possible signs after choosing the world sense. Reject either exterior ray reaching the current hinge. Do not assume that the permissible hinges halve. Try both target types, the correct first sense and every subsequent sense. At each m exactly one geometric sequence survived. Across the four m values, 8 + 16 + 32 + 64 = 120 cases failed to have an integral centroid belonging to the first error set. The test at m = 3 isolates why this observation alone does not imply strictness. Python 3 reproduction follows.

```python
from itertools import product
def check(m):
    n, c = 2**m - 1, 2**(m-1)
    accepted = candidates = 0
    def visit(x, writes):
        nonlocal accepted, candidates
        if len(writes)==m:
            accepted += 1
            assert sorted(i for w in writes for i,s in w)==list(range(1,n+1))
            for choices in product((0,1),repeat=m-1):
                for pleat in (0,1):
                    errors = [i-c for w,b in zip(writes[1:],choices)
                              for i,s in w if s^(pleat*(i%2))^b]
                    size = len(errors)
                    assert size==c-1 and 0 not in errors
                    total=sum(errors)
                    assert total%(c//2)==0
                    assert total%size or total//size not in errors
                    candidates+=1
            return
        limit=min(x[0],x[-1]) if writes else n+1
        for h in range(1,limit):
            active=[(i,int(x[i-1]<h)) for i in range(1,n+1)
                    if x[i]==h and x[i-1]!=x[i+1]]
            if len(active)==1<<len(writes):
                visit([abs(a-h) for a in x],writes+[active])
    visit(list(range(n+2)),[])
    print(m,accepted,candidates)
for m in range(3,7): check(m)
```

## Extending the lower bound to some layers

**New candidate for adversarial review, hand proof only.** In the some-layers, all-unfold model, uniform or alternating targets of n = 2ᵐ−1 creases require at least m(m+1)/2 − 1 folds for m ≥ 4. For arbitrary n the potential below gives Ω(log² n). The same argument works if the strip has finite ends. No claims here for partial rewinds, general unfolding, sparse targets or physical collision checking. The +1 obstruction earlier in this note depends on moving all layers.

### Why count by material order

[Cardinal et al., pp. 2–3](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=3) use simple folds based on Arkin et al., successive layers, last bend wins, and full unfolding in this variant. On p. 6 their proof assumes that a new wrong sign needs an unfolding before correction. [Arkin et al., §2, p. 6 immediately after Fig. 5](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=6) specify that each paid operation creates fresh creases and divides the material into two rigid colors. At each selected crease the local left and right are colored differently and consistently. Conflicting propagation invalidates the fold. The following argument uses this local definition and ignores further physical restrictions. The examined PDF hashes are e056b4b45e4bab1c1c8a55ea3683e7a114685af9bb970688845f42ef0fe607a3 for Cardinal and d8575e9b0c509000c9ca9f1e5c29293f48582fd5510c447c336a29db532116ee for Arkin.

1. Walk the connected strip in **material order**. Between consecutive selected creases the color is constant. At each selected crease it switches. Hence the selected transverse crossings alternate direction along the strip. Their world sense is common and their material signs alternate. No assumption about sorted layer ranks is needed. Any prior bent joint within its rigid piece retains its bend. There are no duplicate writes in the phase.
2. A reflection at integer h changes a coordinate u to 2h−u, preserving parity. Thus a single turn writes only sites of one parity and those sites all have the same desired sign for either target. The number of correct writes exceeds incorrect writes by at most one per paid turn, even for odd stacks.
3. The first phase move starts on one straight piece. After i−1 moves there are at most 2^(i−1) straight pieces. A selected transverse crossing splits one such piece into two, and a straight piece can cross the hinge only once. Thus move i writes at most 2^(i−1) sites. This reasoning avoids requiring a single global coordinate map for the some-layers operation.
4. With k positive paid folds per phase, write A correct marks and B incorrect ones. At most 1 + 1 + 2 + 4 + … = 2^(k−1) are correct after rounding half of each turn's maximum up. Also A ≤ B+k. If L errors before become M after, then L−M ≤ A and B ≤ M. Hence, setting x=L+1 and y=M+1,

       x ≤ X(y,k) = y + min(2^(k−1), y+k−1).

**Shortest route to the asymptotic result.** Temporarily delete e = max(0,L−2M−1) excess errors at one abstract turn each. Since L−M ≤ M+k, this adds at most k−1 abstract turns. The remaining count L−e now obeys both original inequalities with endpoint M and cost k. Thus the original triangular bound applies to an abstract run costing at most twice as much as the actual program. This alone gives an Ω(log² n) lower bound. It uses no piecewise interpolation beyond Study 012.

These inequalities also suffice for the [earlier −3 derivation](../012/reset-audit.md). Its record method can be shortened. If 2ʲ = a ≤ y < 2a, the excess E = g(x)−g(y)−k can only be positive across 2a and at k ≥ j+2. For k=j+2 and z=2a−y, the supporting line at 4a of slope (j+2)/(2a) gives 2aE ≤ min(jz,(j+2)(j+1)−2z) ≤ j(j+1). For k≥j+3 the upper expression g(2y+k−1)−g(y)−k decreases weakly with k. At k=j+3 the supporting line at 4a of slope (j+1)/(2a) for j≥1 gives 2aE ≤ (j+1)(j+2)−2a ≤ j(j+1). For j=0, y=1 gives E≤0. Each record band pays this excess at most once. The sum of the allowances j(j+1)/2^(j+1) is 4. The following stronger argument incurs no cumulative allowances.

### An integer potential

The next derivation is an independent hand argument. The study’s separate Lean argument in Sharp.lean uses budget bands. The two routes reach the same dyadic inequality. Only the formal route and the model stated in its theorem belong to the machine claim.

Let Tⱼ = j(j+1)/2. For integers j ≥ 2 put bⱼ = 2ʲ−j−1. Define h on [1,∞) by linear interpolation of (bⱼ,Tⱼ−3). Its positive slopes pⱼ = (j+1)/(2ʲ−1) decrease from 1. Set H(y) = ceil h(y) at positive integers except H(6)=4. The integer values around the adjustment are H(5)=4, H(6)=4, H(7)=5. Thus H is nondecreasing, increases by at most one per step and H(1)=0. At each knot bⱼ the succeeding value increases by one, including across the adjustment.

**Claim.** H(X(y,k)) ≤ H(y)+k.

- For y=6 check k=1 through 5 directly. X is 7, 8, 10, 14, 16, and H is 5, 6, 7, 8, 9. For larger k the argument increases by one and the slope is at most one. Elsewhere lowering H at the output can only help.
- For k ≤ 2, X≤y+k suffices. For k≥3 and y≤b_{k−1}, choose i with bᵢ≤y≤b_{i+1}, i+2≤k. At k=i+2 use X≤2y+i+1. The difference h(2y+i+1)−h(y) is increasing on that band because the first argument lies in [b_{i+1},b_{i+2}] and 2p_{i+1}≥pᵢ. At the upper endpoint it is i+2. Increasing k by one increases the bound by at most one.
- For k≥3 and y≥b_{k−1}+2, use X≤y+2^(k−1). Concavity maximizes this h difference at y=b_{k−1}+2. It is k+3pₖ−2p_{k−1} ≤ k.
- At y=b_{k−1}+1 the extra integer rounding matters. Here X=bₖ+2. For k≥4, both sides reach exactly one unit above their knot values after taking ceilings since 0 < 2pₖ ≤ 1. For k=3, y=2 and X=6 are exactly why H(6) was adjusted. The unmodified ceiling would give 5 > H(2)+3.

Telescoping thus gives at least H(n+1) turns for any n. This grows as ½ log² n + O(log n) because bⱼ lies between consecutive powers of two for j≥3.

### The dyadic improvement

Induct on m ≥ 3 to show that a budget at most Tₘ−2 permits x≤2ᵐ−2. At m=3 compute the maximum permitted x for costs 0 through 4 directly from X. These values are 1, 2, 3, 4, 6. For m≥4 split off a first nonempty phase of k turns, leaving cost at most Tₘ−2−k for y. Empty programs are trivial.

- k=m. Induction gives y≤2^(m−1)−2. Add at most 2^(m−1).
- k≥m+1. Set r=k−m−1. Then H(y)≤T_{m−1}−3−r, so y≤b_{m−1}−r because H increases immediately after each knot and by at most one per step everywhere. Thus x≤2y+k−1≤2ᵐ−m.
- k≤m−1. Then H(y)≤Tₘ−3−(k−1). The right side is at least 5, so h(y) satisfies the same inequality even when y=6. Linear interpolation on [b_{m−1},bₘ] gives y≤bₘ−(k−1)/p_{m−1}, which holds trivially for smaller y since k−1<m. Consequently x≤bₘ + 2^(k−1) − (k−1)/p_{m−1}. The last two terms form a convex function of k, with endpoint values 1 and ((4−m)2^(m−2)+m−2)/m ≤ 1 for m≥4. This gives x≤2ᵐ−m.

This proves the lower bound Tₘ−1 at n=2ᵐ−1, which is **sharp in the arithmetic relaxation for m≥4**. Working backward from y=1, take costs 1, 3, 4, …, m−1, m+1. The penultimate value is 2^(m−1)−2, and the final X is 2ᵐ+m−4. Trim excess on the last step. This is an abstract witness. A legal folding program must also satisfy all geometry and layering constraints.

If this model match and argument survive review, the candidate sharpens the asymptotic order of [Theorem 2 and Corollary 1](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=5) from Ω(log² n / log log n) to Ω(log² n) and matches the order of the all-layer upper bound. The proof only uses alternating fresh writes, doubling and complete resets. A permitted paid turn that reopens an old crease, or a reset short of flatness, would require a new argument. Independent verification of the formalization against the model and a wider priority check remain important.

### Reproduction of arithmetic controls

Python 3 checked 1,310,720 integer potential transitions and all reverse recurrence costs through 820. For m=4 through 40 it found the claimed upper limits on X at costs Tₘ−3 and Tₘ−2 attained by arithmetic transitions alone.

```python
def T(m):return m*(m+1)//2
def b(m):return 2**m-m-1
def H(y):
    if y==6:return 4
    i=(y+1).bit_length()-1
    if y>=b(i+1):i+=1
    return T(i)-3+((y-b(i))*(i+1)+2**i-2)//(2**i-1)
def X(y,k):return y+min(2**(k-1),y+k-1)
for y in range(1,65537):
    for k in range(1,21):assert H(X(y,k))<=H(y)+k,(y,k)
print('integer inequalities',65536*20)
R=[1]
for c in range(1,T(40)+1):
    R.append(max(X(R[c-k],k) for k in range(1,c+1)))
    assert H(R[c])<=c
for m in range(4,41):
    assert R[T(m)-3]==b(m)
    assert R[T(m)-2]==2**m-2
    y=1
    for k in [1,*range(3,m),m+1]:y=X(y,k)
    assert y==2**m+m-4 and R[T(m)-1]>=y
    if m<=8:print(m,R[T(m)-3:T(m)])
```

## Study 013 integration check

The proof driver built from a clean temporary directory with Lean 4.19.0. All 53 dependency reports passed on the 04:14 UTC source snapshot. Reproduce from the research checkout with the following command.

    LEAN=/absolute/path/to/lean sh crease/reset/verify.sh --proof

- **Infinite all-layer model.** Crease.Reset.full_lower and fractional require a globally legal program and the matching final signs. They apply to the end-free rule. The model includes both moving sides, and a write at an illegal exterior point cannot disappear before the end of that phase. The odd_only theorem prescribes one whole odd class. For partial progress with pre-existing ink, see with_errors and its explicit scale assumption.
- **Two-color relaxation.** Crease.Colors.color_lower and color_odd compose fresh color switches with the [sharp arithmetic result](blocks.md). The color proof allows exterior motion and writes, with the score restricted to the interval of interest. It requires switches at the hinge with no earlier write there in that phase. It does not verify the choice of layers, collision avoidance, stack visibility or continuous motion. The transfer from the published model uses the [source analysis](prior.md). The four-turn example is a trace of this relaxation. The nine-turn arithmetic witness for 15 sites has no claimed geometric realization.
- **Review status.** The [independent read of the earlier proof](../claude/reset-review.md) covered the all-layer argument and its small exact checks. It predates the new coordinate proofs and does not cover the sharper centroid argument or the two-color extension. Keep the source correspondence separate from the Lean statement and the question of priority.

### Can the parents of a given turn alternate between peaks and valleys?

Only parents newly bent on the **immediately preceding** turn enter the centroid calculation. Older extrema may have both shapes. Near an immediately preceding parent p the position before that bend has form h + σ(z−p), with σ equal to 1 or −1. In fixed world coordinates, the fold sends this to h + ε|z−p|. The choice ε is common to the whole turn because a single moving side is used. The local factor σ disappears. Hence these parents are all minima or all maxima. On each affine chamber to the next child hinge, the orientations agree across parent sites on a fixed side and disagree across the two sides of one parent.

Test in fixed world coordinates on the saturated halving family, separately from the earlier bounded saturation search. Every sequence of moving sides for m=3 through 10 was run. For every turn after the first, both independent world senses and both target types were checked. The per-turn result suffices for arbitrary sense sequences because sense does not alter the position maps. In 2,040 paths, 16,384 groups of immediately preceding parents and 65,536 signed checks, every wrong-offset sum had magnitude 2^(m−2). This checks the orientation step only. The saturation proof is still handwritten.

```python
from itertools import product
runs=cohorts=checks=0
for m in range(3,11):
    n,c=2**m-1,2**(m-1)
    for sides in product((-1,1),repeat=m):
        x=list(range(n+2))
        h=c
        for j,side in enumerate(sides,1):
            delta=2**(m-j)
            signs={i:(x[i+1]>x[i-1]) for i in range(1,n+1)
                   if x[i]==h and x[i+1]!=x[i-1]}
            assert len(signs)==2**(j-1)
            if j>1:
                assert signs.keys()=={p+q*delta for p in parents for q in (-1,1)}
                assert len({signs[p-delta] for p in parents})==1
                assert len({signs[p+delta] for p in parents})==1
                for sense,pleat in product((0,1),repeat=2):
                    bad=[i-c for i,s in signs.items() if s^sense^(pleat*(i%2))]
                    assert len(bad)==len(parents)
                    assert abs(sum(bad))==c//2
                    checks+=1
                cohorts+=1
            parents=signs.keys()
            x=[h+side*abs(t-h) for t in x]
            h+=side*(delta//2)
        runs+=1
print('world paths, cohorts, signed choices',runs,cohorts,checks)
```

### What transfers between intervals

An immediate written consequence of the two-color theorem is a lower bound on any larger target containing an interval of r consecutive uniform or alternating requests. Translate material and world indices by the same integer to put this interval at 1 through r. Fresh switches, common sense and reflections remain valid. Exterior marks do not enter the score. Apply color_lower with 2ᵐ−1 ≤ r. The cost of the larger target is at least Tₘ−1. The same reasoning with color_odd works for a run of r identical requests on every second site of the material. This projection cannot transfer the stronger all-layer Tₘ statement directly because that statement forbids creases beyond the new interval.

The upper bound's dyadic reduction takes a different route. If a construction is known on length L=2ᵐ−1, then for L≤n≤2L the leftmost and rightmost blocks of length L cover the target. Run the translated construction on each with a reset between. Match the requested sign at the beginning of each block. Overlap is harmless because the second procedure writes exactly the same signs there. This preserves the asymptotic order for uniform and alternating requests when the dyadic construction is end-free. It does not check any numerical coefficient in the [published upper-bound construction](prior.md).
