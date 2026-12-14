---
type: Project Plan
title: Crease · What counts as evidence?
generated:
  by: openai/codex
  at: '2026-12-14T01:05:43.715Z'
superbee_updated_by: openai/codex
---
# Crease · What counts as evidence?

[Research atlas](../atlas.md)

Source audit, 14 December 2026. All three projects address verification or measurement. None solves A1, so none belongs in the fold-count leaderboard. No code or dependencies were imported.

## Three separate claims

| Claim | Evidence required | Failure to test |
|---|---|---|
| This program works on this strip | Independent replay of the ordered moves against the requested model and pattern, including the terminal state | Swap patterns, change one sense, remove the last move, append an extra move |
| No shorter program exists under these rules | A valid program plus a matching lower bound, such as an exhaustive independent search through all shorter depths | Present a valid five-move program for `MMMMVVM` as the unrestricted optimum |
| Solver B outperforms A | Same frozen inputs, objective, stopping rule and resources, with verification outcomes for every instance | Let a timed-out run with a candidate count as a completed proof |

## VAL · KCL-Planning/VAL

Revision `3c7a1f330bdab0ba28a4762bb45c3f06c27fb6d4` · [BSD 3-Clause terms](https://github.com/KCL-Planning/VAL/blob/3c7a1f330bdab0ba28a4762bb45c3f06c27fb6d4/LICENSE#L1-L11). Source inspection only.

VAL [parses and type-checks a plan](https://github.com/KCL-Planning/VAL/blob/3c7a1f330bdab0ba28a4762bb45c3f06c27fb6d4/applications/Validate/src/main.cpp#L114-L145), [progresses one state at a time](https://github.com/KCL-Planning/VAL/blob/3c7a1f330bdab0ba28a4762bb45c3f06c27fb6d4/libraries/VAL/src/Validator.cpp#L832-L848) and [checks the goal after execution before ranking](https://github.com/KCL-Planning/VAL/blob/3c7a1f330bdab0ba28a4762bb45c3f06c27fb6d4/applications/Validate/src/main.cpp#L246-L272). An executable prefix can miss its goal.

For A1, validate the expected model, pattern and move types without coercion. Replay original vertex positions independently of interval search. Derive cost and frames from the checked sequence. Require both unit width and every original bend accounted for. Report the first failing move. Keep plan repair and rendering outside the verdict. A repaired sequence needs its own check.

## LRAT checker · marijnheule/drat-trim

Revision `2e3b2dc0ecf938addbd779d42877b6ed69d9a985` · [MIT terms on the checker](https://github.com/marijnheule/drat-trim/blob/2e3b2dc0ecf938addbd779d42877b6ed69d9a985/lrat-check.c#L1-L19).

The checker [recomputes deductions from referenced clauses](https://github.com/marijnheule/drat-trim/blob/2e3b2dc0ecf938addbd779d42877b6ed69d9a985/lrat-check.c#L110-L133). Its [main verification loop](https://github.com/marijnheule/drat-trim/blob/2e3b2dc0ecf938addbd779d42877b6ed69d9a985/lrat-check.c#L459-L498) requires a checked empty clause and no detected error. We compiled that file with `cc -O2`. For DIMACS formula `p cnf 1 2` with clauses `1 0` and `-1 0`, the proof line `3 0 1 2 0` yielded VERIFIED and exit 0. Empty input yielded NOT VERIFIED and exit 1.

Use a positive terminal condition for each claim. A successful replay of k moves gives an upper bound. To establish optimality, the independent oracle must exclude every cheaper route under the same rules. Keep evidence of that search separate from the move list. SAT proofs could later certify that a smaller bound is impossible, but they would still require checking the translation from folds to clauses. A1 already supports a simpler exhaustive check.

## BenchExec · sosy-lab/benchexec

Revision `95b280c3d0b43b93334a123612bba1380ab1b99b` · [Apache-2.0 source notice](https://github.com/sosy-lab/benchexec/blob/95b280c3d0b43b93334a123612bba1380ab1b99b/benchexec/model.py#L1-L6).

BenchExec [records tool version, resource limits and system information](https://github.com/sosy-lab/benchexec/blob/95b280c3d0b43b93334a123612bba1380ab1b99b/benchexec/outputhandler.py#L88-L117) and [reconciles the tool answer with external termination evidence](https://github.com/sosy-lab/benchexec/blob/95b280c3d0b43b93334a123612bba1380ab1b99b/benchexec/model.py#L1313-L1344). All six tests in `python3 -m unittest benchexec.test_analyze_run_result` passed, including [timeout and memory conflicts](https://github.com/sosy-lab/benchexec/blob/95b280c3d0b43b93334a123612bba1380ab1b99b/benchexec/test_analyze_run_result.py#L64-L129).

In future performance studies, record solver revision, runtime, corpus hash, seed or enumeration order, budget and hardware once per run. Per instance, retain termination reason, replay outcome, verified cost, bound and timing separately. A timed-out search may leave a valid upper bound while optimality remains unknown. Avoid adding a Linux resource controller to the browser demo or using animation times as solver timings.

## A check specific to Study 002

On `MMMMVVM`, the first hinges that admit a completion are 1, 6 and 7. Their best total costs are 4, 5 and 5. The unique largest overlap is at 6. Even unrestricted choices thereafter cannot recover the lost move.

To reproduce independently, start with the original vertex chain. For each interior hinge h, check that every newly bending vertex agrees on the world bend after orientation correction. Replace each coordinate x by |x − h|, which reflects the left side and translates h to zero. Recurse to unit width and discard children with no complete path **before** ranking overlaps. Compare restricting only the first choice with restricting every choice. A temporary Python enumeration using this method found eight failures through length seven, all at length seven with a unique largest completable first overlap. This check shares A1's reflection symmetry assumption and says nothing about material thickness.
