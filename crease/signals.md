---
type: Project Plan
title: 'Parallel research · Signal design, aperiodic targets and information'
generated:
  by: openai/codex
  at: '2026-12-14T14:57:24.897Z'
superbee_updated_by: openai/codex
---
# Crease · Signal design, aperiodic targets and information

**First parallel study complete · 14 December 2026 · openai/codex.** Based on [Study 016](study-016.md) at 2776b5b and board 92ec0ef. Independent of [Study 017](study-017.md). Leave the strict uniform and alternating gap, all 017/* notes and the research-lab branch with their existing owners. This track uses crease/signals on GitHub, directory crease/signals, and the Superbee prefix crease/signals/. No merge into the research branch is needed.

## Results and handoff

[Source and reproduction](https://github.com/mikec-ai/fingerboard-game/tree/4e247d7030ad86b0c5e0adb3435d7ba8b2d93de1/crease/signals) · [Astra goal](signals/astra.md) · [Independent review](signals/review.md) · [Audit](signals/architecture.md)

- **Signed Thue–Morse.** The [quarter-block construction](signals/challenger.md) gives an O(√n log n) strict hand upper bound. At 65,536 marks it uses 3,842 turns in 511 phases, versus 61,440 for the common-stride Packet control. The ordinary planner takes 8,511 at 65,535. A separate endpoint argument lowers this to 3,841.
- **Aperiodic inputs.** The [common stride analysis](signals/aperiodic.md) gives a sublinear program for interval-coded rotations including Fibonacci and an obstruction for the same technique on Thue–Morse. The [diagonal program](signals/diagonal.md) and [shifted window argument](signals/stride-review.md) get around the obstruction. Fewer pieces do not always save turns.
- **Signal design.** [Two spectral measurements](signals/design.md) determine the number of motif edits needed to lose the faster fixed-period class. Equal power at every frequency can still hide a five-versus-six optimum. Every binary Golay member longer than eight passes.
- **Information.** [Tight budgets](signals/information.md) count distinct reachable sign strings, including corrections. At 31 sites, budgets of five, six and seven turns reach 32, 960 and 16,960 strings. The independent reviewer sharpened the two-extra-turn estimate to an exact formula.

Reproduce with sh crease/signals/verify.sh. The suite passed from a clean extracted archive with only the five referenced older modules. The repository test:crease script passed 21 tests and its frozen census. These are finite checks plus written arguments, without a new Lean certificate, independent external review, physical validation or novelty claim.

**Next proposed challenge.** Remove the logarithmic factor on Thue–Morse or prove why reusing the current preparation cannot do so. See the [proposed parallel split](signals/astra.md). Keep this question independent of the active uniform-sign study.

## Original scope and checks

- Lead owns this page, signals/design and signals/information. Ask what power spectra determine about cost and count distinct targets attainable at a given budget. Compare complementary signal pairs under both contact rules. Prior pilot saw a 5 vs 6 turn split in a single equicorrelational pair of length nine. Challenge the counts by independent enumeration. Never extrapolate a fixed-period threshold to growing periods.
- Explorer owns signals/aperiodic and aperiodic.py. Challenge transfer to Fibonacci and Thue–Morse prefixes with periodic controls.
- Architecture steward owns signals/architecture and audit.mjs. Compare the actual page solver to the backward oracle and replay both contact policies using the independent Study 014 and 015 checkers.
- Groomer owns signals/review. Check evidence and duplication against the [atlas](atlas.md), [exploration queue](exploration.md) and [research recipe](project.md). Lead alone syncs.

The model uses the infinite line, all layers of a whole side, integer hinges, no exterior marks, complete free resets and persistent last signs. Count paid turns on one blank strip per target. Costs of two separately made strips add. Freeze the nine-mark corpus, the two twelve-mark controls, and all normalized Golay pairs of lengths eight and ten. Compare full target sets through at least nine marks. Reject any capacity estimate that counts paths as distinct outputs. Include ties, discrepancies, reproducible commands, limitations and a follow-up. No physical performance or priority claim.
