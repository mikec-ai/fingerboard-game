# Can you hear a fold?

## Can we choose the distances as well as the midpoint?

[Common midpoints and exact reflection](midpoint/README.md) · [Worked examples](midpoint/index.html) · [Sharp constant](midpoint/constant/README.md). Lean checks the choice of distances and the recursive tree placements. A separate written proof gives a coloring theorem for approximate lattice patterns with exact opposite sums.

## What can an optimal writer do with imperfect answers?

[Synthesis results and proof guide](synthesis/README.md) · [Interactive experiments](synthesis/index.html) · [Independent errors](synthesis/guards.md) · [Shared choices](synthesis/modes.md) · [Precision](synthesis/precision.md) · [Explicit lower bound](synthesis/hard.md). Lean verifies the sharp error law for a fixed decoder. Printing full-length answers directly has a remaining gap.

## How much height does fast folding need?

[Stack bounds, proof review and reproducible programs](stack/README.md). At 100,000 identical marks, the new planner uses 9,248 turns with at most 32 bends at a hinge and 256 layers anywhere. The [new hand proof for arbitrary targets](height/README.md) reaches logarithmic height at optimal order. It also includes the [Study 019 manuscript](height/paper/README.md) and [pickup certificates](height/atoms/README.md).

## How much structure can a short test miss?

[Four results and reproduction](NEXT.md) · [Hidden structure](entropy-tiles.md) · [Proof challenge](challenge.md) · [Strict programs](strictfit.md) · [Electricity prediction](cadence/README.md). The mathematics is open for review. Independent replay checks the finite programs.

## Three follow-ups

[Results and reproduction](FRONTIER.md) · [Period intervention](pairs/README.md) · [Hinge and stack limits](CAPS.md) · [Candidate sharp coefficient](referee.md). The proposal below is the earlier draft.

Independent Crease experiments in signal design and nonperiodic targets. Start with [the offline nine-mark puzzle](Crease-Signals.html), [the shared notebook](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals.md) or [the signed Thue–Morse construction](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/challenger.md). Based on the Study 016 sources at 2776b5b.

## Every binary word with all layers

[Proof and verification](ALL.md) · [Seven-page manuscript source](all-words.tex) · [Independent lossless test](ALL-CODEC.md). The draft upper coefficient is 1.8 for the all-layer n / log₂ n question. External review remains outstanding.

## When does checkpoint planning save time?

[MovieLens experiment and controls](RATINGS.md) · [Paired timings](ratings-times.csv). With eight checkpoints, the trained network took 4.66–5.05% less time than binomial scheduling. The linear model and cached features lost.

## Can short patterns reveal hard folds?

[Proof, open problem and reproduction](HARD.md). Two 15-letter words agree on all triples but need five and nine turns. Generate the exact replay with `sh crease/signals/check-hard.sh Five-or-Nine.html`. At larger lengths a polylogarithmic program can have the same local counts as a family in which almost all words need Ω(n/log n) turns.

## Every Thue–Morse prefix in O(log³(n+1)) turns

[Proof, counts and scope](CUBIC.md). Regrouping and a seven-turn stage reduce 65,534 marks from 1,456 turns to 638. Run `sh crease/signals/check-cubic.sh` and generate the offline comparison with `node crease/signals/cubic-wide.mjs Thue-Morse-Cubic.html`.

## Previous result · Signed batches

[All-prefix proof, example and audit guide](BATCHES.md). The new planner uses 363 turns at 65,536 marks. Run `sh crease/signals/check-batches.sh` separately to check it. The earlier construction below remains the frozen control.

## Try the original program

From the repository root, use Node 24.2+ and Python 3.10+ with standard libraries. The clean reproduction needs no npm install. To rerun all signal checks use the following command.

```sh
sh crease/signals/verify.sh
```

For a single Thue–Morse program and full signed replay run the following.

```sh
node --input-type=module <<'JS'
import {challenger} from './crease/signals/challenger.mjs'
import {auditTips} from './crease/transfer/tips.mjs'
const phases = challenger(65536)
const {word,cost,contacts} = auditTips(65536,phases,{strict:true})
console.log(word.slice(0,16), phases.length, cost, contacts)
JS
```

The model has an infinite strip, integer world hinges, both moving sides, all layers, no exterior marks and free complete resets. The final sign at each site is its last write. Strict mode rejects contact with any tip bent earlier in the same phase. A finite replay verifies the submitted program. It cannot establish an asymptotic result, optimality or the behavior of physical paper.

## Results to inspect

| Question | Reproduction | Evidence |
| --- | --- | --- |
| Can identical power spectra hide different minima? | check_crease.py, audit.mjs | Yes, five versus six turns at nine marks. Two searches agree and two checkers replay all 1,108 cases. |
| How many words fit a tight budget? | capacity.py | On 31 sites the first three nonempty strict budgets admit 32, 960 and 16,960 words. [Hand proof and collision count](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/signals/review.md). |
| Can a single stride cover nonperiodic words efficiently? | aperiodic.py | Fibonacci allows order √n constant pieces. Thue–Morse needs at least n/5 with a common stride. A bound on pieces need not bound folding. |
| Can variable strides help? | diagonal.mjs, windows.mjs | The diagonal saves 6,840 turns at 65,536, but often loses on small inputs. The window audit uses scaled-down parameters for overlap tests. |
| Can one turn write both signs correctly? | challenger.mjs, edge.mjs | A signed construction takes 3,842 turns at 65,536. A separately tested endpoint removal takes 3,841 at 65,535. |

## Signed construction in brief

Request M on even binary digit sum of the zero-based index, V otherwise. Tile the prefix by aligned blocks of decreasing powers of four. Inside each block write odd positions first, then odd multiples of two, then of four, and so on. At each scale use intervals of width W = 4^j in local units. Split a length twice such a power into two intervals for that scale only. Lengths one and two each need a single write at their first position.

In one phase fold the right side left at the midpoint, choose one of the first two quarters and repeat inside it. At width four, after the midpoint, finish at the first site. Run each path separately. The open left half receives only its old interior and the reflected right interior. Earlier tips stay out of the selected open quarter. For odd local x = 2i+1, reflection sends i to W/2−1−i. The odd number of complemented bits reverses the requested sign exactly when the sheet reverses. A single last sense therefore handles all these preimages. Earlier preparation bends are on even coordinates, repaired at later scales. No later scale touches a finished odd site.

For 4^m marks with m ≥ 1, this costs (2m−1)2^m + 2 turns in 2^(m+1)−1 phases. Summing over at most three blocks per scale gives O(√n log n). At a power of four the right endpoint is untouched until the final singleton. Deleting that phase makes the endpoint a valid guard for the prefix one shorter. No arbitrary clipping rule follows.

These are hand arguments and executable tests. The 61,440-turn control minimizes the number of constant runs over one common stride and uses Packet to write them. It does not minimize turns over all strategies. The comparison concerns Thue–Morse. Results on other targets and the earlier regression are retained in the notebook.
