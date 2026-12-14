# Referee report: "Shortest all-layer folding by scale" (Study 009, `crease/lab/method.tex`)

Scope: Theorem 1 (O(N log² N) time, O(N log N) space, "dyadic"), the O(N√N) "sparse" solver,
the unequal-width generalisation and Theorem 2 (substrip index). Theorems 3–4 were not refereed.

## Verdict

**I could not break the claim.** I reconstructed the argument for Theorem 1 step by step and
found every step correct; no lemma is false, and I found no counterexample by exhaustive
(all words through 18 marks), structured or adversarial testing. The written proof is terse and
omits some accounting, listed below; none of the omissions changes the bound. The result is
however **not optimal**: `PROOF.md` gives a simpler algorithm with a log factor less.

## Step-by-step status

| # | Step | Where argued | Machine proof? | My check |
|---|---|---|---|---|
| 1 | Physical model ⇒ interval model (radius test + room test) | p.2, by citation | `Ordinal.plan_iff` (integer-coordinate model, not the layered physical one) | Own BFS over folded vertex coordinates written from BRIEF.md: equals the interval optimum for all 16,382 unit words ≤ 13 marks; for unequal widths see row 10 |
| 2 | Restriction (sub-interval never costs more) | p.2 | `Trim.trim`, `Hereditary` | Own 6-line proof for unit strips (`PROOF.md` Lemma 1); monotonicity asserted on all 80,740,350 intervals of words ≤ 18 marks |
| 3 | Deepest hinge per end suffices | p.2 | `Trim.deeper` | follows from 2; my cubic DP (every hinge) = lab quadratic (two hinges) ≤ 18 marks |
| 4 | Density: three centres of radius ≥ t span ≥ t | p.2 | `Ordinal.density` | proof correct; brute-force on all triples ≤ 14 marks |
| 5 | Normalisation lemma (light jumps reorder; one-end prefix before first heavy turn, or light-only first crossing) | p.3 | `Light.normalization` (`Plan ↔ Normal`), instantiated in `Ordinal.normalized`. The note's own text still says the compressed recurrence is unverified; the Lean statement does cover this lemma. I did not run Lean. | Re-derived by hand; correct. The key inequality is "a jump of size d is legal iff the width after it is ≥ d", so a delayed light jump (d ≤ b) only needs final width ≥ b |
| 6 | Closure of the stored set across levels | p.4 | **no** | Correct. Heavy child `[h,r]`: width ≥ b, `h` heavy at `b` and `b/2`, so stored on the level that owns its width. Crossing child: landing `h` is a destination of the level-`b` light map, width ≥ 2b − R_h ≥ b, which is rule 2 of level `b/2`. The code's guard `Missing dyadic child` / `Unsolved heavy child` never fired in any run |
| 7 | Size: O(N) slots per level | p.4 | **no** | Correct (re-proved as `PROOF.md` Lemma 8). Two things the text leaves implicit: (i) `active` in `dyadic.mjs` is the union of left and right destinations and reserves both orientations, which only doubles the constant; (ii) the bound on the number of bins uses `L_h ≤ span`. Measured max slots per level: 7.52·N (family `fibhinge`, N = 2^18) |
| 8 | Case 1: for each heavy `h`, the first light ancestor with `x ≥ max(h−L_h, 2h−r)` is the best prefix; ≤ 8 heavy centres per state | p.5 | **no** | Correct. Maximum observed = 8 (found by hill-climbing, `out/adversary.txt`), so the constant is tight |
| 9 | Case 2: terminal pairs as rectangles in two Euler orders; rollback segment tree | p.5 | **no** | Correct: a terminal `[x,y]` of width ≥ b is reachable from every `(l,r)` in subtree(x) × subtree(y) by any interleaving. The query really is two-dimensional here; it disappears in the anchored recurrence |
| 10 | Unequal widths (`assigned.mjs`, directed limits L_h, U_h) | pp.2–5 | `Directed`, `Ordinal` | All 167,958 inputs with ≤ 6 marks, gaps 1–3 (135,736 infeasible): lab answer = my geometric BFS, including infeasible ones (`out/check_extra.txt`). I did not re-derive the unequal-width proof line by line |
| 11 | Theorem 2 (persistent index) | p.6 | **no** | Argument plausible, not refereed in depth. `shortestIndex(...).cost(l,r)` equals my cubic table on every interval of every unit word ≤ 12 marks |

## Accounting the note omits (all harmless)

* **Ancestor tables.** `forest()` builds ⌈log N⌉ arrays of N words for each of two forests on
  every level: Θ(N log² N) time by itself and Θ(N log N) transient space. Consistent with
  Theorem 1 but it means the log² is paid on every input, not only adversarial ones (measured
  exponent of counted work ≈ 1.17–1.23 on all 17 families up to N = 2^18).
* **Radii.** The unit solvers call `mirrorLimits`, plain expansion, O(Σ R_h) = O(N log N) by
  density. The "linear time radii" of p.7 apply only to `limits.mjs`.
* **Rollback log** can reach 4.3·N entries per level in practice; bound O(N log N) is right.
* **Sparse.** `addRow` filters the anchor list per row: O(H²) extra, which is O(N) because the
  automatic threshold guarantees `2b + 4H ≤ 10√N`. A user-supplied threshold has no guarantee
  (the notebook says so). Worst counted work found: 2.74·N^1.5 (paperfolding-type words),
  exponent 1.50; allocation 4.7·10^8 words at N = 2^18.
* **Reconstruction** recomputes the light maps per level, O(N log N) total; fine.

## Things a reader should know that the note does not say

1. The proof never needs the two-ended light descent. With the left-greedy canonical order
   (`PROOF.md` Theorem A) all exact values live on right-anchored states and rule-2 states only
   need a one-sided run value, so the rectangle structure, the rollback log and one log factor
   are avoidable.
2. `F` is 1-Lipschitz in each endpoint on unit strips (checked ≤ 18 marks; one-line proof: a
   size-1 jump is always legal). Not used by the lab, but it is not Monge (counterexamples
   `VMM`, `VVMM`), so no SMAWK-type shortcut.
3. No independent machine check exists for steps 6–9 or for the JavaScript; evidence there is
   the hand proof plus differential tests.
