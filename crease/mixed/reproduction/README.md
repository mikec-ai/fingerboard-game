# Reproduce the mixed-strip experiments

Run this from the repository root or an extracted mixed-strip release with the same layout. The default path uses Node 24 alone. It reads the local sources and frozen results, writes the report to the terminal and exits on the first failure.

```sh
node crease/mixed/reproduction/run.mjs
```

The command runs native Node tests, the exhaustive [decision and count census](../census.mjs), the [longest-route and forcing-set challenge](../longest.mjs), the [stress comparison](stress.mjs) and a fresh run of all [benchmark](../bench.mjs) rows. Node strips the TypeScript annotations. To check static types separately after `npm ci`, use `npm run test:crease:mixed`, which also reruns the unit tests and census.

Append either or both flags to the core command to add checks.

| Flag | Additional checks | Requirements |
| --- | --- | --- |
| `--lean` | `npm run test:crease:mixed:lean` and `npm run test:crease:decision` | npm and Lean 4.19.0 on PATH or an absolute `LEAN` path |
| `--ui` | `npm run test:crease:mixed:ui` | `npm ci` and Chromium at `/usr/bin/chromium` or an absolute `CHROMIUM` path. The Linux UI test writes to `/tmp`. |

## What the stress test challenges

For each turn a second solver sorts all current marks by physical distance to an end, resolves ties toward the left and reflects **coordinates** inside the open overlap. It looks up corresponding points in a map. It shares the nearest-hinge lemma with the fast solver. It has no palindrome index, gap comparison loop or persistent cursors. Both outputs must agree exactly, including the prefix on a negative instance. The separate vertex checker replays the moves. The ordinal solver can take another route. It must give the same feasibility result and its moves must replay on the original strip. Replacing each width g by the strictly increasing integer function 2¹⁶⁰ + g³ must preserve the ordinal solver's entire trace. That comparison checks invariance, with vertex replay confined to the original safe integer geometry. Unrestricted vertex search also checks the decision for the first group.

| Inputs | Cases | Feasible |
| --- | ---: | ---: |
| 7–14 bends, alternating random and constructed inputs | 1,024 | 515 |
| Larger independent random gaps and signs | 64 | 0 |
| Larger strips built by reversing legal turns | 64 | 64 |
| One sign changed on a constructed strip | 64 | 31 |
| One gap increased by a unit | 64 | 15 |
| Constructed gaps scaled near the safe integer limit | 64 | 64 |

The larger lengths are 31, 127, 511 and 1,023 bends. Sixteen sets per length pair a random input with a constructed input and three variants. Random strips alone would have missed every long positive example here. Scaling must preserve each move. The edit variants may change feasibility. These are reproducible tests of selected cases, with correlated variants. They cannot estimate a population rate or independently validate the greedy lemma on long inputs.

[stress.json](stress.json) freezes the counters, seed and SHA-256 digests. The script consumes a single Park–Miller stream in case order. Hash each JSON input pair `[family,strip]` and each answer separately, one LF-terminated line per case using Node's compact serialization. To inspect regenerated numbers without replacing evidence, use `node crease/mixed/reproduction/stress.mjs --print`. This skips only the frozen summary comparison.

## What the benchmark checks

The runner pins the [original timing archive](../timings.json) by SHA-256 after normalizing CRLF to LF. It checks the input hash, order, actual number of creases, repeats, feasibility, move count, trial count and gap comparison counts in both runs. It recomputes each min, median and max from nine raw measurements. The timings themselves vary by machine and load. To preserve local samples from a separate run, redirect `node crease/mixed/bench.mjs` to a new file.

The two methods run in alternating order in one process after warmup. Nine rounds give one method five first runs. Timings cover validation, index construction where applicable, planning and output construction. Counters and replay run outside the timed section. Uniform inputs expose preprocessing overhead. The center family uses one fewer crease than the nominal size. This experiment measures neither memory nor the cost of editing assignments.
