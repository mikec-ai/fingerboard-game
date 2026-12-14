---
type: Project Plan
title: Crease · Study 008 independent reproduction
generated:
  by: openai/codex
  at: '2026-12-14T01:26:06.248Z'
superbee_updated_by: openai/codex
---
# Study 008 · Independent reproduction

[Study](../study-008.md) · [Architecture practice](../architecture.md) · [Baseline review](../007/architecture.md)

Run `node crease/mixed/reproduction/run.mjs` with Node 24. Default checks use built-in modules and local sources only. Optional `--ui` delegates to the Chromium smoke test after npm installation. Optional `--lean` delegates to the two npm Lean checks. The default result explicitly lists omitted checks. A successful Node run alone does not verify the formal proof.

## Evidence · 14 December 2026

A preflight archive with the mixed sources, proof directory, both TypeScript configs and package metadata ran in a fresh directory without Git history, npm dependencies or the games. The 22 tests, 292,602-instance census, 291,382 single edits, longest-route challenge, stress comparison and all 15 benchmark rows passed on Node 24.22.3. A separate isolated copy passed the same checks plus `--ui` after offline npm installation. Runner SHA-256 prefix `32262296`, stress script `66c9151e`. The integration owner reruns the completed archive after the Lean entry points are in place.

## Tests beyond the frozen census

The local coordinate solver rebuilds the entire candidate ordering at every step and checks reflected positions in a map. It has no radius table, monotone cursor or common gap predicate. It shares Lemma 3.1 with the indexed planner. All 1,344 exact decisions and move prefixes matched. All outputs underwent vertex replay. Negative prefixes alone do not establish impossibility. On 1,024 cases with 7–14 marks, the independent unrestricted vertex search also agreed, including 515 feasible instances.

Larger cases have 31, 127, 511 or 1,023 marks. All 64 independent random samples failed, exposing a weakness in a random-only test. Reversing legal turns supplied 64 solvable instances. They all remained feasible after scaling toward the safe integer bound. One sign edit preserved feasibility in 31 of 64 cases and adding one to one gap preserved it in 15 of 64. These variants are correlated. They are stress tests, without a population interpretation.

The order-only implementation decided every case consistently and its moves replayed on the original safe widths. Applying g ↦ 2¹⁶⁰ + g³ preserved its complete trace in every case. This is a test of order invariance. Large-integer inputs were compared by trace rather than independently replayed on large coordinates. The seeded corpus and outputs are frozen in `reproduction/stress.json` with SHA-256 prefixes `501dde71` and `6bb4ce0d`.

## Timing audit

The runner pins the Study 007 archive after LF normalization. It validates each run's row order, size, repeats, counts and the min, median and max of its nine raw samples. The fresh run must reproduce exact deterministic fields, including equal trial counts. Timings vary. Warmup and alternating order leave a five-to-four split in first runs. Measurements include preprocessing and answer construction. Neither edit latency nor peak memory is measured. Keep the uniform loss visible alongside the adversarial improvement.
