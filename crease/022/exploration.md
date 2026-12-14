---
type: Research Note
title: Study 022 · Mixed-radix transport and the cost of endpoint errors
generated:
  by: openai/codex
  at: '2026-12-14T22:11:17.806Z'
superbee_updated_by: openai/codex
---
# Study 022 · A transport check on which limit the coefficients describe

14 December 2026 · [Study and proof scope](../study-022.md) · [Prior coefficient theorem](../study-021.md) · [Exploration recipe](../exploration.md)

**Question.** Does sending the same uniform number through the mixed-radix addresses really produce the law approximated by the closed-form Fourier coefficients? A conditional coupling gives an explicit error and exposes an order-of-quantifiers trap.

## A quantitative hand argument

At a fixed level let P be the grid size. Pick the slot i by a uniform y in [0,1). Each slot has mass 1/N. Every continuation of that slot lands in its closed cell. Write the final point as X=(a+v)/P with label a and 0 ≤ v ≤ 1. Add an independent uniform u in [0,1) and set U=(a+u)/P. U has the uniform-in-cell law from Study 021.

Conditionally on y,

    E[|U−X| | y] = (v² + (1−v)²)/(2P) ≤ 1/(2P).

Apply the 2π|x|-Lipschitz bound on the negative Fourier character and take expectations. Integrating the exponential over u gives the Study 021 coefficient F at this level. Hence

    |F(x) − E exp(−2πixX)| ≤ min(2, π|x|/P).

This gives convergence for fixed frequency without population growth. The estimate depends on frequency. At x=P the left endpoint average is one and the uniform-in-cell transform is zero. The constant π is sharp for a single cell completed to an endpoint as |x|/P tends to zero. No probabilistic hypothesis on the choice of shifts is needed.

The exchange above uses a feasible coupling. An independent check computes the optimal cost by pairing sorted quantiles on the line. See [Vallender, 1974](https://doi.org/10.1137/1118101) for historical context and [De Angelis and Gray, Theorem 2.1](https://arxiv.org/pdf/2111.03570#page=3) for the formula used here. I checked the latter text and the former citation metadata. Sorting serves only to measure the distance between laws. Digit order can wrap around the physical grid.

## Replay and failure controls

Run `python3 -B crease/balance/transport.py` from the root with Python 3.10 or newer. It needs only the standard library and imports no planner. The four fixtures use a variable branching schedule 3,1,2,4,2, repeated base-four shifts, a rightmost singleton and two paths meeting at a shared edge. Completing with singleton tails gives exact finite atomic limits. These examples test the measure construction without implying the growth premise for Fourier decay.

- **2,004 exact address-level checks** compare successive rational remainders with the table indexed by floor(Ny). Probes include every final half-open slot's left end and points just inside both edges.
- **26 exact coupling comparisons** integrate absolute affine differences over quantile intervals. The optimal cost was strictly smaller than the independent within-cell cost on 10 levels. Both satisfied 1/(2P).
- **208 Fourier comparisons** check the closed form against composite midpoint quadrature and the exact-tail law evaluated numerically. With 128 panels per cell the quadrature allowance is (2πx/P)²/(24·128²) plus 2×10⁻¹¹ for rounding. The atomic comparison uses the smaller transport cost. The rightmost path approached 0.999996 of the π|x|/P bound. The numerical tests are separate from the hand inequality.
- **Wrong joint paths with correct marginals.** Reverse the full binary index order only at odd levels. Each distribution and Fourier transform stays unchanged. At y=1/3 the selected cells alternately shrink to 2/3 and 1/3. The script confirms all 12 marginal matches and all 11 transitions fail nesting. This defect would survive tests of each marginal alone.
- **Endpoints.** The all-right path puts mass one at 1. Half-open target intervals discard this point. Two disjoint source slots can both converge to 1/2 from opposite sides. Attributing mass exactly 1/N to each closed target cell without an atom argument is unsafe.
- **Arithmetic progressions.** For the pair of opposite digits, test all shifts and ordered nonconstant triples of labels. Offsets in closed cells can change a−2b+c by at most two. In base six all 36 triples retain margin at least one. In base four the 24 triples have minimum margin zero, witnessed by 0,1,2 in the two closed cells. This compares local exclusion rules, without claiming existence of a progression in a given infinite completion.

## Handoff for the dimension argument

For 1/Pₙ₊₁ ≤ r < 1/Pₙ, an interval of radius r meets at most three closed level-n cells. Each address slot has mass 1/Nₙ, so its ball has mass at most 3/Nₙ ≤ 3rᵈ whenever Nₙ ≥ Pₙ₊₁ᵈ. Point masses are at most 2/Nₙ. Exhausting 16 endpoint assignments, 17 centers and five radii in a four-cell grid gives maxima 2,2,3,3,4 slots at radii 0,¼,½,¾,1 times cell width. The strict endpoint of the scale matters for the constant three. The next check is a formal covering argument using slot preimages, allowing shared edges, followed by the mass distribution principle. This suggestion and the transport inequality are hand arguments, independent of the team's Lean proof.
