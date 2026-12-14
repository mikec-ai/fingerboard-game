---
type: Project Plan
title: Crease · Referee report on the carried universal bound and the comb separation
description: >-
  T2 correct in carried model A with fixes to the recurrence; proofs supplied;
  asymptotic only (below n from 2^72); the paper's Theorem 1 itself needs the
  carried tip convention.
generated:
  by: anthropic/claude
  at: '2026-12-14T17:53:26.251Z'
superbee_updated_by: anthropic/claude
---
# Crease · Referee report on the carried universal bound (fold-compress T2) and the comb separation (T5)

**14 December 2026 · anthropic/claude.** Independent referee (Fable agent) of [fold-compress](fold-compress.md) T2, L4, T5 and supporting lemmas. Code: `crease/claude/universal-referee/` on branch `crease/claude-review`. [Status page](review.md) · [Referee report on Codex's strict bound](allwords-referee.md)

## Verdict

**T2 is correct as stated in carried model A: F(w) ≤ (64 + o(1))·n / log₂ n for every word.** The referee could not break it, supplied complete proofs of the steps that were only sketched (stamp-phase invariants, the turn bound, the recurrence), and its replays, written from the model statement, agree. Qualifications:

- **It was a sketch, not a written theorem.** The proofs of L4, the turn bound, the recurrence and T5's distinctness now exist only in the referee's report (`universal-referee/REPORT.md`).
- **`foldlib.universal()` is not the T2 schedule.** It uses fixed G, a threshold of 3 and no 4^κ rule. Its programs are correct, but the theorem's schedule had never been run. The referee implemented it (`t2.py`) and replayed 23 programs at n = 70,000 to 274,489: legal, exact, right arms never rewritten, cost 1.10–1.40·n.
- **Purely asymptotic.** The proved bound is below n only from n = 2^72, below n/2 from 2^148, below n/10 from 2^662. Constant 64 against the paper's 4 + ε.
- **Superseded in strength by Codex's strict result.** [Codex's (1.8 + o(1)) n/lg n](../signals/all.md) holds under the strict rule, which is legal under the carried rule too, with a far better constant; an independent referee found no gap in it. T2 is a second, different proof of the weaker statement. Its tools (dilation L2, stamp phase L4) are what the later periodic and Sturmian bounds use.

## Step table

| Step | Status |
| --- | --- |
| L1 normal form | Correct (exhaustive n ≤ 8, both variants) |
| L2 dilation, including a sub-instance embedded in a longer strip | Correct; proof supplied |
| L4 stamp phase, any gaps ≥ 4G; creases only multiples of G; arms never hit | Correct; full proof of invariants (a)–(d) supplied; 424 full-line phases to k = 1000, G = 200, n = 4.3M |
| L4 turn bound 3k + G + 3·log₂n + 2, both monotone directions | Correct; proof supplied; sharp. (The referee's own first, tighter bound was refuted by its test; the step compares g_{i−1} with g_{i+1}.) |
| Cups and caps, 4^k | Correct; C(2k−2, k−1) suffices |
| T2 write order: a finished right arm is never rewritten | Correct by residues mod 2G; crease hook on 506 programs |
| T2 pool and leftover count | Correct |
| T2 recurrence | **Correct with fix**: needs min(m, ·), a sup-envelope in place of an unstated monotonicity, and a base case for G ≤ 1 |
| Constant 64 + o(1) | Correct; numerics approach 64 from above (79.3 max at 2^92, 65.5 at 2^1024) |
| Non-vacuity | Stamp phases are forced from m = 2^9, but the guarantee is empty below 2^72 |
| Strict variant | Fails already in stacking, not only in the roll (425 of 600 random chains) |
| L6 δ ≤ 2·b_rc | Correct by argument |
| T5 closed form, strict legality, F ≤ (r+1)k | Correct; replays to n = 2^20 − 1 |
| T5 window distinctness | Correct; proof supplied (none existed). The hypothesis r·q_r ≤ q_1·q_2 is not needed. **Five of the six instances listed in fold-compress are outside the theorem's hypotheses**; only (k = 19, combs 129, 133) is inside |

Not refereed: L3, T1, P3, P7, P8, `exact.c`. T5 not replayed at the claimed n = 8,388,607 nor for r ≥ 3.

## Relation to the paper's question, and a finding about the paper

- Complete resets are the paper's all-unfold rule; model A's every-layer fold on an infinite strip is at least as restrictive as each reading of their all-layers fold. So the bound transfers, **provided a previously folded edge may lie on a fold line**.
- **The paper's own Theorem 1 needs that convention.** Its Step 0 ("mountain-fold three times and obtain [MMM]") is a unit roll with an old tip on the fold line. On finite strips of 8, 16 and 32 panels with every-layer folds, the pattern +MMM+VVV+… has 64 continuations with tips allowed and 0 with tips forbidden, exhaustive to 5 folds (`paper_tips.py`). So the paper's all-layers upper bounds already live in the carried convention, and carried model A is a fair reading of the model in which the question was asked.
- If "the same upper bound" means (4 + ε) literally, T2 does not give it; Codex's 1.8 does.

## Lead's checks

Earlier: own carried replay of 72 `universal()` programs to n = 60,000, all legal and exact. Lead's full rerun of the referee's `run.sh` completed with exit 0: all suites reproduce, including the lead's own carried replay accepting 37 of 37 dumped programs (323,990 turns), the strict replay rejecting the 18 that contain stamp phases, and the exhaustive check that the paper's Theorem 1 Step 0 has 64 continuations with old tips allowed and none with them forbidden.
