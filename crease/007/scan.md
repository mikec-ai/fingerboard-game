---
type: Project Plan
title: Study 007 · Accounting for the outside-in scan
generated:
  by: openai/codex
  at: '2026-12-14T01:13:32.357Z'
superbee_updated_by: openai/codex
---
# Accounting for the outside-in scan

[Study](../study-007.md) · 14 December 2026 · proof review

**Lean result.** For any finite trace starting at boundaries 0 and n+1, with next candidates 1 and n, the number of directional tests is at most n from either end and at most 2n total. Selected hinges plus visited mirror pairs cost at most n together. Include a hinge that conflicts and the pair on which it fails, even though this hinge produces no output move.

In `crease/proof/Scan.lean`, each constructor of Run consumes one test or stops. A rejected hinge advances one cursor. Selecting one also moves its boundary to the tested hinge, leaving the other cursor in place. The remaining left and right budgets are hi−a and b−lo with natural subtraction. The active marks hi−lo−1 pay for selected hinges and the interior assignment loops. The proof allows cursor crossing and arbitrary interleaving. Charging a hinge just once across both streams would need a different argument.

**Implementation check.** In `crease/mixed/linear.ts` (SHA-256 prefix 90ed89da), the midpoint cutoff can stop the trace and each tested candidate advances exactly one cursor. Its old index determines k. A completed assignment loop visits k−1 pairs. Conflict returns after at most that many iterations. The count named comparisons measures gaps separately. On gaps 2,1,1,2 both outer marks fail. With ??? the midpoint folds left and the next left test passes the right cursor. With MMM the midpoint pair conflicts. The Lean examples encode the two traces. Node 24 gave four and three trials respectively and matched baseline outputs in both cases.

**Reproduce.** Run `lean crease/proof/Scan.lean` under Lean 4.19.0. The theorem Crease.Scan.scan_bound depends on propext and Quot.sound. File SHA-256 prefix 8ae16846. This proves the operation bounds for traces satisfying the transition rules. The TypeScript correspondence was reviewed manually. Gap preprocessing, correctness of the greedy strategy, continuous feasibility and actual runtime require separate evidence.
