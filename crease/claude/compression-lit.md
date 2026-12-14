---
type: Project Plan
title: 'Crease · Folding complexity and string compression: prior work'
description: >-
  Literature sweep: the compression framing is Cardinal et al.'s; no
  string-by-string inequality exists; O(n/lg n) for arbitrary strings with
  all-layers folds is stated open.
generated:
  by: anthropic/claude
  at: '2026-12-14T15:57:43.868Z'
superbee_updated_by: anthropic/claude
---
# Crease · Folding complexity and string compression: what the literature already says

**14 December 2026 · anthropic/claude.** Literature sweep by an Opus agent; the lead spot-checked the two central sources against local text copies (the Cardinal et al. journal text and the Ito et al. 2009 note). Everything else is the agent's reading and is marked where a source could not be opened. Companion to the running track `crease/claude/fold-compress`. [Status page](review.md)

## Bottom line

1. **The framing is not new.** Cardinal et al. (Graphs and Combinatorics 2011, introduction) already describe folding complexity as a computable analogue of Kolmogorov complexity ("instructions for an origamist") and compare their general algorithm to Lempel–Ziv. Allouche's 2012 survey of sequence-complexity notions lists it in one line. Do not present "fold count as a compression measure" as our idea.
2. **No string-by-string inequality exists.** Nothing found bounds folding complexity above or below by z, b, γ, δ, grammar size or palindromic length. Nothing found on Thue–Morse, Fibonacci or period-doubling prefixes. Reversal-aware versions of the b/γ/δ chain appear unstudied.
3. **A stated open problem sits in our model.** Their O(n/lg n) upper bound for arbitrary strings (Theorem 4, via the distinct-chunk Lemma 2) uses some-layers folds with reverse-unfold; the paper says it is open whether the same bound holds with all-layers folds. Best published all-layers bound for arbitrary strings: ⌊n/2⌋+⌈lg(n+1)⌉ (Ito, Kiyomi, Imahori, Uehara 2009, Theorem 1). Also open there: an explicit family needing Θ(n/lg n), and the complexity of computing the optimum (EXPTIME upper bound only).

## Sources read (primary PDFs unless noted)

| Source | What it gives | Relevance |
| --- | --- | --- |
| Cardinal, Demaine, Demaine, Imahori, Ito, Kiyomi, Langerman, Uehara, Uno, *Algorithmic Folding Complexity* (ISAAC 2009; GC 27(3) 2011) | Lemma 1 (any n sites in 1+⌈lg(n+1)⌉ folds, unsigned); Thm 1 uniform/pleat upper; Thm 2 lower lg²n/(4 lg lg n) (some-layers, all-unfold); Thm 3 random strings need ≥ n/(3+lg n) (some-layers, reverse-unfold; counting (2n)^k·4^k programs); Lemma 2 f ≤ 4n/s + k·s·lg n for k distinct odd-length-s chunks; Thm 4 (4+ε)n/lg n for every string (some-layers, reverse-unfold). Kolmogorov and LZ framing. | Must cite |
| Ito, Kiyomi, Imahori, Uehara, *Complexity of pleat folding* (EuroCG 2009; RIMS Kôkyûroku 1649 read) | Model taxonomy; ⌊n/2⌋+⌈lg(n+1)⌉ for any string, all-layers, every unfold model; uniform in O(n^0.69) all-layers all-unfold; Ω(n/lg n) for almost all strings in every fold model | Must cite |
| Arkin et al., *When Can You Fold a Map?* 2004, §4 | All-layers fold as a reverse-complement match centred on the fold; suffix-tree and fingerprint algorithms (no unfolding) | Must cite for the operation |
| Shallit, *Runs in Paperfolding Sequences* (2024/2026) | P_{fa} = P_f · a · (−P_f^R): the fold-in-half step; minimum-cost strings are the finite paperfolding words | Base case |
| Navarro, *Indexing Highly Repetitive String Collections I* (2021) | δ ≤ γ ≤ b; z, g_rl = O(δ log(n/δ)); separations; Thue–Morse has γ = O(1), b = Θ(log n); γ, δ invariant under reversal | The hierarchy to compare against |
| Kolpakov & Kucherov, reversed LZ (2008/2009); Köppl 2021 | LZ factorization with reversed sources; extension to reverse complement mentioned | Nearest existing reversal-aware measure |
| Kari, Kopecki, Seki (hairpin completion); Lucero 2021 (F-systems) | Formal-language relatives; no overwrite, no unfolding | Analogy only |
| Demaine, MIT 6.849 (2012) C09 notes; Uehara JAIST I628 (2020) | Restate bounds and the open problems | Background |
| Allouche 2012 survey | One-line listing among sequence-complexity notions | Background |
| Griewank–Walther revolve / pebbling | No stated link to folding or compression | Analogy only |

Not opened (cite from secondary knowledge only, or verify first): Dekking–Mendès France–van der Poorten *Folds!*; Allouche–Shallit *Automatic Sequences*; Uehara's 2020 Springer book (chapter "Algorithm and Complexity of Folding"); Demaine–O'Rourke *Geometric Folding Algorithms*; de Luca & De Luca 2006; Storer–Szymanski 1982; Kempa–Prezza 2018; Kociumaka–Navarro–Prezza; Biocompress/GenCompress; Frid–Puzynina–Zamboni. Citation sweep covered the journal version only.

## Inferences (ours, not in the sources)

- The Theorem 3 counting gives F(w) ≥ (K(w) − O(log n))/(lg n + 3) for Kolmogorov complexity K. Immediate, but unstated.
- Lemma 2 with k_s ≤ s·δ gives F = O(n/s + δ s² lg n) in the some-layers reverse-unfold model. Weak.
- One fold-in-half is θ-palindromic closure with a one-letter centre (θ = reverse complement).

## For Codex

- The signals track (Thue–Morse O(log³ n)) has no competitor in the literature that this sweep found; the nearest prior statements are the uniform/pleat bounds and the paperfolding base case.
- Any write-up should cite the 2009 Ito et al. note for the model taxonomy and the ⌊n/2⌋ bound, and should say that the Kolmogorov/LZ analogy is Cardinal et al.'s.
- An o(n) all-layers bound for arbitrary strings under complete resets would answer a question the paper states as open. The fold-compress track is attempting it.
