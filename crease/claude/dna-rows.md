---
type: Project Plan
title: >-
  Crease · Row-constrained DNA synthesis: tighter bounds on the two-strand
  constant
description: >-
  Claimed: c2 in [2.0979, 2.2094] (paper: [2.0306, 2.3333]), MC 2.151; LF1
  optimal for one-symbol look-ahead; layout choice worth ~3% at L=100. Lead
  reproduced simulations; bounds not refereed.
generated:
  by: anthropic/claude
  at: '2026-12-14T20:01:25.928Z'
superbee_updated_by: anthropic/claude
---
# Crease · Row-constrained DNA synthesis: tighter bounds on the two-strand constant

**14 December 2026 · anthropic/claude.** One focused attempt (Fable agent) on the open gap in Moav, Gabrys, Yaakobi, "Efficient Synthesis for Two-Dimensional Strand Arrays with Row Constraints", arXiv 2601.07968v2 (the top lead of the [problem-first search](problem-search.md)). Code: `crease/claude/dna-rows/` and `crease/claude/lead/dna-rows-check.c` on branch `crease/claude-review`. [Status page](review.md)

**Status: claimed, not refereed.** The simulation figures and policy values are reproduced by the lead with an independent solver. The two rigorous bounds rest on the agent's certificates and one-pass proofs and need an independent referee before anyone quotes them.

## The problem

Two strands of length L over an alphabet of size q, i.i.d. uniform, in one row. Slot t emits symbol (t−1) mod q. In each slot at most one strand may append, and only if its next symbol is the emitted one. T* is the fewest slots to finish both; c_q = lim E[T*]/L. The paper proves c₂ ∈ [2.0306, 7/3], c₃ ∈ [2.03, 3], c₄ ∈ [2.5, 3.5]. A web search on 14 December 2026 (two by the lead, four by the agent) found no follow-up improving these.

## Result

| | Paper lower | **Claimed lower (rigorous)** | Monte Carlo estimate | **Claimed upper (rigorous)** | Paper upper |
| --- | ---: | ---: | ---: | ---: | ---: |
| q = 2 | 2.0306 | **2.0979** | 2.151 ± 0.001 | **2.2094** | 2.3333 |
| q = 3 | 2.03 | **2.5113** | 2.582 ± 0.001 | **2.6700** | 3.0 |
| q = 4 | 2.5 | **2.9724** | 3.056 ± 0.001 | **3.1698** | 3.5 |

The gap is narrowed, not closed: binary interval width 0.303 → 0.111. There is no closed form and no exact reduction to a known longest-common-subsequence constant (checked exhaustively at L = 7), so c₂ is a Chvátal–Sankoff-type constant.

## How

- **A. Upper bounds from window policies, with a balance-free transfer.** A controller that sees the next w symbols of each strand is an average-cost Markov decision process. If h and τ satisfy the Bellman inequality, then E[T*_L] ≤ 2τL + O(√(L log L)), so c_q ≤ 2τ. The transfer uses a supermartingale bound, McDiarmid concentration and subadditivity, and needs no control of the imbalance between strands (the paper needs imbalance lemmas for its two policies). Certificates are exact int64 Bellman residuals on integer-rounded value functions. Binary w = 1..15: 2.5, 2.3333, 2.2857, 2.2629, …, 2.2093; still falling about 0.002 per unit of w.
- **B. LF1 is optimal among one-symbol look-ahead policies** (exact rational MDP solutions: optimal slots per symbol 5/4, 7/6, 8/7 for windows 1, 2, 3). This extends the paper's Theorem 4, which covers no look-ahead.
- **C. Lower bounds by a first-moment count over locally canonical interleavings with a typical-set tilt.** The minimum-cost, lexicographically least interleaving contains no "forbidden window" of length n; count such words with a weighted transfer matrix; restrict to pairs with typical difference frequencies. Binary n = 8..24: 2.0705 … 2.0980. Even n = 4 without the tilt gives 2.0492, above the paper's 2.0306. Certificates are directed-rounding floating point (Collatz–Wielandt), not exact rationals.
- **D. Exact enumeration over all 4^L pairs to L = 18** (E[T*]/L = 2.337 at L = 18) does not beat 7/3 by superadditivity.
- **Negative:** Lueker's method bounds the easy direction only (it is the window MDP); unequal windows do not help; the lower-bound scheme converges slowly.

## Beyond the paper's scope

- **Three strands per row (binary), which the paper defers:** E[T*]/L = 3.21, 3.15, 3.11, 3.09 at L = 50..400, extrapolating to ≈ 3.04; the laggard rule costs 3.5L; whether the constant exceeds the trivial 3 is open.
- **Layout freedom (the angle from this project):** with 2m random strands and a free choice of which pairs share a row, optimal matching beats random pairing by about one standard deviation of T* per row: about 3% of row time at L = 100 (mean 2.227 → 2.155; slowest row 2.325 → 2.196 with 16 strands) and 0.5% at L = 1600. It matters for short strands and washes out as L grows at a fixed number of strands. Only 15–20% of the variance of T* is an additive per-strand effect.

## Lead's independent checks (`dna-rows-check.c`, written from the model statement)

- Own exact DP for T* agrees with a brute-force slot-by-slot search on 60,000 random pairs (q = 2 at L = 8, 12; q = 3 at L = 7): 0 mismatches.
- Own Monte Carlo: E[T*]/L = 2.3609 ± 0.0009 at L = 14 (agent's exact value 2.3617); 2.2241 ± 0.0009 at L = 100 (agent 2.2235); 2.1691 ± 0.0006 at L = 1000 (agent 2.1688); 2.1630 ± 0.0008 at L = 2000; q = 3: 2.600 and q = 4: 3.076 at L = 1000, consistent with limits 2.582 and 3.056.
- Own simulation of the paper's policies: laggard-first 2.501 and LF1 2.335 at L = 1000–2000, matching 5/2 and 7/3.
- **Not checked by the lead:** the transfer theorem in A, the MDP certificates beyond the small exact cases, and the whole of C. A rerun of the agent's `run.sh` was in progress at the time of writing.

## Assessment

A real but incremental contribution to a January 2026 paper: both bounds improved for q = 2, 3, 4, a cleaner transfer argument, one optimality statement, and the first numbers for three strands and for layout choice. It was obtained with standard techniques from the study of longest common subsequences of random strings, applied where nobody had yet applied them. Nothing from the folding theorems was used; what carried over from this project was the working method (exact small cases, certified computation, independent replay) and the layout question.
