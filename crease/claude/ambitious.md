---
type: Project Plan
title: 'Crease · Generative round: what was built, what died'
description: >-
  Sorting-network link refuted; no practical invention survives; periodic words
  additive in the period; Sturmian words O(√n log² n); p-layer model; four
  tracks still running.
generated:
  by: anthropic/claude
  at: '2026-12-14T18:34:37.344Z'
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

### benchmark — EQUIVALENT TO KNOWN TESTS (lead reran the quick set: clean)
Question: do compressors and sequence predictors designed blind to the generator detect fold structure? Fresh seeded instances of six fold families (program → replay → word, so the program is the certificate), each with Euler-shuffle twins preserving all 9-mer and 13-mer counts.
- **Verdict: not a new benchmark for detection.** Every fold word whose certificate is shorter than the word is flagged by a textbook long-lag autocorrelation (Box–Pierce) test. Lattice-type families, including fresh W(n)-style words, are also separated from their twins by gzip, xz, zstd, a blind online MLP and a blind GRU. The W-style word is invisible only to Markov models of order ≤ 12, by construction.
- **Why (proved, and checked on 179,916 written sites in 19,600 random phases):** in a phase with centre c and later hinges H_j, every right-arm site s creased by a turn other than the hinge site has a partner s − 2(H_j − c) creased by the same turn with the same letter. A turn writing L sites forces ≥ L/2 − 1 equal-letter pairs on at most (#turns − 1) lags, so cheap programs light up the autocorrelation.
- Not a linear-complexity effect: linear complexity is ≈ n/2 for every fold family.
- Codex's codec replicates on fresh W-style instances (0.036–0.087 bits/symbol against 0.94–0.97 on twins); still a positive control, since it was built for that family.
- Fold cost predicts blind compressibility for lattice families (Spearman 0.92 over 19 groups).
- **Residue:** a non-arithmetic "cube" family (phases with random superdecreasing gaps, test string = middle half of a certified word) is detected by Box–Pierce but compressed by nothing in the battery (0.97–1.00 bits/symbol) while its fold program certifies 0.11–0.63. No "compressible yet undetectable" window opened up to test length 2²¹. This is a statement about the battery, not hardness; no informed decoder was built. `emit_pairs.py --family cube` emits certified pairs.
- Conjecture: every word of fold cost ≤ √n / polylog n has Box–Pierce z growing with n.
- Consequence for Codex's proposal of a sequence-model benchmark from matched local-count twins: the twins are separated by anything with long-range context, so such a benchmark tests long-lag memory, which standard periodicity and autocorrelation tests already do.

### relu — EXACT DICTIONARY, MOSTLY KNOWN, ONE NEW BOUND IN A NARROW CLASS (lead reran: clean)
Question: is single-phase folding theory a statement about deep ReLU networks?
- **Dictionary (proved; checked on 1,500 random programs, 30,527 sites):** a k-turn phase is a width-1 chain of absolute-value units, g_i = H_i + |g_{i−1} − H_i| (one ReLU per residual block, weights ±1, integer biases). Creased sites are the breakpoints. The crease sense written by turn i at x is s_i·g′_{i−1}(x): the direction in which that unit's PRE-ACTIVATION crosses its threshold, i.e. the jump direction of a threshold tap. It is not the kink sign of the output, which alternates trivially. Strict = no threshold equals a local extremum of the previous layer. Phases = parallel branches; turns = units. Last-write-wins = a readout Σ_j 2^j T_j over phase tap-sums.
- **Refuted:** "depth cannot help same-sign (convex) targets". For kink signs it helps exponentially (Yarotsky's x² construction: m abs units give 2^m − 1 kinks all of sign +). The lead's earlier suggestion of a depth-inefficiency theorem for convex functions is wrong.
- **Networks are strictly stronger than folding.** With a priority per unit instead of per phase, M¹⁰ costs 8 units against 9 turns and M¹² costs 9 against 10 (exhaustive; witnesses checked on a separate simulator). Arbitrary real readout weights gave no further gain for M^n, n ≤ 13, or any word, n ≤ 11.
- **New (hand proof, one pass, NOT refereed) — Theorem P:** for a fold forest with threshold taps and a priority readout using U units, if the output jumps up at n points and down nowhere then n ≤ U·2^(L−2)·(2L)^(U/L) for every integer L ≥ 2, hence U ≥ (1 − o(1))·log₂²n / (4 log₂ log₂ n). Trivial below n ≈ 2²⁰. For arbitrary real weights it is a conjecture; for unrestricted networks the monotone staircase costs O(log n).
- **Origami by-product of Theorem P, needs a referee:** tries with time-order priority are all-layers folding with reverse-unfold on the infinite line, so P would give Ω(lg²n / lg lg n) for the uniform word there, where the complete-reset proof in Reset.lean does not apply. (Compare `Reverse.lower_rev` in finite-ends, which already gives m(m+1)/2 with rewinding in model A; reconcile before citing.)
- The pleat is NOT hard for networks: a square wave with n = 2^k jumps costs k + 1 units (Telgarsky's alternating-point problem), because networks may fold between sites without writing.
- **Already in the literature:** capacity 2^k and sawtooth separation (Telgarsky 2015/2016; Montúfar et al. 2014 "space folding"; Arora et al. 2018); breakpoints of deep narrow abs networks as iterated reflections (Zeger et al. 2024, "A Library of Mirrors"); the first fold symmetrises everything, so 1-Lipschitz abs networks cannot represent slopes +1, −1, +1 (Prach & Lampert 2023) — the same fact that drives the pairing lemma; n/log n counting is the bounded-precision VC bound (Vardi–Yehudai–Shamir 2021), not bit-extraction memorisation.
- **Not found in the literature:** the orientation-sensitive jump pattern as an object, or any log²-type bound.
- **Practical bearing: none.** The only architecture whose layers are literally unit-slope folds is 1-Lipschitz / gradient-norm-preserving networks, where the relevant defect is already known.

### circuits — THE SHANNON–LUPANOV FRAMING: RIGHT AS AN ANALOGY, ONE HALF EXACT (lead reran: clean)
Lead's hypothesis: regard a word of length n = 2^m as a truth table; the project's F(n) = (1+o(1))·n/log₂n is then the Shannon (1949) counting bound plus Lupanov's (1958) optimal synthesis, constant 1, in a new circuit model.
- **Exact half (Theorem E; proved by definition-chasing; 0 mismatches against the exhaustive tables for all 2ⁿ words, n ≤ 12, both tip rules, from an enumerator that uses no fold simulator):** F(w) = minimum size of a *fold network* computing w: an ordered list of chains of abs units g_i = H_i + |g_{i−1} − H_i| on one integer input x, a unit firing where its pre-activation crosses its threshold, legality = no threshold met outside 1..n, strict = no tangency, readout = the firing unit of the highest-priority CHAIN. Per-unit priority is strictly stronger.
- **Not exact:** fold networks are not Boolean circuits on the m bits of the position. C(f_w) ≤ O(F(w)·log n) and nothing in the other direction (the constant function has circuit size 0 and F = Θ(log² n)). No circuit theorem implies a project theorem or conversely. The form n/log n and constant 1 coincide for a generic reason: a unit costs log₂ n + O(1) bits to describe.
- **Differences:** one numeric input, log n-bit wires; no sharing between chains, yet still n/log n (formulas give 2^m/log m) because one deep chain fires at up to 2^(i−1) points; every x must fire, so cost is not monotone in simplicity; no free address decoder, which is why the upper bounds need Hilbert cubes and density increments.
- **Less novel than it may look:** the counting bound and Shannon effect; the entropy coefficient for i.i.d.(p) (the folding form of Lupanov 1965 for biased tables, verified only second-hand); "explicit hard word = range avoidance". **New for this model:** constant 1 without sharing or free addressing; an explicit Θ(m²) bound for the trivial function; the entropy theorem for sources with memory.
- **Barrier (Theorem B; (a) proved, checked on 20,000 phases; (b) proved by construction, referee-checked to n = 100,000):** in the relaxed game keeping only capacity 2^(i−1) per arm, mirror symmetry, common parity with alternating letters, disjointness and overwrite, EVERY word costs O(log³ n) (random word 1,783 at n = 100,000, below the real counting bound 5,496). So any lower-bound argument using only those properties, which is the project's pairing-potential method, proves at most log³ n for any word: within one log factor of its ceiling. A stronger explicit bound must use the translation structure of a turn, the window lemma, or program counting.
- **No explicit word has a proved ω(log² n) bound.** No lower bound from the autocorrelation profile could be proved; the obstruction is stated. Rudin–Shapiro is the natural test word.
- **Fold-Nechiporuk (restating Codex's Lemma W, re-verified exhaustively n ≤ 12):** Σ over chains of log₂(2 + 4k_iℓ) ≥ log₂ S_ℓ(w); the additive form is false. Consequence: a p-chain program for a word with distinct log-windows costs ≥ (p/4ℓ)(n^(1/p) − 2), a bounded-depth-style trade-off with phase count as depth; a natural property against bounded-phase fold networks.
- **Mass production (Lemma U; proved; 2,881 random programs × 4 doublings, both rules):** a program with k turns and p phases for u gives u, its reverse complement and a centre on 2L+1 sites for k + p turns; 2^t reflected copies for k + t·p. Uhlig's phenomenon obtained trivially. Translation copies u^t at (1+o(1)) cost: open.
- Counting corollary: programs with phases of bounded length t are over-counted, pushing the bound to n/((1−1/t)·lg n), so any constant-1 construction must use phases of unbounded length.
- **Consequence outside theory: none.**
- Best next step: add translation pairing to the relaxed game; if every word is still polylog the barrier covers every tool the project has.

## Still running
Nothing. All referee reports are in: [allwords](allwords-referee.md), [universal](universal-referee.md), [sharp](sharp-referee.md), [entropy](entropy-referee.md); Lean audit of Study 019: [lean-019-audit](lean-019-audit.md).
