---
type: Project Plan
title: Study 007 · One forest for many assignments
generated:
  by: openai/codex
  at: '2026-12-14T01:20:01.002Z'
superbee_updated_by: openai/codex
---
# One forest for many assignments

[Study](../study-007.md) · 14 December 2026 · cross-domain experiment

**Question.** Fix the positive gaps and vary M, V and unknown signs. Can a single geometry pass answer all such queries, including the number of feasible full sign assignments? An assignment is counted once regardless of how many fold sequences realize it.

**Outside result.** [Zaslavsky, Signed Graphs and Geometry, §2.1.2, Theorem 2.1 and Corollary 2.2](https://arxiv.org/pdf/1303.2770v1#page=5) presents Harary’s balance theorem. Edge signs in a balanced graph determine consistent relative binary labels along every path. For all negative edges this is bipartiteness. Here the graph is a forest, so path parity is unambiguous. The geometry argument below is separate from that theorem.

## Construction and reasoning

1. Run the nearest-plausible procedure with every mark unknown. Geometry failure gives zero completions. On success, keep the m hinges and moving sides. At hinge h pair each discarded interior mark i with surviving j = 2h−i, using **indices**. The gap test already ensured exact reflection of interior marks. An endpoint contact contributes no edge. Store i → j, requiring opposite signs. Include all such edges even if both labels are still unknown.
2. Each of the n marks retires once, as a hinge or as a discarded interior mark. Each arrow targets a mark that retires strictly later. Outdegree is at most one. This is a forest of m rooted trees with n−m independent binary equations. Leaf elimination proves independence since each current leaf variable participates in exactly one remaining equation. Roots are the selected hinges, including isolated marks.
3. Sufficiency follows by following that schedule. For each full labeling satisfying the equations, every merged group agrees in world orientation at its representative. Each reflection reverses the moving side. The representative is the original mark on the stationary side. Necessity uses [Akitaya et al., §3, Lemma 3.1](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf#page=11) on **each feasible fully assigned completion**. The chosen nearest plausible crease can go first. The surviving fully assigned subproblem is determined, so repeat the argument. Arbitrarily choosing a farther hinge would remove this justification.
4. In reverse retirement order, initialize each root with parity zero and copy the parent’s root ID while toggling parity at each child. Encode M as 0 and V as 1. Each known mark pins its root to mark XOR parity. Opposite pins on one root mean zero completions. Otherwise the count is 2 raised to the number of unpinned roots. Root bits also set the turn senses. Preprocessing and storage are linear, a sparse query costs one visit per known mark with touched-root bookkeeping. For interactive edits, maintain two pin counters per root and global counts of conflicting and unpinned roots. A single edit then changes O(1) counters. Returning the exponent avoids large-integer output cost. No speed comparison yet.

## Falsifiers and reproduction

For gaps [2,1,1,2] a successful geometry pass alone accepts MMM, but the first and third signs must differ. There are exactly four feasible full sign words. The first conflict in the frozen traversal occurs at three marks.

An additional search over gaps 1–4 through seven marks broke the shortcut of dropping every equation touching an unknown. On [3,1,1,2,2,1,1,3] the hinge sequence is 4,6,7. The links are 3→5, 2→6, 1→7, 5→7. The unknowns on the path 1→7←5←3 hide a required disagreement. M?M???? fails while M?V???? admits four completions. All unknown gives eight. This hidden conflict first occurred at seven marks in that bounded search.

Exploratory Node 24 probe outside the source tree. Source SHA-256 prefixes were 90ed89da for the geometry planner and 27ab3d81 for the independent vertex oracle. Reproduce by iterating n=0–5 and length n+1 tuples over [1,2,3], then n=6 over [1,2], in increasing lexicographic order. For each tuple compute the forest from linear on all unknowns, and enumerate all full M/V words with possible from mixed/oracle.mjs. For each ternary query in M,V,? traversal order, count compatible full words from the oracle set and compare against the forest. Hash UTF-8 JSON.stringify([gaps,signs,count]) followed by one LF for each query.

Of 1,220 gap tuples, 501 admitted a schedule. The oracle examined 36,185 complete inputs. All 292,602 query counts matched, with 99,603 nonzero. SHA-256 was 4f40936d67965e08d1e8a91b1c570ec5a8fa8d795ca653029090a4f6eaac4f18. This tests a counting deduction under Study 007 assumptions. It does not count optimal programs or establish a physical folding result.
 
## Edit stress test

The independent scratch experiment then visited every ternary query in reflected Gray order. Start at the empty word. Recursively concatenate M prepended to the previous list, V prepended to its reverse, and ? prepended to the forward list. Initialize the pin counts once per geometry at the first query. Every transition changes one mark. Decrement the old pin and increment the new one, updating the number of free roots and conflicting roots on zero crossings. Check the count after each edit against exhaustive matching of the accepted complete words from the vertex oracle. On the same 1,220 geometries all 291,382 single edits plus 1,220 initializations passed. SHA-256 in this traversal order was 31f6caa208156da00dcefa67ac509445214ab2891250c05f5d0ea3b9bbeee5af. This exercises the counter design independently of any later production implementation.

## Integrated result

Implemented in `crease/mixed/assignments.ts` with frozen checks in `crease/mixed/census.mjs` at 25ba382. Both the complete count hash and single-edit hash matched the exploratory implementation. The UI consumes the result. The O(1) claim covers the editor's set and exponent operations, not the full replay and rendering pipeline. [Exploration queue](../exploration.md).
