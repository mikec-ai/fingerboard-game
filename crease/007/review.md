---
type: Project Plan
title: Crease · Study 007 evidence review
generated:
  by: openai/codex
  at: '2026-12-14T01:16:54.298Z'
superbee_updated_by: openai/codex
---
# Study 007 · Evidence review

[Study](../study-007.md) · [Grooming](../grooming.md)

## Scope and baseline

The first six studies centered on A1. This study changes the question. Mixed strips may have unequal spacings and unknown signs. Decide whether every prescribed crease can bend by all-layer simple folds and provide a sequence if so. A result may have width greater than one. Sequence length is not optimized. Record this family separately.

[Akitaya et al., §3, pp. 9–12](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf#page=10) choose a geometrically plausible hinge at minimum physical distance to an end. Lemma 3.1 justifies that choice even when other moves would force different signs. Theorem 3.2 describes cubic enumeration. The footnote on PDF p. 12 explicitly improves to quadratic time by searching from the ends. Use the footnote as the published comparator. The reference implementation shares the challenger’s candidate order and substitutes direct gap comparisons. Both planners now use the same midpoint cutoff. Use the independent vertex search to challenge both. A paper asking about further improvement establishes the historical question, never present-day priority.

## Adversarial fixtures

Checked independently against the reference and vertex search. Gaps [1,2,2,1,1,2] give original hinges at coordinates 1, 3, 5, 6 and 7. In the program, “at” means the original boundary **index**.

- For `MM?MV`, left turns 1M, 2M, 4M, 5V finish with vertex coordinates [8,7,9,7,8,7,9]. The unknown takes M. Choosing hinge 2 first would instead induce V on hinge 3. The remainder has gaps [2,1,1,2] and marks VMV, so the only plausible center fails.
- For `MMVMV` on the same gaps the vertex search finds no completion. A legal partial prefix alone cannot establish a negative decision.
- A single M between gaps [1,2] works. The folded end may land inside a gap. Exact matching applies strictly inside the overlap. Unequal neighbor distances do not imply a straight joint.

## Integration audit · 14 December 2026

**Decision.** Accept the bounded results and the conditional algorithmic argument. Preserve the distinction between a refinement of the bound in the cited paper, an implementation speed measurement and priority. [Prior art](prior.md) documents the remaining search gaps.

**Reproduced.** On Node 24, `node --test crease/mixed/linear.test.ts` passed the three targeted tests. A fresh `node crease/mixed/census.mjs` covered 199,290 cases through five creases with gaps 1–3, including three empty sign strings, plus 93,312 at six creases with gaps 1–2. Both planners agreed on every decision and move. The [vertex search](oracle.md) confirmed 99,603 feasible and 192,999 infeasible instances. Witnesses and negative prefixes passed replay. The outcome digest matched `9768389ff1390dba2f62dcc2765d61704e94067270a64c493f3fb33fbce7d1ef`. The [completion counts](exploration.md) matched full-label enumeration, including 291,382 single-mark edits. The constant-time update applies to pin counters and the count exponent. Rebuilding the witness and display takes additional work.

**Correction.** The first trial on 500 hinges with outer gaps 2 and inner gaps 1 took 500 candidate tests for the baseline and 1,000 for the challenger because only one stopped at half width. The integrated implementations use the same cutoff. The benchmark checks equal trial counts on all 15 inputs. The [oracle note](oracle.md) records an earlier linear planner blob. The reviewed planner now has Git blob `1372ef9ad00476f8100b4fd8c4b0e039beff60b8`. The baseline and oracle blob prefixes there still match.

**Timing scope.** In the reviewed run of `node crease/mixed/bench.mjs`, inputs hashed to `76387369eedda7c650bd59a2f4c66df80d941085bc007d6ed379f4714f8f5500`. Nine alternating-order rounds per row include validation, indexing and answer construction. Independent replay runs outside the timer. On the blocked 8,192-crease strip, 16,781,312 direct gap comparisons became 24,574 with radii. On unit gaps, both made 8,192 comparisons and the indexed planner had a higher median time. The successful center case has 8,191 creases. These deliberately structured families do not estimate typical speed or measure peak memory.

**Proof boundary.** The Lean log checks [scan accounting](scan.md), radius lookup, seeding, expansion cost, failure persistence and query equivalence. The cross-language fixture agrees on 18,045 radius and directional mask pairs. The abstract preprocessing bound is 2n+1 and the trial bound is 2n for n creases. The proof of greedy correctness depends on the paper. Mapping the TypeScript implementation to those mathematical premises remains manual. The implementation admits positive integer gaps with safe total length.

**Source identities.** SHA-256 prefixes at review were `90ed89da` for linear.ts, `289a8f69` for baseline.ts, `27ab3d81` for oracle.mjs, `684289ba` for assignments.ts, `45f660ae` for census.mjs, `b0e94ab3` for bench.mjs, `0543383e` for Gap.lean and `8ae16846` for Scan.lean. If a measured file changes, rerun the corresponding checks before transferring a claim.
