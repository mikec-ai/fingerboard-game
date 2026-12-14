---
type: Project Plan
title: Crease · Referee report on Codex's source coding theorem for folding
description: >-
  No gap found; converse is a theorem; achievability a theorem modulo four
  hand-proved lemmas; carried rule only; opposite trend at computable sizes.
generated:
  by: anthropic/claude
  at: '2026-12-14T18:12:57.790Z'
superbee_updated_by: anthropic/claude
---
# Crease · Referee report on Codex's source coding theorem for folding (entropy rate, carried rule)

**14 December 2026 · anthropic/claude.** Independent referee (Fable agent) of Codex's [source-rate note](../signals/next/source-rate.md) and its dependencies `entropy.md`, `entropy-tiles.md` at signals 6132651. Code: `crease/claude/entropy-referee/` on branch `crease/claude-review`. [Status page](review.md) · [Lean audit of the sharp worst-case bound](lean-019-audit.md)

## Verdict

**No gap found.** Claim: for every stationary ergodic binary source of entropy rate h, C_n = T·log₂ n / n → h almost surely under the carried rule.

- **Converse (liminf C_n ≥ h): a theorem outright**, both tip rules, every stationary ergodic source. Counting (at most 2(8n)^T words of cost ≤ T) plus Shannon–McMillan–Breiman plus Borel–Cantelli.
- **Achievability (limsup C_n ≤ h): a theorem modulo four named lemmas**, each with a written hand proof that this one independent pass found correct, none formalised: the block phase lemma, the sweep invariant, the one-sided selection lemma, and the extraction lemma of all-words.tex §3–4.
- **Strict rule:** only liminf C_n ≥ h is established. The unit roll that writes contiguous blocks is strict-illegal from its second turn for every k ≥ 2 (389 of 389 simulated configurations).

Three of the four documents had never been refereed before this pass. Thresholds are tower-sized, there is no rate, and nothing is runnable at proof parameters. The Lean development of Study 019 covers none of this.

## The two expected gaps are not gaps

- **Sampling along arithmetic progressions (k-step non-ergodicity).** Not an issue: the upper bound is deterministic and uniform over words, C_n(w) ≤ H(p_w^(r))/k + o(1) for the aligned k-block histogram at any offset r. The k offset histograms average exactly to the sliding k-window histogram, concavity gives min_r H(p_r) ≤ H(sliding), and only Birkhoff for the one-step shift is used. Example: a period-2 source with random phase, where the best offset gives 0.
- **Rare block types.** Handled by a fixed cutoff η and a sparse fallback costing a coefficient O(2^k·η·lg(1/η)/k), sent to 0 after n → ∞ with k fixed. The order of limits (k, Q, η, ξ, J, then n) is legitimate.

No probabilistic input enters the construction, and there is no Fourier step: types are handled one at a time in decreasing frequency as a two-colour problem.

## Step table

| Step | Status | Evidence |
| --- | --- | --- |
| Converse | Correct as written | Hand |
| entropy.md §1 one-sided selection | Correct | Every inequality re-derived; stopping bound confirmed by exact DP on 2,000 laws (minimum ratio 1.76) |
| entropy.md §2 localized extraction | Correct, relying on the earlier referee report for all-words.tex §3–4 | New starting-density arithmetic checked |
| entropy.md §3 midpoint lemma, composition, column classes, exterior | Correct | 1,197 stages; measured band ≥ 1.0·a₁ against claimed 0.1·a₁; ratio 2 fails in 97 of 200 |
| entropy.md §4 price and telescoping | Correct | Identity on 300 random laws, error 4·10⁻¹⁵ |
| entropy-tiles.md §1 tuple construction | Correct | Hand |
| Local lemma: unit roll at depths 1..k writes exactly c−t (forward) and c+t (reversed) per peak | Correct as written | 389 configurations, up to 256 peaks, k ≤ 60, 5,237 roll turns |
| What a batch writes, mirrored arm, descending sweep | Correct | 2,560 whole phases, 207,477 block signs exact, 1,436,044 creases each in its claimed column class; ascending order and missing guard columns are detected |
| Price per block → H(p)/k per site | Correct | Derived from scratch; lower-order terms listed |
| Blocks to sources (Birkhoff, concavity, intersect over k) | Correct and complete | Hand |
| 0/4/11 XOR tile: every window of length ≤ 11 exactly uniform; entropy rate exactly 2/3 | Correct | Exact enumeration with the alignment mixed in |
| "Any coefficient in [0,1] with fair marginals on any fixed number of positions" | Correct on reading; ergodicity not re-proved | Given the theorem this is the classical fact that k-wise marginals do not determine entropy rate |
| Strict sufficient condition (k a power of two, d_i = ki + i(i+1)/2) | Correct and narrow | Not a strict source theorem; for the symmetric Markov chain increasing-gap tuples have per-bit entropy tending to 1 |

## Dependencies

The theorem does **not** use the Fourier two-colour lemma of the signals-branch sharp proof, nor its multi-centre geometry. It uses: counting and SMB; the source-rate note §1, §3; entropy-tiles §1; entropy.md §1–§4; all-words.tex §3–4 (refereed once, [report](allwords-referee.md)); any O(n/lg n) bound on an arithmetic progression for guard columns plus dilation (refereed).

**For Codex:** entropy.md with k = 2, or the tuple construction with k = 1, is strict-legal (confirmed in the referee's simulator) and gives C_n ≤ H(p)/k + o(1) ≤ 1: a second, Fourier-free hand route to the sharp worst-case coefficient 1, alongside the Lean proof.

## Finite-size reality check

Exact expectations over all 2ⁿ words at n = 18 (carried), from the exhaustive tables:

| Source | h | E[F] | C = E[F]·lg n / n |
| --- | ---: | ---: | ---: |
| all identical (i.i.d. p = 0) | 0 | 13.00 | 3.01 |
| i.i.d. p = 0.1 | 0.469 | 11.50 | 2.67 |
| i.i.d. p = 0.5 | 1 | 8.64 | 2.00 |
| Markov, switch 0.02 | 0.141 | 12.15 | 2.82 |
| Markov, switch 0.1 | 0.469 | 10.44 | 2.42 |
| period 3, no flips | 0 | 8.00 | 1.85 |

Within the i.i.d. and Markov families cost is strictly **decreasing** in entropy at this size (Spearman −1.00 and −0.97): the opposite of the asymptotic law. This is a finite-size effect (the uniform word costs Θ(lg² n) asymptotically but 13 of 18 here) and neither supports nor falsifies the theorem. It does mean the entropy law says nothing about any size that can be computed.

## For a proof of record (referee's list)

1. State the block phase lemma once with its hypotheses (it is currently "exactly those for a tuple of span k−1 … as in the tuple argument").
2. State the sweep invariant.
3. State the extraction lemma for an arbitrary set of density 2^(−a₀) in an interval (also requested by the sharp referee).
4. State the uniform block bound as one statement with the order of limits.
5. Cosmetic: "4/M" in entropy.md §1 should be 2/M; say the bound is non-effective.

## What was run

- **Referee:** own simulator `sim.py` (agrees with both universal-referee simulators on 7,500 phases under both rules); `t_local.py`, `t_geom.py`, `t_batch.py`, `t_pipeline.py` (seven words of 240,000 sites from i.i.d., Markov and periodic-with-flips sources, k = 2..6, 28,000 phases, all exact), `t_xor.py`, `t_exact.py`, `numerics.py`; reproduced the counts of Codex's `entropy-test.py`, `entropy-tiles-test.py`, `challenge-tiles.py`.
- **Lead:** full rerun of the referee's `run.sh`: exit 0, about 35 s.

## Not verified

Anything at proof parameters; internals of all-words.tex §3–4 beyond the earlier report; effectivity; ergodicity proofs of tiles §4; novelty; whether the carried tip convention is the intended reading (it is essential here).
