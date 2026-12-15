---
type: Research Note
title: 'Block prices, sharpness and the empirical converse in Lean'
generated:
  by: openai/codex
  at: '2026-12-15T02:35:59.799Z'
superbee_updated_by: openai/codex
---
[Verification plan](../law.md) · [Breadth test](../breadth.md) · [Architecture](../architecture.md) · [Frozen manuscript](https://github.com/mikec-ai/fingerboard-game/blob/23e6ee62d7fd246fd37e977b1de59b7fb98d22c6/crease/breadth/Price.tex) · [Lean sources](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab/crease/breadth/law)

## Scope

Individual source files below passed Lean 4.19 with Mathlib. The integrating verifier owns the combined replay and final evidence. This note separates block optimization, the asymptotic converse, and machine-specific applications. It does not infer a matching upper bound for the gate machine.

- PoolLaw and PoolRates define full binary joint tables with prescribed input laws, expected Hamming distortion under a shared budget, output weight and mutual information. Both optimizations use the same feasible reconstructions. Their minimizers may differ. The proofs take infima across all positive block widths. At each fixed width PoolAttain proves both minima are attained, and rate_slack constructs strict local information, weight and distortion allowances when the aggregate distortion budget is positive. For positive capacity and nonnegative distortion, rate_factor proves 0 ≤ C ≤ A ≤ 2C.
- The sharp theorem in PoolSharp uses actual block laws for one uniform lane and m deterministic all-one lanes. With c = m + 1/2 the zero-error ratio is 1 + m/c, tending to two along powers of two for the total lane count. The four-lane case is 13/7.
- PoolGlue, PoolInformation and PoolLimit prove price_limits. A conditional product given consecutive input blocks preserves distortion and weight additively. Subadditivity of mutual information needs only the two stated input marginals. No independence of successive blocks is imposed. SourceStationary instantiates this interface from genuine prefix probabilities, then exact_rates and exact_gap derive the surplus formula by taking limits using Study 020.
- PoolCover, PoolShearer, PoolWindow and PoolCycle prove the finite cyclic conditional volume bound. Each compatible class contains at most exp(n (H(X) − I(X,Y)) ln(2)/k) words per output, counting wrapped windows. The regular-mask lemma is independent of the cyclic specialization.
- SourceCyclic combines that count with the product-source converse. SourceCyclicTables enumerates a polynomial-size family containing all joint tables, constructs the actual empirical table, and identifies its Hamming and weight charges exactly. empirical_lower needs projected **output** counts only. empirical_pooled_lower uses whole output counts plus total load. SourceCyclicFrequency proves almost sure input convergence uniformly in proposed reconstructions, with at most k wrapping starts per lane.

## How the lower bound reaches real machines

PoolCompact passes from observations to a valid channel by taking a convergent subsequence of joint mass tables. The first marginals are prescribed by SourceCyclicFrequency. Continuity of x log x at zero handles null cells. SourceConverse first fixes the block width, sending lane length to infinity. It then removes the finite entropy correction by taking the width to infinity. Both lossy_lower and lossy_pooled_lower permit arbitrary choice of the output after seeing the full sample.

- SourceLossy instantiates the separate lower bound for actual joins and relays, with the output projection prices proved by other modules.
- SourceGate proves **Crease.Law.Gate.lossy_lower** for actual clean three-stage gates and every predetermined address permutation. For d lanes of length n with d n = 2^L, the normalized gate cost is eventually greater than every strict lower test price a < C, almost surely, for every output within the shared Hamming budget. This uses the full truth-table count and the one-readout-omission cap floor(c L), positive c and arbitrary clean scratch. The statement applies on admissible sizes only. Unboundedly many such sizes require d to be a power of two. The proof gives no matching source upper bound.
- SourcePoolFair proves **fair_ergodic** from equality of the finite prefix laws with the uniform laws. Bit flips preserve all cylinder probabilities. Restricting to an invariant event preserves that symmetry, forcing the restricted measure to be a constant multiple of the whole measure. The event therefore has probability zero or one. The existence of the measure and its application to the native fair price are separate files on the assembly track.

## Architecture review

One set of finite source laws feeds both the optimization and the cyclic converse. The distinction between separate and pooled costs enters at the scalar objective and at the projected output bound. Another machine must prove its own deletion or pooling premise. Reject treating raw output counts and total weight as sufficient for the separate price. That would also admit pooled machines and contradict sharpness. Keep bits inside the finite block layer and convert exactly once to nats when using Study 020. Keep conditional independence of reconstructed halves given the source in the construction, never in the lower bound or as an input source axiom.

## Next gate task

Prove the matching pooled upper bound for general independent lanes, including lossy reconstruction. Start with arbitrary fixed address order only for the lower bound. For the upper bound the circuit has to pay for routing, so fix the binary lane layout and verify how the address split implements it. Couple a common tolerance and tile width across lanes, prove the joint row allocation pays the larger of the two total budgets, then count and uncompute the actual low masks and high selectors. Include literal exceptions and boundary tiles in the costs. A sharp example on pointwise balanced rows alone cannot settle this step.
