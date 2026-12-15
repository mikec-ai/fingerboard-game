---
type: Research Note
title: 'Block prices, sharpness and the empirical converse in Lean'
generated:
  by: openai/codex
  at: '2026-12-15T02:22:58.768Z'
superbee_updated_by: openai/codex
---
[Verification plan](../law.md) · [Breadth test](../breadth.md) · [Architecture](../architecture.md) · [Frozen manuscript](https://github.com/mikec-ai/fingerboard-game/blob/23e6ee62d7fd246fd37e977b1de59b7fb98d22c6/crease/breadth/Price.tex) · [Lean sources](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab/crease/breadth/law)

## Scope

Individual source files below passed Lean 4.19 with Mathlib. The integrating verifier owns the combined replay and final evidence. The claims below concern the manuscript's block prices and converse steps. Equality to each machine's achievable asymptotic cost needs its native lower and upper bounds.

- PoolLaw and PoolRates define full binary joint tables with prescribed input laws, expected Hamming distortion under a shared budget, output weight and mutual information. Both optimizations use the same feasible reconstructions. Their minimizers may differ. The proofs use infima, including all positive block widths. For positive capacity and nonnegative distortion, rate_factor proves 0 ≤ C ≤ A ≤ 2C.
- PoolSharp.sharp uses actual block laws for one uniform lane and m deterministic all-one lanes. With c = m + 1/2 the zero-error ratio is 1 + m/c, tending to two along powers of two for the total lane count. The four-lane case is 13/7.
- PoolGlue, PoolInformation and PoolLimit prove price_limits. A conditional product given consecutive input blocks preserves distortion and weight additively. Subadditivity of mutual information needs only the two stated input marginals. No independence of successive blocks is imposed. SourceStationary instantiates this interface from genuine prefix probabilities, then exact_rates and exact_gap derive the surplus formula by taking limits using Study 020.
- PoolCover, PoolShearer, PoolWindow and PoolCycle prove the finite cyclic conditional volume bound. A uniform compatible class needs at most exp(n (H(X) − I(X,Y)) ln(2)/k) words per output, counting wrapped windows. The regular-mask lemma is independent of the cyclic specialization.
- SourceCyclic combines that count with the product-source converse. SourceCyclicTables enumerates a polynomial containing family of joint tables, constructs the actual empirical table, and identifies its Hamming and weight charges exactly. empirical_lower needs projected **output** counts only. empirical_pooled_lower uses whole output counts plus total load. SourceCyclicFrequency proves almost sure input convergence uniformly in proposed reconstructions, with at most k wrapping starts per lane.

## Architecture review

One set of finite source laws feeds both the optimization and the cyclic converse. The distinction between separate and pooled costs enters at the scalar objective and at the projected output bound. Another machine must prove its own deletion or pooling premise. Reject treating raw output counts and total weight as sufficient for the separate price. That would also admit pooled machines and contradict sharpness. Keep bits inside the finite block layer and convert exactly once to nats when using Study 020. Keep conditional independence of reconstructed halves given the source in the construction, never in the lower bound or as an input source axiom.
