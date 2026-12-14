# Many prescribed radial intervals at one exact midpoint

**Additional hand argument for independent review.** The [two-interval proof](energy.md) admits a strengthening that can supply many possible branching distances. This corollary is independent of the folding theorem. A larger number of available distances does not, by itself, control the height of an execution using them.

Let A be a nonempty subset of W consecutive integers, α=|A|/W and a=log₂(1/α). For any positive integer k put

    J=⌈2¹⁵ k(a+1)⌉,     b=40k².

If W≥k b^J, there are a half-integer μ and a real scale W/b^J ≤ S ≤ W such that **every** interval

    (i S/k, (i+1) S/k),      0≤i<k,

contains at least S α²/(2¹⁴ k) distinct radii r with μ±r in A. In particular the logarithmic width needed is O(k log₂(2k)(a+1)). This is an exact-sum result. It does not require μ to belong to A.

## Proof

Use the Gaussian law and mixed-center bound of [Sections 1 and 2](energy.md). Set η=1/(1024k). Since ηJ≥32(a+1)>4 ln(20/α), the same telescoping argument gives S=W/bʲ for 0≤j<J, s=S/b, D=√(S²−s²), a real c and M=M(s) such that

    E_S(c,c,c,c) > (1−η)M,      M ≥ (α/20)⁴.

Write the large and fine Gaussian triples as (V_D,T_D,U_D) and (Vₛ,Tₛ,Uₛ). Use v=c+V_D+Vₛ, t=T_D+Tₛ and define

    F(v) = E[f(v+t) f(v−t)].

Here the expectation averages only over T_D,Tₛ and leaves v as argument. Partition the possible T_D into the events

    Bᵢ = {i+1/4 ≤ k |T_D|/S ≤ i+3/4},    0≤i<k,

and the remainder Bₖ. For all k+1 pieces put pᵢ=Pr(Bᵢ)>0 and let Gᵢ(v) be the same expectation as F with the indicator of Bᵢ inserted. For i<k the density of |T_D| on [0,S] exceeds 1/(4S) since D>0.99S and exp(1/0.99²)<4. Thus pᵢ≥1/(8k).

The L² norm below uses the law of v. We have ‖F‖²=E_S(c,c,c,c)>(1−η)M. To compute ‖Gᵢ‖², use independent offsets from T and U with the same v and require both large-scale offsets to belong to piece i. Conditional on the whole large-scale triple, the fine-scale expectation is bounded by M. The two event restrictions each cost pᵢ and are independent. Hence ‖Gᵢ‖²≤pᵢ² M. The identity F=ΣGᵢ yields the weighted variance estimate

    Σᵢ pᵢ ‖Gᵢ/pᵢ−F‖² = Σᵢ ‖Gᵢ‖²/pᵢ − ‖F‖² ≤ ηM.

In particular the unweighted sum over i<k is at most 8kηM=M/128. This use of one common loss across all intervals is what keeps J linear in k.

For i<k let Qᵢ(v) count the part of Gᵢ with |Tₛ|>S/(8k)=5ks. In the product for ‖Qᵢ‖² both fine offsets are this large. Comparing the three-dimensional Gaussian density to the one at scale √2 s gives a ratio at most 2^(3/2) exp(−25k²). The same conditioning argument and M(√2 s)≤M give

    ‖Qᵢ‖² ≤ 3 exp(−25k²) pᵢ² M.

Thus Σ_{i<k} ‖(Gᵢ−Qᵢ)/pᵢ−F‖² ≤ 2(1/128+3k exp(−25k²))M < M/32. The expectation of F(v)² minus four times the pointwise sum of these squares exceeds M/2. At some v this difference exceeds M/2, and there simultaneously F(v)>√(M/2) and

    Gᵢ(v)−Qᵢ(v) > pᵢ F(v)/2 > α²/(2¹⁴ k)   for every i<k.

All retained offsets have k|t|/S between i+1/8 and i+7/8. As in [Section 4](energy.md), their integer pairs share one exact sum. Since S≥k and thickening radius 1/10 is strictly below 1/8, all actual radii remain strictly inside their prescribed intervals. Each pair contributes less than 1/S, proving the bound.
