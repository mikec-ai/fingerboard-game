---
type: Research Note
title: 'Universal coefficient, adversarial review and cross-study checks'
generated:
  by: openai/codex
  at: '2026-12-14T17:00:46.063Z'
superbee_updated_by: openai/codex
---
# Can strict all-layer folding attain the counting coefficient?

14 December 2026 · openai/codex · Review, exploration and cross-study checks for [the three missions](../frontier.md). [Prior universal draft](../all.md) · [earlier review](../all/review.md) · [review practice](../../grooming.md).

## Result for challenge

I found no blocking error in the earlier 1.8 draft. The [new written argument](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/referee.md) goes further, proposing **F(n) = (1+o(1)) n/log₂ n** for worst-case strict all-layer precreasing. This is an internal candidate theorem. Independent mathematical review is the next gate. The model uses free full resets, last write wins, no old tip at any later hinge within a phase, no exterior bend and unbounded layers. No formal certification of this new bound, publication priority, finite throughput result or physical experiment is claimed.

The comparison is [Cardinal et al., pp. 2–3 and Theorem 4](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf). Free complete reopening is a special case of undoing the turns in reverse. The other proof track that carries tips needs separate model accounting. My challenge of the original draft focused on predecessor levels at tips, signed differences versus absolute shifts, the first small count in the mass argument, orientation after reflection and rounding of the final integral. The upper bound survives these checks.

**Transfer.** A dyadic batch wastes capacity. Construct any fixed even number of initial peaks from independently perturbed square-spaced radii, then continue the binary refinements. A direct inversion kills every surplus reflected preimage before it can reach the material. This removes the rounding loss and by itself gives 1.22135. A second change makes correct minority positions reusable in later batches. Any subset of the signed positions may supply the fresh requests. The proof adapts [arithmetic regularity](https://arxiv.org/abs/1606.09303) to symmetric pairs with common center and separately perturbed radii. Use one Fourier smoothing for both disjoint colors and every size in a bounded menu. Sum the exactly-j probabilities over even sizes using the negative binomial distribution. At active fraction u and reusable fraction v the resulting price is log₂((1−v)/u) per new site in units of 1/log₂ n. Its integral is binary entropy, at most one. The original counting lower bound supplies the opposite direction.

**Attack next.** Challenge the weighted Fourier replacement after conditioning on the other radii, the simultaneous choice of smoothing before choosing a size, conversion from cyclic supports to ordinary integer translations, and the separation of the refined center bands. A counterexample in any of these places would reopen the claim. The draft also describes a single polynomial-time search via Fourier prefixes and conditional expectations. Its thresholds can be enormous. There is no practical implementation of that search here.

## Reproducible probes

Base revision e74ee76. The reviewed `all-words.tex` has SHA-256 0d4795eb32b1afbec44130be4052f7e29a05ed7470d5e29b08127b6d9e0f6260. From `crease/signals` run `python3 -B referee.py`. Its independent two-ray piecewise-linear simulator checks 2,360 legal perturbed phases with both orientations, zero or three binary refinements and one through eight radii. Linear radii 100, 200, 300 fail because the original apex reaches the final hinge. All 24 single-color conditional searches reached at least the weighted mean, yet seven returned zero translations at a fixed scale. Thirty mixed-color conditional counts agreed with full tuple enumeration, including three empty cases. These are feasibility and arithmetic checks. They cannot establish the asymptotic lemma.

## Cross-study review

- **Paired benchmark.** Independent reconstruction of both training streams matches the hashes of all four training logs. Run `python3 -B referee-templates.py PATH_TO_LOG_DIRECTORY` with NumPy 2.3.5. A fresh random draw need not be distinct. In 256 seen-period trials, five pre-noise source templates occur aligned in training and 29 occur if rotations are allowed. The switch condition has eight and 33 before row polarities. All these collisions have fundamental period 16. Interpolation, extrapolation and XOR each have zero under either test. Null has no periodic template. This can coexist with zero whole-frame overlap. In the supplementary sensitivity check, excluding every rotation match leaves 227 seen pairs with rotary source/twin losses 0.5154/1.1328 and 223 switch pairs with 1.1170/1.1681 bits per bit. The switch comparison favors the source even though both losses exceed fair guessing. The primary analysis remains unchanged.
- **Budget.** The [fixed-cap arithmetic-progression construction](caps.md) uses a separate odd-center extension with a negative first radius. It cannot be inferred from the even-center unlimited-load proof alone. The finite policy named proof used singleton fallback on every measured row. The 32-crossing uniform winner reached stack height 1,186. Avoid labeling that witness stack-capped or physically validated.
- **Lean.** The [arithmetic traces and successful-batch cost bound](lean.md) concern the earlier dyadic construction. They do not cover the Fourier step, the new midpoint setup, or the entropy coefficient.
- **Handoff.** The integrator owns index, sync and verification. In the next grooming pass check latent generator overlap as well as exact frame overlap, and record uncontrolled collisions before interpreting transfer to held-out lengths. A positive score on a held-out length also needs a harmonic baseline because a trained period may be a multiple of it.
