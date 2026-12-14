---
type: Project Plan
title: Study 016 · From saturated phases to neighboring gaps
generated:
  by: openai/codex
  at: '2026-12-14T14:29:54.709Z'
superbee_updated_by: openai/codex
---
# From saturated phases to neighboring gaps

[Protocol](../study-016.md) · [Fresh review](../claude/grid-referee.md) · [Exact values](../claude/exact-values.md) · [The previous price](../015/fable.md)

## Scope and first decisions

Study 016 independent review and board grooming, starting at bd1ab9f, a11f32d, 9eb6506. Infinite integer material with both guards. A paid turn moves a whole side, writing only at straight crossings. Old marks persist until overwritten and a free reset restores the entire flat line. Uniform and alternating targets are equivalent by reversing the rising sign at even hinges. All lower bounds here allow old tips to ride an axis and so also apply to a total contact ban. Neither arbitrary layer selection nor partial rewinding is included.

Challenge the conjecture that the triangular lower bound can be attained up to a bounded additive term. First control: n=7 reaches six turns, including three singleton corrections. A proof requiring all optimal phases to halve the number of errors would miss this case. Test the first four-turn obstruction at every ordering of rising signs, move sides and representative gap patterns. Limit any search bound to the tested region. The target is an unconditional argument from actual turns. Hand off the proof to the lead before publication and revisit the other contributors' evidence at integration.

## Reading the referee report with Study 015

The report's sharper Grid ceiling U uses at most 5(a−1) doublings, a−2 negations, 2(a−1) pivot calls and J odd completions. The second batch contains at most 2(K−1) mandatory stops. Relative to the Study 015 W ceiling the difference is 9(4a+11)+14(a−1). The leading coefficient 40 is unchanged. The ratio 80 compares an upper and a lower coefficient. A limit for the optimum need not be assumed.

The referee's factor of two looseness for the doubling count holds near a=33 and a=50. It cannot justify halving that coefficient asymptotically. At a=1+b⁵ the five-level traversal is regular. Each depth contributes (b−1)b⁴, so the actual count is exactly 5(b−1)b⁴. The ratio of the old estimate to the actual count tends to one. Likewise, the √(2J) path-length argument is specific to grid-constrained distances. Arbitrarily placed additional filler points require a different count, such as [the direction argument](../015/review.md).

The final referee report supersedes the older running status on the same review branch. It confirms the hand proof in the carried-tip model. The authors' interpretation and priority remain open. It did not audit [the 015 strict refinement](../015/chunks.md), whose prior overhead for the uniform word is an iterated logarithm, or the [shifted rewind construction](../015/rewind.md). Those are separate comparison baselines. The 2009 ISAAC theorem and journal theorem have different exponents and unfold assumptions. The [edition check](../015/rewind.md) remains necessary. Claims of fewer turns need same-length inputs and matching geometry. The several thousand times difference between forced-width and adaptive Grid at practical sizes is unrelated to the hand proof.

## Result on the triangular price

For n≥2ᵐ−1 and m≥4, the new written lower bound is Tₘ + ⌈(m−3)/16⌉. A second argument gives Tₘ + m/2 − 25, where Tₘ=m(m+1)/2. Use the larger bound, rounding up. For instance at m=50 the triangular baseline gives 1,275 and the first improvement gives 1,278. The correction is unbounded. The leading lower coefficient stays 1/2. Both contact conventions, both uniform signs and both alternating targets are covered. The Lean certificate for the baseline does not certify this extension.

See `crease/universal/referee.tex`. For one k-turn phase let N=2^(k−1), X and Y be the errors plus one before and after, d=X−Y, α=N−d, u=2Y−X. At k≥4 the adjacent phase, denoted with primes, obeys N/8 ≤ 2α+4α′+u+u′. Each fully split four-turn interval forces a pair of consecutive wrong sites which both fail a midpoint test. The next phase must either disagree on that interval or miss some splits. A disjoint count turns the exclusions into an additive cost. This also explains the first excluded triangular price at fifteen sites without enumerating fold trees. Existing error weights suffice for the first correction. A continuous potential through (0,0), (15/16,1/2), (1,1) within each octave gives the second correction by charging whole phase pairs.

A larger leading lower coefficient cannot follow from these scalar inequalities alone. Consider an abstract descent halving X=2ʲ exactly, spending j turns at one level and j+1 at the next, alternately. Its deficiencies and costs obey the pair inequalities, even though there need be no geometric realization. The next attack should quantify which signed reflection patterns can actually persist across several resets when a phase uses a few more turns than the doubling minimum.

### Independent checks

Run `node --test crease/universal/referee.test.mjs` from the source root. Direct replay examined 24,320 full four-turn cells across 95 gap triples and all 256 side and sign orders. A further 107,719 positive-length phase prefixes through five turns on eleven sites tested the last-turn argument, allowing carried tips and idle turns. 12,076 final turns touched an old tip, 94,019 had no fresh writes. These categories overlap.

For an independent check of the two potentials, minimize the second endpoint Z over all real error counts satisfying the scalar restrictions. Given consecutive capacities N and P, set Y=max(X/2,X−N). Then Z is at least max(Y/2, Y−P, (3X+Y−15N/8−4P)/6), dropping the last term for k<4. These expressions increase in Y, so no second variable is needed. Piecewise linearity allows exact integer checks at rational breakpoints, including all relevant turn-count pairs. There were 11,741 comparisons in bands j=4 through 10 and 16 for the finite argument, and 163,223 at j=49 and 64 for the stronger correction. Some endpoints repeat across cases. This arithmetic checks selected bands without extrapolating from their outcomes.

## Integration review

### Four preparations per level

The [carried-tip price](price.md) uses one paired axis and both endpoints before a descent. Each ordinary grid list costs at most J+3K stops and edge repairs. The paired dense sweep costs 3J, the transfer J+3K. These sum to 6J+9K. Represented powers are distinct even after centering because ranks increase and differ by less than L/2. A retained rank rises by at most six from the last retained lower rank. Popping only the top keeps ranks bounded by 6K. Every doubling sees a paired axis and uses two strictly separated radii below P/2. With four edge singles it costs at most a−ℓ+7. The initial depth has ℓ=a. At the remaining three depths, each produced exponent is charged at most once per depth. The weighted preparation part is at most 3a²/2, in addition to 2a(a−1) for the level batches. The leading coefficient 7/2 follows within the specified model.

The strict lift to a single reserved class with opposite requests at ±1 works after covering each center list from the two ends by dyadic blocks. With seven depths the leading preparation cost is at most twice (2+6/2)a². At ordinary guaranteed spacing, interpolation starts with gap one in S units. The transfer starts at one half in units of S/2 and thereafter takes gaps of at least one. Both sweeps have at most J stops, which matters for the threshold S/8≥2(2J)³. Counting J fillers and K mandatory stops separately would be insufficient to justify that threshold. The dense grid has J stops and the doublings already avoid ties. For smaller levels and the final odd completion one may split the batches. The strict auxiliary arms require opposite target signs at neighboring offsets. This proof cannot simply be used unchanged for a completely uniform word.

### A single active residue for mixed targets

The launch paths cover all radii through k. On every contributing row i≤N=⌈√k⌉, so floor(iv/N) takes every value from zero through 4i−1. Its successive differences vary by at most one, against a base increment growing by four. This yields O(√p) preparations and O(p) total radii for setup. In the accelerated phase, the arms at +iP and −(i+1)P relative to c+d give all 2Q shifts. Both signs use the same opposite partner modulo the original motif length, including odd p.

For M=P/p≥4096Q³, a section with k jumps stays within k+3 units of M/(2k) per jump, or M/(4k) in the first section. Rounding the internal endpoints costs less than one on each end. Neighboring section means differ by at least 512Q, more than the combined errors. Test `node --test crease/universal/anchor.test.mjs` for the shipped cases. A separate review sweep called `bridge(pM,Q,p,d₀,true)` for Q in {2,3,7,16,31,64,127,256}, p in {3,4,7,10,11}, every 0<d₀<p and M−4096Q³ in {0,1,2,3,1001}. All 1,200 paths and 26,492,700 jumps satisfied the jump bounds, strict increase, auxiliary residues and both-arm coverage.

Each main round pays for at most two dyadic preparations, costing 2(a−log₂ W+O(1)) together when nonempty. Summing at log₂ Q = (1/2+o(1))log₂ a gives the leading upper coefficient two. The early rate cutoff leaves only O(a+Q²) singles. Setup contributes O(a√p+p). The proof choice for Q grows past two beyond the JavaScript input range. Synthetic radii test that branch independently. A fixed very small motif and a growing motif with substantial setup cost should be reported separately.

### Final integration and coefficient three

Pages 16–18 improve the carried-tip coefficient from 7/2 to 3 by shifting all perturbations by the same odd factor R and using sequential labels in short blocks. The earlier measured program retains coefficient 7/2. I checked the regular label bound with positive starting labels 3,6, the unit versus multiple-of-three separation, the paired zero axis, both transfer branches and the exceptional first doubling. A regular top has no interior records below it. Distinguish endpoints consumed before and after the interior records. The congruence for U only needs modulus 2 to the power min(k,a). The extra preparation count is O(ab³). With six subdivision depths and m=4+⌊log₂(a)/8⌋ the strict lift gives coefficient nine for a single mixed parity. Here J²=O(a/log a), so even the quadratic interpolation premium is lower order. Both improved coefficients are hand results. I also checked the minor argument for strict concentration. Its frequency bound takes K fixed and cannot yet rule out dispersed supports.

## Exploratory follow-up only · A possible full extra turn per scale

The current release remains frozen at Tₘ + m/2 − 25. The following draft idea needs independent review before promotion. In particular, check the passage from finite ruler patterns to an arbitrary phase, all counting at boundaries and the proposed price function. There is no leading-coefficient claim.

For k≥5 put T,B,N,α,β,u as on page 5. I conjecture N ≤ 160α + 32(u+u′). Unlike the released neighbor inequality this removes the deficiency of the next phase. The next touched set T′ is symmetric about its first hinge irrespective of its cost. If F is reflection about that hinge, then |B△F(B)| ≤ 2|B△T′| ≤ 2(u+u′). The target lemma is that B itself cannot be close to reflection symmetry when the current phase is full.

Before the last five turns there are at most N/16 open straight intervals. At least N/16−β gain 31 bends, and at most β are deficient. A full interval is a common translated 31-site ruler. The root sign can differ, but the two flanks after every split have common orientation by side, so all later left/right sign choices are common. Build from the bottom up. Given a half-width R, the next two child centers are at ±(R+e) where e>0 is their clearance from the middle. This uses four independent positive unknowns. Two adjacent full intervals have root centers symmetric about their shared earlier tip by the affine flanks of that tip. Write their separation as 2(R+f) with a fifth positive unknown f.

Restrict each full tile to its first through last wrong sites, then reflect these closed intervals by F. These images are disjoint. At most 2(u+u′) have a disagreement between F(B) and B. A surviving interval contains at least 15 wrong sites. The closure of a deficient interval contains at most 32 wrong sites counting both ends. At most four surviving images meet it, two wholly inside and at most two crossing its ends. Thus unless N/16 ≤ 5β + 2(u+u′), a surviving image avoids every deficient closure. Its width is at most 2R. It can meet at most two adjacent full intervals plus their common old tip, since a complete full interval is wider than 2R. Its wrong sequence would be a contiguous subsequence of their wrong sites. A single isolated tile may be padded by another for this test.

The following Python 3 check rejected all 4,352 alignments. Each equality of gaps yields a row of integer coefficients on the five strictly positive clearances. A nonzero row of one sign contradicts equality. In 264 remaining cases two rows sum to such a certificate. This tests only the finite sublemma. It intentionally permits the intervening tip and both target root signs to vary independently. Replacing 5 by 4 does allow matches.

```python
from itertools import product
def plus(u,v):
    return tuple(x+y for x,y in zip(u,v))
def minus(u):
    return tuple(-x for x in u)
def positive(u):
    return any(u) and (min(u)>=0 or max(u)<=0)
def gaps(row):
    return [plus(y,minus(x)) for x,y in zip(row,row[1:])]
zero=(0,)*5
basis=[tuple(int(i==j) for i in range(5)) for j in range(5)]
checks=pairs=0
for signs in product((0,1),repeat=4):
    radius=zero
    cells=[(zero,None)]
    for s,e in zip(signs,basis):
        d=plus(radius,e)
        radius=plus(radius,d)
        def half(offset,flag):
            return [(plus(x,offset),flag if x==zero else tag) for x,tag in cells]
        cells=half(minus(d),1-s)+[(zero,None)]+half(d,s)
    def bad(flag):
        return [x for x,t in cells if t or (x==zero and flag)]
    mid=plus(radius,basis[4])
    for u,v,w,t in product((0,1),repeat=4):
        a=gaps(list(map(minus,bad(u)[::-1])))
        b=gaps(bad(v)+([mid] if t else [])+[plus(x,plus(mid,mid)) for x in bad(w)])
        for i in range(len(b)-len(a)+1):
            rows=[plus(x,minus(y)) for x,y in zip(a,b[i:])]
            checks+=1
            if any(map(positive,rows)):
                continue
            pairs+=1
            assert any(positive(plus(x,y)) for x,y in product(rows,repeat=2))
print(checks,pairs)
```

### Candidate price argument for a referee

Write X=2ʲ(1+x), j=⌊log₂ X⌋, with X,Y,Z consecutive errors plus one. Use h(x)=max(0,160x−159) on [0,1] and

H(X) = Tⱼ+j + 4096x + (j+2−4096)h(x) + 1/√X.

This is continuous. Use it only for j≥4096. Dropping the final term gives an exact halving decrease of j+1+h(x). On [X/2,X] for j≥4097 the slopes are between 4095/2ʲ and 320(j+2)/2ʲ. For k<j, let r=j−k. If r≤16 then Y−X/2≥2ʲ⁻² covers r+3 units of slack easily. Otherwise the drop is at most 160(j+2)2⁻ʳ, below k−1 for k≥2. Thus every phase of cost 2 through j−1 has slack at least one. A singleton has slack at least 1−320(j+2)/2ʲ.

While j≥4098, charge single phases whose price covers H(X)−H(Y). A deficit requires either k=j, in which case x<1/160 by capacity and the lower slope, or k=j+1 and x>159/160. In either case the deficit is at most one and u<X/1024 by the lower slope. Then α=N−X/2+u/2 ≤ N/320+u/2. The proposed stronger inequality implies N/2 ≤ 112u + 32u′, so u′≥N/128 and Y<0.51X. Charge the next phase too. At j′=⌊log₂ Y⌋≥4097, a next cost at least j′ has slack greater than one by u′ and the lower slope. A cost at least two but below j′ has slack at least one as above. For a singleton, the tiny loss 320(j′+2)/2ʲ′ is smaller than the previous phase’s extra saving 1/√Y−1/√X. This would prove pair charging without accumulated loss. Below the cutoff use the old Φ lower bound, differing by at most a fixed constant. The candidate conclusion is Tₘ + m − O(1). All of this subsection is exploratory, outside the release and the kernel.
