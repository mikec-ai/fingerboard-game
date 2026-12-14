# Study 009 · Shortest all-layer folding by scale

[Research note](method.tex) · [Interactive experiments](demo/index.html) · [Superbee research record](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-009.md)

Work from the repository root with Node 24.22.3. The solver checks use only Node, including its support for TypeScript. For the web experiments use `npm ci`, then `npm run dev` and visit `/crease/lab/demo/`.

## Try a new solver

```sh
npm run crease:quick
node crease/lab/falsify.mjs --solver ./crease/lab/dyadic.mjs#dyadic --small 8 --trials 384 --max 512 --seed 1234
npm run crease:check
```

The first command includes the [Study 010 mixed challenge](../frontier/README.md) in newer checkouts. For Study 009 it checks 606 words for each of two unit-strip solvers. It exhausts all nonempty words through eight marks with a geometric oracle, then uses a quadratic reference on 96 generated examples. A candidate is a trusted local function from an M/V string to a move array or an object with a `moves` field. The runner compares the optimum, replays the witness, and on failure tries deletions that preserve the failure category. To see the negative control, run `node crease/lab/falsify.mjs --solver greedy --pattern MMMMMVVM`. Expect exit 1 and a smaller failing case, MMMMVVM, with five turns against four. Exit 2 indicates a harness error.

The full check discovers lab test files, exhausts larger small cases, checks the substrip index, checks the measurement archive digest, recomputes benchmark input hashes, costs and sizes, replays 45 witnesses, verifies the archived medians and checks the LaTeX table. It never replaces timings. Use `npm run test:crease:mixed` and `npm run test:crease:decision` for the mixed objectives and their structural proofs.

## Pick the objective

A strip of N panels has N−1 mandatory marks. Every turn moves all layers crossing a marked position by 180 degrees. No unfolding, thickness, final stack ordering or selective motion. An assigned strip fixes each mark to M or V. The model and proofs are in the [note](method.tex).

```js
import { shortestAssigned, shortestIndex } from './crease/lab/assigned.mjs'
import { cutIndex } from './crease/lab/cuts.mjs'

const strip = {signs:'MVVMMMM', gaps:[3,1,1,2,2,1,1,3]}
const cuts = shortestIndex(strip)
const viability = cutIndex(strip)
console.log(viability.count)          // 31n out of 36
console.log(viability.blocker(0,8))   // { l: 4, r: 8 }
console.log(viability.possible(0,7))  // true
console.log(cuts.cost())              // Infinity
console.log(cuts.cost(0,7))           // 3
console.log(cuts.plan(0,7).moves)     // right turns at 4, 2, 1
console.log(shortestAssigned(strip))  // null
```

- [Assigned strips](assigned.mjs) accept an array of positive safe integers or an array of positive bigints. Use original boundary indices 0 ≤ l < r ≤ N. A cut keeps panels l through r−1 and interior marks l+1 through r−1. Moves retain original hinge indices. The one-shot solver takes O(N log² N) time and O(N log N) space. For repeated queries the persistent index uses O(N log² N) preprocessing time and space. Each cost takes O(log N) time. A plan takes O(log N + output length).
- For feasibility alone, the [cut index](cuts.mjs) uses O(N) preparation time and space and O(1) time per feasibility or obstruction query. It returns the impossible section with largest left endpoint, then smallest right endpoint. Every proper subinterval of this section can fold. Several such obstructions may exist, including shorter ones elsewhere. To list them all, call `.blocker(0,r)` for every right boundary and emit results ending exactly at r. The index shares [directional limits](limits.mjs) with the unequal-width optimizer. Its three stack passes are independent of the optimization tables.
- For nonempty, fully signed, unit-panel strings, [sparse](sparse.mjs) uses one threshold with O(N√N) worst-case time and space under automatic selection. [Dyadic](dyadic.mjs) uses a hierarchy of thresholds. Both return moves and state counts. Keep the [two-end reference](quadratic.mjs) and [independent vertex search](assigned-oracle.mjs) separate from optimized code.
- With optional signs `?` the marks are still mandatory. [Minimum peak](../mixed/load.ts) measures the sum of weights of marks bending for the first time on a turn. The common schedule minimizes the largest such sum and every sum of the k largest loads for nonnegative weights. That schedule can be longer than the shortest schedule.
- For [repair](../mixed/repair.ts), call `repair(gaps)` and then `.set(i, mountainPrice, valleyPrice)` at one-based marks. Prices start at zero. A single null price forbids that sign. The result of `.optimum()` is null if infeasible, or the exact cost and exponent f for 2^f optimal assignments. Use `.target()` for one assignment and `.conflict()` for an infeasibility explanation. Peak and repair share a [geometry and parity partition](../mixed/partition.ts).

Bounds count constant-cost width comparisons and word operations. Large integer arithmetic has additional bit costs. The implementations use 32-bit indices and integer tables, so array sizes, state ids, offsets and scores must fit, with enough memory available. The full benchmark has a substantial memory requirement. Lean establishes the structural claims listed in the note. The compressed optimizer, runtime bounds and correspondence to JavaScript still need independent review.

## Reproduce the measurements and release

```sh
node crease/lab/bench.mjs > /tmp/another.json
node crease/lab/table.mjs > /tmp/table.tex
node crease/lab/demo/export.mjs /tmp/Crease-009.html
node crease/lab/demo/check.mjs /tmp/Crease-009.html
pdflatex -halt-on-error -output-directory=/tmp crease/lab/method.tex
pdflatex -halt-on-error -output-directory=/tmp crease/lab/method.tex
```

The first command creates fresh measurements for comparison. Each solver, family and size gets a separate warmed process and five measured runs. The paper table and viewer both use the archived [timings](timings.json). Review any fresh data before replacing that file and regenerating [table.tex](table.tex). Record the reason and update the digest in [check.mjs](check.mjs) when archiving a replacement. Include losses and keep inputs comparable. The reference adapts an interval recurrence locally. The measurements establish no published speed record.

From a Git checkout, choose a trusted committed revision and a **new** output directory outside the checkout. The release uses HEAD by default. Uncommitted files are excluded.

```sh
LEAN=/absolute/path/to/lean npm run crease:release -- --out /tmp/Crease-009
cd /tmp/Crease-009 && sha256sum -c SHA256SUMS
```

Use Linux, Git, unzip, Node 24 with npm, Lean 4.19.0, Chromium for Playwright, TeX Live with the document packages, and pdfinfo. The driver archives the research source, installs dependencies from the lockfile, runs the checks in the extracted copy, tests the portable viewers, builds the PDFs (three of each at Study 009, four at Study 010, five at Study 011, six at Study 012) and records stage results. A failed run retains its log and report. The zip is a source snapshot, so extracted copies can run the individual checks without Git. See the [mixed guide](../mixed/README.md) for the older results.
