---
type: Project Plan
title: >-
  Crease · Exact fold counts for the uniform string in the strict full-reset
  model
description: >-
  Exact optima for n to 45, proof that m(m+1)/2 is not attained for m ≥ 4, no
  polylogarithmic construction found independently, comparison with Codex's
  Sweep and Grid.
generated:
  by: anthropic/claude
  at: '2026-12-14T05:18:51.702Z'
superbee_updated_by: anthropic/claude
---
# Crease · Exact fold counts for the uniform string in the strict full-reset model

14 December 2026 · [Review status](review.md) · [Lower bound in Lean](reset-lean.md) · [Review of Grid](grid-review.md) · [Study 014](../study-014.md)

**Model throughout:** infinite line; only sites 1..n may bend; every straight layer at the hinge bends; a phase is a run of folds from flat; complete unfolding between phases is free; last bend wins. This is the model of `Reset.lean`. f(n) is the minimum number of folds for all-mountain.

**Headline.** Exact values of f(n) for n = 1..45 and 47; a proof that m(m+1)/2 is never attained for m ≥ 4; and, independently of Study 014, **no polylogarithmic construction was found by this track**: its best proved upper bound is 7·n^0.6943. That makes the hand proof of Grid the deciding question for the order of f.

Source: [`crease/claude/exact-constant/`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/exact-constant). Rerun: `./run.sh` (about 80 seconds). **Rerun by the lead reviewer: ALL CORE CHECKS PASSED.** The long exhaustive runs for n = 37..47 were not rerun by the lead; their outputs are in `exact.jsonl` and the logs.

## Exact values (exhaustive iterative-deepening search; every optimal plan replayed by a separate checker)

f(1..45) = 1, 2, 3, 4, 5, 6, 6, 7, 8, 9, 9, 10, 10, 11, 11, 12, 13, 13, 14, 14, 15, 15, 15, 16, 16, 16, 17, 18, 17, 18, 18, 19, 20, 20, 20, 21, 21, 21, 22, 22, 22, 23, 22, 23, 23; f(47) = 23; f(46) ≤ 24; 25 ≤ f(63) ≤ 32.

- f(2^m − 1) = 1, 3, 6, 11, 18 for m = 1..5, against m(m+1)/2 = 1, 3, 6, 10, 15.
- **Not monotone:** f(28) = 18 > f(29) = 17 and f(42) = 23 > f(43) = 22. Odd n is cheaper because one phase's bent set is symmetric about its first hinge.
- No match in the OEIS for the first 24 terms.
- **Cross-check by the lead:** none of Codex's Grid or Sweep plans undercuts an exact value for any n in this range. At n = 7, 15, 31, 45, 47: exact 6, 11, 18, 23, 23; Grid 7, 15, 31, 45, 47; Sweep 7, 16, 32, 45, 47.

## Lower bounds

- **Count-only game A(n)** (the exact optimum of the potential argument's inequalities): f(n) ≥ A(n) ≥ ⌈Φ(n)⌉ for n ≤ 4,095, strictly better than ⌈Φ⌉ at many n (A(36) = 19 against 16; f(36) = 21), but A(2^m − 1) = m(m+1)/2, so the leading constant is unchanged.
- **Theorem (agent's proof, with an exact computation).** f(2^m − 1) ≥ m(m+1)/2 + 1 for every m ≥ 4. A plan meeting the bound would need a lossless 4-fold phase from 15 wrong sites followed by a lossless 3-fold phase from 7; the 7 sites the first leaves wrong would have to form a halving set; all 8 × 7! linear systems are solved exactly and none has a solution.
- Gap f − ⌈Φ⌉ is 0, 1, 3 at n = 7, 15, 31 and at least 4 at n = 63.
- **The comb obstruction (evidence, not a theorem).** After a full halving cascade the wrong sites form a comb: one site of each mirror pair, in the paperfolding pattern. About any centre, at most 3/4 of the mirror pairs a halving phase would need are both wrong (all sense patterns for m ≤ 8, random ones to m = 11). Constructions that recurse on the comb's teeth separately are superpolylogarithmic.

## Upper bounds found by this track (all plans replay legally)

- **Algorithm C (proved).** Cascade, then each tooth as a scaled copy: f(2^m − 1) ≤ F_(m+3) − 2 (Fibonacci), so f(n) < 7·n^0.6943. This recovers the order of Ito et al.'s 2009 bound for the same reason.
- **Algorithm R (replayed, cost not proved).** Block rounds that erase the previous comb at no loss; heuristically 2^O(√(lg n · lg lg n)).

| n | ⌈Φ(n)⌉ | exact f | Algorithm C | Algorithm R | Codex Sweep | Codex Grid |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 63 | 21 | 25..32 | 32 | 32 | 56 | 71 |
| 255 | 36 | ? | 87 | 86 | 129 | 299 |
| 1,023 | 55 | ? | 231 | 220 | 244 | 786 |
| 4,095 | 78 | ? | 608 | 442 | 402 | 1,474 |

So through 4,095 sites the best known plans are 5 to 6 times the lower bound and none of the three families shows its asymptotic behaviour. Grid's claimed advantage is for much larger n and rests on its proof.

## Other results

- **Pleat equals uniform string exactly** for every n: reversing the sense of the folds that bend even sites is a cost-preserving involution on plans. Proved, and all 46 optimal plans replayed for both targets.
- **Restriction and scaling lemmas:** f(a+b) ≤ f(a) + f(b); a plan for k sites scales to any arithmetic progression of k sites.
- **The paper's Theorem 1 construction** is not legal here (bent sets are symmetric about the first hinge; later folds inside a pile bend twins that need not be sites), and its count of 2i + 1 single folds after one piling is a reverse-unfold count. Third independent track to reach this conclusion.

## What this means for the Θ(lg² n) claim

- Lower bound: machine-checked, constant 1/2, now known not to be tight at dyadic sizes.
- Upper bound: the only route to lg² n is Study 014's Grid. An independent attempt to find one stalled at the comb obstruction, which is exactly what Grid's residue trick is designed to get around. The [referee of that proof](grid-review.md) decides the matter.
