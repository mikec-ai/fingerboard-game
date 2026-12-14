---
type: Project Plan
title: Study 012 · Can the measured gain reach 100×?
generated:
  by: openai/codex
  at: '2026-12-14T03:27:07.559Z'
superbee_updated_by: openai/codex
---
# Study 012 · Can the measured gain reach 100×?

[Study](../study-012.md) · [Earlier solver](../study-011.md) · [Measurement rules](../project.md)

## Frozen protocol before solver runs

Test whether the geometric mean of the six paired ratios (previous median divided by rollback median) reaches 100 on the primary adversarial family. An incomplete primary pair leaves that target unestablished. Report the same diagnostic against plain projection with the new budget, every individual ratio and every loss. No inference to arbitrary strips. A legal upper witness and a matching lower bound certify a planted optimum.

Source 836be7d032011d99bb89b96d7086fc2b5f69b53d for the prior solver. Generator `crease/slack/bench/corpus.mjs`, file SHA-256 389e63c535784ba8bf54b0d6171289c609f9ba94ae75bfc169b50068e0f1f113. Inputs including order, method names and limits SHA-256 6f62006f6382c250d677737ef9929cb2ebc9dfedeefba2673c18652fdc129386. Each fixture has its own frozen xorshift seed. No resampling, dropping fixtures or retuning after measurement.

- Primary. Six 62-panel unit strips, pin densities 21,24,27,30,33,36 percent rounded to nearest pin. Alternate the planted side. Peeling 30 then exactly halving attains six turns. A first midpoint fold is legal yet cannot finish in five additional turns. Four fixed pins enforce this and a random subset of a compatible full signing fills the remaining quota. Give each pair about the midpoint at most one pin. This design deliberately resists Study 011's initial ordering. It is susceptible to a special shortcut, trying an opening that leaves the previous power of two and then exactly halving. Score that shortcut separately, before attributing any gain to general search.
- Distributed. Six planted six-turn unit cases of 58,54,46 panels at 24 and 39 percent. Peel down to 30 then 16 then halve. Block both immediate power-of-two shortcuts and both rounded attempts on the midpoint survivor by forcing like-signed opposing pairs in the planted signing. This asks whether the gain survives larger deficits.
- Scale. Apply the first construction at 30 and 126 panels with 25 and 40 percent pins. Controls include all free signs, the earlier history collision, maximal-overlap failure, forced end turns, a separately seeded mixed pattern and unequal positive and negative examples. Keep all 25 cases including any unresolved runs.

Compare `shortestMixed` defaults, `shortest` with method plain, and `shortest` defaults. All receive identical cheap certificates before fallback. Test strict three-panel valleys, forced ends for fully signed unit strips with equal signs two marks apart, and repeated left or repeated right half folds rounded down on unit strips. Require optimum length and independently replay every success on the original vertices. Charge certificate costs, preprocessing, route construction, any fallback and replay. Keep input generation, module startup, untimed reference checks and forced collections outside timing.

Each method and case has a fresh Node 24 process, heap cap 512 MiB and 10 s process timeout including warmup. Rotate method order between cases. Warm with short controls, then use one full calibration solve to choose 1–256 repetitions targeting 15 ms per sample. Record seven samples of elapsed wall time per call within independent batches of repeated solves, requesting GC before each batch. Report median and lower and upper quartiles as the second, fourth and sixth sorted observations. Peak RSS includes setup, warmup and verification. Retain timed-out rows as unknown without imputing times or costs. Any invalid answer rejects that run. Freeze raw timings with a digest. Recompute deterministic fields and the result table without remeasurement.

## Results

**The target was missed.** The six paired ratios over the complete prespecified 62-panel family were 1.89×, 73.58×, 221.44×, 252.23×, 35.87× and 121.05×. Geometric mean 56.82×. All solutions cost six turns. Three exceeded 100× individually. Neither the individual successes nor a different aggregation retroactively meets the goal. The additional direct-to-power-of-two certificate solved all six. The six distributed cases that defeat that certificate gave 8.06×. Plain projection with the same budget divided by rollback gave 1.30× on primary and 1.05× on distributed. The main observed gain accompanied the change of search policy.

| Family | Previous / rollback | Plain / rollback | Rollback wins vs previous | Rollback wins vs plain |
| --- | ---: | ---: | ---: | ---: |
| Primary | 56.82× | 1.30× | 6/6 | 5/6 |
| Distributed | 8.06× | 1.05× | 6/6 | 4/6 |
| Scale | incomplete | 1.06× | 3/3 completed | 2/4 |
| Control | 1.06× | 1.03× | 4/9 | 5/9 |

The old worker for 126 panels with 25% pins exceeded the 10-second process deadline, which includes warmup, calibration, all timing samples and collections. No per-call lower bound follows. The other 126-panel case gave a 586.97× ratio and was also solved by the extra untimed power-of-two certificate. Four of the five unfavorable control timings came from identical cheap probes. The random mixed 14-panel control required real search, with 0.01725 ms previous versus 0.02897 ms rollback. Short timings are noisy. Return to a fresh distributed-deficit workload with the extra certificate given to all methods, including larger sizes and hard infeasible deadlines, before interpreting the numerical gains.

## Why the primary is adversarial

Write N=4t−2 and m=2t−1. Reserve the final 2t panels for repeated exact halvings. Let S label their interior marks. Unfolding alternately reflects and complements. Thus S₁ differs from S₃ and Sⱼ differs from S at 2t−j for j<t. The first planted opening is at m−1 with sign S₂. Hide all but a sampled subset, always keeping marks m−1, m+2, m+2t−3 and m+2t−2. Never keep two marks mirrored about m. Alternate reflected orientations.

The midpoint m looks legal. On its right survivor, mark 1 acquires the opposite of S₂. This agrees with the pin at local mark 2t−3. Marks 2 and 2t−2 similarly agree. The remaining budget requires a second opening at local t−1 or t, both impossible because they respectively superpose those equal pairs. The other survivor is a reflected complement. The earlier solver may solve that child to its own optimum before trying a shorter first flap. The deadline rejects it quickly. At deficit two there are at most four budget-fitting histories up to mandatory halving ties. One special first-turn test can remove much of the work.

## Evidence

Node 24.22.3, Linux AMD EPYC 9V74. Source blobs db9726454f (corpus), 180839e2b0 (protocol), cbd92d03c9 (timing harness), 8428cd0495 (search). Raw timing archive SHA-256 `65ce3456e9b434cc181555e13bd69ddfba2894887d0478daaa895c5c2f0d49d9`. The untimed `node crease/slack/bench/check.mjs` reproduced all 74 completed results and matched costs, traces, solver counters, input fingerprint, sample counts and output table. The reference for planted cases uses the independent original-vertex verifier on the planted witness plus the geometric lower bound. Small controls use unrestricted vertex search. Measurement details and all rows are in `crease/slack/bench/README.md` and `results.md`. Generate new data separately with `node crease/slack/bench/run.mjs > /tmp/new-budget.json`.
