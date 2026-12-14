# Study 011 · A fresh audit of the Study 009 unit-strip timings

## Protocol frozen before executing the solvers

On 14 December 2026 the starting revision was `be934d9afe2eb9d844e4315444a665430a953887`. The question is whether either local alternative has lower median solve time than the quadratic reference when **every** solver gets the same two exact shortcuts. Compare all three on every input. Include ties, failures and losses. A disagreement or rejected witness invalidates the run. No tuning, time-based replacement, filtering or early stopping. These are designed tests of one implementation on one host. They do not estimate prevalence on real strips.

- Input is a fully assigned M/V word with unit panels. A turn folds every layer at a single mark through 180 degrees. No unfolding. Minimize turns to finish every mark. Report the whole witness.
- Use every row of [inputs.mjs](inputs.mjs) in order. The generator SHA-256 is `894ed9c60fdc594d642bd402826045d70017dee6a93bd655365451da8f936695`. Hashing one JSON array [family, mark count, seed, word] per line in UTF-8 with LF gives `5a7690b34ea5e5e12828ee6df5319039ef66731aff8c34668a9c1b1fc0cdabc9`.
- The 36 cases cross 383, 1,535 and 6,143 marks with seeds 0x50692a0c and 0xc9a7d435. Size and family select distinct streams. Families are unbiased bits, runs switching with probability 1/24, repeated motifs of length 17–32, local reverse-complement blocks of 16–256 panels, random words built to halve repeatedly, and a one-bit scar in the first quarter of each halving word. Each scar and parent are related. Treat parity flips and reversals as related too. No performance inputs from Study 009 have these lengths. After measurement, these cases are regressions.
- Every method pays for the retrospective probe. If each sign agrees with its second neighbor, overlaps larger than one cannot work. Return end peels. Otherwise repeatedly turn the left half, rounding down. Use that witness only if all overlaps are compatible. It attains the lower bound because no turn reduces width by more than half. On abstention use the method's general solver. Recheck the retrospective certificates against the small geometric oracle separately.
- Run Node 24 sequentially, one fresh process for each input and method. Rotate quadratic, automatic single threshold and multiscale order by row. Warm on five repetitions of all six families at 127 marks with seed 0x12345678, then one complete call on the target. Force GC before each of seven measured calls. Include the probe, any fallback preprocessing and complete moves. Exclude process startup, input construction, explicit GC, digesting and replay. Record raw end-to-end and fallback times in ms, their median and range, and process peak RSS in KiB including runtime, warmup and checking.
- Replay every measured witness. Require equal optimum lengths from all three methods. Independently rerun the quadratic recurrence even on shortcut hits in the deterministic audit. Compare exact witness hashes within each method, allowing different optimal solutions across methods. Report shortcut coverage separately. Compare medians on fallback cases using quadratic as reference. Common shortcut hits have no method winner. Keep all rows visible. These checks provide implementation evidence. They do not prove priority, general complexity or physical validity.

## Results

[Paired measurements and memory](results.md) · [Raw samples](timings.json)

Six deliberately constructed halving cases took the shared shortcut. No other case did. Among 30 fallback cases, the automatic threshold had the lowest end-to-end median 25 times and quadratic had it five times. Multiscale beat quadratic ten times and never beat threshold. Comparing fallback-only medians gave the same win counts against quadratic.

| Marks | Fallback rows | Threshold faster than quadratic | Multiscale faster than quadratic |
| --- | --- | --- | --- |
| 383 | 10 | 7 | 0 |
| 1,535 | 10 | 8 | 1 |
| 6,143 | 10 | 10 | 9 |

One flipped sign in a halving word sent every method to its general solver. On both smaller sizes, quadratic won both scar cases. At 6,143 marks threshold won both. Peak worker RSS across the ten large fallback rows ranged from 96–102 MiB for quadratic, 67–83 MiB for threshold and 79–87 MiB for multiscale. Several elapsed ranges overlap. Count these as observed medians only. The two seeds per family and seven repeats per process are too few for broad performance conclusions. Warmup, allocation and runtime overhead matter on small inputs.

The measured run completed on Linux x64 using Node 24.22.3 on an AMD EPYC 9V74. All 756 measured witnesses replayed successfully. The audit rebuilt 108 representative programs and replayed their original vertices, verified bare quadratic optima on all 36 inputs and checked 162 small certificates against independent geometric search among 8,190 words. The 36 inputs are distinct under reversal and independent parity flips.

## Reproduction

From the extracted source root use Node 24. The first command verifies hashes, deterministically recomputes costs, witness fingerprints and solver statistics, and checks the raw summaries and report. The second produces fresh host-dependent timings in a separate file.

```sh
node crease/review/bench/check.mjs
node crease/review/bench/bench.mjs > /tmp/crease-011-repeat.json
```

Archive SHA-256 is `442d71482486d0fd4e1996f4ca30a0b48c6ef5af245d29f0036bbeb717ea8cf5`. The check pins measured solver code. Changing those sources requires a new review of the evidence. The [report generator](table.mjs) reads the archived run.
