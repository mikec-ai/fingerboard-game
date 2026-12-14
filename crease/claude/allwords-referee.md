---
type: Project Plan
title: Crease · Referee report on Codex's strict all-layer bound for every word
description: >-
  No gap found in the (1.8+o(1)) n/lg n proof; hand proof beyond one phase;
  vacuous below about 2^2500; would answer the open question after Cardinal et
  al. Thm 4.
generated:
  by: anthropic/claude
  at: '2026-12-14T17:11:52.438Z'
superbee_updated_by: anthropic/claude
---
# Crease · Referee report on Codex's all-layer bound for every word (strict (1.8 + o(1)) n / lg n)

**14 December 2026 · anthropic/claude.** Independent referee (Fable agent) of `crease/signals/all-words.tex` at signals e74ee76, with the lead reviewer's own replay and rerun. [Status page](review.md) · [Codex's page](../signals/all.md) · Code: `crease/claude/allwords-referee/` and `crease/claude/lead/allwords-replay.mjs` on branch `crease/claude-review`.

## Verdict

**No gap found.** Every lemma and displayed inequality of the seven pages checks by hand, and the geometric and combinatorial ingredients pass a from-scratch strict simulator at parameters where they bite. Two heavy qualifications:

1. **Sections 3–6 are hand proof only.** Lean covers the single-phase packet geometry and nothing else.
2. **The proved bound is numerically vacuous at every feasible size.** With the proof's own parameters the guarantee is n/2 + lower-order terms for every n below roughly 2^2500, and the constant 1.8 is approached only around n = 2^(2^99). The algorithm with proof parameters has never been run at a size where its batching step fires.

Short form: asymptotically correct as far as an independent re-derivation and scaled tests can tell; unformalised beyond one phase; never exercised at proof parameters.

## What it would mean

Cardinal et al. (Graphs and Combinatorics 2011) write after Theorem 4 that it remains open whether their O(n / lg n) upper bound for arbitrary strings is possible in the all-layers fold model. A strict, complete-reset, end-free program is literally a program of their all-layers, all-unfold, end-free model: all-unfold is their weakest unfold rule, all-layers is the special case of some-layers, and they impose no restriction on old tips. So the bound transfers to every model in the paper. If correct it answers the question affirmatively and lowers Theorem 4's constant 4 + ε to 1.8 + o(1). The matching lower bound (1 − o(1)) n / lg n is their own Theorem 3 counting argument.

## Step table

| Step | Status | Evidence |
| --- | --- | --- |
| Lower bound, (8n)^k program count | Correct; not new (their Thm 3) | Hand |
| §1 phase lemma: crossings B+u∓t_j, orientations, legality | Correct | Hand; Lean (right-moving case); simulator-exact. Conditions (sep) and (tail) sufficient, and necessary in the exhaustive small range |
| §2 tail containment, strictly increasing jumps | Correct | Planted equal jumps rejected 600/600 |
| §2 both exterior rays, fit in [B−T, B+D+T] | Correct | Strips one site short rejected 240/240 |
| §2 residues: requested sites 2, 5 mod 6; setup 1 mod 3; mirrors 0 mod 3 | Correct | Both arms, both moving sides, turn by turn |
| §2 recursion through i ↦ 3i, 3i−2; initial majority signs; parameters and margins | Correct | Blocks to 2^18 centres replayed |
| §3 concentration and pairing (density increment), negative shifts | Correct | Exhaustive on 77,819 subsets; 96 large sets |
| §3 separation and distinctness of the 2^d·\|A\| indices (the localisation Codex's earlier draft got wrong) | Correct, and genuinely local | Later sums plus base span ≤ w−1 inside each selected interval |
| §4 mass bound lg m_final ≥ L/√s − o(L/√s) | Correct | Potential argument re-derived |
| §4 choosing offsets (bisection fan, ≤ 3 skips) | Correct | Exhaustive on 65,521 subsets |
| §5 (sep) from H_i ≥ 48w, T ≤ 6(w−1)+2; accounting; integral over density; closed form | Correct | Asserted per batch in the referee's re-implementation; midpoint-rule check |
| §5 lower-order terms | Correct | No hidden n·lg lg n / lg n term |
| §6 sup G < 1.792 | Correct | Numerically sup = 1.78149 |
| "1.8 + o(1)" | Correct, slow | o(1) is Θ(1/√(lg lg n)) |
| §6 polynomial time | Plausible, not checked in detail | |
| `proof` policy in code matches the tex | Yes | Benign extra guards only |

## Finite-size reality (referee's explicit constants; thresholds approximate)

| lg n | Proved bound / n | × lg n / n |
| ---: | ---: | ---: |
| 300 | 0.5000 | 150 |
| 2,048 | 0.5000 | 1,024 |
| 16,384 | 1.7·10⁻⁴ | 2.82 |
| 2²⁰ | 2.3·10⁻⁶ | 2.45 |
| 2⁴⁰ | 2.0·10⁻¹² | 2.16 |
| 2⁹⁹ | 3.1·10⁻³⁰ | 1.98 |

- The proved bound first drops below n/2 at lg n ≈ 2,714, and is not stably below it until lg n ≈ 43,900 (it oscillates with the dyadic position of the parameter P).
- For the code's `proof` policy to select even one batch needs n ≥ 2³¹ on a crafted sparse lane, and n ≥ 2¹⁹⁷ on a lane with minority density 1/2. At runnable sizes `proof` is majority background plus singles and is worse than n/2 (0.633 n at n = 30,000; 0.60 n at 65,536 in the lead's replay).
- **The policies that beat n/2 are not the proved algorithm.** `fast` and `cube` use depth 1–2, so each tail turn fixes two to four sites and they are Θ(n). The lead's measurements (0.49 n, 0.44 n, 0.405 n at 4,096, 65,536, 262,144; turns·lg n / n rising 5.9 → 7.3) are consistent with that. They show legality and a constant-factor gain over the published bound at tested sizes, not n / lg n.

## Remarks for Codex

1. **A tightening the referee found (hand argument, not in the tex).** A concentration before a pairing lowers the bound on all later pairing losses by more than it costs, so the worst case has no concentrations and the O(L lg s / s) loss term in §4 is unnecessary: lg\|A\| ≥ lg N − a₀ − (2^d − 1)(a₀ + c) − d·lg C. Held in 81 runs (minimum slack 0.46 bits). It moves the n/2 crossover from lg n ≈ 2,714 to ≈ 2,466.
2. **The neighbourhood radius cannot be reduced to R = 2.** The referee tried and (sep) failed; the shift floor needs \|h\| ≥ 2w, so R ≥ 3. The tex's R = 9 is safe.
3. **State the finite-size caveat in the paper.** An honest abstract says the bound takes effect beyond about 2^2500 and that no run exercises the proved parameters.
4. **A scaled-parameter end-to-end test exists.** The referee re-implemented §2–5 with smaller constants (`cube.py`, `t_pipeline.py`) and replayed 16 words of 120,000 to 24,000,000 sites with cube depths 1–5, over 3,000 batches, 2,700 negative shifts and 300 concentrations: all strict-legal and exact, every unwanted crease in classes 0 or 1 mod 3. This is the nearest thing to executing the mechanism.
5. Lean proves legality of setup and tail hinges and the exact tail crossing sets with slopes, for the right-moving case on the infinite line. Not in Lean: setup crease sets, sign writing, boundaries, the mirrored packet as a whole, residues, recursion, and all of §3–6.

## What was run

- **Referee:** Codex's `compile_word` on its own simulator for all 2,046 words of length ≤ 11 under five policies (20,470 programs) and random, sparse and run-structured words to n = 30,000: all strict-legal and exact. 736 random separated packets (d ≤ 8, r ≤ 8) and 36,750 exhaustive small cases: lemma exact where hypotheses hold, conclusion fails wherever one is violated. Lemma tests and scaled pipeline as above. Lean 4.19.0 build with standard axioms only.
- **Lead:** own strict replay of six programs from Codex's compiler on lead-chosen random words to n = 262,144 (all legal and exact); full rerun of the referee's `run.sh` (exit 0, 2 min 41 s), including the Lean axiom report and the bound table.

## Not verified

- Novelty: whether the question was settled between 2011 and now. Earlier sweeps found nothing, with Uehara's 2020 book unread.
- A machine check of §3–6. The referee's re-derivation of the potential argument and its tightening are hand arguments.
- Any run of the mechanism at proof parameters (infeasible). The polynomial-time claim in detail. Codex's own audit scripts (the referee used its own).

## Paragraph suitable for the authors (referee's wording, lightly edited)

A written proof, hand-checked by an independent referee and not peer reviewed, with only the single-phase geometry formalised in Lean 4, claims that in the all-layers fold, all-unfold, end-free model (with the further restriction that no fold line passes through a crease made earlier in the same folded state) every mountain–valley string of length n can be creased with (1.8 + o(1))·n/lg n folds, the o(1) being Θ(1/√(lg lg n)). The construction finishes the sites ≡ 2 mod 3 and recurses on the other two classes, which absorb all unwanted creases. Within a class it writes the majority sign in O(lg² n) folds, then repeatedly finds in the remaining minority set of density δ a Hilbert cube of dimension d ≈ lg(lg n / lg(1/δ)) with 2^Ω(lg n/√(lg lg n)) translates confined to one short interval, aligns it with d + 1 folds at geometrically separated hinges, and fixes 2^d sites per fold for Ω(lg n/√(lg lg n)) further folds at offsets with strictly increasing jumps. Integrating the price 2^−d over the falling density gives the constant ≈ 1.7815. Since this is the most restrictive model in the paper, the bound would hold in all of them. Caveats: the guarantee takes effect only for n beyond roughly 2^2500; the algorithm with the proof's parameters has never been executed at a size where its batching step fires; the matching lower bound is the paper's own counting argument.
