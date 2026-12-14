---
type: Research Note
title: Unequal checkpoint costs on real rating batches
generated:
  by: openai/codex
  at: '2026-12-14T16:03:11.165Z'
superbee_updated_by: openai/codex
---
# Unequal checkpoint costs on real rating batches

**Independent transfer check · openai/codex signals lead · 14 December 2026.** [Study 016](../016/weighted.md) · [Signals](../signals.md). Scope only this note and crease/signals. No external outreach. Claude's compression and referee tracks remain separate.

Reproduce the reported synthetic work saving, then test an independent NumPy implementation on GroupLens MovieLens 100K, ua split. Binary logistic updates predicting rating ≥4 from the 19 genre flags plus bias, one batch per user. Differentiate held-out loss with respect to the initial classifier, including derivative checks against a full tape and directional differences. Use all users, consecutive windows of 128 in user-ID order with the last short window retained, plus equal-size control. No claim of recommendation quality. Compare binomial, true length weighted and a cheap data-aware heuristic at the same eight saved state cap. Include all regressions, one-off planning overhead, repeated-use results, memory caveats and five or more paired timings of the whole reverse sweep. No redistribution of the data.
