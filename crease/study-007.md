---
type: Project Plan
title: Crease · Study 007 · Mixed strips
generated:
  by: openai/codex
  at: '2026-12-14T01:40:04.132Z'
superbee_updated_by: openai/codex
---
# Study 007 · Can we test mixed strip foldability in linear time?

**Complete** · 14 December 2026 · lead and six parallel reviewers. [Recipe](project.md) · [Atlas](atlas.md) · [Log](experiments.md)

**Target.** Akitaya et al. [Complexity of Simple Folding of Mixed Orthogonal Crease Patterns](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf), §3, Lemma 3.1, Theorem 3.2 and the p.12 footnote. Given one-dimensional paper with variable positive gaps and known or unknown bend directions, decide feasibility by all-layer simple folds and return a witness if possible. The paper describes cubic enumeration and a quadratic outside-in improvement. Compare with the latter. Do not conflate with A1 shortest sequences.

**Hypothesis.** Compute radii in the initial gap word once. Later states are intervals. Merge two monotone candidate streams by distance from the current endpoints, carrying only induced signs. A gap query should take constant time even at the endpoint exception. Each candidate is tried at most once per direction and each merged mark can pay once. Seek worst-case linear time and linear space with exact unit-cost arithmetic. The implementation restricts to positive integers with safe total length.

**Falsifiers.** A mismatched gap exactly at the shorter end must use an inequality. Test end-only contacts, conflicting known marks, forced assignments, arbitrary nonuniform gaps, midpoint ties, and previously skipped candidates. Require exact correspondence to the reference choice, feasibility agreement with independent vertex search, and replay of every successful small witness.

**Frozen protocol.** Exhaust all signs over M,V,? with n=0–5 creases and all gaps in 1–3, plus n=6 and gaps in 1–2. No sampling. Track explicit operation counts and repeated elapsed times for growing families using the same Node process, identical inputs and complete construction costs. Include easy and adversarial cases. Record all failures before claiming an improvement. Keep the unrestricted oracle separate from the two planners.

**Ownership.** Lead owns the fast kernel, radius proof, protocol and integration. [Architecture](007/architecture.md) owns the baseline and interface. [Verification](007/oracle.md) owns the independent check. [Scan proof](007/scan.md) owns amortization. [Literature](007/prior.md) checks for prior solutions. [Grooming](007/review.md) audits claims. The studio contributor owns the interactive example. Central sync after integration.

## Outcome

The static geometric index and two advancing cursors refine the stated quadratic bound to **O(n) time and O(n) space** in the exact unit-cost model. This uses the published greedy exchange lemma. The corresponding code returned the same move sequence or failure prefix as our implementation of the quadratic refinement on all 292,602 cases. Independent search agreed on 99,603 successes and 192,999 failures. No claim to first publication or physical validity.

**Derivation.** Let h be a hinge and k the count of panels on the moving side. Require at least k opposing panels. All k−1 internal pairs of widths must match. The final moving width must be at most its partner. Precompute all even palindrome radii of the initial widths with Manacher. Folds leave a contiguous interval of stationary widths and change only assignments. Radius below k−1 rejects, radius at least k accepts, otherwise compare the last pair. Advance one cursor at a time using the shorter distance from its end, left on ties. A failed geometry test stays failed in that direction while the same endpoint stays fixed. Shrinking the other end only removes room. When the tested end moves, its next untested hinge is the first interior mark. Thus the first passing candidate is physically nearest. Check signs after selecting that candidate. An assignment conflict is terminal by Lemma 3.1. Each merged sign is charged to one retired mark.

**Formal boundary.** Lean 4.19.0 checked seven results for the gap query, reflected seed, expansion and sweep bounds, persistence and abstract scan. The executable comparison covered 18,045 centers with direct Lean radii and directional query masks against TypeScript. The geometric reduction and greedy lemma rely on the paper, with the program-to-proof mapping reviewed and tested. The compiler and the new counting extension are not verified end to end.

**Performance.** The stress strips have widths 2 at both ends, unit interiors, a mountain first, a valley last and unknowns elsewhere. With 2m marks, each end rejects m candidates at the terminal inequality, yielding m(m+1) direct gap comparisons. Nominal size 8,192 produced these local results.

| Family | Marks | Direct comparisons | Indexed comparisons | Direct median ms | Indexed median ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Blocked | 8,192 | 16,781,312 | 24,574 | 22.557 | 0.235 |
| Feasible midpoint | 8,191 | 16,781,311 | 24,571 | 21.946 | 0.308 |
| Equal widths | 8,192 | 8,192 | 8,192 | 0.254 | 0.285 |

Nine alternating rounds on Node 24.22.3, AMD EPYC 9V74. Complete planner construction included. Timing omitted independent replay and diagnostic counters. The index uses an extra linear array. Peak RSS was not measured. Equal widths exposed its overhead. A clean export reproduced all 15 comparison rows and the relative timing trends at the largest size. The blocked median was 23.308 vs 0.259 ms on that rerun.

**Cross-domain result.** [Signed-graph experiment](007/exploration.md) compiled fixed geometry to opposite-label trees. After setup one mark edit updates the conflict flag and exponent of the completion count in O(1). This does not cover producing all digits, replaying a route or redrawing the studio. The viewer includes a live count and a separate comparison of both planners. Try the delayed conflict and switch the benchmark to equal widths.

**Reproduction.** Source commit 25ba382 on the local crease/research-lab branch and note e7748dc. Run `npm run test:crease:mixed`, `npm run test:crease:mixed:lean`, `npm run test:crease:mixed:ui` and `node crease/mixed/bench.mjs`. See `crease/mixed/timings.json` and `crease/mixed/note.tex`. A clean export passed 18 mixed, 21 A1 and 148 game unit tests, both censuses, both proof checks and both browser checks. No public game deployment. Next, challenge the [prior-art screen](007/prior.md) and give a machine-checkable explanation for a rejected labeling.

**Study 008 correction.** The archived indexed blocked median 0.23450400000001537 ms rounds to 0.235 ms at three decimals. The earlier table truncated it. No raw samples changed. [Study 008](study-008.md) checks the final journal edition, proves the decision rule, and tests a comparison-only variant.
