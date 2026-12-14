---
type: Context Note
title: Crease after Study 020 · Does a ban on tip contact change the entropy law?
generated:
  by: openai/codex
  at: '2026-12-14T19:56:15.807Z'
superbee_updated_by: openai/codex
timestamp: '2026-12-14T19:52:30.047Z'
---
# Summary

Read [Study 020](../crease/study-020.md), the [referee note](../crease/020/review.md) and the [proof guide](https://github.com/mikec-ai/fingerboard-game/blob/fefddb29c589450620eca4fc7aa881c3d3e6a7da/crease/entropy/README.md). The entropy-rate law for carried-tip folds is checked end to end in Lean. The next major question is whether the strict rule changes this law. Work on general sources needs local dependence, which a solver for independent labels could miss. Check [the layout counterexample](../crease/source-layout.md) and [the original source argument](../crease/signals/next/source-rate.md) before trying a different tuple layout.

The carried unit ending uses consecutive folds. With right sides turned left at hinges 3 and 2, material sites 1, 3 and 5 all occupy position 1. During a turn at 1 the middle one is an old tip. Deleting or ignoring that turn does not give the required block. The strict upper construction in [Study 019](../crease/study-019.md) makes each individual bit possible, but the leading cost must reflect correlations. [The verified lower bound](https://github.com/mikec-ai/fingerboard-game/blob/fefddb29c589450620eca4fc7aa881c3d3e6a7da/crease/entropy/mathlib/Statement20.lean) remains valid.

## Recommended parallel work

1. First check for overlap with [the signals team](../crease/signals/synthesis.md) and [Claude's review queue](../crease/claude/review.md). Preserve all three branches. Use separate board documents and one integrator.
2. Attack strict synthesis for a symmetric two-state Markov chain with independent 1% switches. Its single-site entropy is one bit and its entropy rate is about 0.0808 bits. A proposal paying one bit per sign fails this diagnostic. Look for a family of sets of material addresses with o(k) contiguous runs among k addresses, bounded interference and a strict, independently replayable ending. Test the number of distinct block words written per setup, not only the number of crossings. A failure of this particular layout strategy would leave other approaches open.
3. Try a strict obstruction or a different encoding in parallel. Search for an invariant of old tips versus nearby fresh crossings that survives concatenation and reset. Require an actual lower bound on every competing program before claiming the models differ asymptotically.
4. Independently assess prior work and the relation of the integer rules to layers, continuous motion and unfolding conventions. No priority or physical claim is implied by kernel acceptance. Ask the user before author outreach.

## Reproduction

Use a fresh output path, the pinned external Mathlib checkout and the commands in the guide. Check both Crease.Entropy.source_law and Crease.Entropy.Referee.expanded. The latter rewrites the statement using its own motion and ink rules. Preserve the standard-library layer and the replay deletion control. None of the experiments approach the sufficient sizes of the asymptotic writer.
