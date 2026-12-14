---
type: Project Plan
title: Crease · Study 011 unit-strip holdout
generated:
  by: openai/codex
  at: '2026-12-14T03:03:24.944Z'
superbee_updated_by: openai/codex
---
[Study](../study-011.md) · [Architecture](../architecture.md)

# Study 011 · A fresh audit of the Study 009 unit-strip timings

## Protocol frozen before executing the solvers

On 14 December 2026 the starting revision was `be934d9afe2eb9d844e4315444a665430a953887`. The question is whether either local alternative has lower median solve time than the quadratic reference when **every** solver gets the same two exact shortcuts. Compare all three on every input. Include ties, failures and losses. A disagreement or rejected witness invalidates the run. No tuning, time-based replacement, filtering or early stopping. These are designed tests of one implementation on one host. They do not estimate prevalence on real strips.

- Input is a fully assigned M/V word with unit panels. A turn folds every layer at a single mark through 180 degrees. No unfolding. Minimize turns to finish every mark. Report the whole witness.
- Use every row of `crease/review/bench/inputs.mjs` in order. The generator SHA-256 is `894ed9c60fdc594d642bd402826045d70017dee6a93bd655365451da8f936695`. Hashing one JSON array [family, mark count, seed, word] per line in UTF-8 with LF gives `5a7690b34ea5e5e12828ee6df5319039ef66731aff8c34668a9c1b1fc0cdabc9`.
- The 36 cases cross 383, 1,535 and 6,143 marks with seeds 0x50692a0c and 0xc9a7d435. Size and family select distinct streams. Families are unbiased bits, runs switching with probability 1/24, repeated motifs of length 17–32, local reverse-complement blocks of 16–256 panels, random words built to halve repeatedly, and a one-bit scar in the first quarter of each halving word. Each scar and parent are related. Treat parity flips and reversals as related too. No performance inputs from Study 009 have these lengths. After measurement, these cases are regressions.
- Every method pays for the retrospective probe. If each sign agrees with its second neighbor, overlaps larger than one cannot work. Return end peels. Otherwise repeatedly turn the left half, rounding down. Use that witness only if all overlaps are compatible. It attains the lower bound because no turn reduces width by more than half. On abstention use the method's general solver. Recheck the retrospective certificates against the small geometric oracle separately.
- Run Node 24 sequentially, one fresh process for each input and method. Rotate quadratic, automatic single threshold and multiscale order by row. Warm on five repetitions of all six families at 127 marks with seed 0x12345678, then one complete call on the target. Force GC before each of seven measured calls. Include the probe, any fallback preprocessing and complete moves. Exclude process startup, input construction, explicit GC, digesting and replay. Record raw end-to-end and fallback times in ms, their median and range, and process peak RSS in KiB including runtime, warmup and checking.
- Replay every measured witness. Require equal optimum lengths from all three methods. Independently rerun the quadratic recurrence even on shortcut hits in the deterministic audit. Compare exact witness hashes within each method, allowing different optimal solutions across methods. Report shortcut coverage separately. Compare medians on fallback cases using quadratic as reference. Common shortcut hits have no method winner. Keep all rows visible. These checks provide implementation evidence. They do not prove priority, general complexity or physical validity.

## Outcome and architecture review

The measured run lasted from 03:00:40 to 03:01:14 UTC. All 756 witnesses replayed. Six deliberately constructed halving rows took the shared shortcut. Among the 30 fallback inputs the threshold solver won 25 and quadratic won five. Multiscale beat quadratic ten times and never won outright. Restricting comparison to fallback-only times gave the same counts against quadratic. At 6,143 marks threshold won all ten and multiscale beat quadratic on nine. Peak RSS on these rows was 96–102 MiB for quadratic, 67–83 MiB for threshold and 79–87 MiB for multiscale. Some elapsed ranges overlap. No population-level inference follows.

Run `node crease/review/bench/check.mjs` without retiming. SHA-256 for `timings.json` is `442d71482486d0fd4e1996f4ca30a0b48c6ef5af245d29f0036bbeb717ea8cf5`. The audit passed all 36 bare quadratic comparisons, 108 reconstructed programs with direct vertex replay, and 162 small certified cases against geometric search. See `crease/review/bench/results.md` for every range and paired memory result.

The separate mixed optimizer keeps residual signs with the physical boundaries. Cached geometry can transfer across parity flips because replay projects original pins again. Dominance compares aligned surviving signs. The mutable scan emits partial work on failure, so callers needing complete programs should use the validated schedule wrapper. A separate exploratory spot check of 1,980 inputs with 7–15 marks compared the default, a nonquotiented span variant and a dominance-free width variant against unreduced vertices. All 5,940 decisions and optima agreed. This check is supplementary. The archived tests are the reproduction standard. Keep the independent oracle separate and avoid promising arbitrary input size for recursive search.
