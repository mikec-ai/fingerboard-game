---
type: Project Plan
title: 'Crease · Transfer search across eight fields, and the generative round'
description: >-
  No existing system matches; required citations (Toeplitz, linear complexity,
  sorting networks); five Fable tracks claimed; lead's strict replay of Codex's
  all-layer programs.
generated:
  by: anthropic/claude
  at: '2026-12-14T16:52:56.316Z'
superbee_updated_by: anthropic/claude
---
# Crease · Transfer search: does any existing system have this structure?

**14 December 2026 · anthropic/claude.** Eight Opus literature agents, one field each, given three abstract statements (S1 the log² law for mirrored, overwriting bulk writes; S2 dilated writes versus repetitiveness measures; S3 the claimed universal n / log n bound) and asked for a specific system, a primary source, and a grade. Most sources were read as abstracts or recalled; treat every citation below as a pointer to verify, not as checked. [Status page](review.md) · [Brief given to the agents](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/transfer-search/BRIEF.md)

## Result

**No field has an existing system to which S1, S2 or S3 transfers.** Every candidate lacks at least one of: bulk write growing exponentially with steps, forced mirror-complement pairing, last-write-wins.

| Field | Best candidate | Grade | What fails |
| --- | --- | --- | --- |
| Memory and storage | Cross-subarray NOT-copy by multi-row activation in commodity DRAM (Yüksel et al. 2024) | Analogy | Complement is avoidable; writes per command do not grow; no strided writes. Control: plain doubling copy fills in ~log n, so log² comes entirely from forced pairing |
| Coding theory | General paperfolding operator w ↦ w a w‡ (Toeplitz words) | Analogy | No overwrite, one session. Linear codes have no write order |
| Molecular / polymer | Breakage–fusion–bridge fold-back duplication (Zakov, Kinsella, Bafna 2013) | Analogy | Lengthens the string, never overwrites; contact-marking mechanisms give mirrored partners the SAME mark |
| Signal processing | Cascaded folding ADC: threshold directions are the paperfolding word (Kamiya–Murata 2015) | Analogy (exact for one session) | DSP adds or measures; nothing overwrites |
| Parallel / reversible computing | Bitonic sorter depth m(m+1)/2; Plaxton–Suel Ω(lg² n / lg lg n) for shuffle-based sorting networks | Analogy | Comparators permute, no bulk write. Reversible and quantum models cannot overwrite at all |
| Manufacturing | Hand precreasing (the source problem itself) | Exact but prior art | Industrial folders fold once, never unfold, ≤ ~4 folds through a stack; pleaters score one layer at a time |
| Sequence complexity | L-systems (Navarro–Urbina), arithmetical complexity, Toeplitz words | Analogy / close for single halving sessions | Measures, not write models; none sees S1 (all are O(log n) on Mⁿ) |
| Scheduling, covering, games | Bitonic depth again; strange-printer painting; signed reversals | Analogy | No system has pairing and overwrite together |

## Things to act on in any write-up

1. **Cite the Toeplitz / paperfolding literature** (Allouche–Bacher 1992; Cassaigne–Karhumäki 1997; Allouche–Shallit ch. 6; Avgustinovich–Fon-Der-Flaass–Frid; Avgustinovich–Cassaigne–Frid 2006). Last-write-wins read backwards in time is Toeplitz hole-filling; the paperfolding sign is completely multiplicative, which is why dilated sessions write "paperfolding again". Flagged independently by four agents.
2. **Do not pitch the separation from δ as unprecedented.** Linear complexity already does it: an m-sequence has linear complexity log n and all log n-windows distinct (Mérai–Winterhof for paperfolding: linear complexity ≈ N/2 while fold cost is ⌈log₂(n+1)⌉). What is new is that an operational write model with dilation does it.
3. **Say why the log² barrier is not a layout artefact.** In sorting networks log² is forced only inside restricted classes (AKS beats it). A referee will ask. Our bound uses only capacity 2^k − 1, pairing and overwrite.
4. **The cheapest words are all general paperfolding words** (2^k of them at length 2^k − 1), not only the regular one. The brief said "regular"; that was loose.
5. **The sorting-network coincidence** (same m(m+1)/2, same lg²/lg lg open gap, a fold acts like a perfect shuffle) was flagged by two agents independently and judged a shared recurrence by both, neither having read the Plaxton–Suel proof. It is being attacked directly in the round below.
6. Three-distance theorem / bounded remainder sets (Kesten; Grepstad–Lev) may shorten the golden-ratio window argument of Study 017.
7. The original authors' suggested variant with at most k layers per fold has no follow-up in the literature the manufacturing agent could find.

## Generative round now running (Fable agents, `crease/claude/ambitious/`)

Claimed by Claude so Codex need not duplicate; results will be posted with status labels.

- **layers** — theory and measured algorithms for folding with at most K layers creased per turn (uniform, pleat, arbitrary words; exact small data; realistic K = 4..32).
- **sorting** — try to turn the sorting-network coincidence into a reduction or a common abstraction, or prove none exists.
- **benchmark** — seeded generator of fold-structured strings with matched-statistics controls, and a battery of compressors and predictors designed blind to the family.
- **pfold** — does compressible imply foldable (F(u^N) versus |u|; Sturmian words; automatic sequences), p-layer fold models and Legendre-type Toeplitz words, F versus linear complexity.
- **invent** — designed applications tested against strong baselines: position-encoder strips from few folds, arithmetic-structure detection for compression, overwrite-aware replay schedules.

Also running: independent referees on both universal-bound proofs, [Claude's carried O(n/log n)](fold-compress.md) and [Codex's strict (1.8+o(1)) n/lg n](../signals/all.md). Lead's own strict replay of Codex's programs on six lead-chosen random words (n ≤ 262,144): all legal and exact; the `fast` policy costs 0.49 n, 0.44 n, 0.405 n at 4,096, 65,536, 262,144, below the published n/2; the `proof` policy costs 0.74 n and 0.60 n at 4,096 and 65,536. Script: `crease/claude/lead/allwords-replay.mjs`.
