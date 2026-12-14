# Study 010 · All cuts of a mixed folding strip

[Six-page note](paper.tex) · [Experiment](demo/index.html) · [Superbee](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-010.md)

Try the opening puzzle in **The Hidden Fold**. All 35 proper sections work. With both pins present, one fold forces mark 7 to be a valley and another demands a mountain. Change mark 5 to M and check the full strip again.

## Use the index

Run the following from the repository root with Node 24.22.3 in module mode.

```js
import { mixedIndex } from './crease/frontier/mixed.mjs'

const strip = {gaps:[3,1,1,2,2,1,1,3], signs:'M???V??'}
const a = mixedIndex(strip, {counts:true})
console.log(a.count)              // 35n feasible sections
console.log(a.blocker())          // { l: 0, r: 8 }
console.log(a.possible(0,7))      // true
console.log(a.exponent(0,7))      // 3 means 8 complete sign patterns
console.log(a.exponent(1,8))      // 4 means 16 patterns
console.log(a.exponent())         // null

// Make the two requests soft, charging one unit for changing either.
const prices = Array.from(strip.signs, c => c==='?' ? [0,0] : c==='M' ? [0,1] : [1,0])
const b = mixedIndex({...strip, signs:'???????'}, {prices})
console.log(b.optimum())          // { cost: 1n, exponent: 3 } means 8 cheapest patterns
```

Supply N positive widths, either all safe integers or all bigints. Each of the N−1 mandatory marks has a hard M, hard V or free ? sign. Queries take original boundaries `0 ≤ l < r ≤ N`, defaulting to the entire strip. Panels l through r−1 remain. Marks at either cut drop out. One panel admits the empty word. An index snapshots its input. Rebuild it after edits.

- The default index answers feasibility, counts feasible sections and locates a failure. A blocker is null on success. On failure it returns the rightmost failing start and the earliest failing end there. Every proper piece of that blocker works. A shorter blocker can exist elsewhere.
- With `counts:true`, `exponent` gives the base-two logarithm of the number of compatible words. With `prices`, both `exponent` and `optimum` are available. Give one pair of nonnegative safe integers or bigints per mark in [M,V] order. Hard pins still pay their specified price. Both methods give null on failure.
- A turn folds all crossing layers by 180 degrees without unfolding or splitting panels. Thickness and final layer order are ignored. The index counts words once regardless of turn order. For one program see [ordinal](../mixed/ordinal.ts). For one cheapest word see [repair](../mixed/repair.ts). The [assigned planner](../lab/README.md) minimizes turns with fixed signs. Minimum turns with free signs is a separate question.

## Why the index is small

In [mixed.mjs](mixed.mjs) two panels see each other if every intervening width is strictly smaller than both. Each such pair forces a midpoint fold on its own section. The sets of marks nest or are disjoint. Reflect whole sign classes across child sections, retiring a class on each successful comparison. The [shared frontier](../lab/windows.mjs) keeps only the successive rightmost failures. This suffices for feasibility.

For counts and prices, [rank.mjs](rank.mjs) records the loss of free choices on each merge. Two prefix differences plus a [range minimum](rmq.mjs) count only merges wholly inside a cut. Use the same minimizing position for price changes and ties, even when the tie changes have both signs. This is the key to supporting several objectives with one index.

The bound is O(N) preparation and space and O(1) per query on a word RAM with constant-time width comparisons, bit scans and price arithmetic. JavaScript uses signed 32-bit array indices and 32-position masks. Bigint operations have additional bit costs. The optional diagnostic field `stats.pairs` is a Number and can lose precision above 2⁵³−1. It plays no role in queries. Returning a pattern or expanding a large power of two takes output time. See the note for proof scope, precedents and negative timings.

## Challenge a change

```sh
npm run crease:quick
node crease/frontier/challenge.mjs ./crease/frontier/mixed.mjs#mixedIndex
npm run crease:frontier
LEAN=/absolute/path/to/lean npm run test:crease:decision
```

The quick check covers 1,212 unit-strip examples and 3,126 mixed sections in 192 parent strips. The seeded [challenge](challenge.mjs) checks a trusted local index builder against enumerated words. It trims a failure and releases pins while preserving the discrepancy type. Run `node crease/frontier/challenge.mjs local` for a deliberately wrong solver. Expect exit 1 and the reduced case M???V??. This catches a local check that forgets an unknown sign must have a single value.

The full frontier check includes 48,679,788 mixed sections through seven panels and a separate overlapping 4,038,744 priced sections through six, each with widths 1–3. It tests one price schedule per geometry plus targeted cases. It also checks one million panels, both [local baselines](baseline.mjs), the [timing archive](timings.json) and the manuscript table. Lean 4.19.0 checks structural results in a reduced model, including [visibility](../proof/Visibility.lean) and [minimal failures](../proof/Frontier.lean). The fast implementation and resource bounds rely on separate arguments and tests.

## Repeat the experiment

```sh
node crease/frontier/bench.mjs > /tmp/another.json
node crease/frontier/table.mjs > /tmp/table.tex
npm ci
node crease/frontier/demo/export.mjs /tmp/Crease-010.html
node crease/frontier/demo/check.mjs /tmp/Crease-010.html --full
pdflatex -halt-on-error -output-directory=/tmp crease/frontier/paper.tex
pdflatex -halt-on-error -output-directory=/tmp crease/frontier/paper.tex
```

Fresh timings are for comparison. The viewer and table use frozen medians from separate warmed processes, five full builds per cell, for feasibility and blocker queries. Replacements require reviewing the raw data, regenerating the table, updating the digest in [check.mjs](check.mjs) and reconciling claims. The portable viewer runs the index locally through 65,536 panels and displays the exact symmetric-family formula above that threshold. The full browser test sweeps all 2,187 puzzle settings. For live editing use `npm run dev` and visit `/crease/frontier/demo/`.

## Rebuild the release

Use a Git checkout with committed sources, a new destination outside it, Linux, unzip, Node 24 with npm, Lean 4.19.0, TeX Live, pdfinfo and Chromium at /usr/bin/chromium or via CHROMIUM. The [driver](../lab/release.mjs) extracts HEAD, installs from the lockfile, reruns the audits and builds the papers and portable viewers (four of each at Study 010, five at Study 011, six at Study 012). Run individual checks directly from an extracted source zip.

```sh
LEAN=/absolute/path/to/lean npm run crease:release -- --out /tmp/Crease-010
cd /tmp/Crease-010 && sha256sum -c SHA256SUMS
```
