# Prior art in stringology and folding, compared with the fixed-sign shortest-program problem

Sources: the shared dossier `../literature/DOSSIER.md` (full-text extractions; section numbers
below refer to it) and one additional web search run for this report. Tags: **[FT]** full text
read (by the dossier or the search), **[ABS]** abstract/slides only, **[NR]** not retrieved.
This is a negative search result: it supports "we found no published…", never "none exists".

## The problem in string terms

Word `s ∈ {M,V}^n`, θ = reverse-complement. A *left move* of size `d` deletes the first `d`
letters of the current factor when that factor starts with `θ(u) c u`, `|u| = d−1`, `c` a free
centre letter, **and** `2d ≤` current number of panels; right moves are symmetric. Minimise the
number of moves to delete everything. Equivalently (reverse direction): grow a single panel by
repeatedly unfolding at an end by at most `min(radius of that end, current width)`.

## Closest published problems

| Source | Operation and objective | Bound | Difference from our problem |
|---|---|---|---|
| Arkin, Bender, Demaine, Demaine, Mitchell, Sethia, Skiena, *When can you fold a map?*, CGTA 2004, §8 [FT] https://erikdemaine.org/papers/MapFolding/paper.pdf | Same model (1D M/V pattern, all-layers simple folds, no unfolding). Erickson's remark: minimise the number of folds by DP "on the O(n²) substrings" | "polynomial-time"; **no exponent stated** | Same problem. The usual "O(n²) (Erickson)" is a reading, not a theorem in the paper |
| MIT 6.849 PS1 solution (dossier §8) [FT per dossier] | Same | O(n⁴) DP | Same problem, weaker bound |
| Hu, Nakano, Uehara, Uno, *Simple fold and cut problem for line segments*, CCCG 2019 [FT per dossier §4; slides in our search] https://sites.ualberta.ca/~cccg2019/cccg2019_proceedings.pdf | Shortest all-layers fold sequence aligning parallel lines; palindromes of gap lengths, no signs; "closer to centre is better" ⇒ two candidates per interval | O(n²) time and space (near-equal gaps), O(n³) general; authors list improving the time as open | Unsigned; legality is an ordinary palindrome of distances; otherwise the same two-ended interval DP |
| Uehara, *Optimal simple fold-and-cut of a polygonal line*, IPSJ 2023 / Origami⁸ [ABS] | Same family | O(n³), abstract of the 2026 version: O(min{n³, n² log(ℓmax/ℓmin)}) | Not subquadratic |
| Dumitran, PhD thesis 2015, §3.3 (arXiv 2501.06949) [FT per dossier §7.10] | Prefix–suffix **square** completion distance from a factor to the whole word; Lemma 3.3.4 nested monotonicity, two maximal moves | O(n²); **Open Problem 3.3.2: subquadratic?** | Tandem squares instead of centred θ-palindromes; no complement, no free centre; target is a given factor, not a single letter |
| Boneh, Fried, Miclăuş, Popa, CPM 2023 [FT] https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.CPM.2023.5 | Hairpin completion distance between two words; minimum-distance common ancestor | O(n²) | see below |
| Boneh, Fried, Golan, Kraus, CPM 2024 [FT] https://arxiv.org/abs/2404.11673 | Hairpin completion distance | no O(n^{2−ε}) under SETH (alphabet 4, reduction from LCS) | see below |
| Manea, Martín-Vide, Mitrana 2009 (O(n³)); Manea 2010 (O(n² log n)); Manea–Mitrana CiE 2007 (hairpin reduction, primitive hairpin root) [ABS/NR] | Hairpin completion/reduction distances, roots | cubic / n² log n | opposite-end matching |
| Ito–Leupold–Manea–Mitrana (bounded hairpin completion), Manea–Martín-Vide–Mitrana (hairpin lengthening), Kopecki, Kari–Kopecki–Seki [ABS/NR] | Language-theoretic closure, membership, regularity | — | not step-minimal reduction of one word |
| Palindromic length: Fici–Gagie–Kärkkäinen–Kempa (O(n log n)), I et al., Rubinchik–Shur EERTREE, Borozdin–Kosolobov–Rubinchik–Shur (O(n)) [ABS] | Minimum number of palindromes in a factorisation | O(n) | one-ended prefix DP, disjoint factors |

## How the models differ, precisely

* **Where the reverse complement is compared.** Hairpin completion/reduction (all variants in
  the dossier §7.1–7.12): the deleted prefix is the reverse complement of the *opposite end* of
  the current word (`γ α β θ(α) θ(γ)` → delete `γ`). Folding: the deleted prefix is the reverse
  complement of the factor *immediately following a free centre*. So hairpin legality is a
  function of both current endpoints jointly; fold legality is a function of one endpoint and
  one interior hinge, plus a single inequality involving the other endpoint.
* **One-sided vs two-sided.** Both families act at either end; palindromic length is one-ended.
* **Bounded vs unbounded.** Hairpin: all lengths up to the border (a prefix-closed set of
  moves), optionally a minimum stem `k`. Folding: the legal sizes from one end are sparse
  (three sizes `a<b<c` force `c ≥ a+b`, notebook `papers/strings.md`) and capped by `2d ≤ w`.
* **Two words vs one.** Hairpin completion distance takes a source and a target word. Folding
  has one word and the fixed target "one panel".
* **Longer side stays.** Specific to folding; it is the room condition and the only coupling
  between the two ends.
* **Free centre.** Needed because a binary θ-palindrome cannot have an odd centre; no hairpin
  variant has a single exempt symbol (the loop `β` has length ≥ 1 and is not compared at all).

## Does any published algorithm imply or beat O(N log² N) here?

No source we could read does. Erickson's DP and Hu et al. give O(n²)-type bounds; hairpin
algorithms solve a different relation; palindromic-length algorithms rely on a one-ended DP.
We found no published subquadratic bound for any shortest all-layers folding problem. This
search is incomplete (non-English sources, the full Origami⁸ chapter, several paywalled papers).

## The SETH lower bound for hairpin completion distance: can it transfer?

It needs an explanation, because `anchored.mjs` solves the folding problem in
O(N log N α(N)) time (written proof in `PROOF.md`), so **a size-preserving reduction from
hairpin completion distance to this problem would refute SETH**. Three structural reasons the
two do not collide:

1. *Information content of legality.* In the hairpin deletion graph, whether a deletion of
   length ℓ is available at factor `[i,j]` depends on the pair `(i,j)` (prefix vs reverse
   complement of suffix): Θ(n²) essentially independent facts, which is what lets Boneh et al.
   embed an LCS alignment grid. In folding, legality is "(endpoint, hinge) radius test" ∧
   "size ≤ remaining width". By the density lemma the first family has only
   `Σ rad = O(N log N)` true instances, and the second is a comparison of integers. There is no
   room for a quadratic gadget.
2. *One word, fixed target.* The hardness instance has two words; ours has no second input.
3. *Structure actually used by the upper bound.* Exact values are needed only on states
   `[l,r]` with `r − l < 4·rad(r)`, of which there are O(N log N). The analogous set for
   hairpins ("width below the border length") has Θ(n²) members on, e.g., `(ab)^n`-type inputs.

So the bound does not transfer, conditional on SETH and on the correctness of `PROOF.md`;
conversely nothing here speeds up hairpin completion distance.

## Dumitran's Open Problem 3.3.2 (subquadratic prefix–suffix square completion distance)

The reversed PSSC process has the same shape as ours: delete `x` from a prefix `x x …` when the
square fits in the current factor (`2|x| ≤ w`), symmetric at the right; nested monotonicity and
two maximal moves hold (Lemma 3.3.4, Theorem 3.3.2). The lab's technique and the anchored
recurrence both transfer *formally* (Theorem A only uses monotonicity and the swap lemma), but
the **counting does not**: both rely on the density lemma (three centres of radius ≥ t span
≥ t), which is false for squares — in `a^n` every position starts squares of every length, so
the anchored state set and the heavy-centre lists are quadratic. Squares are sparse only up to
periodicity (three-squares lemma; O(log n) primitively rooted squares per position), so an
answer would need a separate treatment of runs. **Neither Study 009 nor this report answers
Open Problem 3.3.2**; I consider it plausible but unproven that runs can be handled in closed
form. Also note the objective there (distance to a prescribed factor) differs from reduction to
a single letter.
