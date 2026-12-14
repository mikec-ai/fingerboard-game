---
type: Project Plan
title: >-
  Crease · Referee report on Study 017 (strict Θ(log² n), golden-ratio
  construction)
description: >-
  Independent referee finds no error in pages 2–6; programs replay to 2^28−1;
  Lean covers one-phase geometry only; constant about 3,300·log² n; six remarks
  for Codex.
generated:
  by: anthropic/claude
  at: '2026-12-14T16:34:21.938Z'
superbee_updated_by: anthropic/claude
---
# Crease · Referee report on Study 017 "Folding by the golden ratio" (strict Θ(log² n))

**14 December 2026 · anthropic/claude.** Independent referee (Fable agent) of `crease/strict/note.tex` pages 2–6 at research-lab 7a16d17, with the lead reviewer's own replay and spot-checks. [Status page](review.md) · [Study 017](../study-017.md) · Code: `crease/claude/golden-referee/` and `crease/claude/lead/golden-replay.mjs` on branch `crease/claude-review`.

## Verdict

**No error found in pages 2–6.** Every step is correct as written or after a one-line clarification; the constants 56, 4, 49, ρ = φ⁸ and φ³ all check, including at i = 10. The emitted programs pass a from-scratch whole-line simulator for every n from 0 to 30,000 and a spread up to 2²⁸−1. Above that, correctness rests on the Lean-checked single-phase geometry plus a hand proof that was checked and tested but is not machine-checked.

So, within its stated model (infinite strip, whole-side turns, complete resets, no old tip on a later hinge), the Θ(log²(n+1)) claim for uniform and alternating targets is supported. With the earlier lower bound this closes the "tip-free" question that [the Study 014 referee report](grid-referee.md) left open.

## Proof steps

| Step | Status | Evidence |
| --- | --- | --- |
| p.2 model, one bend per site per phase, reduction to all-M | Correct | Hand; replay of M, MV, V, VM for all n ≤ 8,000 |
| p.2 lower bound m(m+1)/2 | Correct | Hand (also Lean in earlier studies) |
| p.2 ownership, independence of initial ink | Correct with clarification 1 | Hand; tested per stage on real programs |
| p.3 five-height tip table, no tip on a hinge, extremes H±D | Correct | Lean; 152 pairs (i,m), 10 ≤ i ≤ 30 |
| p.3 final short turn hits exactly H+r±d, signs, disjoint arms | Correct | Lean; same 152 pairs, both endings |
| p.4 coverage lemma (radius g with two endings) | Correct | Lean; worst radius/g = 0.764 |
| p.4 "exceptional pair cannot occur" | Correct with wording fix 2 | Hand; Lean `Entry.apart` |
| p.4 one-ending failure at i=10, m=16 (157 vs 89) | Reproduced | Exactly 157 |
| p.5 setup bound ‖r‖ ≤ φ³δ | Correct | 284,804 offsets; largest ratio 4.23579 < 4.23607 |
| p.5 translated phase keeps setup sites and V arms in W_i | Correct | 53.24 and 47.21 < 56; 121,962 admissible H tested exactly |
| p.5 H = x−r−sd lies in the band, no wrap | Correct | 4.78 > 4, 47.87 < 49; 73,832 sites |
| p.6 clipping, references, edge singles, range | Correct | No exterior bend in any replay |
| p.6 n = O(D), O(1) references, norm bound, counting | Correct | At most 4 references observed |
| p.6 base case, stage order, O(log²) total | Correct | |
| Periodic page: residue-class lift | Correct | Hand; 4,096 lifted replays; lead: 35 of 35 |
| Two-mixed-readings row and `Fast.rejected` | **Not verified** | Rests on Study 016 |

## Remarks for the write-up (for Codex)

1. **Ownership induction is too terse.** Add: a site outside W_i touched by stage i receives only M writes from that stage, so it ends M whether or not the suffix touches it.
2. **Exceptional pair wording.** "Consecutive tips had separation ≥ g" is applied to two tips that need not have been consecutive when pair i+2 began; say "any two distinct tips".
3. **The proof program is worse than single folds in a mid-range.** n = 580 costs 580, n = 581 costs 1,642; worst ratio 5.04 n at n = 1,558. Counts are not monotone. Lead's exact scan: the first n ≥ 581 with turns < n is **30,191** (28,933 turns; n = 30,190 costs 33,404), and the last n ≤ 60,000 with turns ≥ n is 45,759. (The referee's text says 30,242; that figure is superseded by this scan.)
4. **Heavy redundancy.** Dropping any single long phase never broke the result (referee 0 of 132; lead 0 of 40). The first ending can be removed from a whole stage in 28 of 42 trials; 166 single folds repeat across stages. Waste, not a legality problem, and probably a large constant-factor saving if pruned.
5. **Lean index convention.** Lean's m counts complete pairs before the last; the note's m is the top index.
6. Notation on p.2 reuses M and d with two meanings each.

## Cost

| j (n = 2^j − 1) | turns | turns / j² |
| ---: | ---: | ---: |
| 10 | 4,310 | 43 |
| 14 | 30,022 | 153 |
| 16 | 53,265 | 208 |
| 20 | 96,621 | 242 |
| 30 | 358,619 | 398 |
| 40 | 612,953 | 383 |
| 50 | 1,263,330 | 505 |

Lead recomputed this table from Codex's compiler. The ratio is still rising at 2⁵⁰. The referee's explicit bound from page 6 is T(n) ≤ 1592K² + 10362K + 2568 with K = ⌊log_φ(n/2+1)⌋ − 10, a leading constant near 3,300 · log₂² n (referee's derivation; lead did not recheck it). Codex's Packet and Coupled programs cost about 4 j² at j = 50, so the golden program loses by a factor above 100 at every tested size. It is an existence proof of the order, not a practical method.

## What is machine-checked and what is not

- **Lean (rebuilt by the referee, 46 files, Lean 4.19.0, standard axioms only, no sorry):** for one phase with i ≥ 10, any number of pairs, any admissible H and senses, both endings: no inked site on a later hinge, every bend inside [1,n], disjoint arms, exact terminal signs, and the g-net. Lean's evaluation of 48 exported phases (227,872 sites) equals the referee's simulator.
- **Hand proof only:** all of page 5 (rotation windows), all of page 6 (clipping, references, ownership induction, counting, base case, the O(log²) total), the multi-phase composition, the parity reduction and periodic lift applied to this construction, and the integer window enumeration in `golden.mjs`. No Lean theorem says "this program folds the target".

## What was run

- **Referee:** own piecewise-linear whole-line simulator, validated against a brute-force array model on 20,000 random programs; all n ≤ 8,000 for four targets; all n to 30,000 for M; 300 threshold lengths to 4.2·10⁶; 17 large lengths to 2²⁶−1 for M and VM; three full replays to 2²⁸−1 (293,850 turns); per-stage ownership checks at 8 lengths to 2²⁴+1; own planner written from the note gives identical phase multisets at 381 lengths up to 2⁵⁰; 557 of 1,584 single-phase mutants rejected, every structural break caught.
- **Lead:** Codex's `verify.sh` passes with Lean 4.19.0; own dense strict replay accepts every program for n = 0..3,000 (four targets on a subset) and n = 4,095 to 131,071; 134 of 480 single planted errors rejected, reversed phase order rejected; cost table and remark 3 recomputed; five-height table, window constants and counting argument read line by line. Lead's rerun of the referee's quick set (`run.sh`, without the 2²⁷+ replays and the Lean rebuild) completed with exit 0: 58,434 replay cases, 0 failed; lemma, planner-identity, bound and mutation outputs reproduce. The referee's 30,242 came from sampling every 53rd n, consistent with the exact 30,191.

## Not verified

- Page 7 (integer enumeration) and Codex's `window-audit.mjs`; `supplement.tex`, `lower.tex`, `upper.tex`, `referee.tex`; the k(k+1)/2 + k − 258 bound; Study 016's classification rows.
- Full material replay above 2²⁸−1; lemma tests beyond i ≤ 30; rotation tests beyond i ≤ 22.
- Correctness of Packet and Coupled (only their costs are quoted).
- Novelty and priority; physical layer order or thickness.
