# Study 011 · What a fold remembers

Start with eight equal panels marked `M????VM`. Fold the right flap at 7, then 4. Two more turns suffice. Try 6, then 4. The same four panels remain with the same number of requests, yet they need three turns. A mark hidden by a fold can constrain a mark on the surviving strip. The **positions** of those constraints matter.

Try the [interactive experiment](demo/) with `npm run dev` at `/crease/review/demo/`. Flip mark 7 to see the cost of insisting on either opening. The [six-page study](paper.tex) gives the arguments, measurements, sources and limitations. The [research record](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-011.md) includes prior work, rejected ideas and review notes.

## Check a result

Use Node 24 from the repository root or the extracted Crease directory. The first command needs no package installation, Git, network, Lean or browser.

```sh
node crease/review/check.mjs
npm run crease:quick
npm run crease:check
```

The first command reruns Study 011. It rejects a cache keyed only by pin counts, checks an independent physical-coordinate model of the discrete strip, reproduces the search counts, audits frozen results and verifies the three summary tables in the paper. The other two commands cover Studies 009–011 at two depths. To repeat timings use the separate [solver](bench/README.md) and [query](workload/README.md) protocols. Keep new runs separate from the frozen samples.

| Question | Evidence | Limit |
| --- | --- | --- |
| Can we find one schedule for all feasible sign completions? | [Direct scan](scan.mjs), both tie policies against all 1,793,613 strips of 1–7 panels with widths 1–3 and arbitrary pins | The hinge sequence is shared. Its turn senses depend on the chosen completion. Earlier work describes closely related methods. |
| Which fixed-sign solver should we use? | [All 36 cases](bench/results.md). Six shared shortcuts. The single threshold won 25 of 30 remaining comparisons. | Local medians, seven warmed calls per method and input. The largest input had 6,143 marks. |
| When does indexing pay? | [Whole batches](workload/results.md), including construction. The first sustained win for wide price and count queries occurred at 64 queries on all three strips. | Only six prefix sizes tested. Fresh evaluation won every single query. The random wide batch had no successes. |
| How much history does an exact search need? | [Search ablation](ablation.json). Solved states fell from 2,369 to 535 over 40 fixed cases. [Vertex oracle](oracle/vertex.mjs) checks minima without using the planner. | A state count measures search effort. It gives no speed guarantee. |
| What does line coding contribute? | [Parity walks and capacity](explore/span.mjs). The bound matched the optimum on 76,329 of 88,573 unit words with up to ten marks. | This tests the bound. Exhaustive general optimizer tests cover 9,841 unit words through eight marks and 22,143 strips of widths 1–3 through five panels, with overlap. |

## Use the solvers

```js
import { schedule } from './crease/review/scan.mjs'
import { shortestMixed } from './crease/review/mixed.mjs'
import { replay } from './crease/mixed/oracle.mjs'

const strip = { gaps: Array(8).fill(1), signs: 'M???V??' }
const plan = schedule(strip)       // 7 turns, exponent 5, hence 32 possible words
const best = shortestMixed(strip)  // 4 turns for a best completion
replay(strip, plan)
replay(strip, { foldable: Number.isFinite(best.turns), moves: best.moves })
```

Widths must be positive safe integers or all positive bigints. Supply one M, V or ? per interior boundary. Every mark must bend, including each ?. Each turn bends every layer at a single hinge through 180 degrees. The model omits thickness, unfolding, and continuous motion. The separate coordinate replay requires number inputs with a safe total width.

- `schedule(strip, leftOnTie=true)` validates the input and copies the signs. It returns a concrete witness or an empty move list with `foldable: false` and a null exponent. Its low-level core `scan(gaps, mutablePins, emit, leftOnTie)` assumes valid input, overwrites one slot per affected mark and may emit a prefix before rejecting. It returns the exponent or null. This streaming version needs linear work and constant extra storage beyond input and output.
- `shortestMixed(strip, { quotient: true, dominance: true, bound: 'capacity' })` shows the defaults. Try `width` or `span` for weaker bounds. Failure gives Infinity and no moves. The memo holds a best next turn per residual state. The search has an exponential general upper bound and can exhaust the recursion stack. Use small instances. The separate singleton projection experiment stays outside the solver.
- [Lean checks](../proof/check-decision.mjs) extend the fixed-sign proof to coordinate matching and turn reordering. They do not certify the complete optimized programs or the new mixed search. These are internal results awaiting independent review.

## Build and verify

Install dependencies with `npm ci`. Use Chromium via CHROMIUM or /usr/bin/chromium. For the complete release first populate the npm cache, then follow the [release requirements](../lab/README.md#reproduce-the-measurements-and-release) and choose a new output path outside the checkout.

```sh
node crease/review/demo/export.mjs /tmp/Crease-011.html
node crease/review/demo/check.mjs /tmp/Crease-011.html
LEAN=/absolute/path/to/lean npm run test:crease:decision
LEAN=/absolute/path/to/lean npm run crease:release -- --out /tmp/Crease-011
```

The release driver uses a committed Git revision. It tests a fresh archive and produces five papers, five offline viewers, checksums and a log.
