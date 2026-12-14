# Review of the fixed-sign shortest-program claim (Study 009) — report

Independent review by Claude. Everything here lives in `crease/claude/assigned/`; nothing else
in the repository was modified. **Rerun everything:** `./run_all.sh` (≈15 min, 8+ cores, Node 26;
outputs land in `out/`, fixed seeds). Individual commands are listed at the end.

## What I set out to do

1. Referee the O(N log² N) / O(N log N)-space claim ("dyadic"), plus "sparse" and unequal widths.
2. Attack the complexity bounds with work counters on adversarial families.
3. Look for a better or simpler algorithm.
4. Place the problem in the stringology literature.

## Results, by kind of evidence

### A. Proven (written proofs in `PROOF.md`; not machine-checked)

* **Theorem A (new one-sided recurrence).** With `hL/hR` the deepest legal hinges,
  `F(l,r) = min(1 + F(hL(l,r), r), Q(l,r))`, where `Q` follows the *forced* right run and stops
  at the first landing `y` for which the next left hinge falls inside the mirror image of the
  part just folded; such a landing always satisfies `y − l < 2·rad(y)`. Consequently exact
  values are needed only on the O(N log N) *right-anchored* intervals `r − l < 4·rad(r)`.
* **Theorem B (improved bound).** The optimum and a witness for a unit strip are computable in
  **O(N log N · α(N)) time and O(N log N) space** (`anchored.mjs`), a log factor better than
  the lab's O(N log² N), with no rectangle-stabbing structure, no rollback log, no binary
  lifting: per state at most 9 offline "first ancestor below a threshold" queries answered by
  union–find. With Gabow–Tarjan static-tree union–find the bound would be O(N log N); that
  variant is **not implemented**.
* **Lemma C (interleaving criterion).** A left chain and a right chain can be interleaved into
  a legal program iff no left jump (size `d`, landing `h`) and right jump (size `e`, landing
  `h'`) have `h' − h < min(d,e)`. Not used by the algorithm.
* Own short proofs of restriction (unit strips), density and the destination-counting lemma.
* **The lab's Theorem 1 argument is correct** as far as a careful manual reconstruction can
  tell (`REFEREE.md`): no false lemma, no counterexample; only omitted accounting.

### B. Exhaustive checks (bound stated)

| Check | Universe | Outcome | File |
|---|---|---|---|
| my geometric BFS (physical model) = my cubic interval DP | all 16,382 unit words ≤ 13 marks | equal | `out/check_small.txt` |
| lab quadratic, sparse (auto), dyadic = my cubic DP, witnesses replayed | all 524,286 words ≤ 18 marks (sparse with thresholds 1,2,3,5 ≤ 12 marks) | equal | same |
| restriction and 1-Lipschitz property of F | 80,740,350 intervals, words ≤ 18 marks | hold | same |
| Lemma C by brute force over all chain pairs | all 32,766 words ≤ 14 marks | holds | same |
| Theorem A, Lemma 5, Lemma 6 (F ≤ W ≤ Q), density | every interval of every word ≤ 14 marks (3,014,654 intervals) | hold | `out/check_theorems.txt` |
| **anchored = cubic DP, witnesses replayed by the lab verifier** | **all 2,097,150 words ≤ 20 marks** | equal | `out/anchored_exhaustive.txt` |
| lab unequal-width solver = my geometric BFS | all 167,958 inputs ≤ 6 marks, gaps 1–3 (135,736 infeasible) | equal | `out/check_extra.txt` |
| lab substrip index = cubic table | 647,166 intervals, unit words ≤ 12 marks | equal | same |

### C. Random / structured testing

* anchored vs lab quadratic (and my cubic when ≤ 160 marks): 4,000 structured and perturbed
  words of 20–600 marks, seed 2026 — all equal, witnesses replayed (`out/anchored_mid.txt`).
* anchored vs sparse (all), dyadic (≤ 2^16), quadratic (≤ 2^14): 17 families × sizes
  2^k−1, 2^k, 2^k+37 for k = 10..18 step 2, 255 cases — all equal (`out/anchored_large.txt`).

### D. Measurements (work counters, not time; `out/sweep_summary.txt`, `out/sweep_anchored_summary.txt`)

17 deterministic families (random, uniform, periodic, Fibonacci word, Thue–Morse, paperfolding
and three perturbations, general paperfolding, the lab's Fibonacci-hinge family, period-2q
blocks tuned to √N and N^¼, multi-scale blocks, nested blocks), N = 2^10..2^18 (2^20 for anchored).

| Solver | Claimed | Worst family found | Fitted exponent (N ≥ 2^14) | Normalised work at largest N |
|---|---|---|---|---|
| sparse | O(N^1.5) | paperfolding-type (`genfold`, `paperfold`, `fibhinge`) | 1.50 | 2.74·N^1.5; 4.7·10^8 words allocated at 2^18 |
| dyadic | O(N log² N) | `fibhinge` | 1.23 (N log² N alone gives 1.18 on this range) | 28.8·N lg² N, ratio still creeping up (21.2 at 2^10) but with shrinking increments; ≤ 7.52·N slots per level; ≤ 5.73·N lg N slots |
| anchored | O(N log N α) | `fibhinge` | 1.11 (N log N alone gives 1.09) | 33.3·N lg N (27.9 at 2^12, 31.3 at 2^16); ≤ 3.55·N lg N states; ≤ 4.0 queries per state |

* **I could not exceed any claimed bound's shape.** Hill-climbing on N = 256 from five starts
  (3,000 mutations each) reached at best 17.15·N lg² N against 15.81 for the `fibhinge` start
  (+8%), and did reach the theoretical maximum of 8 heavy centres inside one state, so that
  constant is tight (`out/adversary.txt`).
* Dyadic pays its log² on *every* input (ancestor tables): exponent ≥ 1.17 even on `MMMM…`.

### E. Wall clock (`out/bench_summary.txt`; same word per row, fresh process per cell, median of 5, one 16-core macOS machine, Node 26.12.1; preprocessing and witness included)

| N | family | anchored ms | sparse ms | dyadic ms | quadratic ms |
|---|---|---|---|---|---|
| 2^14 | random | 29.5 | **6.6** | 88.0 | 273 |
| 2^14 | paperfold | **37.8** | 45.6 | 169 | 278 |
| 2^18 | random | 520 | **52** | 2200 | – |
| 2^18 | uniform `M…M` | 291 | **20** | 1177 | – |
| 2^18 | period 4 | 441 | **18** | 1988 | – |
| 2^18 | Fibonacci word | 384 | **25** | 2053 | – |
| 2^18 | paperfold | **1113** | 5989 | 7505 | – |
| 2^18 | paperfold + noise | **853** | 5633 | 6682 | – |
| 2^18 | Fibonacci hinges | **1381** | 9518 | 11761 | – |
| 2^18 | √N blocks | **422** | 5056 | 2403 | – |
| 2^18 | multi-scale blocks | **422** | 649 | 2664 | – |

**Losses, stated plainly:** anchored is 4–25× *slower* than sparse on unstructured inputs
(random, uniform, periodic, Fibonacci word) at every size, and slower than sparse on 6 of 9
families at N = 2^14. It beats dyadic in all 27 cells (2.6–8.5×) and beats sparse only on
strongly nested inputs from about 2^16 (up to 12× at 2^18). Sparse remains the practical
choice for ordinary inputs; anchored is the one with the best worst case.

### F. Conjectures / open

* Whether O(N log N) (or the α-free variant) is optimal; I have no lower bound beyond Ω(N).
* The anchored recurrence should extend to unequal widths (replace `rad` by the directed limits
  `L_h, U_h`); **not done, not tested** — anchored handles unit strips only and has no
  substrip-query index, so it does not replace the lab's Theorem 2 or `assigned.mjs`.
* The counted work constant for anchored is still rising slowly at 2^20; the proof bounds it,
  the measurement does not show the plateau.

## Prior art (details and URLs in `PRIOR_ART.md`)

Closest published: Erickson's substring DP as reported by Arkin et al. §8 ("polynomial-time",
no exponent), and Hu–Nakano–Uehara–Uno's two-candidate O(n²) DP for an unsigned variant. In
stringology the nearest relatives are hairpin completion distance (O(n²), n^{2−o(1)} under
SETH) and Dumitran's prefix–suffix square completion distance (O(n²), subquadratic posed as
open). Hairpin operations compare a prefix with the reverse complement of the *opposite end*;
folding compares across an adjacent free centre and couples the ends only by "size ≤ remaining
width". The SETH bound cannot transfer (a size-preserving reduction would contradict Theorem B
under SETH); the structural reason is that fold legality carries only O(N log N) facts by the
density lemma. Neither the lab's technique nor mine settles Dumitran's Open Problem 3.3.2: the
recurrence transfers but the density lemma is false for squares (`a^n`). No published algorithm
found implies or beats O(N log² N) for this exact problem; the search is incomplete.

## What failed or was abandoned

* No O(N) algorithm; no lower bound.
* `F` is not Monge (65,388 positive and 27,088 negative violations ≤ 12 marks; `VMM`, `VVMM`).
* Decoupling the ends (shortest left chain + shortest right chain, ignoring room) is a lower
  bound that is tight on only 32.6% of words ≤ 16 marks and has unbounded gap (`V^k M^k`: gap
  k−1). `out/negatives.txt`.
* Bit-parallel rows, a frontier ("staircase") BFS on the reversed growth process, and
  "largest jump first" / "left jumps first" global normal forms: all still quadratic in the
  worst case; only the adjacent-swap forms survive (Lemma 3, and the by-product in Lemma C).
* First implementation of anchored had an off-by-one in the size of the run-value table
  (all optima read as 0 at N = 8); found by the exhaustive test, fixed before any result above.

## What I am unsure of

* `PROOF.md` is a hand proof by the same agent that wrote the code. The exhaustive checks
  cover correctness of the optimum up to 20 marks and of each lemma up to 14, but they cannot
  confirm the asymptotic counting (Lemma 8, the ≤ 8 heavy hinges) beyond the measured growth.
* I did not run Lean; statements about what the Lean files prove come from reading them.
* The unequal-width proof in the note was tested, not re-derived line by line; Theorem 2's
  space bound was not measured.
* Wall-clock numbers are from one machine and one JS engine.

## Files

`ref.mjs` (geometric BFS, cubic DP, chain-pair brute force) · `check_small.mjs` ·
`check_theorems.mjs` · `check_extra.mjs` · `anchored.mjs` (new solver) · `check_anchored.mjs` ·
`families.mjs` · `build_inst.mjs` → `inst_dyadic.mjs`, `inst_sparse.mjs` (generated, counted
copies of the lab code) · `measure.mjs`, `sweep.sh`, `summarize.mjs` · `measure_anchored.mjs`,
`sweep_anchored.sh` · `adversary.mjs` · `negatives.mjs` · `bench.mjs`, `bench.sh` ·
`PROOF.md` · `REFEREE.md` · `PRIOR_ART.md` · `out/` (recorded outputs).
