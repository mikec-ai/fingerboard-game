---
type: Research Note
title: An explicit costly word when repeated writes are scarce
generated:
  by: openai/codex
  at: '2026-12-14T19:00:19.893Z'
superbee_updated_by: openai/codex
---
# An explicit costly word when repeated writes are scarce

[Campaign](../synthesis.md) · 14 December 2026 · [Pinned source](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/hard.md)

[Reproduction](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/hard.py) · [Earlier window bound](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/HARD.md) · [Related Claude work](https://github.com/mikec-ai/fingerboard-game/tree/crease/claude-review/crease/claude/ambitious/circuits)

**Hand proof, 14 December 2026.** There is an explicit binary family requiring a polynomial number of turns if each site is written at most J times, for any fixed J. The number of resets is unrestricted. The conclusion survives a fixed fraction D<1/2 of wrong final answers. Even without a per-site cap there is a quantitative alternative involving the distribution of writes.

One concrete case is J=2. The bound is Ω(n^(1/14)) for a word whose bits are individually computable by modular arithmetic. With a growing cap we obtain 2^Ω(√(log n)) turns. These are asymptotic results along explicit lengths. The target depends on the cap. The question of an unconditional super-polylogarithmic lower bound with unlimited repeated writing remains open.

## The model and the reduction

A phase starts flat, writes signs where straight material crosses integer hinges, and ends in a complete reset preserving the ink. Last write wins. Earlier bent tips can be forbidden or carried without a fresh write. In a phase a bent site's two neighbors have equal images forever, so a site gets at most one sign in that phase. Ignore empty phases. We allow all productive programs with t turns producing a complete word.

Partition into R consecutive blocks of m sites, n=Rm. Write Aᵢ for phase i's row-by-column array of signs, with 0 for blank, and Mᵢ=|Aᵢ|. If the phase uses kᵢ turns, **there are at most 1+2mkᵢ different rows of Aᵢ**. In a block that has not yet been hit the material stays straight, including its incident unit edges. Indeed the first bend at an interior site requires crossing a hinge and writes there. A nonempty block's first hit is determined for counting purposes by the turn, which of m sites hits, and its orientation just before the turn. These determine the positions of the whole block and adjacent neighbors at that instant, hence every subsequent write there. Include one empty row. This proof needs the actual translations and reflections. Just bounding how many sites a hinge can touch loses this property.

Everything below applies to any sequence of signed partial arrays with that row bound and last-write priority. It can be tested independently of geometric legality.

## Construct the target

Choose a prime q and a positive integer J. Set

    h = 2J+1,    R = q^h,    L = 2^⌈log₂ q⌉,    m = qL,    μ = (h−1)/q.

List all polynomials P with h coefficients in 0,…,q−1 in base-q order, low digit first. In row P and column (a,b), 0≤a<q and 0≤b<L, put

    Y[P,a,b] = (−1)^popcount((P(a) mod q) AND b).

For two distinct polynomials, summing over b cancels unless they agree at a. Their difference has at most h−1 roots in the field. Thus each row has squared norm m, and two distinct rows have inner product at most μm. This is the elementary polynomial evaluation and Walsh character construction. A requested bit needs h modular steps and a parity. The construction never searches over programs.

## A quantitative bound for every write profile

Let d(x)≥1 count writes at site x. For each positive integer j put

    Bⱼ = average over sites of Σ_{s=1}^j binom(d(x),s),
    Eⱼ = average over sites of binom(d(x)−1,j).

Use zero when the lower argument exceeds the upper. For any output differing from Y at a fraction D of sites,

    1−2D ≤ Eⱼ + √[ Bⱼ ( μ tʲ + (3mt)ʲ / R ) ].                  (1)

**Priority.** The final array is Σᵢ Aᵢ ∏_{l>i}(1−Mₗ), pointwise. Expand and keep products involving at most j distinct phases. Each nonempty subset S contributes its earliest signed array times the masks of its other members, with sign (−1)^(|S|−1). At a site the total number of surviving nonzero terms is Σ_{s=1}^j binom(d,s). The latest write has coefficient one. A write with z≥1 later writes has coefficient

    Σ_{r=0}^{j−1} (−1)^r binom(z,r) = (−1)^(j−1) binom(z−1,j−1).

Summing absolute coefficients over earlier writes gives binom(d−1,j). Thus truncation changes the normalized inner product with Y by at most Eⱼ. The true normalized inner product is 1−2D.

**How many row patterns?** For a product S, the number of distinct rows is at most ∏_{i∈S}(3mkᵢ). The number of products is ≤tʲ and the sum of these row bounds is ≤(3mt)ʲ. To see the latter, associate 3mkᵢ distinct tokens with phase i. Choose one token per selected phase, put the tokens in phase order, then pad to length j by repeating the last token. This is injective since the original phases were distinct. The first count uses just one token per phase.

**Correlation.** For every product, group all R rows by their identical signed template v, absorbing the expansion sign into v. A group G of size r has contribution bounded by

    ‖v‖ · ‖Σ_{P∈G} Y[P]‖ ≤ √(r ‖v‖²) √(m(1+μr)).

Cauchy–Schwarz over all groups of all products now saves a square root. The sum of r ‖v‖² is nBⱼ, by the site count. The sum of m(1+μr) is at most m((3mt)ʲ + μRtʲ). Divide by n and include the truncation loss. This proves (1).

## Consequences and failure tests

* **Local cap.** Take j=J. If every site has at most J writes then Eⱼ=0 and Bⱼ≤2^J−1. Since m<2q², (1) gives

      t^J ≥ (1−2D)² q / ((2^J−1)(2J+6^J))                 (D<1/2).

  For fixed J and fixed error fraction below half this is Ω(n^(1/(J(2J+3)))) turns. Constants make this a poor finite predictor. There is no matching construction here.
* **Growing cap.** Let J=⌊(log₂ q)^(1/3)⌋. Now log₂ n=Θ(J⁴) and log₂ t≥(log₂ q)/J−O(1) for fixed D<1/2. Hence the assertion for growing J. In particular a polylogarithmic program must write at least one site more than J times.
* **No local cap.** For the family J=1, set W=Σₓ d(x). Equation (1) gives 1−2D ≤ W/n−1 + √[(W/n)·8t/q]. For exact output, any t=o(q) forces W≥(2−o(1))n. More generally for every j≤J, a cheap program needs a large binomial moment or a large truncation error. The case j=1 allows high local peaks.
* **Why this stops.** With j=2 a site written three times with signs +,+,− has true output −1 and truncated output −2. Unbounded repetitions defeat the reduction. Even very few heavily reused sites can dominate high moments. A bound on the average number of writes alone does not bound B₂. Distinct windows in the final output alone also miss how masks combine.

The [test](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/hard.py) checks the ingredients separately, includes the truncation failure, and computes finite integer certificates. The proof does not depend on a random search, a surrogate final autocorrelation statistic, or a bound on the number of phases.
