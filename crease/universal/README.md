# Study 016 · The last writer

Repeat a nonempty M/V word along an infinite strip. Read the odd and even positions separately, using two copies of an odd-length word. **Can the cost grow more slowly than the squared logarithm of the number of marks?** Lean proves the answer is yes exactly when both readings contain both signs. This holds with or without a ban on old tips meeting later axes.

## Try the experiment

Run `node crease/universal/demo/build.mjs /tmp/Last-fold.html` from the repository root and open the resulting file offline. The default strip pairs marks 1 and 15. Follow the correction to turn 26, then change mark 5. The classification concerns arbitrarily long strips. The pictured relief illustrates marks on the reopened paper. Each of the 64 patterns has a real checked 24-mark program.

## Replay

Use Node 24, Python 3.11+ with the standard library and the official Lean 4.19.0 distribution. Put Lean on PATH or set LEAN to its executable. The tests use temporary build directories with fresh imports. From the project root or an unzipped release run

```sh
sh crease/universal/verify.sh
# Include the four proof-width replays at exponents 20, 22, 44 and 50.
sh crease/universal/verify.sh --stress
node crease/universal/bench.mjs
python3 -B crease/universal/weighted_bench.py --repeats 5
node crease/universal/weighted-pebble.mjs
```

The stress command includes the regular suite. The largest replay uses a 2 GiB JS heap ceiling. Wall times and process memory depend on the host. An optional browser check uses the repository Playwright installation and Chromium. Run `node crease/universal/demo/check.mjs /tmp/Last-fold.html` after building the page. It reads the HTML into a page with networking disabled, exercises five window sizes and checks every program against the ordered-stack simulator.

To build the release in a full checkout run `sh crease/universal/release.sh /tmp/out`. This also needs Git, pdfLaTeX with the Palatino and Helvetica packages, TikZ, pdfinfo, zip, unzip and sha256sum. It uses committed HEAD. It compiles four papers, creates the HTML and datasets, checks the extracted ZIP including the four large replays, regenerates counts and HTML, and checks hashes before and after. Timings in Gradients.json are a fresh trial. The paper records an earlier run. Grid.jsonl is a separate replay log from the sealed ZIP.

## Evidence map

| Question | Source and check | Boundary |
| --- | --- | --- |
| Can a motif beat squared-log cost? | FastCriterion.lean, FastPeriodic.lean, FastLower.lean and their imports | End-to-end Lean theorem for both directions and optimal order on the passing branch. `fast.audit.mjs` independently replays actual Lean output. |
| Can one changing neighborhood pay for the rest? | `anchor.mjs`, `anchor.test.mjs`, paper pp. 12–15 | Hand proof. `anchor(n,w,{proof:true})` uses the prescribed fast schedule on passing words. The default tries smaller subdivisions. On failing words the practical code uses Packet directly or on the remaining class. |
| What is the price of uniform and alternating targets? | `referee.tex`, `price.tex`, `price-three.tex`, `price*.mjs` | Lower correction and upper coefficients are hand proofs. `priceProgram` implements the four-preparation method, including a guaranteed width mode. The refinement from 7/2 to 3 has separate arithmetic tests and no full emitter. |
| What obstructs a strict upper bound? | `alternate*.tex`, `alternate.test.mjs` | The stronger obstruction requires concentration of all touched sites at many scales. The unconditional gap for zero mixed parities remains open. |
| Can the earlier proof widths run? | `../construction/grid-large.mjs`, `grid-stream-audit.mjs` in that directory | The verifier infers coverage from fixed-world phases for a specific schedule. Its acceptance is sufficient. Its rejection need not imply illegality in general. |
| Can the tradeoff help reverse differentiation? | `weighted.tex`, `weighted*.py`, `weighted-pebble*.mjs` | Equal-size states, fixed work prices and slot rent. Planning time, memory and reverse work are accounted for separately. |

## Implementation boundaries

A phase consists of ordered `{h,left,sense}` turns with integer world hinges. A whole half-line moves, all layers move together and every phase starts flat. Only a straight crossing gets a sign. No exterior bend is allowed. Ink persists between phases. A complete return to flat is free. Undoing just part of a phase, choosing exposed layers and real paper with thickness are different problems.

The JS planner accepts safe mark counts from zero through 2^50. Use `anchor(n,word)` for strict arrays. For carried uniform or alternating runs use `priceProgram(n,{first:'M',pleat:false})`. Its price is a BigInt. Iteration emits turns separated by null. Materialize only short results with `.arrays()`. Earlier Grid programs now stream large results. Use `gridProgram` for a stable iterable at all lengths. Independent checkers intentionally do not call the planner to reconstruct its intended signs.

Counts.csv compares the Study 015 periodic solver, the two Anchor policies, Grid and the paired planner. Empty cells are inapplicable. The widest paired counts come from descriptor arithmetic, distinct from the fully replayed earlier Grid stress test. The guaranteed fast radix grows beyond two only outside the supported length range, so tests explicitly construct larger bridges. No test of a finite program establishes an asymptotic claim.

[Study protocol and results](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/study-016.md) · [Earlier construction](../construction/README.md) · [Strict recursion](../transfer/README.md)
