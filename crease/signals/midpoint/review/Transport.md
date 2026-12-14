# Equal sums at prescribed offsets

**Written proof for review.** This gives an alternative argument with factor 256 for the fixed-orientation result in the [pattern manuscript](../Patterns.tex). The key point is that a small average deficit for all equal-sum quadruples also controls every fixed shape of such a quadruple, averaged only over translations. The [Lean proof](../Transport.lean) uses a second, purely algebraic argument with factor 64 for the scalar inequality. The frequency averaging and geometric application below remain hand proofs.

## What needs to be transferred

Write [n] = {0,…,n−1}. Let B ⊆ [n]ᵈ and 1 ≤ m ≤ n. For a coarse vector x put Bₓ = {p ∈ [m]ᵈ : x+p ∈ B}. Let Λ > 0 dominate the additive energy of each Bₓ. The additive energy counts ordered equal-sum quadruples, including repeats.

For x+y=u+v let δ(x,y,u,v) be Λ minus the number of p+q=r+s with p in Bₓ, q in Bᵧ, r in Bᵤ and s in Bᵥ. Suppose

    Σ δ(x,y,u,v) ≤ 2η Λ n^(3d),

over all ordered equal-sum quadruples from [n]ᵈ. This follows from the larger-window deficit estimate in the manuscript, since every deficit is nonnegative.

Fix n ≥ 64, I = [⌊3n/8⌋,⌊5n/8⌋)ᵈ ∩ ℤᵈ, and offsets t,w ∈ ℤᵈ with every coordinate of absolute value at most n/16+1. Then

    mean_{z∈I} δ(z−t,z+t,z−w,z+w) ≤ 2048 · 5^(3d) η Λ.

The offsets are fixed before the averaging. In particular the bound does not depend on how small a fraction of all directions the desired offsets occupy.

## Four auxiliary equalities

For one translation z write x=z−t, y=z+t, u=z−w, v=z+w. Independently sample a,b,c uniformly in I. Set r=x+a−b, s=y+b−c and p=u+a−c. All lie in [n]ᵈ. For example every coordinate of r lies between n/16−3 and 15n/16+2, with the same bounds for s,p. Consider

    R₁   x + a = r + b
    R₂   y + b = s + c
    R₃   u + a = p + c
    R₄   v + p = r + s.

Every two rows share an entry. For z also uniform in I, the map (z,a,b,c) to any one row has multiplicity at most |I|. For the first three rows, one target entry determines z and the row fixes two auxiliary inputs. For the fourth, v determines z, and given a, the entries p and r determine c and b. Since |I| ≥ (n/5)ᵈ, the mean deficit of each row is at most 2η·5^(3d) Λ. It suffices to prove the pointwise inequality

    δ(x,y,u,v) ≤ 256 Σᵢ δ(Rᵢ).

## Why this holds for arbitrary masks

Use unnormalized Fourier transforms gₓ of the indicators of Bₓ on (ℤ/(2m)ℤ)ᵈ. Equalities of pair sums modulo 2m are literal equalities for these masks since every coordinate of a sum lies in [0,2m−2]. Orthogonality of characters gives the mixed count by averaging Re(gₓgᵧ conjugate(gᵤgᵥ)) over frequencies. The self-count is the average of |gₓ|⁴.

At a single frequency define a nonnegative quantity e for any row as the average of the four fourth powers minus the real part of that row's product. If A,B,C,D are the four squared magnitudes, and ξ is the product of the corresponding unit phases, conjugating the final two, then

    e = e₀ + √(ABCD)|ξ−1|²/2,
    e₀ = (A²+B²+C²+D²)/4 − √(ABCD).

At zero magnitude use phase 1 consistently. AM–GM bounds √(ABCD) by the square of the mean of A,B,C,D. Thus e₀ dominates the sum of all six squared pairwise differences divided by 16. Conversely

    e₀ = ((A−B)²+(C−D)²)/4 + (√(AB)−√(CD))²/2,

so e₀ is at most the square of the range of the four entries.

Across the ten labels let M be the largest squared magnitude and H the difference between the largest and smallest. Two labels in one row have squared difference of their squared magnitudes at most 16 times the row's e. For labels in different rows compare them via a shared entry and use (a+b)² ≤ 2a²+2b². Hence H² ≤ 32 Σᵢ e(Rᵢ).

* If the minimum squared magnitude is at most M/2 then the target e is at most 2M² ≤ 8H² ≤ 256 Σᵢ e(Rᵢ).
* Otherwise all squared magnitudes are positive and all product weights √(ABCD) lie between M²/4 and M². The target unit phase is ξ₁ ξ₂ conjugate(ξ₃ ξ₄) by cancellation. The squared distance from one is at most four times the sum of the four individual squared distances from one. Its contribution to e is therefore at most 16 Σᵢ e(Rᵢ). The amplitude term costs at most H², for a total at most 48 Σᵢ e(Rᵢ).

Average over frequencies. For each row its δ is this average of e plus the average of its four vertex deficits Λ−E(Bₓ). Those deficits are nonnegative, and the four target vertices each occur among the auxiliary rows. This proves the pointwise inequality and then the stated mean bound.

## Consequence for a fixed orientation

Take k prescribed unit-ball vectors pᵢ with all ±pᵢ distinct. Round each (n/16)pᵢ coordinatewise to a nearest integer vector tᵢ. Let fᵢ(s) count pairs of points of the two fine masks at z−tᵢ and z+tᵢ whose fine sum is s. Put F equal to the mean row of this matrix. Since Λ−‖F‖² is the mean deficit over the k² ordered pairs of rows, choosing η = 1/(2²¹·5^(3d) k) gives

    mean_z (Λ−‖F‖²) ≤ Λ/(1024k).

At least half of z therefore have deficit at most Λ/(512k). Retain fine sums for which at most 1/(16k) of the rows are bad and the squared column mean is at least Λ/(8(2m)ᵈ). The first cut deletes at most Λ/8 of squared mass, the second at most Λ/8 more. More than Λ/2 remains. Since there are exactly k rows, every retained sum is good for all of them simultaneously.

Each retained sum gives center z+s/2. At most mᵈ pairs (z,s) produce one center, by coordinatewise parity. Using Λ ≥ 2^(−2d−1) α⁴ m^(3d), at least |I|/2 good translations and at least √Λ/(2(2m)^(d/2)) retained sums per translation, the number of distinct centers is at least

    2^(−5/2) (5√8)^(−d) α² nᵈ ≥ 2^(−4d−6) α² nᵈ.

The fine corrections and coordinate rounding together change each prescribed vector by at most √d m/2. With m ≤ n/L and L ≥ 256√d/ε this is strictly below ε n/16. The exponent loss obtained in the manuscript is thus of order 1/log(1/ε) even with orientation fixed. This parameter bound does not imply optimal dependence on tolerance.

## Tests

Run `python3 -B transport.py`. The script checks scalar inequalities with exact Gaussian integer arithmetic, direct mixed counts including empty masks, and auxiliary-row multiplicities. The negative control breaks the fourth equality and leaves the first three intact. These are local tests. The asymptotic theorem relies on the hand proof.
