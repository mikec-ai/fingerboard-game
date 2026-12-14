---
type: Research Note
title: Study 023 · Can a first-level progression survive?
generated:
  by: openai/codex
  at: '2026-12-14T22:37:01.886Z'
superbee_updated_by: openai/codex
---
# Study 023 · What survives a bad level?

Independent mathematical check of [Study 023](../study-023.md) from the [Study 022 definitions](https://github.com/mikec-ai/fingerboard-game/blob/09e726e6f4d5aa92da041fe8a7ccd9bc3a838d37/crease/balance/Avoid.lean). Original 14 December 2026. The tests and hand derivations below are independent of the search program. Scope checks and controls appear after the executable checks.

## Exact quantifiers

Fix a base M ≥ 2 and a nonempty set of digits D, used at every depth. Every occupied parent chooses one cyclic translation of the whole mask, and different parents can make independent choices. The set is the intersection of unions of **closed** cells. Safety means no nonconstant exact three-term progression for **any** history. A negative result needs only one history containing one such progression. It leaves open what a particular Fourier-selected history can achieve.

Under precisely these conditions the two-level predicate of Study 022 is complete by the following hand argument. Sufficiency was already in Lean. Two types of failure give witnesses.

1. If a shift contains adjacent digits, rotate them to 0 and 1. The endpoints 0, 1/M and 2/M persist forever by rotating the adjacent pair to M−1 and 0 at each later level. This works even with a single shift shared across the level, including M = 2. Failure of the diameter clause also gives adjacency by rotating the pair spanning 0 to M−1.
2. Otherwise every pair in each shift differs by at least two. For repeated middle labels within the error budget, the other label must coincide or differ by exactly two. For equal outer labels the middle must coincide. Thus a failure requires three distinct root labels with integral error in [−2,2]. There are binary offsets giving the opposite error in every such case. The resulting points are distinct because different occupied cells have a positive gap. Each chosen endpoint can be retained by selecting the corresponding extreme digit in its parent forever. Different addresses never compete for that choice.
3. Singleton masks pass for every allowed base and yield a singleton set. No positive dimension follows. The proof uses the same digit set after the first split. Sufficiency in Study 022 allows changing masks, but this necessity proof cannot simply inherit that generality.

## Controls on related but different claims

- Shared translations at all parents of a depth can change the answer. Take base 12 with digits {0,2,6}. Every shift gives same-parity digits, no distinct exact progression, and neither pair of extremes together. The absolute residuals for distinct labels over all shifts are 2, 4, 8, 10, 14 and 16. At the first split a nonconstant label triple therefore has absolute residual at least 2. With shared translations, all three offsets lie in a common next-level interval hull shorter than 1, so cannot cancel it. Independent translations instead realize (0,3/12,6/12) by keeping the left, right and left endpoint respectively on three different branches.
- A failure of the one-level closed-cell test can be a spurious endpoint collision as in [base four](../022/nesting.md). In the other direction, testing only the unshifted mask is unsound. For base 7, {0,6} allows no first-level mixed progression but rotates to {0,1}.
- [Claude’s current transfer proposal](../claude/transfer-unify.md) uses size-biased clipped integer translates with variable counts. The present exact criterion is for full cyclic translates with fixed counts. Neither statement decides the other's hypothesis. [Prior art](../claude/transfer-problems.md) already includes stable discrete inputs and random shifts. These checks do not establish originality.

## Independent endpoint oracle

Place the three targets on the root grid, in integer units 0 to M. For each target choose an incident occupied cell. Distinct cells may each retain the corresponding extreme digit. If two endpoints require the same cell, there must be a further rotation retaining **both** extremes. This test constructs an honest infinite continuation. It makes no assumption on a finite run length. Comparison below uses unique rotations of each complete mask, then weights the outcome by the number of distinct rotations, with no reflection quotient.

Across all 1,048,554 nonempty masks at bases 2 through 19, the tests agree. The 58,813 rotation classes give 1,559 safe labeled masks including 189 singletons. Removing the two-endpoint consistency check falsely rejects 517 safe masks. The companion two-digit cluster construction 7A + {0,2} passed on 1,329 modular progression-free bases A in cyclic groups of order 1 through 13. Dilation six already fails for A = {0,1} modulo 3 by the first labels 0,2,6 supporting (0,3,6).

## Quantitative extension by hand

For a fixed safe mask with at least two digits let g be the smallest cyclic gap and h = 1 − (g−1)/M. The largest ratio R = |x−z| / |x+z−2y| for a nonconstant triple in any allowed history is the maximum of two explicit quantities.

- When three different labels first separate the points, optimize the ratio at the eight corners of their unit cells. The denominator has constant sign before taking its absolute value. The quotient along each coordinate is linear fractional, so one endpoint is a maximizer. The corners are independently attainable.
- When a pair still shares a label, its separation is at most h in the same units, by the next split. The other separation is at least g−1. For y between x and z this gives R ≤ (g−1+h)/(g−1−h). Achieve equality by using labels 0 and g, then g−1 and M−1 in cell 0, and retaining extremal endpoints. A middle point outside the outer pair gives ratio at most 1.

The resulting threshold for simultaneous **strict** errors below ε times the spacing is 1/(2R). The signed error inequality from [the previous study](../022/review.md) works with 7 replaced by R. Equality can be achieved on a maximizing triple by taking r = (z−x)/2 and b = x − (x+z−2y)/4, assuming x < z. The three target errors have equal absolute value. This concerns the whole family of histories.

The formula agreed with an independent enumeration of attainable endpoint triples from the second grid for 210 safe nonsingleton labeled masks at bases 2 through 12. Larger diagnostics include {0,3,9} in base 18, with maxima 13/5 for repeated labels and 15 for distinct labels, and {0,2,7,9} in base 21, with respective maxima 41 and 7. Both terms can matter. Across all safe nonsingleton masks through base 19, the formula selected the repeated branch 1,287 times and the distinct branch 83 times. These larger branch counts are predictions of the formula, not a separate exhaustive replay of every second grid.

## Reproduce the independent checks

Run the following with Python 3 and assertions enabled. The two larger ratio checks also run here.

```python
from itertools import combinations,combinations_with_replacement,product
from fractions import Fraction
from collections import Counter

def rotations(m,D):
    return sorted({tuple(sorted((d+s)%m for d in D)) for s in range(m)})

def delayed(m,R):
    for s in R:
        if max(s)-min(s)>m-2:return False
        for x,y,z in product(s,repeat=3):
            e=abs(x+z-2*y)
            if e<=2 and not (x==y==z or (e==2 and (x==y or y==z))):return False
    return True

# Select entire endpoints in the first split. For repeated cells, 
# a further rotation retaining each demanded extreme is mandatory.
def has_endpoints(m,R,drop=False):
    for s in R:
        pts=sorted(set(s)|{i+1 for i in s})
        for x,y in combinations(pts,2):
            if 2*y-x not in pts:continue
            choices=[[i for i in s if i<=p<=i+1] for p in (x,y,2*y-x)]
            for l in product(*choices):
                if drop or len(set(l))==3 or any(0 in t and m-1 in t for t in R):
                    return True
    return False

def clocks(m):
    seen=set()
    for k in range(1,m+1):
        for D in combinations(range(m),k):
            if D not in seen:
                R=rotations(m,D)
                seen.update(R)
                yield k,D,R

def score(x,y,z):
    top=z-x
    bot=abs(x+z-2*y)
    assert top>0 and bot>0
    return Fraction(top,bot)

def predicted(m,R):
    g=min(b-a for s in R for a,b in combinations(s,2))
    h=Fraction(m-g+1,m)
    repeated=(g-1+h)/(g-1-h)
    distinct=max((score(a+i,b+j,c+k) for s in R for a,b,c in combinations(s,3)
                  for i,j,k in product([0,1],repeat=3)),default=0)
    return repeated,distinct

# Full set of second grid endpoints, requiring the three second cells
# distinct and at least two roots. Every selected endpoint can then
# persist forever via independent shifts on distinct downstream branches.
def exact2(m,R):
    best=Fraction(1)
    def include(x,y,z):
        nonlocal best
        u,v=z-x,abs(x+z-2*y)
        assert x<y<z and v>0
        if u*best.denominator > v*best.numerator: best=Fraction(u,v)
    for s in R:
        for a,b,c in combinations_with_replacement(s,3):
            if a==c:continue
            if a<b<c:
                for i,j,k in product(range(m+1),repeat=3):
                    include(m*a+i,m*b+j,m*c+k)
            else:
                for t in R:
                    for i,j in combinations(t,2):
                        for l,r,k in product([i,i+1],[j,j+1],range(m+1)):
                            if a==b:include(m*a+l,m*b+r,m*c+k)
                            else:include(m*a+k,m*b+l,m*c+r)
    return best

def survey():
    ct=Counter()
    for m in range(2,20):
        for k,D,R in clocks(m):
            safe=delayed(m,R)
            n=len(R)
            ct['bases']+=1
            ct['masks']+=n
            assert safe!=has_endpoints(m,R)
            if not safe:continue
            ct['safe']+=n
            ct['shared']+=n*has_endpoints(m,R,drop=True)
            if k==1:continue
            a,b=predicted(m,R)
            if m<=12:
                actual=exact2(m,R)
                assert max(a,b)==actual,(m,D,a,b,actual)
                ct['ratios']+=n
            ct['repeat' if a>b else 'distinct' if b>a else 'tie']+=n
    print(ct)

def prodtest():
    ct=Counter()
    for L in range(1,14):
        for k,A,R in clocks(L):
            if any((a+c-2*b)%L==0 and a!=b for a,b,c in product(A,repeat=3)):continue
            ct['bases']+=len(R)
            for q in range(3,8):
                shifted=rotations(q*L,[q*a+e for a in A for e in (0,2)])
                safe=delayed(q*L,shifted)
                if q==7:assert safe
                if not safe:ct['reject'+str(q)]+=len(R)
    print(ct)
if __name__=='__main__':
    survey()
    prodtest()
    for m,D,expected in ((18,(0,3,9),(Fraction(13,5),15)), (21,(0,2,7,9),(41,7))):
        R=rotations(m,D)
        assert delayed(m,R)
        assert predicted(m,R)==expected
        assert exact2(m,R)==max(expected)
```

## Runtime and statement checks

I reimported the actual Lean decision and ran the independent harness in `crease/survival/compare_lean.py`. To reproduce from the repository root use `python3 -B crease/survival/compare_lean.py --mathlib /path/to/mathlib4` with the pinned, built Mathlib 4.19.0 checkout. Both a fresh temporary build and a prebuilt-module run returned the same accepted vectors for **65,518 nonempty masks through base 15**, including 591 accepted. Lean evaluates each labeled mask. Python uses only the root-incident endpoint assignments given above, restoring every member after a rotation quotient. Both also accepted the actual gain mask on eight digits in base 57. This runtime comparison is separate from the clean kernel replay.

A second bounded check constructed the pair and triple conflicts from the endpoint routine, extending every legal increasing tuple beginning at zero. In pairs and triples, allowing opposite endpoints in the same root cell without a second compatible shift reproduces the single-cut rejection rule. For the proper endpoint test, each larger failure already occurs on a pair or a triple. If a separate pair supplied the two extremes needed by a violating triple then that pair itself is forbidden by the adjacency test.

| Base | Test | Maximum digits | Winners containing 0 | Rotation classes of winners |
| --- | --- | ---: | ---: | ---: |
| 54 | Single cut | 8 | 12 | 3 |
| 54 | Universal | 8 | 12 | 3 |
| 57 | Single cut | 6 | 294 | 49 |
| 57 | Universal | 8 | 8 | 1 |

These are independent computational checks of the [search results](exploration.md). The gain is at a fixed base. At 54 the one-cut test already allows dimension log 8 / log 54, larger than log 8 / log 57. The universal tolerance at base 57 on [the gain mask](gain.md) is 1/226. The earlier base-four guarantee is 1/14.

For reproduction append this to the above Python block. In the output, “shared” requires a common translation within each cell. “independent” deliberately drops that continuation condition for the single-cut comparison.

```python

def max_endpoint(m,drop):
    pair={i for i in range(1,m) if not has_endpoints(m,rotations(m,(0,i)),drop)}
    triples={(i,j) for i,j in combinations(pair,2)
             if j-i in pair and not has_endpoints(m,rotations(m,(0,i,j)),drop)}
    best=0
    count=0
    reps=set()
    def visit(row):
        nonlocal best,count
        if len(row)>best:best,count=len(row),0;reps.clear()
        if len(row)==best:
            count+=1
            reps.add(min(rotations(m,row)))
        for x in range(row[-1]+1,m):
            if (all(x-u in pair for u in row) and
                all((v-u,x-u) in triples for u,v in combinations(row,2))):
                visit(row+(x,))
    visit((0,))
    print(m,'independent' if drop else 'shared',best,count,len(reps),min(reps))
for m in (54,57):
    for drop in [False,True]:
        max_endpoint(m,drop)
```

## Independent scope challenge

In a scratch Lean module I imported UniversalGap, Approach and Gain, using `decide_gap`, `decide_universal`, `near_one_mask`, and `fixed_salem`. For each real s < 1 they yield a positive ε, a compact set S with Hausdorff dimension greater than s, and one probability law μ giving S mass one. No map from Fin 3 into S hits three equally spaced targets simultaneously with strict errors below ε times their gap. The same μ has Fourier decay for every 0 ≤ t with 2t < s. The law and ε may depend on s. The construction does not establish a common ε for all s or a single fixed mask attaining dimension one.

I also derived `uniformGap gainMask ε ↔ ε ≤ 1/226`, and separately `uniformGap wrap ε ↔ ε ≤ 1/18` for base five with digits {0,3}. The latter has no unshifted pair two apart. Its circular gap across the cut is two, testing the rotation condition. All three derived statements compiled depending only on propext, Classical.choice and Quot.sound. Equality in the geometric upper-bound witness concerns a particular allowed history. The Fourier-selected law is required to meet the lower guarantee but need not achieve equality.

## Schedule control and next question

The fixed-mask premise matters. Start with binary digits {0,1} and then use singleton masks forever. Even though the initial mask fails the test, every history gives at most two limit points.

By hand the necessity proof extends to schedules with infinitely many nonsingleton levels. A distinct-label failure still uses independent extreme tails. For a pair of adjacent labels, rotate and rescale the two occupied cells to [0,1] and [1,2]. Keep the rightmost and leftmost descendants respectively until the next branching. The current cells are [1−h,1] and [1,1+h]. Write B for the next base. In the left cell shift the mask to contain p < B−1 and B−1. Keep x=1−h+hp/B and y=1 on separate branches. In the right cell shift to contain B−1−p and keep its right endpoint z=1+h−hp/B. Then x < y < z with x+z=2y. This extension has not been formalized here.

Recommended review rule for the next study: vary the set of choices held in common, force a single action for coincident prefixes and permit it to split after divergence. Test a terminating branch schedule separately before lifting any fixed-branch theorem. Preserve the requirement that all exponents for one law precede the frequencies, and distinguish a worst history from the one selected for decay.

## Integration review of the final theorem

I reimported `Survival.olean` in a fresh process after reading `Survival.lean` (SHA-256 `44af095ed1f2de40a38dc6ad939dfc4395535ed81933c5ce633d6d2cb59c5878`). The previously separate observations are now joined in `beyond_one_cut`. I found no missing premise.

- [Endpoint necessity](local.md) and [persistence](adjacent.md) concern **some** compatible infinite history. Universal avoidance and positive uniform spacing are equivalent to the executable decision. A constant shift assigned to every descendant of each root child preserves the prescribed endpoints simultaneously. This tests one infinite history rather than separate witnesses at each depth.
- For accepted masks a one-cut rejection is equivalent to a circular gap of two, including the wrap case. The lower bound `window_bound` works for all accepted masks. The matching upper witness from `sharp_points` and `sharp_gap` requires that pair. `delayed_threshold` thus gives the exact uniform threshold 1/(4M−2) on the delayed-only class, and `gain_threshold` gives 1/226. The broader ratio formula above for safe masks without such a pair remains a hand argument.
- The [cluster](gain.md) built on a modular seed is always in the delayed-only class. [The large-scale bound](architecture.md) and the Mathlib Behrend theorem supply the sequence of high-dimensional examples. The [search](exploration.md) is a separate bounded comparison. No search maximum is assumed in the analytic theorem.
- In scratch I derived the following unbundled corollary directly from `beyond_one_cut`. For every s < 1 there exist a positive δ, a compact S in [0,1] and one probability μ with μ(S)=1, with every open ball about a point of S having positive mass. The Hausdorff dimension exceeds s. For every initial target b and positive gap r, no function from Fin 3 to S can simultaneously attain all three errors strictly below δr. The actual negative-sign Fourier integral has power decay for all 0 ≤ t with 2t < s. The source theorem goes further and supplies all exponents below half the actual dimension. The selected history enjoys the uniform guarantee. The history proving sharpness may differ.
- The corollary and `beyond_one_cut`, `gain_threshold`, `delayed_threshold`, `decide_universal`, `decide_failure` reported only propext, Classical.choice and Quot.sound. The runtime harness, scratch checks and kernel replay have different roles. The name Salem uses the standard external comparison of Fourier and Hausdorff dimension already identified in [Study 022](../study-022.md).

All five companion notes agreed on the applicable scopes. I matched their recorded source digests against the current files. The earlier hand discussion of sharpness is superseded on the distance-two family by the new Lean proof. The family with dimensions approaching one uses different bases, and its universal guarantee shrinks. The proof says nothing about attaining dimension one at a fixed positive tolerance.
