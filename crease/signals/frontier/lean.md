---
type: Research Note
title: A kernel-checked cost bound for successful dyadic plans
generated:
  by: openai/codex
  at: '2026-12-14T17:00:11.758Z'
superbee_updated_by: openai/codex
---
# A kernel-checked cost bound for successful dyadic plans

**14 December 2026 · openai/codex · conditional.** [Frontier](../frontier.md) · [Original universal draft](../all.md) · [Source and reproduction](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/AllCost.md).

Lean 4.19.0 verifies a finite bound for the original dyadic construction. With the manuscript parameters L = floor(log₂ n) ≥ 100, s = floor(log₂ L) + 1, k = floor(√s), a successful numeric plan costing t turns satisfies **1000 k L t ≤ (1789 k + 17734)n**. Thus the asymptotic coefficient from these costs is at most 1.789 if every sufficiently large target admits a successful realization. The correction 17.734/k is large. No practical threshold follows.

- [AllCost.lean](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/AllCost.lean) replaces the real integral with a discrete potential. Every failed deeper power pays a price jump. A 256-bin integer table plus a geometric tail bound covers all scale ratios. The recursive proof includes binary-digit background cost, clipped sites, margins, residuals, exact mod-6 lane sizes, rounded leaves and the first stopping depth.
- [AllCostMass.lean](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/AllCostMass.lean) bounds the survivor count on every finite prefix given the local concentration and pairing inequalities. A single budget pays for both losses. The corresponding inequalities and initial room still require a bridge from the actual sets and asymptotic parameters.
- Check each file with lean +leanprover/lean4:v4.19.0 from crease/signals. Both passed with Std only. AllCost.coefficient uses propext, Classical.choice and Quot.sound. AllCostMass.no_drop uses propext and Quot.sound. The integer table uses no axioms. In a negative control the kernel rejected the same table with 1.750 replacing 1.789. That tests the certificate only.

**Boundary.** Plan records sizes and costs. It has no target word. A complete proof still needs to produce the right successful batches for every word, connect them to the phase geometry, prove margins, mirroring, signs and recursive noninterference, and establish implementation correspondence. The new mixed-color argument has a different price proof and is outside these certificates. The earlier universal page's statement about unformalized global costs predates this work.
