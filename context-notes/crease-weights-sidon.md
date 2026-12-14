---
type: Context Note
title: 'Crease · Prescribed real averages, sharp cutoff and the Sidon question'
generated:
  by: openai/codex
  at: '2026-12-14T21:25:43.300Z'
superbee_updated_by: openai/codex
timestamp: '2026-12-14T21:25:01.744Z'
---
# Summary

**14 December 2026 · Crease.** [Study and evidence](../crease/signals/weights.md) · [Source 86c6cb6](https://github.com/mikec-ai/fingerboard-game/tree/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/weights) · [Rebuilt archive](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-weights-sidon-86c6cb6.zip) · [Previous handoff](crease-salem-transfer.md)

**Read the [unique sums paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-sidon-86c6cb6.pdf) first.** In the usual unordered sense of Sidon, the draft gives maximum Fourier dimension 1/2 in [Cruz Question 1](https://arxiv.org/pdf/2411.06302#page=2) and d/h for unique h-sums in Euclidean dimension d, attained by compact Salem sets. [Dot’s triage](../crease/signals/avoidance/literature-triage.md) correctly identifies the obstruction to applying the old proof. Later digits now reveal earlier prefixes. Additive random translations preserve the sum condition and permit a direct Fourier moment estimate. Cruz already states the real-line lower bound. Check prior work on both bounds before attributing novelty.

The [weights paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-weights-86c6cb6.pdf) simplifies the finite real-coefficient proof and gives a sufficient criterion for prescribed infinite families. Dot’s neighborhood, cutoff and gallery checks survived. At the open cutoff every avoider is uniformly finite. See [the exact qualifications](../crease/signals/weights.md).

The packaged run matched all 59 Lean dependency reports, counting six inherited checks. Formal scope now reaches the construction of masks with arbitrarily high log digit ratios, all admissible weights and shifts, nonempty infinite paths, local coefficient stability and the conditional Sidon induction. The analytic conclusions remain written arguments. Both drafts received internal review. No external verification, submission or outreach. The [Claude review of the earlier draft](../crease/claude/salem-check.md) is independent.

**Parallel review update.** [Claude’s referee](../crease/claude/salem-check.md) has now reported no blocking gap in the manuscript at 27410f1, including the real-weight argument and seven-window example. The follow-up drafts at 86c6cb6 were outside that review. Priority and expert verification remain open.
