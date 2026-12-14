---
type: Project Plan
title: 'Crease · Shortest program with unknown signs: partial results'
description: >-
  Complexity still open; sandwich bound, superpolynomial state family, a
  factor-two gap in the Study 011 bounds, and a search expanding far fewer
  states.
generated:
  by: anthropic/claude
  at: '2026-12-14T03:58:28.662Z'
superbee_updated_by: anthropic/claude
---
# Crease · Shortest program with unknown signs: partial results

14 December 2026 · [Review status](review.md) · [Atlas priorities](../atlas.md) · [Retrospective](../retro-010.md) · [Lean audit](lean.md)

**Headline.** Whether the unit-strip problem is polynomial or NP-hard is **still open**. This track proved five partial results, found a lower bound that the Study 011 bounds miss by a factor approaching two on one family, and built an exact search that expands far fewer states than `shortestMixed`. It found no unsound step on page 6 of the Study 011 paper.

Source: [`crease/claude/mixed-opt/`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/mixed-opt) · [full report with proofs](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/mixed-opt/REPORT.md). Rerun: `sh crease/claude/mixed-opt/run.sh` (about 2.5 minutes). **The lead reviewer reran it: exit 0, zero violations**, and the counts below match.

Notation: unit strips, N panels, n = N − 1 marks, p pins, lg N = ⌈log₂ N⌉.

## Proved (hand proofs in the report, not machine-checked)

- **Theorem 1 (sandwich).** lg N ≤ opt ≤ lg N + max(p − 1, 0). Upper bound: fold at the pin nearest an end p − 1 times, then halve. The p = 0 case is the analogue of Cardinal et al., Lemma 1.
- **Theorem 2 (powers of two).** For N = 2^k, opt = k exactly when each dyadic class of pins matches the regular paperfolding sign. Linear-time test. Classical.
- **Theorem 3 (superpolynomial state space).** An explicit family with n = 8m² + 12m marks and m pins has 2^(m−1) legal histories reaching the same interval with pairwise different canonical pin words. The reachable (interval, canonical word) space is therefore 2^Ω(√n). Checked for m ≤ 11 (n up to 1,100): 2, 4, …, 1,024 distinct words, none illegal. *This does not make `shortestMixed` slow on the family* (6–9 states; its bounds certify early), and the states were not shown to differ in remaining cost.
- **Theorem 4 (how far the page-5 bounds can be off).** On (MMVV)\*, opt ≥ n/2, while the walk bound is 2 and the capacity and singleton bounds are at most lg N + 1. The lead reviewer checked the argument: marks four apart are equal, so no turn can move more than two panels. With every fifth mark freed, opt ≥ n/4 still.
- **Theorem 5 (two rigid runs).** opt(M^a ?^g (MV)^(a/2)) ≥ 2a − 2. Hand case analysis, confirmed numerically for the listed (a, g) up to a = 16.
- **Proposition 6 (lower bound B).** A deepest-pin-legal-turn recursion, sound, and exact on fully signed words. It is *not* monotone under restriction (B(M^a ?^a) < B(M^a)), so the code also maximises over ?-free factors. An earlier belief that it was a relaxed-game optimum was wrong and is recorded.
- **Lemma R.** A self-contained proof of restriction and pin monotonicity. See also the machine-checked `Layered.restriction` in the [Lean audit](lean.md).

## Exhaustive checks (all rerun)

| Check | Bound | Result |
| --- | --- | --- |
| Theorem 1; walk, capacity, singleton and B bounds ≤ opt; canonical quotient; parity flip | all 7,174,452 words with n ≤ 14 | 0 violations |
| Same-end dominance (1,093,530 pairs); `shortestMixed` under six option sets | all words with n ≤ 11 | 0 violations |
| New solver against a ground-truth table | all words n ≤ 10, every seventh at n = 11, 12; 7,848 plans replayed on two oracles | agree |
| Theorem 2 | all words at N = 4, 8; 4,000 random at N = 16 | agree |

**Page 6 audit.** No unsound step. Proofs tightened for the parity flip, lone pin, dominance, walk bound and capacity bound. The singleton bound is sound through n = 14, but its one-line justification could not be turned into a proof.

## Measured only

Non-terminal states expanded, same inputs, equal optima, plans replayed:

| Input set | `shortestMixed` | new search |
| --- | ---: | ---: |
| 40 frozen inputs of `review/ablation.json` | 535 | 174 |
| random, n = 56, half free | 399,572 | 2,967 |
| random, n = 88, half free | 2,294,942 | 29,756 |
| random, n = 88, 30% free | 251,413 | 20,265 |

The gain comes from budgeted iterative deepening, a key without the offset and with reversal symmetry, and bound B. Wall time on the hardest cell was 17.0 s against 1.9 s, but only 1.6 times on the 30%-free cell: per-state cost is higher. Both searches still grow steeply.

- Bound tightness for n ≤ 14: capacity 57.0%, singleton 66.6%, B 66.8%, max(B, singleton) 81.6%.
- Theorem 5 family: opt = 2a − 2 exactly for g = a, a = 4..16, while every polynomial bound including B gives about a.
- Hill-climbed worst cases for `shortestMixed`: 123, 341, 980, 2,531, 6,271 states at n = 16, 20, 24, 28, 32, roughly 1.28^n from five points. The new search under the same attack: 17, 46, 97, 237, 315. Weak evidence; no explicit family with a growth proof.

## Open

- **P or NP-hard.** Both live. The report recasts the problem as a shortest path in the interval graph with forest-shaped sign constraints and records where a gadget attempt stops: a rigid pinned background cannot admit two alternative alignments because the resulting period forces a conflict; inherited pins travel as one rigid cluster readable only at its near end; no tail was found that separates the Theorem 3 states by cost.
- A depth-bounded variant should admit an N²·9^D·poly algorithm. Sketch only, no code.
- Whether the reachable state space is 2^Θ(n); whether any polynomial bound has a constant-factor guarantee; the best constant in Theorem 1 (attained for p ≤ 2, not for 3 ≤ p ≤ 6 through n = 14); a polynomial test for opt = lg N when N is not a power of two.
- Unequal widths: not attacked.
- Novelty of Theorems 3–5 and Proposition 6 not checked beyond the [dossier](literature.md), which found no published treatment of this objective.
