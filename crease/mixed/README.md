# Mixed strips · Studies 007 and 008

[Manuscript](paper.tex) · [Reproduction kit](reproduction/README.md) · [Study 008 review](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-008.md) · [Earlier note](note.tex)

Can every mark on a strip bend using all-layer simple folds? Panel widths can vary. Each mark is a prescribed mountain (M), valley (V) or a mandatory bend with a free sign (?). The goal is to decide feasibility and return turns. A successful solution can stop at any width when all marks have bent. The ideal model excludes extra folds, unfolding, material thickness and selective layers.

**A useful surprise.** Fix the widths. If a solution exists, one list of hinges and sides works for every feasible full sign word. The turn senses may vary. This list has maximum possible length c. Before imposing any signs, exactly 2^c words work. With four equal panels the end-first list admits all eight words, while starting in the middle allows only four. Try Study 008 in the [demo](demo/index.html#routes).

## Try it

From the root with Node 24, run `npm ci`, then `npm run dev` and visit `/crease/mixed/demo/#routes`. For a portable page run `node crease/mixed/demo/export.mjs /tmp/Mirror.html`. The saved page needs no server.

```ts
import { ordinal } from './ordinal.ts'
import { assignments } from './assignments.ts'

const gaps = [2,1,1,2]
const result = ordinal({gaps, signs:'M??'})  // 2M left then 3V left
const editor = assignments(gaps)
editor.set(1,'M')
editor.exponent()                            // 1, two possible labelings
editor.minimumPins()                         // [2], reveal mark 2 of your target
editor.set(3,'M')
editor.exponent()                            // null, no labeling
```

- Give n signs and n+1 positive widths. [ordinal.ts](ordinal.ts) uses only comparisons and accepts either safe integers or BigInts throughout. Any strictly increasing replacement by positive widths preserves its indexed witness. Keep ties. Only rank individual widths, since ranking cumulative coordinates would lose information. External sorting and bit costs are separate.
- A move's `at` is a one-based original boundary index. Its sense is the world bend for a face-up layer. The shorter side moves, with the left moving at a tie. A failed result contains the successful prefix only. Prefix replay cannot certify infeasibility.
- [assignments.ts](assignments.ts) builds an opposite-sign forest from the all-unknown ordinal schedule in linear time. An edit and a count-exponent query take constant time. Null denotes zero completions. Otherwise the count is two raised to that exponent. Given a feasible target extending the pins, `minimumPins()` lists one smallest set of additional marks to reveal from that target in O(n), or returns null for an impossible input. The demo still recomputes a whole route when a mark changes.

## What is checked

Run `node crease/mixed/reproduction/run.mjs` from the repository or archive root with Node 24. See [reproduction](reproduction/README.md) for the optional Lean and browser tools. A full run uses `node crease/mixed/reproduction/run.mjs --lean --ui`. Use `npm run test:crease:mixed` for TypeScript checking, unit tests and the census.

- [Model.lean](../proof/Model.lean) describes arbitrary choices of valid hinges for a completed labeling. [Decision.lean](../proof/Decision.lean) proves the coordinate-scanning executable succeeds exactly when some extending word has a route. [Schedule.lean](../proof/Schedule.lean) proves the common schedule for all such words. No imported greedy conjecture is assumed. Run `npm run test:crease:decision` for the proof builds, printed axiom checks and comparisons with both planners and independent search on 292,602 inputs.
- [Gap.lean](../proof/Gap.lean), [Index.lean](../proof/Index.lean) and [Scan.lean](../proof/Scan.lean) cover directional tests, the executable mirror table with its comparison bound, and abstract scan budgets. Run `npm run test:crease:mixed:lean` for these statements and 18,045 radius and mask comparisons. Both Lean commands use 4.19.0 with the standard library. Supply an absolute path via `LEAN` if needed.
- The connection to layered strips, coordinate-to-gap reduction, optimized TypeScript correspondence, overall linear time, longest-route deduction and forcing sets use mathematical arguments and finite checks. Lean verifies the reduced integer reference, not the production planner. [oracle.mjs](oracle.mjs) tracks original vertices without solver imports. [longest.mjs](longest.mjs) enumerates histories and forcing queries. [census.mjs](census.mjs) checks counts, edits and one minimum pin set against feasible complete words.
- [baseline.ts](baseline.ts) and [linear.ts](linear.ts) preserve Study 007's nearest-distance policy. They and the vertex oracle require safe positive integers with a safe total. The ordinal solver reuses the radius and query functions from the indexed planner. Its answer can differ while agreeing on feasibility. The [timing archive](timings.json) covers only the two physical-priority methods and includes the equal-width slowdown.
- To build the manuscript, run `pdflatex -halt-on-error -output-directory=/tmp crease/mixed/paper.tex` twice with TeX Live including TikZ, Palatino and the standard LaTeX packages. Study 007's note has a rounding correction to 0.235 ms for the indexed blocked median. The frozen measurements are unchanged.

The [2023 journal article](https://thaijmath.com/index.php/thaijmath/article/download/1563/1523#page=12) gives a quadratic sketch. The [2020 paper](https://erikdemaine.org/papers/InfiniteSimpleFolds_GC/paper.pdf#page=11) already conjectures a related extension. The linear bound may be implicit in earlier techniques. Priority remains unresolved.
