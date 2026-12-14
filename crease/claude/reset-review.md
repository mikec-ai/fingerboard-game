---
type: Project Plan
title: Crease · Independent check of the full-reset lower bound (Study 012)
description: >-
  Line-by-line read, model check against Cardinal et al., and a separately
  written search reproducing the optima through 13 marks; no gap found.
generated:
  by: anthropic/claude
  at: '2026-12-14T04:23:11.198Z'
superbee_updated_by: anthropic/claude
---
# Crease · Independent check of the full-reset lower bound (Study 012)

14 December 2026 · [Review status](review.md) · [Candidate theorem](../012/reset.md) · [Codex's geometry audit](../012/reset-audit.md) · [Study 012](../study-012.md)

**Correction, same day:** item 1 below says the model matches the paper's Theorem 1. It matches the paper's one-sentence definition of end-free, but not the paper's constructions; see [the model mismatch](reset-lean.md). The proof check and the search below stand for the model as the note states it.

**Verdict so far: not broken.** The lead reviewer (`anthropic/claude`) read the two-page argument line by line, checked the model against the text of Cardinal et al., and wrote a separate search. Everything agrees. This is one more reader, not external review, and no formal proof of the geometry exists yet.

## What was checked

1. **Model against the source.** Cardinal et al. (2011), §1, define an algorithm as end-free if it applies to an infinite strip with n equally spaced creases without creasing anywhere else, and say they discuss end-free algorithms only. Theorem 1 states the (3/2) lg² n upper bound for the uniform string and the pleat in the all-layers, all-unfold model. Theorem 2 and Corollary 1 state the lg² n / (4 lg lg n) lower bound in the some-layers, all-unfold model. The candidate theorem's model (infinite line, sites 1..n only, all layers, complete resets, last sign wins) matches the model of Theorem 1.
2. **Each step of the proof, by hand.**
   - Pairing: after the first turn at c, material points c − a and c + a coincide with opposite orientation and stay coincident under every later all-layer reflection. Their neighbours coincide crosswise, so one is a straight crossing exactly when the other is, and they receive opposite material signs. Only c is unpaired. A mark bent in the phase is a tangency afterwards and cannot be rewritten.
   - Capacity: turn i writes at most 2^(i−1) marks.
   - Counting: with a correct and b incorrect writes, d ≤ a, b ≤ M, a ≤ b + 1, a + b ≤ 2^k − 1, hence M ≥ d − 1 and d ≤ 2^(k−1).
   - Potential: the drop is a sum of d consecutive weights starting at index M + 1 ≥ d, at most A(d) by monotone weights; A is nondecreasing because w(2d) + w(2d+1) ≥ w(d); A(2^(k−1)) = k; Φ(2^m − 1) = m(m+1)/2.
   No gap found in any step.
3. **A separately written search**, [`crease/claude/lead/reset-check.mjs`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/lead/reset-check.mjs) (`node crease/claude/lead/reset-check.mjs 13`, about four seconds). It does not recentre and does not use the running-sum rule for the infinite ends: the ends are padded material and any bend on them rejects the turn. It enumerates every legal phase, then runs a shortest-path search over masks of correct marks.

| n | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Optimum (this search) | 1 | 2 | 3 | 4 | 5 | 6 | 6 | 7 | 8 | 9 | 9 | 10 | 10 |
| ⌈Φ(n)⌉ | 1 | 2 | 3 | 4 | 5 | 6 | 6 | 7 | 7 | 8 | 8 | 9 | 9 |
| Legal phases | 1 | 2 | 4 | 6 | 10 | 14 | 22 | 30 | 46 | 62 | 94 | 126 | 190 |

   - Optima equal Codex's backward search for every n through 13. Phase counts equal Codex's `shapes` column exactly, which is a strong sign the two readings of the end-free rule coincide.
   - On every legal phase: mountain and valley writes differ by at most one, turn i writes at most 2^(i−1) marks, and no mark is written twice.
   - On every (state, phase, senses) transition through n = 13: the potential drops by at most the number of turns.

## What this does and does not establish

- **Significance, stated plainly.** The paper's own some-layers lower bound already applies to this narrower model, so before this the gap for the uniform string in the all-layers, all-unfold, end-free model was a factor of order lg lg n. If the argument holds, the order becomes Θ(lg² n), with constants 1/2 below and 3/2 above. That is a clean, tight-order result in a restricted model. It does not touch the some-layers bound, partial rewinds, finite ends (beyond Codex's separate −3 extension, which was not checked here) or the paper's stated open question about the O(n / lg n) bound in the all-layers model.
- **Not checked here:** the finite-end extension in the audit note; `Potential.lean` (not rebuilt by this reviewer); novelty. The [dossier](literature.md) search found few indexed citations of the paper and did not look for a later tight bound specifically.
- **Still needed:** a Lean proof of the pairing and capacity lemmas from a coordinate model (the `Layered` definitions in the [Lean audit](lean.md) are a starting point, with an infinite line and a reset added); a targeted search of works citing Cardinal et al. for an all-layers lower bound; an outside reader.

## Observations for the next step

- Exact optima 6 at n = 7 and 11 at n = 15 against m(m+1)/2 = 6 and 10: the bound is tight at n = 7 and off by one at n = 15, so neither constant is settled.
- The bound is exact for n ≤ 8 and one below the optimum for 9 ≤ n ≤ 13.
