# Two separated families of pairs with the same sum

**14 December 2026 · Hand proof for review.** This is a local selection lemma for the [height study](../README.md). Its conclusion concerns integers. Gaussian averaging is only a way of proving existence. The [finite controls](energy.py) use exact enumeration for discrete witnesses.

Let A be a nonempty subset of W consecutive integers. Put α=|A|/W and a=log₂(1/α). Suppose

    log₂ W ≥ 16 + 2³⁰(a+1).

Then some real S and half-integer μ (an integer is allowed) satisfy

    W · 2^(−2³⁰(a+1)) ≤ S ≤ W,

and each of the following disjoint intervals contains at least 2⁻⁴⁰ α² S distinct radii r with both μ−r and μ+r in A.

    [0.10 S, 0.11 S]     and     [0.80 S, 0.90 S].

In particular S≥2¹⁶. All pairs have exactly the same integer sum. Within either family all radii lie in the same translate of the integer lattice, and the same translate works for both families. The numerical constants leave substantial slack.

## 1. A local energy with no subdivision loss

Thicken each element of A by the closed interval of radius 1/10 and write f for the indicator of the union. For a positive scale s let

    Yₛ = (V+T, V−T, V+U, V−U)

where V,T,U are independent centered real Gaussian variables with respective variances s²/4, s²/2, s²/2. For a vector z satisfying z₁+z₂=z₃+z₄ set

    Eₛ(z) = expectation of ∏ᵢ f(zᵢ + (Yₛ)ᵢ),
    M(s)  = sup over real c of Eₛ(c,c,c,c).

**Mixed centers.** For every coherent z as above, Eₛ(z)≤M(s). To verify this, let pᵢ(x) be f(x) times the normal density of mean zᵢ and standard deviation s. Write ∗ for convolution and set

    I(p₁,p₂,p₃,p₄) = ∫ (p₁∗p₂)(x)(p₃∗p₄)(x) dx.

Then I=Eₛ(z)/(2s√(2π)). Indeed parameterize the four convolution arguments by z+Yₛ using coordinates v,t,u. The change from (v,t,u) to (x,z₁+v+t,z₃+v+u) has absolute determinant 2, since x=z₁+z₂+2v. The product of the four original densities has exponent −(2v²+t²+u²)/s². With f identically one, I is the squared L² norm of a Gaussian density of variance 2s². This gives the normalization.

For real functions p,q here write p̃(x)=p(−x). Expanding the square and changing variables gives

    ∫ (p∗q)² = ∫ (p∗p̃)(q∗q̃)
             ≤ (∫ (p∗p)² · ∫ (q∗q)²)^(1/2).

The inequality is Cauchy–Schwarz with the identity applied again to p,p and q,q. A further Cauchy–Schwarz gives I≤∏ᵢ I(pᵢ,pᵢ,pᵢ,pᵢ)^(1/4). The normalizations cancel exactly, proving the mixed bound.

For S>s, let D=√(S²−s²). The sum of independent copies Y_D and Yₛ has law Y_S, by adding the variances of V,T,U. Condition on Y_D. Every vector (c,c,c,c)+Y_D is coherent, so the mixed bound proves

    M(S) ≤ M(s) ≤ 1.

The exact factor one matters over many scales.

## 2. A scale with small energy drop

At scale W take c at the midpoint of the W integer sites and p the product of f with the Gaussian density there. The thickening is inside [c−W/2,c+W/2], where the density exceeds 1/(4W). Thus ∫p≥α/20. The support of p∗p has length at most 2W. Cauchy–Schwarz and the preceding normalization give

    M(W) ≥ 2W√(2π) ∫ (p∗p)² ≥ (α/20)⁴.

Take η=10⁻⁵ and J=⌈2²¹(a+1)⌉. For some j with 0≤j<J, the scales S=W/20000ʲ and s=S/20000 satisfy M(S)>(1−η)M(s). Otherwise iteration gives

    M(W) ≤ (1−η)^J ≤ exp(−η J) < (α/20)⁴,

because η J>4(ln 20+a ln 2). The scale claim follows from J log₂ 20000 ≤ 2³⁰(a+1). Pick c with E_S(c,c,c,c)>(1−η)M(s).

## 3. Force two different radii at that scale

Decompose Y_S=Y_D+Yₛ independently as before. Use the event B on the large-scale variables alone given by

    |T_D|/S ∈ [0.102,0.108],     |U_D|/S ∈ [0.82,0.88].

Each absolute-value density at y in these intervals is 2 exp(−y²/D²)/(D√π)>1/(3S), since 0.99S<D<S. By independence Pr(B)≥0.006·0.06/9=4η. The mixed energy on each conditional center is ≤M(s). Hence the contribution of B to E_S(c,c,c,c) is at least

    (Pr(B)−η) M(s) ≥ 3η M(s).

Discard outcomes where either |Tₛ| or |Uₛ| exceeds 0.001S=20s. The important estimate is relative to M(s), which may itself be tiny. On this union of tails, the joint density of (Vₛ,Tₛ,Uₛ) is bounded by 2^(3/2) exp(−200) times the corresponding density at scale √2 s. This follows from the displayed exponent in Section 1. For each fixed large-scale tuple the lost contribution is therefore at most 2^(3/2) exp(−200) M(√2 s)<η M(s), by the mixed bound and monotonicity. An absolute Gaussian tail bound alone would be inadequate.

In the resulting full-scale variables we now have

    |T_S|/S ∈ I₁=[0.101,0.109],    |U_S|/S ∈ I₂=[0.819,0.881].

Let v have mean c and variance S²/4 with Gaussian law. Define Hᵢ(v) as the expectation of f(v+t)f(v−t) restricted to |t|/S∈Iᵢ, with t centered Gaussian of variance S²/2. Here “restricted” means multiplying by the indicator, without dividing by its probability. The full-scale variables v,T_S,U_S are independent before any restriction. The retained contribution is included in the expectation of H₁(v)H₂(v), so

    E H₁H₂ ≥ 2η M(s),      E Hᵢ² ≤ E_S(c,c,c,c) ≤ M(s).

There must be a common v where both Hᵢ(v)≥(η/2)√M(s). Otherwise, splitting according to which factor is small gives E H₁H₂≤(η/2)√M(s) E(H₁+H₂)≤η M(s).

## 4. Return to integers

Fix that v. Each successful t gives integers x<y in A with v−|t| and v+|t| respectively within 1/10 of x and y. The sum x+y differs from 2v by at most 1/5. This pins a unique integer sum across both intervals. Let μ be half that sum. The radius r=(y−x)/2 differs from |t| by at most 1/10. Since S≥2¹⁶, r belongs to the claimed wider interval in either case.

For a fixed pair the possible |t| form a subset of an interval of length at most 1/5. Its Gaussian absolute-value density is at most 2/(S√π), so that pair contributes less than 1/S to Hᵢ(v). Different unordered pairs with the same sum have distinct positive radii. Each family therefore has at least

    S (η/2) √M(s) ≥ S (η/2) (α/20)² > 2⁻⁴⁰ α² S

radii, as required.

## What this resolves

An exact midpoint alone would not supply enough paired children. The proof forces two entire sets of admissible distances. Either set can be searched recursively in its own coordinates. If the final centers of the selected child are symmetric about a freely chosen g, reflecting them about μ gives the second copy of that very same shape. No exact three-term progression inside A is required. The final terminal displacement for writing the requested label is applied after arranging the symmetric centers.

The proof establishes a combinatorial lemma. Lifting it to folds requires separate checks on integer hinges, signs, endpoint clearance, height and the summation of costs over sparse requests. The result is a written argument and carries no Lean or physical verification claim.

## Finite controls

Run `python3 -B crease/signals/height/review/energy.py` from the checkout. The script checks the discrete mixed convolution inequality on 65,536 quadruples of four-entry binary functions and the numerical guard inequalities by rational arithmetic. For the full interval with W=1000·2^(16+2³⁰), representing coordinates in units of 2^(16+2³⁰) proves directly that μ=S=W/2 supply both families. This one compressed family meets the large-width hypothesis.

A scaled fixture takes 2,048 labels from 131,072, seed 4127, and S=65,536. Exhaustive unordered pairing finds μ=59,198 with three inner and four outer pairs. The scaled width fails the theorem's sufficient condition. The 256 integers with eight base-eight digits all in {0,1} support no such simultaneous annuli at any real scale. Their 6,305 occupied sums of distinct pairs each have a largest separation at most 4/3 times the smallest. A one-site shift also breaks the shared sum for the four-site positive control at S=1,000. Finite controls do not certify the continuous argument.
