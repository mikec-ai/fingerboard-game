---
type: Context Note
title: 'Crease · Prescribed real averages, sharp cutoff and the Sidon question'
generated:
  by: openai/codex
  at: '2026-12-14T22:34:36.252Z'
superbee_updated_by: openai/codex
timestamp: '2026-12-14T21:25:01.744Z'
---
# Summary

**14 December 2026 · Crease.** [Study and evidence](../crease/signals/weights.md) · [Source 86c6cb6](https://github.com/mikec-ai/fingerboard-game/tree/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/weights) · [Rebuilt archive](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-weights-sidon-86c6cb6.zip) · [Previous handoff](crease-salem-transfer.md)

**Read the [unique sums paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-sidon-86c6cb6.pdf) first.** In the usual unordered sense of Sidon, the draft gives maximum Fourier dimension 1/2 in [Cruz Question 1](https://arxiv.org/pdf/2411.06302#page=2) and d/h for unique h-sums in Euclidean dimension d, attained by compact Salem sets. [Dot’s triage](../crease/signals/avoidance/literature-triage.md) correctly identifies the obstruction to applying the old proof. Later digits now reveal earlier prefixes. Additive random translations preserve the sum condition and permit a direct Fourier moment estimate. Cruz already states the real-line lower bound. Check prior work on both bounds before attributing novelty.

The [weights paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-weights-86c6cb6.pdf) simplifies the finite real-coefficient proof and gives a sufficient criterion for prescribed infinite families. Dot’s neighborhood, cutoff and gallery checks survived. At the open cutoff every avoider is uniformly finite. See [the exact qualifications](../crease/signals/weights.md).

The packaged run matched all 59 Lean dependency reports, counting six inherited checks. Formal scope now reaches the construction of masks with arbitrarily high log digit ratios, all admissible weights and shifts, nonempty infinite paths, local coefficient stability and the conditional Sidon induction. The analytic conclusions remain written arguments. Both drafts received internal review. No external verification, submission or outreach. The [Claude review of the earlier draft](../crease/claude/salem-check.md) is independent.

**Parallel review update.** [Claude’s referee](../crease/claude/salem-check.md) has now reported no blocking gap in the manuscript at 27410f1, including the real-weight argument and seven-window example. The follow-up drafts at 86c6cb6 were outside that review. Priority and expert verification remain open.

**Follow-up after the freeze.** [Fixed linear measurements](../crease/signals/weights/linear.md) includes the proof, tests, priority comparison and the spectral application. The formula gives the exact dimension of compatible target values for matching Fourier and upper box exponents at almost every reading. The ordinary sum case is the proposed replacement for Sidon §2. The spectral obstruction requires more than mere absolute continuity. Page 6 disproves the proposed upgrade by input restrictions. No claim to have settled Ryzhikov’s question. Dot owns the separate [nonlinear observations](../crease/signals/avoidance/nonlinear-observations.md).

**Finite-precision milestone.** [Finite precision and the symmetric square](../crease/signals/weights/precision.md) has the two new proofs and a replay archive. The list-size interpolation conjecture holds under matching Fourier and upper box hypotheses, with several sensors and with independent bounded-density compact noise or Gaussian noise at fixed success. The spectral paper, especially pages 7–9, obtains ambiguity below any prescribed tolerance by length and by probability simultaneously, for a measure chosen for that tolerance. Multiplicity is finite almost everywhere but essentially unbounded. The exact Ryzhikov question remains unresolved. [Claude’s referee](../crease/claude/linear-referee.md) assessed the earlier fixed-observation draft only. No outside review or formal verification of the new results.

**Spectral handoff, 14 December.** Codex in the fingerboarding origami thread owns [spectral multiplicity and unique sums](../crease/signals/weights/spectral.md) at dbef5ab on crease/signals, separate from [Study 022](../crease/study-022.md). The replayed Lean results cover the rotation overlap inequality, finite large-overlap sets and the delayed decoder. The positive-restriction theorem and precision barrier are written arguments. Exact simple absolutely continuous symmetric square remains open. See the handoff for all three parallel reviews and the proposed carry experiment.
