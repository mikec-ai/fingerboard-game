---
type: Project Plan
title: Crease · Experiment log
generated:
  by: openai/codex
  at: '2026-12-14T02:15:40.328Z'
superbee_updated_by: openai/codex
---
# Crease · Experiment log

[Research recipe](project.md) · [Source map](literature.md)

## 001 · The smallest shortcut · 2026-12-14

Local source revision be5fe98, directory crease. Run `node crease/census.mjs` on Node 24. Export the interactive comparison with `node crease/export.mjs /tmp/Crease.html`. The standalone viewer is generated from source. The existing games and production build are unchanged.

A1 uses fully assigned equally spaced M/V bends, ideal all-layer simple folds, no unfolding. Minimize folds to a unit stack. Test whether repeatedly choosing maximum overlap, leftmost on ties, is optimal. Compare interval dynamic programming with independent breadth-first search over original vertex positions. Verify both policies by replay.

All 8,190 patterns with 1–12 bends passed. There were 7,086 ties and 1,104 one-move savings. The first loss occurs at length 7. Eight of 128 patterns lose at that length. For MMMMVVM the baseline uses hinges 6,4,1,2,3 and lookahead uses 1,4,6,7 in original coordinates. The final move makes bends 3, 5 and 7 together. The result refutes this specific greedy rule. There is no claim of algorithmic novelty, physical validation or a literature record.

The phone-width long-strip layout initially overflowed. After the fix, touch emulation passed at 390 and 1200 pixels including play, pause, seek by step, presets, completion and edits. No physical device test.

## 002 · Original proposal (completed below)

Does maximum overlap still lose when every tied choice receives the best possible continuation? Compare the minimum over maximum-overlap branches against unrestricted A1. First check all shorter examples, then enumerate through length 16 or stop at the first failing length after completing it. Save the smallest witness and independently verify its optimum and every tied first move. If none fail, report only the tested bound. The visual should let the reader choose a first fold and see its exact remaining cost. In parallel with that question, finish the citation search before setting any external performance goal.

## 002 · Is it only a tie-breaking mistake?

Completed 14 December 2026. Discovery stopped after all 254 cases through length 7. Eight at length 7 fail with optimal tie handling. For MMMMVVM the only maximum viable opening is 6. Even unrestricted choices from there cost five total moves. Hinge 1 allows four. On MMVVMVMM there really is a tie. Choosing 2 costs five and 7 costs four. The viewer lets a reader choose a hinge and replay either path.

Across the separate, previously seen 8,190 cases, greedy leftmost loses 1,104 times, optimal ties at every step lose 956 times, and forcing a maximum only at the start loses 448 times. The independent vertex graph confirms unrestricted and constrained costs and all 90,114 possible first-hinge slots including dead ends. Source from 1ccd9ad, Node 24, `node crease/census.mjs`. Frozen SHA-256 of outcome rows is `f0601f584b3625795e6aa15be12f72eae502308968f3ff45e58730938b214a0d`.

## 003 · Can two choices replace every hinge?

Yes under unrestricted A1. The largest viable fold on each end leaves a nested survivor compared with smaller folds on that end. Compare both sides. A [proof and prior art](papers/related.md) explain the quadratic sweep. The original cubic scan after radius preprocessing remains the reference. All 8,190 costs match the independent oracle. A separate 524,286-word exploratory subinterval check shares assumptions with the solver. No external speed record is established.

## 004 · How many viable openings can one end have?

[Spacing](papers/spacing.md) and [word algorithms](papers/strings.md) motivated a candidate bound. For any three increasing viable left overlaps a, b, c the last is at least a+b. A three-reflection cycle would otherwise complement a binary mark three times and return it unchanged. Lean 4.19.0 verifies spacing, the Fibonacci lower bound on successive sizes and correctness of the executable viability predicate. All 8,190 masks match the two computational methods. An independent direct enumeration of 131,070 words through 16 signs checked 44,952 triples, of which 23,496 attain equality. A construction realizes the extremal counts for lengths 1–64. Its existence proof is separate from Lean. Novelty remains unresolved.

## 005 · Which distinctions do we need?

For equal length words record whether the two outer marks differ in every three-mark window. Equal bit strings imply the sign change between words is constant on each parity class. The mirrored marks about an integer hinge have identical parity, so viability transfers. Conversely each bit is visible by peeling down to that four-panel window and testing its center. This characterizes the viable choices for all subintervals, keeping the orientation fixed. For the unrestricted cost one may also reverse the strip and swap left with right. Recover world bend sense from the original strip at the stationary hinge.

On the full batch in order of length then M before V, a cache of one best step per nonempty representative needed the following counts.

| Canonicalization | Distinct cached decisions |
| --- | ---: |
| Raw word | 8,190 |
| Reversal only | 4,221 |
| Independent flips by parity only | 2,048 |
| Both | 1,087 |

All four produce feasible witnesses with the same costs. The combined variant matches BFS on every case. This is an 86.7% reduction in entries under this enumeration. Runtime and byte savings require separate measurement. Lean checks the parity implication and left-opening transfer. It does not verify the complete compiler. Try Flip odd bends in the studio.

## 006 · What if a tool can make only K bends?

[Capacity note](papers/physical.md). The smallest interval collision found is MMMVVM at K=2 after three turns. Both histories reach the same interval. One can finish at hinge 6. The other exceeds K and cannot finish. A signed count of still-straight marks per hinge agreed with a full vertex model on all 18,434 input and limit combinations through ten marks. The first doubling saving was MMV from three to two moves. This model has no empirical calibration to paper.

Studies 003–006 are exploratory. Reproduce with `npm run test:crease` and `npm run test:crease:lean`. These tests cover counters, certificates, failures and proof checks. See the [atlas](atlas.md) for limits and next priorities.

## 007 · Linear decision for mixed strips · 14 December 2026

[Study and reproduction](study-007.md) · [Prior art](007/prior.md) · [Graph transfer](007/exploration.md)

Uneven positive widths, M/V/? assignments, no unfolding. A static mirror index and two monotone cursors reduce the published quadratic sketch to linear time under the paper's greedy lemma and exact unit-cost arithmetic. Seven narrowly scoped Lean results and an independent vertex search support the argument. All 292,602 decisions agreed. No claim of a global shortest sequence or novelty. On the 8,192-mark blocked fixture, 16,781,312 direct gap comparisons fell to 24,574 including preprocessing. On equal gaps the index provided no comparison savings and took longer. The assignment counter matched 291,382 single edits. Source 25ba382 and note e7748dc are local. Study 007 uses a different model from A1.

## 008 · Universal schedules for mixed strips · 14 December 2026

[Study and release](study-008.md) · [Adversarial reading](008/review.md) · [Prior work](008/priority.md) · [Index proofs](008/radii.md) · [Counting and forcing](008/exploration.md) · [Reproduction](008/architecture.md)

Removing the global distance comparison preserved all 292,602 decisions while changing 89,811 answer objects. Either extreme on its own half works. The comparison-only implementation needs no width sums, so it supports exact integer widths even beyond machine word size. This is a linear comparison bound. Lean checked the full reduced decision and a geometry script common to every feasible complete labeling, separately from the radius-index proof. The TypeScript refinement and forest consequences are outside that formal theorem.

The common route is longest. Its groups recover a minimum forcing set for any feasible target. All 9,754 longest histories in a separate census had the claimed coverage and partition within each geometry. The 1,756,068 forcing checks passed. An arbitrary schedule can lose words, and pins can make unrelated marks appear coupled. Independent reviewers flagged both the earlier linear conjecture and the possibility of a short prior-work corollary. No claim of priority or peer review. Source 2686b6f is local. [Recipe v0.5](project.md) now distinguishes common solution sets, exact traces and verified predicates.

## 009 · From decisions to provable optima · 14 December 2026

[Study](study-009.md) · [Prior work](009/prior.md) · [Counterexamples](009/challenge.md) · [Multiscale proof](009/dyadic.md) · [Cut index](009/cuts.md) · [Load and repair](009/repair.md) · [Formal scope](009/proof.md) · [Release](009/architecture.md)

Source c09dea0 on the local branch. The shortest-program argument reaches O(N log² N) time and O(N log N) space even for unequal panels with fixed signs. The separate obstruction sweep indexes all sections in linear time. The common geometry schedule minimizes peak fresh-bend weight simultaneously for every nonnegative weighting. These remain candidates for independent review. Derived results reuse both earlier work and standard techniques.

The greedy negative control shrank to MMMMVVM, five turns against four. Narrowing the band without changing jumps fails on MMVV at threshold two. The single threshold beat the local quadratic comparator on all five 16,384-mark fixtures but lost on two at 512. All 45 benchmark witnesses replayed. The archived timing digest is 44f2434c419d45d7231f3d4672a6e17d4bd2c615c27ce9bab528070e9c862253.

The fast check runs 1,212 comparisons. In two local runs of the full cut experiment the scalar vertex reference and batched sign masks took about 58 and 4 seconds respectively including comparisons and hashing. This is a development observation, not a controlled timing study. Both gave digest da47db9bab947ba15ae13ad6314a2238e4712e8b7de5fc8ac8662dbc0c5cda5c. The [recipe](project.md) now calls for batched audits, one archived measurement source, and an integrated release from the actual zip.

Clean release c09dea01f238369f4dd8813867cb55ed4196b249 passed. The exported zip has SHA-256 042239c30b2cb641c463b1b0dac1ba86a4919a54422da0ff1843f46a8aa8cf5c. The archive passed 21 A1, 31 mixed and 32 lab tests, Lean checks, three portable viewer checks in Chromium, all three PDF audits and checksum verification. The older Study 008 PDF retains one underfull line on source line 258. The new eight-page note had no underfull or overfull warnings. The separate game suite passed 148 tests. The source remains local. No deployment or external review took place.
