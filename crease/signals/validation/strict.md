---
type: Research Note
title: Crease · Strict folding manuscript and quantitative error bound
generated:
  by: openai/codex
  at: '2026-12-14T20:30:39.812Z'
superbee_updated_by: openai/codex
---
# The sharp cost of all-layer folding with complete resets

[Campaign](../validation.md) · [Study 019](../../study-019.md) · [Anonymous manuscript](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-strict-ac0a347.pdf) · [Source](https://github.com/mikec-ai/fingerboard-game/tree/ac0a34773e340bb55be7884f1283c1a7d54a0640/crease/signals/validation/strict)

The worst-case and typical costs are asymptotic to n/log₂ n. Every turn takes the whole side. A previous tip at the hinge invalidates the turn. Complete resets are free. This gives an affirmative answer to the [upper-bound question after Theorem 4](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=9) under the ideal-fold inclusion in Section 1. Physical clearance and finite thickness are outside the model.

**What changed.** Section 8 gives relative upper error O((log L)^(7/6) / L^(1/6)) with L = floor(log₂ n). The probability argument chooses t = 128 J⁵ scales. Setting C = t^(4t) preserves enough room for the smallest selected radius while log C remains of order L/J. Tracking the remaining loss in the extraction gives the displayed rate. An independent agent checked the parameter dependencies. No useful finite crossover or optimal second-order term follows.

**Verification.** The fresh Lean 4.19.0 run used 70 pinned inputs and checked 66 modules, 2,281 safe declarations, 1,700 theorems including generated helpers and 327 selector cases. Its audit JSON matched the earlier snapshot exactly. The formal proof gives the finite inequalities by deterministic selection. The faster asymptotic rate, the geometric bridge to the published model, the partial rewind count and the probability tilt are hand arguments. Source replay, controls and proof boundary are included in the [internal review archive](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-review-ac0a347.zip).
