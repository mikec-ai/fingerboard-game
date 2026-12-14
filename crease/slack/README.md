# Study 012 · Fold to one

Play the [interactive puzzle](demo/) at `/crease/slack/demo/` after `npm ci` and `npm run dev`. In **31 in 5**, try folding at 14. Four turns remain, but the survivor is one panel too wide. Undo and try hinge 15. Only two routes of 1,461,494 finish. Those are counts of unit-panel hinge sequences, ignoring bend direction and choosing the left flap on midpoint ties. The count ends at one panel or the deadline. Solver visits and signed assignments have different counts.

The [eight-page paper](paper.tex) explains the algorithms, proofs, prior work and limitations. [Study log](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-012.md) · [Earlier mixed solver](../review/README.md) · [Literature corrections](../research/related-work.md).

## Run from a checkout or the extracted source

Use Node 24 from the repository root. The full 012 audit needs no npm installation, Git, network, browser or Lean. It verifies archived measurements without timing them again.

```sh
node crease/slack/check.mjs --quick
node crease/slack/check.mjs
```

The audit includes the following checks.

- Independent original-vertex optima and replay, unequal widths, both tie orientations, budget failures, million-panel cases, and sparse inputs through 2³⁰ panels.
- Exact counts against a separate hinge recurrence through 2,048 panels. The [alignment audit](alignment.test.mjs) reconstructs missing signs and tests bit masks against direct reflection. The [Gray-code experiment](explore/check.mjs) includes a deliberate relaxation that gives false positives.
- The [pin construction](pins/README.md), including the corrected padding bound and 173 directed separators. The lower bound applies to retaining every optimal continuation set. The example admits a shared optimal script.
- [All initial results](bench/results.md), the later [six additional cases](bench/scale.md), witness replay and all five measured rows in the paper. See [protocol and reruns](bench/README.md).

## Choose a question

```js
import { within, shortest } from './crease/slack/search.mjs'
import { tightProgram } from './crease/slack/register.mjs'
import { sparse } from './crease/slack/sparse.mjs'
import { tightShapes } from './crease/slack/count.mjs'
import { replay } from './crease/mixed/oracle.mjs'

const x = {gaps:Array(8).fill(1), signs:'M???V??'}
within(x,3).found                   // false
tightProgram(x).found               // false
sparse(8,[[1,'M'],[5,'V']]).found   // false
const best = shortest(x)            // four turns, a best completion
replay(x,{foldable:true,moves:best.moves})
tightShapes(31)                     // 2n, free unit shapes only
```

All marks are mandatory. A question mark leaves only the direction free. General strips use positive safe integer gaps or exclusively positive bigint gaps. The independent original-vertex replay requires number gaps with a safe total. The discrete model does not check physical collisions, thickness, layer order or unfolding. A move gives a one-based original hinge, the moving side and its world sense.

| API | Result | Scope |
| --- | --- | --- |
| `within(strip,k)` | `{found,moves,stats}` | At most k turns. Exact. Defaults to reversible sign updates. The option `{method:'plain'}` copies projected words. |
| `shortest(strip)` | `{turns,moves,stats}` | Exact minimum or Infinity and no moves. If a budget fails and the next deficit exceeds 64, the default can switch to the earlier memo solver. Check `stats.fallback`. Use `{fallback:false}` for pure iterative deepening. |
| `tightProgram(strip)` | `{found,moves,stats}` | Only the minimum width budget. Register long sign blocks once. Fall back to direct budget search when blocks are too short. |
| `sparse(n,pins)` | `{found,moves,stats}` | Same tight-budget question on unit panels. Supply only [index, sign] pairs. No dense input allocation. Up to 2³⁰ panels. |
| `tightShapes(n)` | bigint | Exact normalized winning shapes for free equal panels at the tight deadline. Uses a table through twice the deficit. |

A tight-budget failure may still allow a longer program. A program that meets the width bound proves optimality. For large deficits the exact searches and partition table can be prohibitively expensive. The older memo solver is recursive. Diagnostic counters are JS numbers and can lose precision in extreme searches.

## Why the deadline matters

Write N for panels, k for turns and D = 2ᵏ − N. If a turn reduces n panels to m, its unmatched width 2m − n consumes part of D. Each later turn costs twice as much per unmatched panel. At the minimum possible k the count of free finishing routes is A(D), the number of partitions of 2D into powers of two. The binary overpartition identity is [classical](https://doi.org/10.1007/s00026-005-0262-6).

- [Reversible search](search.mjs) uses O(N A(D)) time and O(N) space for a deadline. The pure optimizer has the same time bound at its first successful deadline. This can still be expensive even one turn above the width bound.
- [Sign registration](register.mjs) separates reading the input from checking the candidate routes. For the tight budget it uses O(N + A(D)(D+1)²) time under constant-time word operations. Only tests of the geometry need the full gap index. The summary for 1,048,566 panels uses 16 blocks with 11 shifts each and short boundary strips. This implementation is separate from the timed solver.
- [Sparse search](sparse.mjs) visits only the p listed requests through the potentially unbalanced prefix. The perfect suffix needs one phase test per remaining pin. Work is O(k + A(D)(p+1)(1+ceil(log₂(D+1)))) in the specified integer model. For D ≤ 3 the [Gray-code decoder](explore/gray.mjs) is another O(p+k) construction.

## Rebuild the complete evidence

Install the locked dependencies first. Use Lean 4.19.0, Chromium via CHROMIUM or /usr/bin/chromium and the [release tools](../lab/README.md#reproduce-the-measurements-and-release). Use a new directory outside the checkout for the release. The driver extracts the committed Git revision, runs the audits there, and builds six papers and six portable viewers.

```sh
npm ci
npm run crease:quick
npm run crease:check
LEAN=/absolute/path/to/lean npm run test:crease:slack
node crease/slack/demo/export.mjs /tmp/Crease-012.html
node crease/slack/demo/check.mjs /tmp/Crease-012.html
LEAN=/absolute/path/to/lean npm run crease:release -- --out /tmp/Crease-012
```

Lean proves the mixed budget equivalence in the reduced integer interval model, including sign projection, and formalizes the numerical shape correspondence. The optimized JavaScript data structures, time bounds and Gray-code characterization remain outside the machine proof. No external priority claim is made.
