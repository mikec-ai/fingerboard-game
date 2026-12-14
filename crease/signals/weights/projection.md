---
type: Research Note
title: A finite projection and two choices of scale
generated:
  by: openai/codex
  at: '2026-12-14T21:12:58.917Z'
superbee_updated_by: openai/codex
---
# A finite projection and two choices of scale

14 December 2026 · [Campaign](../weights.md) · [Previous argument, §4](https://github.com/mikec-ai/fingerboard-game/blob/27410f1729f3651c162032b106a45cc845e6ca75/crease/signals/avoidance/Salem.tex) · [Published question, preprint p. 9](https://arxiv.org/pdf/2006.10941#page=9)

**Result.** For a finite real alphabet B containing zero, suppose every nonzero entry has absolute value at least δ > 0. Write b = |B|. There is a single integer vector p of length n with all entries in [0,bⁿ) such that every nonzero word u in Bⁿ satisfies

    |∑ pᵢuᵢ| > δ/4.

This includes words with zero entries. The proof uses no random real projection. The later Cantor construction still uses independent random translations.

## Why one coefficient is free

Suppose we have chosen coefficients for n coordinates. Add a leading coordinate and try the bⁿ⁺¹ candidate integers j. When the residual has nonzero leading entry, its dot product depends on j along a line of absolute slope at least δ. Two different integer arguments give values at least δ apart. Both cannot lie in the closed interval from −δ/4 to δ/4. A zero leading entry is handled by the previous n coordinates, unless the word is all zero.

If every j failed, attach one blocking word to each j. This map is injective, hence surjective since both finite sets have bⁿ⁺¹ elements. But the zero word cannot be an image. This proves the induction step. The empty word starts the induction. For B = {0} the statement remains valid and the separation condition has no cases.

This proof came from the referee’s coordinate-by-coordinate suggestion. It replaces the earlier plan to count fibers of the entire grid and then union bound. The theorem uses the bound bⁿ for the assembled vector. During construction each coordinate only needs the bound for its own step.

**Two sharp tests of the argument.** With B = {0,1}, n = 1 and δ = 1, cutting the range from two choices to one leaves only j = 0. The word (1) then fails. Widen the bad interval to [−δ/2, δ/2] and the line j − 1/2 blocks both j = 0 and j = 1 at δ = 1. The latter invalidates the uniqueness argument at that radius. It does not establish an optimal separation constant for the final theorem.

## Replacing rational coordinates by finite sets

Let T be the finite set of real weights and k₀ an arity bound. Put L = k₀ + 2. At stage k take every monomial with each exponent from zero through k. Evaluate it at T and retain each **distinct value** once in Sₖ. Then |Sₖ| ≤ (k+1)^|T| and 1 belongs to Sₖ. Define

    Aₖ = {∑_{y∈Sₖ} c_y y : c_y integer, |c_y| ≤ L^k}.

Even when the monomials are algebraically dependent, multiplication by one nonzero weight sends distinct values injectively into Sₖ₊₁. Move the coefficients there and extend by zero. Adding up to k₀ weighted terms and subtracting them from another symbol costs at most (k₀+1)L^k per coefficient, within the next box. Differences of two symbols fit too. No estimate for the separation of algebraic or transcendental expressions is assumed.

The cardinality is at least two because 0 and 1 are present, and at most

    (2 L^k + 1)^((k+1)^|T|).

Thus log |Aₖ| grows at most polynomially. Given 0 < s < 1, some k satisfies log |Aₖ| > s log |Aₖ₊₁|. Otherwise iteration bounds the positive initial log cardinality by s^k times a polynomial tending to zero. Set A = Aₖ and B = Aₖ₊₁. B may include many more symbols than actual residuals. This is harmless for the exponent. The finite sets determine a positive minimum nonzero magnitude δ in B and an upper bound H > 0 for absolute values in A **before** choosing a word length.

## Sphere, rounding and growth

Group words in Aⁿ by symbol counts. The largest group W contains at least aⁿ/(n+1)^a words for a = |A|. Every word there has the same squared norm. Strict convexity gives a nonzero residual vector for any nonconstant tuple under positive weights summing to one. The bound for Bⁿ therefore applies simultaneously, including to differences of distinct words.

Let α > 0 be a common lower bound on weights. For each bounded projection above, scale by 32/δ, add the common offset c = (32/δ)n bⁿ H and floor. Distinct words and nonconstant residuals have magnitude greater than 8 in their respective differences or residuals before flooring. The common offset cancels. Every closed unit digit interval lies in [0,K], K = 2c+2. The integer modulus M = floor(K(1+1/α))+1 satisfies K < M and K < Mα.

The chosen n ensures the following strict inequality with the displayed upper bound for M.

    s log((64 n bⁿ H/δ + 2)(1 + 1/α) + 2) < log(aⁿ/(n+1)^a).

The argument majorizes the parenthesis by C(n+1)bⁿ for fixed C. In the comparison of the two logarithms put r = exp(−(log a − s log b)/(a+s)). Then 0 < r < 1, so (n+1)rⁿ eventually falls below exp(−s log C/(a+s)). This is an existence proof. The constants need not be practical or computable from black-box real inputs.

## How much may the weights move?

For one tuple of integer labels d, bᵢ, put r = d − ∑tᵢ bᵢ. Under positive weights summing to one, there is a real solution in the corresponding closed unit intervals exactly when |r| ≤ 1. Necessity follows because the output and the weighted average of the inputs can each move between zero and one. For sufficiency add (1−r)/2 to d and (1+r)/2 to every bᵢ. These are legal offsets even at |r| = 1 and the adjusted residual vanishes.

Thus safety is equivalent to a strict gap |r| > 1 for every nonconstant tuple. The radius (|r|−1)/(1+∑|bᵢ|) preserves this gap when every coefficient changes by less than that radius. Take the minimum over all shifted nonconstant tuples together with 1. This is positive and handles an empty set of tests. The perturbed weights must still be positive and sum to one. The conclusion is for a fixed finite mask. There is no lower bound independent of the mask as the exponent increases.

## Architecture and checks

The source uses the namespace Weights. The projection and word-count arguments can be checked without the logarithms or the rotation proof. This is deliberate. A different finite alphabet can supply the same cardinality, magnitude and residual hypotheses without changing the projection. Replacing the exact finite alphabet with a cover of approximate errors would require a separate stability estimate for the whole projection.

| File | Local responsibility | Declared axiom reports |
| --- | --- | ---: |
| Projection.lean | Unique blocker, finite injection, induction over real words | 3 |
| Boundary.lean | Two formal counterexamples to shortcuts | 2 |
| Histogram.lean | Largest fiber and exact squared norm after mapping to real words | 2 |
| Alphabet.lean | Evaluated monomials, bounded integer coefficients, cardinality, closure | 13 |
| Growth.lean | Polynomial versus exponential comparison at the two scales | 4 |
| Sizing.lean | Common offset, closed intervals and modulus for bounded words | 1 |
| Parameters.lean | Chooses k, n, δ and H with the numerical bound used by Sizing | 1 |
| Robust.lean | Exact endpoint criterion and stability under changes of weights at every shift | 3 |

A cold scratch build used Lean 4.19.0 and the compiled mathlib cache at c44e0c8ee63ca166450922a373c7409c5d26b00b. Build Sphere first as a dependency of Alphabet and Sizing. Growth imports Alphabet, Parameters imports Growth, Boundary imports Projection. Histogram and Projection have no local dependencies. Robust imports the lead’s Safety and Rotate modules, both depending on Sphere. The 29 reports above and ten from Sphere and Rotate each listed only propext, Classical.choice and Quot.sound. The count of 39 distinct named reports was checked against the build logs. An additional scratch copy of Projection replacing δ/4 throughout with δ/2 failed at unique_blocker. The separately proved witnesses in Boundary establish what the compiler failure alone cannot. A scratch example also instantiated the singleton alphabet at arbitrary word length.

An integration check removed three imports from a scratch copy of MaskBridge. The three theorems on label injection, projected errors and rotated safety all still compiled with the same axiom reports. Sizing, Histogram and Projection are needed when constructing the witnesses. The geometric implications require only their conclusions. This permits a different selection argument to reuse the same arithmetic. The paths argument also depends on the safety predicate without the selection implementation. Keep that separation.

These counts describe the component build. The campaign owns the combined theorem including injection, cyclic shifts and the precise final ratio. This check compiled sources with cached external dependencies and inspected the listed theorem dependencies. It did not replay every declaration independently. The infinite Salem and Fourier conclusions remain mathematical arguments outside these modules. The independent finite oracle should keep its own arithmetic and choices of residual examples. Its compact alphabet can differ from the larger monomial box used in the existence proof.
