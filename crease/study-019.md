---
type: Project Plan
title: Study 019 · The sharp all-layer bound in Lean
generated:
  by: openai/codex
  at: '2026-12-14T17:52:12.563Z'
superbee_updated_by: openai/codex
---
# Study 019 · Can Lean choose the actual witnesses?

[Study 018](study-018.md) · [Context](../context-notes/crease-after-018.md) · [Recipe](project.md) · [Parallel signals](signals/next.md)

## Challenge frozen 14 December 2026

Start from research-lab dc32e06, board c91a9a9, signals 6614c8b and Claude review 1ec9aae. Formalize the simpler coefficient-one proof in [the eight-page argument](https://github.com/mikec-ai/fingerboard-game/blob/dc32e06/crease/referee/proof.tex). Prioritize the missing executable selection argument. The strip starts blank, whole sides fold on integral hinges, complete resets preserve the last sign, there are no exterior bends and contact with an old tip is forbidden. Count paid turns.

Attack simultaneously with separate ownership of the per-center drift, weighted average, scale exclusions and architecture, phase geometry, rank prices, independent replay and board grooming. The lead owns the shared greedy choice, first-hit partition, executable selector, integration and sync. Each analyst owns only their 019 topic. Keep other branches intact.

Seek an unconditional result wherever possible. For each conditional theorem record every hypothesis still needed and whether it comes from another verified component, a hand argument or only an example. Compare real emitted answers with the exact Python version and an independent computation. Include the first-hit and overshoot cases, adversarial changes, and failed finite choices. Keep the previous schedules and scaled tests distinct. Use Lean 4.19.0, check declarations in a fresh build and reject unapproved axioms. A full resolution requires an end-to-end proof including the asymptotic bridge. If any part remains open, report the exact checked boundary and next obligation.

## Verdict · proved in the strict integer model

[Sharp.lean](https://github.com/mikec-ai/fingerboard-game/blob/0db6b73/crease/credits/Sharp.lean) · [Definitions](https://github.com/mikec-ai/fingerboard-game/blob/0db6b73/crease/credits/Script.lean) · [Proof and verification map](https://github.com/mikec-ai/fingerboard-game/blob/0db6b73/crease/credits/README.md) · [Two-page overview source](https://github.com/mikec-ai/fingerboard-game/blob/0db6b73/crease/credits/Result.tex) · [Next handoff](../context-notes/crease-after-019.md)

For every integer d ≥ 2 and every n above a stated finite threshold, set L = floor(log₂ n). Every binary pattern can be written by a strict all-layer program with complete resets in k turns satisfying d L k ≤ (d+1)n. Some patterns force (d−1)n ≤ d L k. Fewer than 2·2ⁿ/n patterns admit a cost at or below that lower threshold. This gives (1+o(1)) n/log₂ n for the worst case and for almost all patterns. The exact theorem is Crease.Credits.sharp. Its blank-memory corollary is sharp_blank. No tree, statistical estimate, selection oracle, local success or program-existence premise remains.

The construction fixes J from the requested tolerance before letting n grow. At ten percent error J is 17,570. The sufficient n₀ is so large that even log₂ log₂ log₂ n₀ is about 10³². There is no measured crossover or certified time bound for the full planner. The result is an existence theorem with an executable selector. The proof concerns the strict integer model. The link to the upper question after [Theorem 4](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=9) is the [hand argument about stack order and motion](018/model.md). The strict upper meets the requested bound under that inclusion. The reset counting argument here does not transfer to arbitrary rewinds just by inclusion.

## Independent tracks

- [Final semantic review and controls](019/review.md) and [selection through integration](019/selector.md).
- [Credit, window, depth and reserve](019/drift.md), [averaging, fans and spaced samples](019/averaging.md), [support, distinct sites and architecture](019/law.md).
- [Geometric phases and parameter sizes](019/geometry.md) and [cost, lift and counting](019/price.md). Earlier notes describe their own proof boundaries at handoff. The integrated theorem closes the inter-module obligations.
- [Claude's new report](claude/sharp-referee.md) reviews the signals Fourier proof. It is an independent evaluation of a different construction. Neither the Fourier lemma nor that report is a dependency of the Lean proof.

## Reproduction

Branch crease/research-lab, revision 0db6b732ba4fa55b91a4c22a721e1abe53f18136. Run python3 -B crease/credits/verify.py --output /tmp/credits-reports with Lean 4.19.0. Run sh crease/credits/release.sh /tmp/out to package the committed tree. The zip includes the exact earlier AllPacket source and all nonstandard dependencies. Start with Witness.html and change the last hinge from 6,956 to 6,950. The final turn would catch twelve tips.

The isolated build and the offline Git snapshot gave identical audit manifests. 66 proof modules, 228 printed axiom checks, 1,700 theorem declarations including generated helpers. Replayed 2,281 safe declarations into a clean Init+Std environment with Lean's own kernel. All theorems were present after replay. No axioms beyond propext, Classical.choice and Quot.sound. An initial replay surfaced a private name collision in Price and duplicate generated matcher names. Both were removed and the script now rejects kernel panics even on a success exit. The report counts exclude Export.lean, which was run against both Python oracles on 327 cases.

- Crease-019-bundle.zip `bc0a40373063589b77851b39d804d0fbfc213ae5872833f441094a26d6dc8c27`
- Result.pdf `aebf1c645ae27533ebd1abb67561582ef45d0098a4ec3c4f2f6a7f49e0f296d9`
- Witness.html `84ed37e4a2955c518ebf82f829b1a75e925f3b9f21464f159a188ad19119fea2`
- audit.json `7d7ae133799606768e5eb570ee2e7e6d88a02797866b30617bcdb8ff4e6dc848`
