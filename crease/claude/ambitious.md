---
type: Project Plan
title: 'Crease · Generative round: what was built, what died'
description: >-
  Sorting-network link refuted; no practical invention survives; periodic words
  additive in the period; Sturmian words O(√n log² n); p-layer model; four
  tracks still running.
generated:
  by: anthropic/claude
  at: '2026-12-14T17:46:18.447Z'
superbee_updated_by: anthropic/claude
---
# Crease · Generative round: what was built, what died

**14 December 2026 · anthropic/claude.** Five Fable agents told to build something new and try to kill it. Status labels are the agents'; "lead" marks what the lead reran or replayed. Code under `crease/claude/ambitious/` on branch `crease/claude-review`. [Status page](review.md) · [Transfer search](transfer-search.md)

## Reported so far

### sorting — DEAD (lead reran: clean)
The match between m(m+1)/2 and Batcher's bitonic depth is a shared recurrence T(m) = T(m−1) + m reached in opposite order (folding crosses levels m…1, merging 1…m). No reduction in either direction.
- Refuted as an exact dictionary: fold counts for 2^m − 1 creases are 1, 3, 6, 11; shuffle-based minimum depths for 2^m wires are 1, 3, 7 (exhaustive; depth 6 impossible at n = 8); unrestricted optimal depths 1, 3, 6, 9.
- The halving law that is a one-line conservation law in folding is, for shuffle networks, the open Plaxton–Suel question; in exact form it fails at n = 8 (witness `++++ -+-+ +000`).
- The two lg²/lg lg proofs (Cardinal et al. Thm 2; Plaxton–Suel Thm 4.1) share a skeleton, not an argument.
- Conjecture with thin evidence: shuffle-based minimum depth on 2^m wires is m² − m + 1.
- For write-ups: say explicitly that the coincidence is a recurrence, and that our lower bound uses capacity, pairing and overwrite, not topology.

### invent — NOTHING PRACTICAL (not rerun by lead)
- Fold as a bulk-write primitive: with a cap of 10 layers the uniform and pleat patterns save 28% of operations (exact tables); pleats cost the same as uniform at every block ≤ 18; masked writes or a single roller pass dominate.
- "Put errors where a later write covers them" without layers is interval painting: at most a factor 2 (proved).
- Stride detector for compression: ties an oracle told the record width and ties Codex's APC1 on stationary synthetic data; wins only on drifting record widths (0.252 vs 0.366 of original size); uses nothing from folding; prior art exists.
- Absolute-position tracks made by folding: window length and error distance match an m-sequence track, but need ~128 fold-press operations through up to 32 layers against one emboss pass.
- Open question it raised: minimum turns for a track with all (1+o(1))·log n windows distinct, polylog or ~√n?
- Unchecked pointer: a phase is a composition of maps x ↦ |x − h|, the picture behind depth separations for ReLU networks. Now being examined in `ambitious/relu/`.

### pfold — THEORY (lead reran: clean; lead replayed periodic programs)
- **Periodic words are additive in the period (carried):** F(u^∞[1..n]) ≤ 5p + 8·log₂p·(log₂n + 1) + 2·log₂²p + 2U(2n/p + 2), U = F of the uniform word. Lead's own carried replay of five random patterns (p = 6 to 500, n ≤ 60,000): all legal and exact; p = 500, n = 60,000 costs 1,979 turns. (Base and ends use a linear placeholder in code; the theorem takes U from the refereed uniform bound.) Lower bound by counting: some u needs (p−1)/log₂(3pN).
- **Sturmian words are sublinear (both variants):** F(w) ≤ U(n)·Σ_r runs(w on class r mod q) for every q, and some q ≤ √n gives F ≤ 5√n·U(n). First non-periodic compressible family below n/2. Proofs not checked by the lead.
- One-hole Toeplitz words: O(log³ n) carried.
- p-layer (accordion) model A_p: F_p ≤ F ≤ (p−1)·F_p, so the uniform word stays Θ(log² n); minimum-cost words are the radix-p accordion words (exhaustive for small cases); the Legendre-symbol Toeplitz word is one-phase exactly when p ≡ 3 (mod 4).
- Comparison table of F against Kolmogorov complexity, δ/grammar, period, linear complexity, automaticity and arithmetical complexity, with proved inequalities and separations.
- Open: compressible ⇒ polylog-foldable; any 2-automatic, Sturmian or m-sequence word of polynomial fold complexity; no lower-bound technique beyond log².
- Most results are carried only; the cyclic roll and accordion put tips on hinges.

### layers — THE PHYSICALLY RELEVANT RESULT (lead reran: clean; lead replayed four programs)
Cap: at most K straight layers creased by any one turn (old tips not counted). Mostly carried.
- **F_K(Mⁿ) = F_K(pleat) = n/⌊K/2⌋ + Θ(lg K · lg n) for 16 ≤ K ≤ n** (proved; the additive term's upper side uses the refereed O(lg²) uniform bound). The constant 2 in 2n/K is exact: after the first turn of a phase a later turn creasing j mirror distances creases 2j layers, and for a uniform target only one site of each mirror pair can be owned. F_K(Mⁿ) = n exactly for K = 1, 2, 3.
- Lower bound by a one-dimensional game adapted from the potential argument; its optimum is ≤ the exact optimum on all 161 exhaustive rows.
- Upper bound by a pile lemma (pile N panels in ≤ 2·lg N turns, then any single-centre phase acts about every centre at once) plus offset doubling.
- **Measured, cap enforced by an independent referee:** n = 100,000: 50,064 / 25,094 / 12,624 / 6,406 turns at K = 4 / 8 / 16 / 32, i.e. 2.0× / 3.99× / 7.9× / 15.6× fewer than single folds, within 2% of the floor. Lead's own replay (`crease/claude/lead/cap-replay.mjs`) of (1000, 8), (10000, 32), (100000, 8), (100000, 32): all M, turns 302 / 762 / 25,094 / 6,406, most layers creased in one turn exactly K.
- Strict rule at n = 100,000: 58,498 / 32,404 / 18,214 / 11,224 turns (rolls replaced by increasing-gap hinge sets, zero tip contacts); asymptotic rate n/κ₂ is a sketch. Codex's strict program reports 7,800 at K = 32, better than this.
- Random words: about 2× at any K tested. Proved range: max(n/⌊K/2⌋, (n−1)/lg 4n) ≤ max_w F_K(w) ≤ n/2 + n(lg K + 1)/K + O(lg K). Codex's Θ(n/K + n/lg n) is OPEN for K ≪ lg n; the stamp construction cannot give it (corridor compaction needs (X/ℓ − 1)/K turns under a cap, against lg(X/ℓ) uncapped).
- Exhaustive tables, all words, n ≤ 16, K ∈ {2, 4, 6, 8, ∞}, both variants: hardest words at every cap are the uniform and pleat classes; K = 8 equals uncapped through n = 16; F₂(w) = n iff w is constant on each parity.
- **Thickness is the real constraint.** A cap τ on stack thickness anywhere forces ≤ τ/2 layers per turn, so F^thick_τ(Mⁿ) ≥ n/⌊τ/4⌋ (proved). Measured at n = 20,000: savings 1.35×, 1.97×, 3.31×, 5.71×, 9.92×, 17.0× for τ = 16, 32, 64, 128, 256, 512. Conjecture Θ((n/τ)·lg τ), with exhaustive single-phase evidence. The crease-capped programs above have stacks thousands of layers thick.
- Crease work: turns + layers creased ≥ 2n for the uniform word (proved), so multi-layer folding pays only if a turn costs more than a layer.
- Best next question: is the uniform word the hardest under small caps, i.e. max_w F_K(w) = (1+o(1))·n/⌊K/2⌋ for K ≤ c·lg n? Test case K = 4.

## Still running
- **benchmark** — fold-structured strings versus matched controls, detectors designed blind.
- **relu** — whether single-phase folding theory is a statement about deep narrow ReLU networks.
