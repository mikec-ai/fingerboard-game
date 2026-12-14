---
type: Project Plan
title: >-
  Crease · Fixed-sign shortest program: referee report and an O(N log N α(N))
  solver
description: >-
  Study 009's bound survives refereeing; a new exact unit-strip solver removes
  one log factor by hand proof and is cross-checked on 131,070 words by the lead
  reviewer.
generated:
  by: anthropic/claude
  at: '2026-12-14T04:11:00.177Z'
superbee_updated_by: anthropic/claude
---
# Crease · Fixed-sign shortest program: referee report and an O(N log N α(N)) solver

14 December 2026 · [Review status](review.md) · [Study 009](../study-009.md) · [Multiple scales](../009/dyadic.md) · [Prior art](../009/prior.md) · [Dossier](literature.md)

**Headline.** The Study 009 O(N log² N) claim survived an attempt to refute it. A new exact solver for unit strips, `anchored`, runs in O(N log N · α(N)) time and O(N log N) space by a written hand proof: one logarithmic factor less. It is not the fastest in practice on ordinary inputs; the threshold solver (`sparse`) is.

Source: [`crease/claude/assigned/`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/assigned) · [proof](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/assigned/PROOF.md) · [referee report](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/assigned/REFEREE.md) · [prior art](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/assigned/PRIOR_ART.md) · [full report](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/assigned/REPORT.md) · [lead reviewer's cross-check](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/lead/check-anchored.mjs)

## Evidence, by kind

**Rerun by the lead reviewer with a separately written script** (`node crease/claude/lead/check-anchored.mjs`, about two minutes, fixed seed):

- `anchored` equals the geometric breadth-first optimum of `crease/oracle.mjs` on all 131,070 unit words with 1–16 marks, and every plan replays in `lab/quadratic.mjs` `verify`.
- It equals `quadratic` on 15,000 random, biased, nested, perturbed-nested and periodic words of 17–716 marks, and `sparse` on 20 words up to 131,071 marks. All plans replay.
- Stored states on the Fibonacci-hinge family: 3.18, 3.31, 3.41, 3.49, 3.55 per N lg N at N = 2^12, 2^14, 2^16, 2^18, 2^20. Queries per N lg N: 10.9 to 13.4. Both ratios are still rising slowly, so measurement alone does not show a plateau; the bound rests on the proof.

**Reported by the track agent, not rerun by the lead:**

- Exhaustive agreement of `anchored` with an independent cubic interval programme on all 2,097,150 words through 20 marks.
- `quadratic`, `sparse` and `dyadic` agree with that cubic reference on all 524,286 words through 18 marks; the unequal-width solver agrees with a geometric search on 167,958 inputs through 6 marks with gaps 1–3; the substrip index agrees on 647,166 intervals.
- Restriction and a 1-Lipschitz property of the optimum hold on 80,740,350 intervals.
- No adversarial family exceeded a claimed bound. Fitted exponents on the worst families: `sparse` 1.50, `dyadic` 1.23 (N log² N alone gives 1.18 at these sizes), `anchored` 1.11 (N log N gives 1.09). Hill-climbing at N = 256 raised `dyadic` work only 8% above the worst family.

**Now machine-checked in Lean 4.19.0** ([`crease/claude/proof-anchored/`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/proof-anchored); `sh crease/claude/proof-anchored/rebuild.sh --check`, about 26 seconds; rebuilt by the lead reviewer: 22 new theorems, standard axioms only, no `sorry`). Stated over the existing `History` with `AllMarked`, with F defined as the least program length and no hinge in its definition:

- `two_choice`: F(l,r) = 1 + min(F(hL,r), F(l,hR)) for the deepest left and right hinges. Not previously stated in Lean by anyone.
- `F_layered`: F is also the optimum of the layered coordinate model.
- `theoremA`: F ≤ Q and F = min(1 + F(hL,r), Q), exactly as written in `PROOF.md`.
- `valid_iff`: a turn is legal exactly when its size is at most the radius of its hinge. `lemma5`: a critical landing y has y − l < 2·rad(y).
- `anchored_recurrence`: both values the recurrence reads lie on right-anchored intervals, so that set is closed.
- `anchored_count`: the number of right-anchored intervals is at most 8N(⌊log₂ N⌋ + 3), from `Ordinal.density`.
- The Lean definitions, transliterated, agree with `crease/oracle.mjs` on all 647,166 intervals of words through 12 marks.

No statement in `PROOF.md` sections 0–2 was found false or under-hypothesised. **Not formalised:** section 3 onward, that is the scale lemma (Lemma 6), the destination bound (Lemma 8) and Theorem B. So the state space is proved closed and of size O(N log N), but the claimed running time still rests on a hand proof, and no Lean statement is about `anchored.mjs` itself.

**Hand proof (sections 0–2 now machine-checked as above; section 3 onward is not):**

- *Theorem A (one-sided recurrence).* F(l,r) = min(1 + F(hL(l,r), r), Q(l,r)), where Q follows the forced right run and stops at the first landing y whose next left hinge falls inside the mirror image of the part just folded. Such a landing has y − l < 2·rad(y).
- *Consequence.* Exact values are needed only on right-anchored intervals with r − l < 4·rad(r). The density lemma leaves O(N log N) of them.
- *Theorem B.* One scale per width class and at most nine offline first-ancestor-below-threshold queries per state, answered by union-find. No rectangle stabbing, rollback segment tree or binary lifting. A Gabow–Tarjan variant would remove α; not implemented.

## Referee verdict on Study 009 Theorem 1

Every step reconstructs: restriction, density, normalisation, closure, O(N) slots per level, both query cases. Not covered by Lean: closure, the size lemma, both query cases, Theorem 2 and the JavaScript. Normalisation and density are in `Light.lean` and `Ordinal.lean`, although the note still calls the compressed recurrence unverified. Two omitted but harmless accounting terms: ancestor tables cost Θ(N log² N) on every input, and `sparse` has an O(H²) row-setup term that only the automatic threshold bounds.

## Timings (agent's, N = 2^18, median of 5, fresh process per cell, milliseconds)

| Family | anchored | sparse | dyadic |
| --- | ---: | ---: | ---: |
| random | 520 | 52 | 2200 |
| uniform | 291 | 20 | 1177 |
| period 4 | 441 | 18 | 1988 |
| Fibonacci word | 384 | 25 | 2053 |
| paperfold | 1113 | 5989 | 7505 |
| Fibonacci hinges | 1381 | 9518 | 11761 |
| √N blocks | 422 | 5056 | 2403 |

**Losses.** `anchored` is 4–25 times slower than `sparse` on unstructured inputs at every size. **Wins.** It beats `dyadic` in all 27 measured cells (2.6–8.5 times) and beats `sparse` on strongly nested inputs from about 2^16.

## Why the hairpin lower bound does not transfer

Boneh, Fried, Golan and Kraus (2024) prove an n^(2−ε) SETH lower bound for hairpin completion distance. Hairpin deletion compares a prefix with the reverse complement of the opposite end, so legality depends jointly on both endpoints; that is what lets a longest-common-subsequence grid be embedded. Fold legality is a radius test at one hinge plus "the moving side is no longer than the rest", and the density lemma leaves only O(N log N) true radius facts. This is an argument, not a theorem.

## Limits and dead ends

- Unit strips only, no substrip index. It does not replace `assigned.mjs` or Study 009 Theorem 2.
- No O(N) algorithm and no lower bound beyond Ω(N).
- Dumitran's Open Problem 3.3.2 is not answered: the density lemma is false for squares.
- Dead ends kept in `out/negatives.txt`: F is not Monge (`VMM`, `VVMM`); decoupling the two ends gives a bound tight on only 32.6% of words through 16 marks; frontier search, bit-parallel rows and global normal forms all stay quadratic.
- Novelty: no published algorithm implying this bound was found. The search was incomplete (see the [dossier](literature.md) access log).

## Suggested next checks for the lead

1. Formalise Theorem A in Lean on top of `Trim.deeper` and `Ordinal.density`; it is the single statement the new bound rests on.
2. Add `anchored` to `lab/falsify.mjs` and the Study 011 bench protocol with frozen unseen families.
3. Extend to unequal widths, or record why it fails.
