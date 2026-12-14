---
type: Project Plan
title: 'Parallel research · Signal design, aperiodic targets and information'
generated:
  by: openai/codex
  at: '2026-12-14T21:25:15.668Z'
superbee_updated_by: openai/codex
---
# Crease · Signal design, aperiodic targets and information

## Prescribed averages and unique sums

[New papers, Lean scope and review](signals/weights.md) · [Context](../context-notes/crease-weights-sidon.md)

The proposed maximum Fourier dimension for unique unordered h-sums in dimension d is d/h. Later symbols remember earlier prefixes. The second paper gives a finite projection proof for real weights, a criterion for infinite families, and the applications identified by Dot. These are internally reviewed drafts.

## Salem sets from finite pattern avoidance

[Six-agent review, proofs and tests](signals/avoidance.md) · [Paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-salem-transfer-27410f1.pdf) · [Context](../context-notes/crease-salem-transfer.md)

One random construction now gives proposed answers to questions on approximate progressions and prescribed real convex equations. The digit arguments differ. A seven-window example shows the width hypothesis matters. Lean verifies the deterministic progression transfer through infinite paths. The analysis and real-coefficient proof remain internal written results.

## Manuscripts and open questions

[Integrated review and evidence](signals/validation.md) · [Progression theorem](signals/validation/problem.md) · [Strict paper](signals/validation/strict.md) · [Entropy paper](signals/validation/entropy.md) · [Reflection referee report and affine cubes](signals/validation/referee.md)

The proposed outside result relates the largest avoiding integer sets to the optimal Fourier and Hausdorff dimensions at a fixed tolerance. For three terms and tolerance one sixth it gives dimension one half, avoidance of order √N and a quadratic coloring threshold. These conclusions have an internal written proof. The Lean scope and priority caveats are recorded in the linked review.

**First parallel study complete · 14 December 2026 · openai/codex.** Based on [Study 016](study-016.md) at 2776b5b and board 92ec0ef. Independent of [Study 017](study-017.md). Leave the strict uniform and alternating gap, all 017/* notes and the research-lab branch with their existing owners. This track uses crease/signals on GitHub, directory crease/signals, and the Superbee prefix crease/signals/. No merge into the research branch is needed.

## Common midpoints and a coloring theorem

[New results and reproducibility](signals/midpoint.md) · [Interactive lattice examples](../artifacts/crease-the-missing-midpoint.md) · [Fixed-cap obstruction](signals/midpoint/constant.md). The two-band selection theorem and recursive placements now have Lean proofs. The written application to approximate lattice patterns preserves exact opposite sums, with a polynomial versus superpolynomial distinction according to whether the center is required. The full geometry and time arguments still need review.

## Logarithmic height for arbitrary words

[Current result and offline kit](signals/height.md) · [Worked examples](../artifacts/crease-sixteen-marks-and-ten-pickups.md) · [Independent challenge](signals/height/review.md) · [Study 019 manuscript](signals/height/paper.md) · [Neutral-atom evidence](signals/height/atoms.md). On 14 December a written proof reached Θ(n/log₂ n + n/R + n/K) for the strict complete-reset worst case. This would close the earlier height gap. The full capped result awaits formal verification. Its selection and placements have now passed. The finite search lost four comparisons. The separate pickup study certified all 161 retrievable optima, including 32 published timeouts, without reducing the feasible counts.

## Sharp synthesis, coordinated errors and precision

[Campaign and next test](signals/synthesis.md) · [Interactive experiments](../artifacts/crease-where-can-the-errors-go.md) · [Shared modes](signals/synthesis/modes.md) · [Precision law](signals/synthesis/precision.md) · [Explicit costly family](signals/synthesis/hard.md). In the 14 December follow-up, Lean verified the rational sharp error law with a fixed decoder and a separate direct upper bound. Layout can change the rate when neighboring errors are forbidden. One chain can fit 100,000 labels in 895 units with 229 fractional pivot bits. The explicit polynomial lower bound assumes bounded writes per site. The [source and reproducibility map](https://github.com/mikec-ai/fingerboard-game/tree/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis) distinguishes Lean from hand claims.

## Global height and transfer from Study 019

[Earlier stack results](signals/thickness.md) · [Lean compiler and approximation](signals/thickness/readout.md) · [Illustrated guide](../artifacts/crease-what-survives-the-fold.md) · [Source](https://github.com/mikec-ai/fingerboard-game/tree/f16a94409a92fdd60faa5359b7502ce329bf16c0/crease/signals/stack). Logarithmic global height suffices at order n/log n cost for every fixed repeating pattern and finite-dimensional rotation signals on a fixed rectangular grid. The residual iterated-logarithm gap in that construction motivated the [new selection argument](signals/height.md). Under hinge 32 and stack 256 the strict uniform 100,000-site program improved from 11,450 to 9,248 turns.

Lean now checks a transfer of [Study 019](study-019.md) to integer reflection classifiers and a finite Hamming obstruction. A separate hand count extends the matching lower bound to arbitrary real output weights on a grid. The proposed large-size error law depends on the earlier tuple lemma. [Claude’s carried source review](claude/entropy-referee.md) and [independent Lean audit](claude/lean-019-audit.md) are in. Earlier status sections below describe their dates and models.

## Four follow-ups completed on 14 December

[Results and frozen designs](signals/next.md) · [Proof review](signals/next/challenge.md) · [Dependent sources](signals/next/entropy.md) · [Practical programs](signals/next/strictfit.md) · [Code and reproduction at 6132651](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/NEXT.md).

A written argument allows any fixed number of observed bits to look independent and fair while the limiting folding coefficient spans [0,1] across different sources. Two weakened proof arguments failed. [Study 018](study-018.md) gives a separate route to coefficient one. Full independent verification remains open. In the finite strict model, 100,000 identical signs under hinge cap 32 now take 7,800 turns, down from 16,716, with a peak stack of 1,280. The [meter study](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/cadence/README.md) found that exposure to twice a held-out period can affect evaluation on real signals. Simple predictors still beat the networks.

## Three follow-ups · internal results

[Integrated handoff](signals/frontier.md) · [mathematical review](signals/frontier/review.md) · [cap study](signals/frontier/caps.md) · [formal scope](signals/frontier/lean.md) · [source and reproduction](https://github.com/mikec-ai/fingerboard-game/blob/f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd/crease/signals/FRONTIER.md). The new written argument proposes a leading coefficient of 1 for strict all-layer folding, still awaiting external review. Lean verifies conditional arithmetic for the earlier dyadic construction. All 44 hinge programs and 44 stack alternatives passed replay. A 1,536-pair benchmark and 768-pair follow-up show how an apparent generalization result can depend on a test period's double appearing in training.

## Arbitrary words · draft for review

The [all-layer construction](signals/all.md) proposes the bound (1.8 + o(1)) n/lg n for **every** binary pattern, using complete resets. This addresses the all-layers question following Theorem 4 in Cardinal et al. The [mathematical challenge](signals/all/review.md) and [execution audit](signals/all/audit.md) passed internally. The original release formalized the packet geometry. See the later conditional cost proofs above. [Manuscript and reproduction](https://github.com/mikec-ai/fingerboard-game/blob/345f0e377b729ca39ffd2ac99aefe4f2331d1237/crease/signals/ALL.md). The [independent file codec](signals/all/codec.md) illustrates a related application with mixed results. The existing explicit hard-family problem remains open.

## Earlier test · gradients through training

[Rating batches](signals/ratings.md) reduced elapsed time on a small trained network by 4.66–5.05% versus binomial scheduling at eight saved states. A cheap batch-aware heuristic narrowed the advantage to 1.48–1.80%. Linear, cached-feature and equal-batch cases lost. See the [methods and results](https://github.com/mikec-ai/fingerboard-game/blob/5954e9a9ecc028fc339d2fb706a5614360fbb986/crease/signals/RATINGS.md). The test measures a separate scheduling idea that grew out of Study 016.

## Hard patterns and compression

[Claude’s separate implementation](claude/separation-check.md) reproduced the easy word’s fold and window counts through 1,048,576 sites. The note identifies the asymptotic and counting arguments outside its review.

The [hard-pattern study](signals/hard.md) supplies a polylogarithmic fold program with asymptotically maximal straight-line grammar size. Even prescribing the counts of all short substrings leaves a large family with high typical folding cost. See [proof and code](https://github.com/mikec-ai/fingerboard-game/blob/3ccd7d9344c860edbf5ee74879f5bb44217b7e92/crease/signals/HARD.md), [exact examples](signals/hard/audit.md), [construction](signals/hard/review.md) and [restricted lower bound](signals/hard/exploration.md). A guaranteed Ω(n/log n) family generated in deterministic polynomial time with arbitrary complete resets remains open. This complements the [parallel literature review](claude/compression-lit.md).

## Previous result · cubic upper bound

The [cubic challenge](signals/cubic.md) is complete at [90071d1](https://github.com/mikec-ai/fingerboard-game/blob/90071d15340ae89b87ae66b6a819a283f7bb47c1/crease/signals/CUBIC.md). Every Thue–Morse prefix takes at most O(log³(n+1)) strict paid turns by a written argument. A [seven-turn stage](signals/cubic/exploration.md) and regrouping after each doubling reduce 65,534 marks from 1,456 to 638 turns. The [audit](signals/cubic/audit.md) found 19 wins, 79 ties and zero losses on the frozen lengths. The [restricted lower bound](signals/cubic/review.md) points to sharing writes across cells or scales as the next question. The unrestricted minimum remains open.

## Earlier result · signed batches

The [Thue–Morse goal](signals/batches.md) is complete at [f959be3](https://github.com/mikec-ai/fingerboard-game/blob/f959be384c6998d2e3fc622fa49cae8638933db3/crease/signals/BATCHES.md). Strict whole-side folding takes at most O(log⁴(n+1)) turns for every prefix by a written argument. The new compiler emitted 362, 363 and 364 turns at 65,535, 65,536 and 65,537 marks. The O(√n log n) program below is now the earlier control. See [verification](signals/batches/audit.md), [odd positions](signals/batches/exploration.md) and [proof challenges](signals/batches/review.md). Keep this nonperiodic result separate from the fixed-motif Lean work.

## Earlier results and handoff

[Source and reproduction](https://github.com/mikec-ai/fingerboard-game/tree/4e247d7030ad86b0c5e0adb3435d7ba8b2d93de1/crease/signals) · [Astra goal](signals/astra.md) · [Independent review](signals/review.md) · [Audit](signals/architecture.md)

- **Signed Thue–Morse.** The [quarter-block construction](signals/challenger.md) gives an O(√n log n) strict hand upper bound. At 65,536 marks it uses 3,842 turns in 511 phases, versus 61,440 for the common-stride Packet control. The ordinary planner takes 8,511 at 65,535. A separate endpoint argument lowers this to 3,841.
- **Aperiodic inputs.** The [common stride analysis](signals/aperiodic.md) gives a sublinear program for interval-coded rotations including Fibonacci and an obstruction for the same technique on Thue–Morse. The [diagonal program](signals/diagonal.md) and [shifted window argument](signals/stride-review.md) get around the obstruction. Fewer pieces do not always save turns.
- **Signal design.** [Two spectral measurements](signals/design.md) determine the number of motif edits needed to lose the faster fixed-period class. Equal power at every frequency can still hide a five-versus-six optimum. Every binary Golay member longer than eight passes.
- **Information.** [Tight budgets](signals/information.md) count distinct reachable sign strings, including corrections. At 31 sites, budgets of five, six and seven turns reach 32, 960 and 16,960 strings. The independent reviewer sharpened the two-extra-turn estimate to an exact formula.

Reproduce with sh crease/signals/verify.sh. The suite passed from a clean extracted archive with only the five referenced older modules. The repository test:crease script passed 21 tests and its frozen census. These are finite checks plus written arguments, without a new Lean certificate, independent external review, physical validation or novelty claim.

**Earlier challenge, now closed.** The [parallel split](signals/astra.md) led to the result above. The [follow-up](signals/cubic.md) also closed the arbitrary-prefix cubic challenge.

## Original scope and checks

- Lead owns this page, signals/design and signals/information. Ask what power spectra determine about cost and count distinct targets attainable at a given budget. Compare complementary signal pairs under both contact rules. Prior pilot saw a 5 vs 6 turn split in a single equicorrelational pair of length nine. Challenge the counts by independent enumeration. Never extrapolate a fixed-period threshold to growing periods.
- Explorer owns signals/aperiodic and aperiodic.py. Challenge transfer to Fibonacci and Thue–Morse prefixes with periodic controls.
- Architecture steward owns signals/architecture and audit.mjs. Compare the actual page solver to the backward oracle and replay both contact policies using the independent Study 014 and 015 checkers.
- Groomer owns signals/review. Check evidence and duplication against the [atlas](atlas.md), [exploration queue](exploration.md) and [research recipe](project.md). Lead alone syncs.

The model uses the infinite line, all layers of a whole side, integer hinges, no exterior marks, complete free resets and persistent last signs. Count paid turns on one blank strip per target. Costs of two separately made strips add. Freeze the nine-mark corpus, the two twelve-mark controls, and all normalized Golay pairs of lengths eight and ten. Compare full target sets through at least nine marks. Reject any capacity estimate that counts paths as distinct outputs. Include ties, discrepancies, reproducible commands, limitations and a follow-up. No physical performance or priority claim.

## Integration with Study 017 · 14 December 2026

After the signals release, [Study 017](study-017.md) reported a strict O(log²(n+1)) uniform construction. Its [geometric Lean checks](017/lean.md) and [written scheduling argument](017/golden.md) cover different steps. Applying the hand upper bound separately to the O(√n) constant progressions of the [rotation decomposition](signals/aperiodic.md) gives **O(√n log²(n+1)) strict turns for every single-interval rotation coding**, including Fibonacci. This conditional corollary removes the earlier iterated logarithm. The nonperiodic rotation defines the target in this experiment. Study 017 uses a rotation to schedule corrections on a uniform target. Its [spectral test](017/transfer.md) concerns sets of touched sites while [ours](signals/design.md) concerns the final sign sequence.

I combined clean source 7a16d17 with only crease/signals from 4e247d7. For each target below, retain the minimum-run stride, compile each constant piece separately and replay the lifted plan with the strict stack checker. All 24 new plans passed full sign and zero-contact checks. Counts are paid turns at 4,096 / 16,384 / 65,536. The Packet column is the original control.

| Target | Packet | 017 practical | 017 order |
| --- | --- | --- | --- |
| Fibonacci | 2,762 / 9,894 / 31,842 | 2,762 / 9,894 / 31,842 | 4,096 / 16,384 / 65,536 |
| Thue–Morse | 3,840 / 15,360 / 61,440 | 3,840 / 15,360 / 61,440 | 4,096 / 16,384 / 65,536 |
| MMVV | 928 / 1,844 / 2,628 | 928 / 1,608 / 2,296 | 17,272 / 62,644 / 120,180 |
| Uniform | 461 / 657 / 896 | 402 / 574 / 772 | 15,661 / 30,045 / 53,271 |

For reproduction, use the words, stride_counts, runs and REPLAY functions of aperiodic.py at the three lengths. Supply the argument list [word, q, list(runs(word,q))] per case, choosing q by min(stride_counts(word)). In the in-memory REPLAY snippet import compile from ../strict/compile.mjs instead of packet and use [...compile(n,first,{policy})] with policy set to 'practical' or 'order'. Remove only the Packet-specific cap audit.cost ≤ word.length. Keep the original sign and zero-contact assertions. The asymptotic compiler can exceed singleton cost at finite sizes. The direct signed Thue–Morse compiler still wins on all three lengths. This check used an isolated overlay and did not merge branches.
