# Placement, model boundaries and an obstruction to symmetric tails

14 December 2026 · Internal audit of the [height construction](../../height/height.tex). The formal results here establish the selection and arrangement of sites. The signed-tail obstruction below and the [four-relation argument for prescribed offsets](Transport.md) are separate hand proofs.

## From equal sums to a placement

The normalizing count at width n need only satisfy n³/2 ≤ Dₙ ≤ n³. The exact formula is dispensable. [Boundary.lean](Boundary.lean) covers all newly admitted equal-sum quadruples by four sets, one per coordinate in the extra fringe of width m. Fix that coordinate and two others. The last is determined. The resulting expansion of at most 4m(n+m)² is below Dₙ/10⁶ when 2²⁴m ≤ n.

[Scales.lean](Scales.lean) passes to an actual subproblem whose normalized score increases by a factor of at least 1.000001 on each failure. No monotonicity between arbitrary widths and no separate estimate for all padded windows is needed. Each block of 2²⁴ failures multiplies the score by at least 16 by Bernoulli's inequality. Starting at 1/(2·2⁴ᵃ), a+1 blocks would exceed one. Repeated floor divisions agree with a single division by the product. The available width budget covers every step because 24·2²⁴+24 ≤ 2²⁹.

Let α = #A/W, b = log₂(1/α) and a = ⌈b⌉. In [two_bands](../Select.lean), take S = n/2 and μ = v/2. A pair in either fiber has doubled radius y−x, so the band inequalities give the literal ranges [0.10S,0.11S] and [0.80S,0.90S]. The sum and difference determine the pair uniquely. The inequalities

    2²⁹(a+1) ≤ 2³⁰(b+1),     2ᵃ < 2/α

convert the original width assumption and give more than 2⁻²⁷ α² S distinct radii in each band. This suffices for the 2⁻⁴⁰ claim. [Radii.lean](../Radii.lean) also records the density form directly with integer powers.

[Tree.lean](Tree.lean) proves Midpoint.place. Suppose A lies in an integer interval of width W, with W ≤ 2ᵃ #A. For a depth d tree it suffices that

    W ≥ 2^(16 + 2²⁹ (2ᵈ − 1)(a+26)).

The child density exponent is 26+2a. Taking the child width to be n itself covers both sets of left endpoints, and the two child placements need not match. The exponent required at this depth exceeds that required in a child by exactly 2²⁹(a+26), which covers the cost of selecting a scale.

The conclusion gives a subset B ⊆ A and a pair of integers v,s. In lane coordinates the size is 4ᵈ, the midpoint is v/2, B is closed under x ↦ v−x and s is three times its diameter plus one. Each node uses two children of equal depth. If a child has midpoint u/2, then the other copy of that child is translated by v−u. The proof checks that this translation equals reflection about v/2 as sets. For the two children with midpoint numerators u,w and extents s₁,s₂ the guards are

    8s₁ ≤ 3(v−u),    8s₂ ≤ 3(v−w),    4(v−u) ≤ v−w.

Thus the geometric radii in a stride-six lane are 3(v−u), 3(v−w). Midpoint.place_budget replaces 2ᵈ by any proposed integer M ≥ 1 in the sufficient exponent, rounds down to a power of two and proves M² < 4 #B with 2ᵈ ≤ M.

**Boundary of the proof.** The Lean trees describe positions, translations, extents and separation. Interpreting the radii as turns, the assertion that all turns are legal, global stack bounds, last-write correctness and amortization over the entire target remain separate arguments. The Lean results above do not establish a leading constant for a height cap.

## Why changing the signs of a long tail is insufficient

One tempting route to the sharp constant is to append long increasing-jump tails from the uncapped construction to the symmetric groups from the height study. An unrestricted translation of an asymmetric tail need not land in the prescribed reflected group. Can we recover symmetry merely by selecting which side of a terminal peak supplies each desired mark?

**Proposition, hand proof.** Let 0 < t₁ < ⋯ < tₕ have strictly increasing consecutive differences. Choose at most one of −tᵢ, tᵢ at each index. A subset of these choices that is symmetric about any point has size at most

    1 + 2⌊(2h+1)/5⌋ + 2(1 + b(b−1)/2 + ⌊(h−1)/(b+1)⌋)

for every integer b ≥ 1. Taking b = ⌈h^(1/3)⌉ gives 4h/5 + O(h^(2/3)). In particular this method cannot make a fraction tending to one of a long tail symmetric.

**Proof.** Reflection around zero would require both signs at one index, so take a positive center after an overall change of sign. Let C be twice the center. There is at most one fixed point. Every other selected point belongs to exactly one of the following types of pair.

* Opposite signs give tⱼ − tᵢ = C for i < j. Order these m pairs by i. The end indices j increase too. The index gaps j−i strictly decrease since translating a fixed positive index gap to the right strictly increases the corresponding difference in t. Hence consecutive starts differ by at least two, and the first end index is at least m+1. Among the first m indices at most ⌈m/2⌉ are used by these pairs. It follows that h ≥ 2m+⌊m/2⌋, giving m ≤ ⌊(2h+1)/5⌋.
* Equal signs give tᵢ + tⱼ = C for i < j. Order these pairs by i. The end indices decrease. For two successive such pairs, let p be the increment of the start index and q the drop of the end index. The increases in t on the left equal the decreases in t on the right. Thus p/q equals the mean consecutive spacing on the right divided by the mean on the left. As the pairs move inward, the first mean strictly decreases and the second strictly increases. All ordered pairs (p,q) are distinct. Their p+q sum telescopes to at most h−1. There are at most b(b−1)/2 distinct positive integer pairs with p+q ≤ b and at most ⌊(h−1)/(b+1)⌋ remaining terms. Counting the first pair gives the last term of the bound after multiplying by two.

This argument concerns a single signed choice per increasing-jump offset in a common symmetric support. It leaves open alternating unrestricted placements across subtrees, more general folding dynamics and selections in which a terminal turn can make both arms useful.

## Independent controls

Run from this directory with Python 3.11 or later. The scripts do not import a solver.

~~~sh
python3 -B probes.py
python3 -B tails.py
python3 -B transport.py
~~~

* In 8,149 scale checks the largest normalized window energy increased 1,210 times on growing the width. On {0,2} it goes from 1/6 at width two to 6/19 at width three. At scale S=5 the set {0,1,8} hits both bands at different sums and fails the common-center condition. The set {0,4,5,9} requires a half-integer center at this scale. The script also reconstructs the 16-site asymmetric example from the two child translations. Removing one extreme destroys the reflection identity.
* There are 59,048 nonempty choices of distinct positive jumps up to ten and one sign at each jump. Enumerating every positive pair sum covers negative centers by global sign reversal. The largest symmetric subsets by length 1 through 10 have sizes 1,2,3,4,5,6,6,6,6,6. This bounded search cannot rule out larger jump choices. In fact the signed offsets −18,−7,3,12,25,34,44,55 have common opposite sum 37, and sorting their magnitudes gives strictly increasing jumps 3,4,5,6,7,9,10,11. At h = 10⁶ the proved ceiling with b = 100 is 829,703. Allowing equal consecutive jumps instead permits all h positions to be symmetric.
* The finite examples do not meet the enormous sufficient width. The theorem uses symbolic arithmetic to reach that regime.
