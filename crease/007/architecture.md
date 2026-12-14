---
type: Project Plan
title: Crease · Study 007 architecture and reference planner
generated:
  by: openai/codex
  at: '2026-12-14T01:17:00.812Z'
superbee_updated_by: openai/codex
---
# Study 007 · Architecture and reference planner

[Study](../study-007.md) · [Architecture](../architecture.md)

## Boundaries

The A1 planner minimizes turns on a fully assigned unit strip. An unassigned mark on mixed paper can inherit an inverted assignment from a previous turn. A policy over A1 intervals cannot describe that history. Keep a separate module under `crease/mixed`. Share the input validator, move shape and answer shape between planners. Keep geometry scans, sign transfer and the independent vertex oracle separate. A failed answer includes the prefix before failure. Its prefix alone cannot certify impossibility.

The contract admits n ≥ 0 signs drawn from M, V and ?, and n+1 positive integer gaps with safe total length. Prefix coordinates fit exact JavaScript integers. The world hinge index stays fixed when its original boundary survives. When physical distances tie, turn the left side. A still unassigned hinge defaults to M. Never reinterpret this move index as a distance on a variable-gap strip.

## Reference method

[Theorem 3.2 and the p. 12 footnote](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf#page=12) motivate a quadratic outside-in scan. This is a fresh implementation. Compare the physical distances of the next candidate from either end. Search first for geometric symmetry and only then inspect assignments. Lemma 3.1 makes a conflict at that specific nearest plausible hinge decisive. Interior mirrored gaps must match exactly. The turning edge may end partway into the last gap or meet a stationary hinge.

Each cursor moves monotonically. Rejections on the unchanged end persist while that end remains nearer. A nearer opposite end can retest the hinge with its own cursor. There are at most 2n trials, each costing at most n direct gap comparisons, with O(n) memory. Trials count candidate tests, comparisons count paired gap checks including the edge inequality. They exclude distance, sign and validation operations. For n=2m, gaps of 2 at the ends and 1 elsewhere require 2m trials and exactly m(m+1) comparisons before rejection. This is a worst-case family for the reference algorithm.

## Handoff

From the repository root run `npx tsc -p crease`, `node --test crease/mixed/model.test.ts crease/mixed/baseline.test.ts` and `node crease/mixed/census.mjs`. On 14 December 2026 the eight targeted tests passed. The shared census matched all 292,602 reference and fast answers including moves. The vertex search found 99,603 feasible cases. Output SHA-256 was `9768389ff1390dba2f62dcc2765d61704e94067270a64c493f3fb33fbce7d1ef`. The two planners follow the same theorem. The vertex search supplies the independent feasibility comparison.

Before sharing a saved program with A1, encode and check the model, gaps, target and objective. An untagged answer belongs only to the caller's mixed instance. Keep the direct scan as a regression baseline even if radius preprocessing wins on the adversarial family.

## Adversarial integration review · 14 December 2026

Reviewed `linear.ts` (SHA-256 prefix 90ed89da), `assignments.ts` (684289ba), `baseline.ts` (289a8f69) and `bench.mjs` (b0e94ab3). No decision or count discrepancy found. The following argument for the assignment forest is a manual review, separate from [the scan theorem](scan.md).

**Necessity.** Fix any feasible *complete* M/V labeling. Apply [Lemma 3.1](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf#page=10) to that fully labeled instance. The nearest plausible hinge depends only on geometry. Thus some solution for this very labeling starts at the same geometric hinge as the all-unknown plan. On an exact half, changing the moving side mirrors the whole resulting packet, preserving feasibility. Every pair of aligned interior marks must have opposite signs. After retaining the stationary side its existing labels remain valid and the remainder is feasible. Repeat on that fully assigned survivor. This establishes the constraints for every feasible labeling even if its original solution used a different fold order. Only the geometric hinges and sides transfer. Default M choices on the unknown plan need not transfer.

**Sufficiency.** A labeling satisfying every recorded opposite pair can take the chosen geometric turns in order with each hinge's assigned sense. Inductively no merged label disagrees with its stationary representative. If geometry alone gets stuck, no completion exists. Otherwise every non-hinge mark discarded on a turn gets exactly one edge to a surviving mark. Parents retire strictly later. Each selected hinge roots a component. A root sign fixes the other labels by path parity. Two contradictory votes at a root rule out every completion. Otherwise the number of **labelings**, counting each once regardless of route, is two to the number of unpinned roots. The editor returns that exponent, or null on failure. Materializing the number and exporting a complete witness have separate costs.

**Edit challenge.** A supplementary local probe enumerated every binary labeling by vertex search on six gap words, then checked 2,000 edit requests per geometry including no-ops. It compared the exponent to the filtered feasible set, reran both planners and required matching traces and trials. No differences appeared. For reproducibility the gap words were `31122113`, `311221122113`, `21221322312`, `122112`, `2112`, `13131313131`, with respectively 8, 32, 0, 16, 4 and 0 feasible labelings before edits. Reset the seed to 617 and signs to all ? for each word. Each draw replaces the seed by 16807 times the seed modulo 2147483647. Draw twice per request, first modulo n for a zero-based index and then modulo 3 into MV?. Keep the exhaustive census as the reproducible acceptance test.

**Benchmark challenge.** Regenerating the 15 inputs yielded SHA-256 `76387369eedda7c650bd59a2f4c66df80d941085bc007d6ed379f4714f8f5500`. All paired traces and trial counts matched. At nominal size 8192, blocked uses 16,781,312 direct vs 24,574 indexed gap comparisons. Center uses 8,191 actual marks and 16,781,311 vs 24,571 comparisons. Uniform uses 8,192 for both. Both timed paths include validation, construction and moves. Replay and counters run outside timing. Warmup and alternating order mitigate run-order effects. Nine rounds give one method five first runs. Timing alone cannot establish an asymptotic bound. These measurements cover planning from scratch. They do not measure incremental edit latency.
