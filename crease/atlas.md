---
type: Project Plan
title: Research atlas · Crease
generated:
  by: openai/codex
  at: '2026-12-14T02:14:19.861Z'
superbee_updated_by: openai/codex
---
# Research atlas · Crease

[Recipe](project.md) · [Results](experiments.md) · [Comparison matrix](comparison.md) · [Architecture](architecture.md) · [Grooming](grooming.md) · [Foundation](foundation.md)

## What changed our decisions

| Contrast | Experiment and consequence |
| --- | --- |
| [FOLD and Rabbit Ear](code/formats.md) vs [precise plan checking](code/verification.md) | M and V can give identical coordinates. Keep signed turns as the program, regenerate frames from checked moves, and corrupt a sign in negative tests. |
| [Animation and physics](code/simulation.md) vs [physical constraints](papers/physical.md) | Endpoint poses do not establish clearance. Sample from immutable snapshots. Preserve stack information only for questions that need it. |
| [Published substring search](papers/simple.md) vs [fold-and-cut](papers/related.md) | Credit Erickson for the DP observation and Hu et al. for closely related two-choice pruning. Compare both ends in a quadratic table. |
| [Search implementations](code/algorithms.md) vs [precreasing and parity](papers/precrease.md) | Symmetry caching from a construction solver and integer parity suggest sharing across strips. Four ablations reduced 8,190 decisions to 1,087. |
| [Prefix algorithms](papers/strings.md) vs [spacing and three squares](papers/spacing.md) | A related inequality has a different predicate. Prove A1 spacing directly and check the bridge to the solver. |
| [Motion and layer order](code/algorithms.md) vs [thickness](papers/physical.md) | An external checker accepted 32,760 final stacks across four solver configurations counting repeated solutions separately and rejected the same number of deliberately corrupted ranks. This evidence covers final order only. |

The [initial survey](literature.md) is historical. Primary notes identify examined sections, algorithm assumptions, pinpoints, reproduction probes and missing evidence. The matrix compares hand-coded techniques, without automatic review of whole repositories. No priority or state-of-the-art claim.

## Next opportunities, in order

1. **Prove the capacity reduction or break it.** Review the smallest failure and the proof obligation that every merge of coincident straight marks persists until all bend together. Try to disprove equal future costs for two histories with the same signed loads. Include lost feasibility. Keep this model separate from physical claims.
2. **Measure costs of reuse.** Compare cold single inputs, repeated families, and a frozen unseen mixture. Measure solved fraction, exact cost, elapsed time and peak bytes including key construction. Reject any claim of faster code from entry counts alone. Archive adversarial uniform, alternating and Fibonacci cases.
3. **Continue the literature search.** Follow Hu et al. §3 and Arkin et al. §8 forward, plus complementary word symmetry and center-exempt antipalindrome references. Seek an equivalent or faster published bound before claiming novelty. Test one external solver under matching rules if found.
4. **Defer a language front end.** The checked move program already connects search to replay. Revisit syntax when a second validated model or repeated human task makes concrete demands on it. Never infer continuous feasibility from this certificate.

## Study 007 · New evidence

[Linear mixed strips](study-007.md) · [Outside techniques](exploration.md) · [Prior-art check](007/prior.md) · [Signed constraints](007/exploration.md)

A static index can serve the entire decision problem even when a fold changes the remaining assignments. The key is to separate geometry from sign validity. The argument applies to Akitaya's feasibility rule. Do not import it into the shortest-schedule or capacity experiments without a new proof. The follow-up queue is now split between the earlier A1 questions above and rejection certificates for mixed strips.

## Study 008 · One schedule for every completion

[Decision and schedule](study-008.md) · [Priority objection](008/priority.md) · [Extreme proof](008/review.md) · [Longest history](008/exploration.md)

One can exhaust the left end and then the right. No sums of widths are needed. Each new root is a free sign before pins. A common geometry schedule maximizes the number of turns and supports a linear-time minimum forcing set. Lean proves the reduced decision and common schedule. The forest deductions, connection to layers and full optimized runtime use separate arguments.

The live implementation is in the local research branch. The next bridge to formalize is from the gap test to the coordinate model, including contact exactly at the outer edge, followed by the equivalence of both directional sweeps to the specification. For human-facing explanations keep the rejection-certificate experiment in the [exploration queue](exploration.md).

## Study 009 · Which structure survives each objective?

[Portfolio](study-009.md) · [Single threshold](009/challenge.md) · [Multiple scales](009/dyadic.md) · [Failure witnesses](009/cuts.md) · [Partition](009/review.md) · [Prior art](009/prior.md)

A single strip supports multiple queries. For fully signed strips, restriction makes the optimum monotone under trimming and makes feasibility hereditary. Two directional mirror limits per mark feed both the shortest program and the obstruction scans. For partially signed strips, a geometry-only partition with relative signs serves peak load, counts and repair. A cost table indexed only by surviving boundaries would lose promises made to unknown marks.

### Next tests in order

1. Try to falsify the near-linear optimization result against the full revised Uehara chapter and algorithms for shortest two-ended word derivations. Ask an external reviewer only with authorization. Close the formal gap from gap comparisons to coordinate turns and formalize the light-turn exchange, including failed searches and exact threshold crossings.
2. Test whether inclusion-minimal obstructions can be recovered in linear or near-linear time under partial assignments. Reject merely checking opposite fixed marks. The forced relative signs of marks can persist through many turns. Begin with mixed vertex enumeration and an independently computed frontier by sliding endpoints.
3. Reduce the extra logarithm in the optimization index. Charge all binary lifting tables, sorted events, reconstruction and retained versions. The threshold solver still beats the hierarchy on the archived 16,384-mark families. Keep the practical reference when attacking the worst case.
4. Investigate the shortest route under a cap on simultaneous fresh-bend weight. An arbitrary history can merge partition groups. Equal surviving endpoints can hide different accumulated weights. Begin with a separation example or prove a sufficient state representation before proposing an algorithm.
