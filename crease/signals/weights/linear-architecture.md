---
type: Research Note
title: Crease · Conditional energy for fixed matrices and rank tests
generated:
  by: openai/codex
  at: '2026-12-14T21:41:58.332Z'
superbee_updated_by: openai/codex
---
# Fixed linear observations and conditional dimension

14 December 2026 · Independent proof review of [Dot’s linear observation result](../avoidance/sum-fiber-extensions.md) and the proposed quantitative extension of [the summand calculation](fibers.md). Hand proof. No Lean verification or priority claim.

## What can be shared

Write X for the whole tuple, L for a d-row observation matrix and T for a fixed m-row target matrix, with arbitrary dependencies among its rows. Write A = [L; T] for their vertical concatenation. If LX has an L² density f, let K_z be the conditional probability law of TX given LX=z. Testing the modulated law against bounded functions of LX shows its density is f(z) K̂_z(η). For each η, Plancherel gives

    ∫ f(z)² |K̂_z(η)|² dz = ∫ |μ̂(Lᵀξ + Tᵀη)|² dξ.                 (1)

Here μ is the joint law. The kernel on the left is jointly measurable. This identity requires no independence. Independence is one way to factor the right side. A product upper bound suffices for the quantitative application.

In Dot’s Brascamp–Lieb case the stated inequality for the block maps L_iᵀ gives f ∈ L². If a row τ of T lies outside row(L), use (1) for this scalar row. Approximate the squared block Fourier transforms by compactly supported functions in L^(1/p_i). Telescoping and Brascamp–Lieb bound the errors uniformly in η since translations preserve each norm. The compact product vanishes eventually since dist(ητ,row(L)) grows linearly. The right side therefore tends to zero. Averaging in η over expanding intervals on the left counts the mass of the diagonal under two independent conditional draws, by dominated convergence. Its vanishing rules out atoms of τX and hence TX for almost every observation. If all rows lie in row(L), TX is known from LX. The exceptional set can depend on T.

The positive p_i condition matters. For L(X,Y)=X+Y with independent standard Gaussian X and fair Bernoulli Y, p=(1,0) would allow the bounded transform of Y. Yet Y given the sum has two atoms, despite its row lying outside row(L). The power estimate below is a separate sufficient hypothesis. Neither proof depends on the Sidon construction.

## A quantitative extension for fixed matrices

Let X_i be blocks in ℝ^(r_i) with joint law μ satisfying

    |μ̂(v)|² ≤ C ∏_i (1+|v_i|)^(−s_i),    0<s_i≤r_i.

Independent inputs with the corresponding marginal decay satisfy this condition. With dependence, bounds on the marginals alone are insufficient. Taking X₁=X₂ a standard Gaussian gives deterministic X₁ given X₁+X₂ even at s₁=s₂=0.9. The joint transform is one along the anti-diagonal.

For a subset J of blocks write s(J)=Σ_{i∈J}s_i and let M_{Jᶜ} retain the columns of M outside J. Assume L has rank d and

    s(J) + rank L_{Jᶜ} > d     for every nonempty J.               (2)

For each fixed T, define

    D = min_J [s(J) + rank A_{Jᶜ}] − d, including J empty.          (3)

Then LX has an L² density. For LX-almost every z, K_z has finite γ-energy for every 0<γ<D, so even a Borel set of positive conditional probability has Hausdorff dimension at least D. The empty cut gives D≤rank A−d≤m. Under (2), D>0 exactly when T fails to factor through L.

Condition (2) is equivalent to requiring dim V < s(supp V) for every nonzero subspace V of row(L), where supp V consists of the blocks on which V has nonzero projection. Indeed the largest subspace of row(L) supported in J has dimension d−rank L_{Jᶜ}. A zero such subspace imposes only the automatic inequality s(J)>0.

### Elementary power counting

For finitely many linear maps F_i on ℝⁿ and positive numbers a_i, the integral

    ∫ ∏ (1+|F_i u|)^(−a_i) du

is finite if each nonzero subspace V satisfies dim V < Σ_{i:F_i V ≠ 0} a_i. Partition into scales 2^k_i ≤ 1+|F_i u| < 2^(k_i+1) with nonnegative integers k_i. Fix one ordering k₁≤⋯≤k_N. Put V₀=ℝⁿ and V_j=⋂_{i≤j}ker F_i. The last space is zero by hypothesis. Greedily select dim V_{j−1}−dim V_j independent new scalar rows from F_j at each step to form a basis of the dual. The volume of the scale cell is at most a fixed constant times

    2^(Σ_j k_j (dim V_{j−1}−dim V_j)).

After including the integrand and setting k₀=0, the exponent becomes

    Σ_j (k_j−k_{j−1})(dim V_{j−1}−Σ_{i≥j} a_i).

Every coefficient is strictly negative, even if V_{j−1}=0. Sum the geometric series in the gaps and then the finitely many orderings.

### Proof of the bound

Apply the test to L_iᵀ on ℝᵈ using (2). Plancherel gives f ∈ L². For 0<γ<D integrate (1) against |η|^(γ−m). On |η|≤1 use |K̂_z|≤1. Elsewhere the integrand on the right is bounded by a constant times the previous product for the maps on ℝᵈ × ℝᵐ

    F_i(ξ,η) = L_iᵀξ + T_iᵀη,     a_i=s_i,
    P(ξ,η) = η,                   a_P=m−γ.

For V inside ker P the test is (2). Otherwise let J consist of blocks with F_i V ≠ 0, excluding P. Then

    dim V ≤ d+m−rank A_{Jᶜ} < s(J)+m−γ

by (3), including J empty. The test applies even when T has repeated rows or zero rows. The Riesz energy formula and Tonelli now give ∫ f(z)² I_γ(K_z) dz < ∞. Use a countable sequence of γ increasing to D, monotonicity for pair distances below one and the common null sets of f dz and f² dz. No energy assertion at D is needed.

## A matching upper bound and a control

Suppose compact carriers E_i have upper box dimensions s_i, and the same joint law satisfies the product power bound for exponents approaching those values from below. For every J the image A(∏ E_i) lies in the sum of the J-block image and a bounded ball in a space of dimension rank A_{Jᶜ}. Product covers give upper box dimension ≤d+D by (3). Cover at scale δ=2^(−n) by O(δ^(−d−D−ε)) balls. The integral over z of the number meeting the slice with first d coordinates z, times δ^(D+2ε), is O(δ^ε). Summability and Fubini give slice dimension ≤D+2ε for almost every z. Use ε decreasing to zero, absolute continuity of LX and the lower bound with the limiting exponents. The resulting target slices and conditional laws have dimension exactly D. Indeed disintegrating the original joint law puts conditional mass one on the appropriate slice.

For a proper cut that cannot be dropped, take four scalar blocks with exponents (0.6,0.6,0.9,0.9),

    LX=(X₁+X₂, X₁+X₃+X₄),     TX=X₁.

The two rows overlap. In row(L), the only minimal nonempty supports are {1,2}, {1,3,4}, {2,3,4}. Each supports one dimension and the whole space has dimension two, so (2) holds. The row space of A is spanned by e₁, e₂, e₃+e₄. The cut {1,2} gives D=0.2, whereas both the empty and full cuts give 1. With matching carriers the first observed sum alone restricts the possible first coordinates to dimension at most 0.2 for typical observations. This defeats the shortcut using only total decay and output rank.

## What is already in the literature

[López and Moreira, Definition 2.1 and Theorem 2.3](https://www.numdam.org/article/AIHPC_2015__32_4_833_0.pdf#page=3) already use the minimum over nonempty J for projections of products, averaging independent dilations and rotations of the blocks. The empty cut imposes the usual rank cap. [Terrin and Taqqu](https://math.bu.edu/people/murad/abstracts/53/53.html) study power counting for affine functionals. The potential distinction here is the conditional conclusion for a fixed pair L,T. Its priority remains open.

The same proof recovers an averaged variant for compactly supported joint laws with finite mixed energy ∫∫∏|x_i−y_i|^(−s_i) dμ(x)dμ(y). Use independent block rotations and dilations G_i for which G_iᵀv is isotropic Gaussian of scale |v| for every fixed v, with signed Gaussian dilation in dimension one. The expected squared transform E |μ̂((G_iᵀv_i)_i)|² equals the double integral of exp(−cΣ|v_i|²|x_i−y_i|²). Compact support bounds it by the mixed energy times a constant times ∏(1+|v_i|)^(−s_i). Tonelli at both power-counting steps gives the conclusion for LGX and TGX for almost every such G. This variant does not require independence of the input blocks.

## Integration decision

Keep (1) as the common argument. The Brascamp–Lieb endpoint and the strict power estimate require different majorants. Passing to a basis of the target, deriving a separate estimate for cylindrical truncations or writing a rank optimizer would add machinery without strengthening this proof. Preserve the spatial partition proof as an independent check. The [integrated proof](linear.md) keeps the linear maps intact, including dependent target rows. No change to formal dependencies or frozen manuscripts is required.
