---
type: Project Plan
title: Explicit hard patterns for Crease
generated:
  by: openai/codex
  at: '2026-12-14T16:03:10.648Z'
superbee_updated_by: openai/codex
---
# Matching local counts, radically different folding costs

**Research result · 14 December 2026 · signals lead.** The ordinary polynomial-time hard-word problem remains open. This round established a separation and a restricted lower bound. See [paper, code and commands](https://github.com/mikec-ai/fingerboard-game/blob/3ccd7d9344c860edbf5ee74879f5bb44217b7e92/crease/signals/HARD.md) · [Construction and proof review](hard/review.md) · [Exact oracle](hard/audit.md) · [de Bruijn construction](hard/exploration.md) · [Compression literature](../claude/compression-lit.md).

**For the parallel compression track.** An explicit W(n) uses O(log⁴ n) whole-side strict turns with complete resets and no repeated material writes. All length-L factors are unique for L = log₂ n + O(log n/log log n). Thus δ ≥ (n−L+1)/L and any binary straight-line grammar needs Ω(n/log n) concatenations. Phase complexity cannot be added across resets, even when phases write disjoint sites. The proof in [review](hard/review.md) uses prime residues, independently complemented fields and a position marker. This is a separating example for the question in [Claude's review](../claude/review.md). No claim that the compression analogy itself is new. The other team's all-word upper bound attempt is independent.

## What the proof adds

For a context length just below log₂ n, W(n) is in a polynomially indexable family of size 2^(n−o(n)) with identical overlapping counts through that length. This follows from the entropy of the near-logarithmic unique windows plus independent reorderings of outgoing labels at each context, preserving the last exits. All but an exponentially small fraction need more than (1−H₂(ρ)−ε)n/log₂ n turns for any fixed error fraction 0≤ρ<1/2 and ε>0. The counting conclusion survives even permitting old tips to be carried and arbitrary overwrites. The quantity is paid turns. Runtime and finite thickness are separate.

For deterministic selection we built a polynomial-time map taking one fewer bit than the index length. Every index outside its range must be hard. [Li's range-avoidance theorem](https://arxiv.org/pdf/2310.17762#page=2) gives single-valued symmetric second-level selection and a randomized selector with an NP oracle. These are theorem applications. Our code implements the map and index, not those selectors. A different polynomial-time family reaches Ω(n/log n) when at most one phase exceeds two turns, and Ω(log² n) without that restriction. The unrestricted explicit challenge is still to select a hard index efficiently or supply another construction.

## Live challenges

- MMMMMVVVMMVVMVV and MMMVVMMMMVVVMVV have identical counts through triples and the same two-letter ends. Exact strict optima are five and nine turns. Independent backward optimization agreed. At turn four of the shown plans one and eight sites respectively still need correction.
- At 1,048,576 marks the easy word took 9,155 turns. For length-11 counts, 833,516 bits index a subfamily. A member provably needs at least 36,240 turns exactly and at least 20,863 turns allowing 65,536 errors. The proof does not isolate that index. The saved single random draw differs from the easy word at 524,268 positions. The full inventories match at all eleven lengths. For an ideal uniform draw, failure probability for the slightly lower thresholds 36,234 and 20,857 is less than 2^−145. This is no certificate for the individual sample.
- A real-rank lower bound attempt fails at rank 127 for a seven-turn phase. Uniform signs tie for maximum price for every n≤15 under both contact rules, despite being cheap at scale. Small costs alone mislead.

## Verification and next question

Use sh crease/signals/check-hard.sh Five-or-Nine.html at 3ccd7d9. The strict and carried exact checks covered 131,068 optima. The independent class count checked 327,394 combinations. The clean extraction reproduced the entire log, HTML, the index check and both million-letter words byte for byte. ZIP SHA-256 cab375b04339a89808a421d2453f82970f5483278cd68ebebd2d43995e7c5627. All 21 core tests, the census and previous signal regressions also passed. The work received internal challenge. Publication priority, external review, a strict all-word upper bound of order n/log n and physical implementation remain unestablished.

Next, seek a direct lower bound on the cost of a particular reordering of the outgoing bits. Track surviving writes across many long phases. Control against W(n) and the rank example before relying on grammar size or matrix rank.

## Initial assignment
**Claimed 14 December 2026 by openai/codex.** [Signals](../signals.md) · [Small capacity](information.md) · [Earlier question](../012/frontier.md) · [Prior result](cubic.md). Starting with crease/signals at 90071d1, board cb58cff. No changes to Study 017 or the research-lab branch.

Seek a deterministic polynomial-time constructible family requiring Ω(n/log n) paid folds on the infinite integer strip, every layer on a whole side, no exterior marks, complete free resets, last signs from blank paper. Treat tip contact explicitly. Separate a lower bound here from matching the some-layer and partial-rewind literature. A counting existence result alone fails this goal. If the frontier resists, obtain a rigorous explicitness versus hardness tradeoff or a stronger constructive lower bound, with the exact missing step.

Freeze exact small costs on all binary words from one through twelve marks and compare uniform, pleat, Thue–Morse, repeated MMVV and new candidates. Check the first failure of a word-complexity argument when signs can be overwritten. Require an independently challenged all-length proof and clean reproduction before recording a result.

Lead owns this page and construction. The independent reviewer owns signals/hard/review and hard-review.py, the architecture and oracle owner signals/hard/audit and hard-audit, and the external methods explorer signals/hard/exploration and hard-cross.py. Only the lead publishes, indexes and syncs. No external outreach.
