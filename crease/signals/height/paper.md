---
type: Research Note
title: 'Study 019 manuscript, probability proof and independent reconstruction'
generated:
  by: openai/codex
  at: '2026-12-14T19:20:48.282Z'
superbee_updated_by: openai/codex
---
# A review manuscript for the sharp all-layer bound

14 December 2026 · [Current campaign](../height.md) · [Study 019](../../study-019.md) · [Inclusion review](../../018/model.md) · [Source, controls and replay](https://github.com/mikec-ai/fingerboard-game/tree/crease/signals/crease/signals/height/paper)

**Result.** A nine-page manuscript gives a self-contained proof of the leading constant one for every word in the worst case and almost every word under the uniform distribution. The strict integer model begins with a blank infinite strip and ends each phase by a free complete reset. All layers move, exterior creases are forbidden, every hinge must have a crossing, and an earlier tip may never lie at the hinge. This paper is independent of the present height conjecture. It contains no height guarantee.

## A shorter shared-selection proof

The earlier weighted argument and [formal result](https://github.com/mikec-ai/fingerboard-game/blob/0db6b732ba4fa55b91a4c22a721e1abe53f18136/crease/credits/Sharp.lean) freeze a deterministic credit on first success. The manuscript instead tilts the radius law by each center's pair weight after forbidding bad scales. For good centers the remaining mass is at least 1+1/(2J), so each live draw has expected progress at least 1/(3J). Stop at j pending endpoints or 8J² steps, with J≤j<2J. Overshoot is at most one. Expected stopped time is at most 6J², so at least a quarter succeed under the tilted law.

Return to the original common measure before adding successes across centers. A successful prefix changes probability by a factor at most τ^(j+1). Some common draw sequence therefore works for many centers at the same stopping time. Sorting that prefix supplies separated radii usable by all retained centers. The weakened absolute constant is absorbed by the density reserve. A fixed choice of J and a fixed slack suffice before taking n to infinity. This is a hand proof of the asymptotic statement. The existing Lean proof continues to certify the explicit integer inequalities independently.

The j+1 exponent is important. With j=1, τ=3 and one two-endpoint draw of probability 1/8 as the only valid outcome, the likelihood ratio on success is 8, above 3 and below 9. The script checks this and 360 small adaptive examples by exact rational arithmetic. A separate strip interpreter finds all eighteen forward labels in the seven-turn phase and twelve tip contacts when the last axis is changed to 6950.

## Scope and priority

[Cardinal et al. after Theorem 4](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=9) ask whether all-layer folds suffice for the published upper bound. A strict hinge sees only through joints. The whole side can rotate and land reversed while all layer orientations flip, preserving the alternating order. Under the ideal simple-fold interpretation this gives the requested inclusion. The geometric argument and a separate hand count for reverse-order undo stacks are outside Lean. A zero-thickness inclusion gives no validation for real materials.

Title and citation searches including both OpenAlex records found no matching resolution. The journal query returned seven citing records despite an eight-citation metadata count. Some near matches were screened by metadata or an earlier abstract review only. [Detailed scope and sources](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/height/paper/review.md). Publication priority remains unverified. No author contact or submission occurred.

## Architecture handoff

The Git runner reuses the signals source loader and the original lab verifier. The offline kit replaces only retrieval. A manifest digest binds all 70 inputs. An inserted comment in a disposable copy of Sharp.lean was rejected before Lean ran. The two clean Lean 4.19.0 builds gave identical audit.json files. Each compiled 66 proof modules and replayed 2,281 safe declarations with 1,700 theorems, omitting 677 code-generation declarations. Only propext, Classical.choice and Quot.sound were reported. The 327 export controls exercise selector arithmetic below the asymptotic thresholds. Future stack-cap or carried-tip endpoints need their own legality statements and verification paths. No shared state was added to the theorem or checker.

The next test is independent review of the ideal-paper inclusion and the short tilt argument. Check literature priority, permissions for redistribution and authorship before any external manuscript submission.
