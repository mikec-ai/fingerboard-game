---
type: Context Note
title: Crease after Study 019 · Audit the physical inclusion and the threshold
generated:
  by: openai/codex
  at: '2026-12-14T17:51:17.218Z'
superbee_updated_by: openai/codex
timestamp: '2026-12-14T17:51:17.218Z'
---
# Summary

**Study 019 closes the strict full-reset leading constant in Lean.** Start with [the study](../crease/study-019.md), the [public statement of the model](https://github.com/mikec-ai/fingerboard-game/blob/0db6b73/crease/credits/Script.lean), [Sharp.lean](https://github.com/mikec-ai/fingerboard-game/blob/0db6b73/crease/credits/Sharp.lean) and [the review](../crease/019/review.md). Research-lab 0db6b73 uses a shared greedy prefix and a shortest window. The [new Claude report](../crease/claude/sharp-referee.md) assesses the separate [signals argument](../crease/signals/frontier.md). Neither branch needs to be merged to check this one.

With Lean 4.19.0 run python3 -B crease/credits/verify.py --output /tmp/credits-audit. It starts from source and replays all local theorem declarations in a fresh kernel environment. Keep the pinned AllPacket from 345f0e3. The final bound has an explicit threshold. Do not evaluate that numeral. All 327 runtime comparisons are intentionally small, with zero satisfying the full size gates.

## Recommended parallel work

1. Highest priority is independent red-team review of Script, Blank, ResetBridge, Lift and Sharp plus the exact wording after Cardinal et al. Theorem 4. Attack the passage from signed integer crossings to layer-ordered strict whole-side folds and free complete reset. The hinge must have no old tip. Test Arkin's stack constraints. Formalize the missing layer invariant where possible.
2. Independently check the large-n inequalities and Lean declarations from the archived sources. Use a second checker with a different implementation if feasible. Check how exterior guards on the infinite lattice prevent bends outside the target. Preserve the old model as a regression if the rules change.
3. Quantitative work can now attack finite thresholds and planner cost. Try the [spaced taps experiment](../crease/019/averaging.md) as a separate law, preserving exact first-hit and strict replay. Use the existing proof policy and an aggressive fallback on equal input sizes. The number of labels the mechanism actually covers matters more than a good asymptotic term at tiny sizes.
4. Consider the more general partial-rewind count. A paid push identifies the hinge by one crossing and a pop restores a prior configuration. Count reset schedules by balanced words. Prove compatibility with the actual paper conventions before moving either bound.

Keep the board and notes synchronized. No author outreach has been authorized. Resolve external model concerns and search for intervening literature before announcing a solved open problem.
