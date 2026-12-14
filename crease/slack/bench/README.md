# Study 012 · Can the measured improvement reach 100×?

[Protocol](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/012/benchmark.md) · [All rows, quartiles and losses](results.md) · [Input generator](corpus.mjs) · [Compared methods](protocol.mjs)

Run from the repository root, with Node 24.22.3 on Linux. The first command checks the archive and replays all completed cases. The other two write a separate set of fresh measurements and its table.

```sh
node crease/slack/bench/check.mjs
node crease/slack/bench/run.mjs > /tmp/new-budget.json
node crease/slack/bench/table.mjs /tmp/new-budget.json > /tmp/new-budget.md
```

## The measured target was missed

Rollback beat Study 011 on all six primary cases. Ratios of median elapsed times ranged from 1.89× to 252.23×. Their geometric mean was **56.82×**, below the frozen 100× target. An extra untimed probe solved every primary case by peeling to a power of two. The distributed family defeats that probe and had a smaller geometric mean of 8.06×. Comparing plain projection under the same budget against rollback gave 1.30× on primary and 1.05× on distributed. Most of the observed gain came with changing the search strategy.

The previous solver exceeded the 10-second process deadline on the 126-panel case at 25% pins. A worker includes warmup, calibration, seven samples and collections. The timeout says nothing precise about the time for one solve. All 74 completed method-case runs matched the independent costs. Of nine controls, the previous solver's pipeline was faster on five. Four of these used identical cheap probes. The fifth was the random 14-panel control, where a genuine search ran. Several of the smallest timings have overlapping quartiles. No published speed record is implied.

## What the comparison tests

All three methods minimize turns for the same mandatory mixed-sign strip. Previous is Study 011's exact optimizer at its default settings. Plain bounds the search by the turn budget but allocates a projected word at each child. Rollback uses the same budget search, recording only edits to unknown signs and undoing them on return. Both Study 012 methods retain the default fallback to Study 011 for loose budgets.

Each solver receives the same probes. A three-panel valley, where both outer widths exceed the middle one, certifies failure. On fully assigned unit strips whose signs agree at distance two, only single-panel folds are possible. On unit strips try repeated left and repeated right half turns rounding the moving panel count down. A successful plan of that length meets the doubling lower bound. Both previous and plain use the same projection primitive as this test. Independently [replay](../../mixed/oracle.mjs) every completed plan on original vertices. Small control optima are computed by [exhaustive vertex search](../../review/oracle/vertex.mjs).

## A locally legal opening that wastes the budget

Write N = 4t − 2, where t is a power of two. The primary fixture uses t = 16. Let m = 2t − 1. Construct an assignment S of the 2t−1 interior marks of a 2t-panel survivor by undoing exact halvings with pseudorandom turn senses. This means that S at positions j and 2t−j are opposite for j < t. In particular S₁ and S₃ are also opposite, since the last four-panel subproblem imposes this relation and reflected copies preserve it.

Prepend a flap of m−1 panels with hinge sense S₂. The completed word before hiding pins is the inverted reversal of the first m−2 signs of S, followed by S₂, then S. This provides a program at the width lower bound. Prescribe signs at marks m−1, m+2, m+2t−3 and m+2t−2, then sample more marks without ever pinning both members of a pair mirrored about m. Reverse alternate instances. Both midpoint directions therefore pass their immediate test.

A first turn at m leaves 2t−1 panels. The remaining budget can reach one panel only if the second turn leaves exactly t. Take the right survivor. The two candidate local hinges are t−1 and t.

- The first combines positions 1 and 2t−3. Position 1 inherited the opposite of S₂ from the initial hinge pin at m−1. Position 2t−3 has S₂ₜ₋₂, also opposite S₂. The equal signs conflict.
- The second combines positions 2 and 2t−2 with signs S₃ and S₂ₜ₋₁. Both are opposite S₁. Again the equal signs conflict.

The other survivor is the reflected complement. The check verifies these conflicts in both directions for every planted fixture. This family intentionally exposes search that pursues an over-budget child to its own optimum before returning. A special shortcut tries peeling down to the previous power of two and then halving. It solves **all six primary inputs**. That diagnostic is outside timing. At deficit two there are at most four opening sequences before mandatory halvings once orientations at exact ties are identified.

## Wider scope and controls

The distributed family spreads lost doubling capacity over multiple turns. Start at 58, 54 or 46 panels. Plant the sequence down to 30 then 16 and then halve. Select like-sign pairs from that full assignment to block both direct peels to 32, and both rounded halves on the midpoint survivor. The generator chooses the first set of pairs meeting those restrictions and the no-dual-pin rule. The order and densities were fixed before timing. Planted optima follow from the width bound plus independent replay of the planted moves. Two other scales and nine controls test easy wins, a prior history collision, a greedy failure, a fresh mixed word, impossible geometries and conflicting signs.

## Measurement

The primary statistic is the geometric mean of the six ratios of previous median time over rollback median time on the 62-panel adversarial family. A timeout leaves the affected group aggregate unknown. Larger ratios favor rollback. The same diagnostic against plain isolates the projection cost change within the bounded search. Nominal pin percentages in row labels are rounded to the nearest whole pin. No filtering is based on results.

A fresh process handles each solver and fixture with a 512 MiB heap cap and 10-second wall timeout. Solver order rotates. Warm on short controls, calibrate on the full input once, then collect seven samples. Each sample averages 1–256 complete solves and verifications targeting 15 ms per batch, with GC requested before the batch. Record peak process RSS and second, fourth and sixth ordered samples. Peak process memory includes module startup and warmup. Timings include probe, fallback if any, construction, solving, reconstruction and full vertex replay. Input generation, imports, setup of the harness, diagnostics and explicit collection requests stay outside. Comparisons on tiny cases are sensitive to timer resolution and runtime effects. This is an adversarial fixture study on a single machine. It cannot establish a typical speedup or priority over a published method.

## Separate seven-turn follow-up

After observing the first results, we [specified six more cases](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/012/scale.md) at 122, 118 and 110 panels. All now pay for an opening that leaves 64 followed by exact halves, tried from both sides before the common probes. All six resist that shortcut and the rounded starts. The witness goes through 62 then 32 panels. The whole-worker limit is 30 seconds. Other timing rules remain the same. New input digest `4ef40b1da37fee3226e7a56e7bd4ef2782b365e5d6abe766f6a98220079bfa80`.

All 18 method-case runs completed. The [separate table](scale.md) gives 348.47× versus the previous solver and 1.09× versus copied projection. The original 56.82× result remains the primary measurement. These planted cases do not estimate performance for arbitrary strips.

```sh
node crease/slack/bench/run.mjs --scale > /tmp/new-seven.json
node crease/slack/bench/table.mjs /tmp/new-seven.json > /tmp/new-seven.md
```
