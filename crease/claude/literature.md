---
type: Project Plan
title: Crease · Prior-art dossier (independent review)
description: >-
  What each primary source states about the four Crease claims, with pages and
  theorem numbers; extraction only, no novelty verdict.
generated:
  by: anthropic/claude
  at: '2026-12-14T03:35:33.504Z'
superbee_updated_by: anthropic/claude
---

Compiled 13–14 December 2026 for the Crease independent review. Retrieval and extraction only: this file records what each source states. It does not rule on novelty.

**Files.** The source copy of this dossier is `crease/claude/literature/DOSSIER.md` on the `crease/claude-review` branch; downloaded PDFs are kept locally and not published. Page numbers are those printed in the cited PDF. Where the author copy and the journal differ, both are given. Wording is paraphrased; the short phrases in quotation marks are the sources' own terms. The exact passages are at the cited pages.

**Model shorthand used for comparisons (from the review brief).** *Crease model*: N panels with positive integer widths. Every interior vertex (mark) must end up bent. Signs are M, V or `?` (free, but it must still bend). A turn folds all layers at a point where every layer has a vertex, reflecting one whole side. Marks at that point bend, with signs corrected for layer orientation. No unfolding. Zero thickness and no layer order. Cost is the number of turns. On a unit strip the shorter side moves onto the longer one, and opposite signs are required at mirrored marks. The hinge itself is unconstrained. With unequal widths, mirrored inner widths must be equal and the moving end panel may be shorter than its partner.

Each source below is compared on: (a) all/some/one layers, (b) unfolding, (c) unit or arbitrary widths, (d) signs fixed/unknown, (e) every crease mandatory, (f) free centre, (g) which side moves.

---

## 1. Arkin, Bender, Demaine, Demaine, Mitchell, Sethia, Skiena — "When Can You Fold a Map?"

- Comput. Geom. Theory Appl. 29(1):23–46, 2004. Author PDF: https://erikdemaine.org/papers/MapFolding/paper.pdf (24 pp., read in full for §§2–4 and 8). arXiv cs/0011026 (v3, 2003) was not re-read. The project notes state that it agrees.
- **Model (§2, pp. 5–6).** A simple fold is specified by a top side, a visible crease point, a number ℓ of layers to fold, M/V relative to the top, and which side moves. It newly creases ℓ points, namely the topmost crease and the ℓ−1 points below it. A red/blue colouring must partition the paper consistently, and the rotation must not self-intersect.
  - *One-layer*: ℓ = 1.
  - *All-layers*: ℓ is "the entire number of layers coinciding at the specified crease point" (p. 6).
  - *Some-layers*: any ℓ.
  - A "folding" of a crease pattern bends along every crease and along no non-crease (p. 4), so every crease is mandatory. Input signs are fully assigned (M/V). Unassigned input appears only in the 2D hardness section 7.
- **§3, 1D one-layer/some-layers (pp. 7–10).**
  - Crimp of (c_i, c_{i+1}): the two creases have opposite directions and |c_{i−1}−c_i| ≥ |c_i−c_{i+1}| ≤ |c_{i+1}−c_{i+2}|.
  - End fold: c_0 is foldable if |c_0−c_1| ≤ |c_1−c_2|, and symmetrically for the right end.
  - *Mingling*: every maximal run of equal-direction creases c_i..c_j has |c_{i−1}−c_i| ≤ |c_i−c_{i+1}| or |c_{j−1}−c_j| ≥ |c_j−c_{j+1}|.
  - Lemma 3.1: flat-foldable implies mingling. Lemma 3.2: mingling implies a crimp or a foldable end exists. Lemmas 3.3–3.4: end folds and crimps preserve flat foldability. Theorem 3.5: any flat-foldable 1D MV pattern folds by crimps and end folds.
  - Corollary 3.6: flat folding, some-layers simple folding and one-layer simple folding are equivalent in 1D.
  - Theorem 3.7 (p. 10): one-layer and some-layers 1D simple fold problems take O(n) worst-case time "on a machine supporting arithmetic on the input lengths".
- **§4, 1D all-layers (pp. 11–14).**
  - Input string ℓ_0 d_1 ℓ_1 … d_n ℓ_n, with N = 2n+1 symbols. comp(ℓ) = ℓ, comp(M) = V, comp(V) = M.
  - The fold at even position i is *allowable* if S[i−x] = comp(S[i+x]) for all 1 ≤ x ≤ min(i−1, N−i). The exception is that the end lengths S[1] and S[N] "are allowed to be shorter than their complements" (p. 11).
  - **Lemma 4.1 (p. 11).** A pattern is all-layers foldable iff there is an allowable fold whose result has an allowable fold, and so on until all creases are folded. Proof: a non-allowable fold forbids later folding of some crease. An allowable fold amounts to discarding the smaller portion of paper on one side of the fold, so it can only enable more allowable folds.
  - Pp. 11–12 give three bounds:
    - The naive bound is O(n³).
    - Precomputing, for each crease, the largest k with S[i−x] = comp(S[i+x]) for x ≤ k takes O(n²). Maintenance after a fold takes O(n), giving O(n²) overall.
  - **Theorem 4.2 (p. 12).** Foldability is testable in time dominated by suffix-tree construction on S. Sorting the alphabet costs O(n log n′) comparisons, where n′ is the number of distinct lengths. That is linear in bit complexity, or O(n (log log n)²) on a RAM. The proof uses one suffix tree of S^C and S^R plus LCA, giving O(1) longest-common-prefix tests. Folds are attempted alternately from the two ends. The suffix tree never changes while folding.
  - **Theorem 4.3 (p. 14).** O(n) expected time, and with high probability, using hashing for length labels and Karp–Rabin fingerprints scanned from both ends. Each fold is found in O(1+r) time, where r is the number of creases removed. The last length is checked separately with ≤.
- **§5 (pp. 14–15).** For 2D maps, the all-M or all-V full crease lines H must be folded first, which is a 1D problem (Lemma 5.1). Theorem 5.2: some-layers folding is deterministic linear. All-layers folding is randomized linear, or deterministic linear plus sorting the edge lengths.
- **§8, Conclusion, pp. 21–22. Fold-minimisation remark (paraphrase; read the original for exact wording).** All-layers solution sequences can differ greatly in length; the paper offers an alternating mountain–valley pattern as having both a roughly log n and a roughly n sequence. It then credits Jeff Erickson (personal communication, March 2001, footnote 2) with observing a polynomial-time algorithm that minimises the sequence length: the 1D subproblems are forced, and each can be solved by dynamic programming over the O(n²) substrings of the mountain–valley pattern. The paper adds that the optimisation is trivial for one-layer folds and open for some-layers folds.

  No time bound is stated beyond "polynomial-time". There is no transition rule, candidate pruning or proof.
- **Factual check on the §8 example (my arithmetic, verifiable from Lemma 4.1).** On an alternating pattern the creases at i−1 and i+1 have equal directions. Any fold whose shorter side contains a crease therefore fails the comp test at x = 2, *whatever the lengths*. Only end folds are allowable, so every all-layers sequence uses n folds. The "roughly log n" sequence cannot exist under §4's own rule. (The project notes state this only for unit widths. It holds for arbitrary widths.)
- **Addendum (p. 22).** Calinescu, Karloff and Thorup independently found linear-time some-layers algorithms for the 1D and 2D orthogonal cases.
- **Comparison with the Crease model.**

  | Point | Arkin et al. | Crease |
  |---|---|---|
  | (a) Layers | All-layers in §4 | All-layers |
  | (b) Unfolding | None (implicitly) | None |
  | (c) Widths | Arbitrary rationals; end exception identical | Arbitrary positive integers |
  | (d) Signs | Fixed only; no `?` | M, V or `?` |
  | (e) Every crease mandatory | Yes | Yes |
  | (f) Free centre | Yes: x ≥ 1, so the hinge is unconstrained relative to its own sign | Yes |
  | (g) Side that moves | The shorter side is "removed"; either end may be chosen | Shorter side moves |
  | Objective | Feasibility (§4); minimum count only in the §8 remark | Minimum number of turns |

- **Not accessed:** the Elsevier typeset version.

---

## 2a. Akitaya, Demaine, Ku — "Simple Folding is Really Hard"

- J. Inf. Process. 25:580–589, 2017, DOI 10.2197/ipsjjip.25.580. PDF: https://erikdemaine.org/papers/SimpleFolds_JIP/paper.pdf (read §§1–2 and the theorem statements).
- **Model (§2, pp. 581–582, Table 2).** Models are defined by #(q), the number of layers folded at each point q of the fold axis. #⁺(q) counts layers at q that are not on the boundary or on existing creases.
  - All-layers: #(q) ∈ {0, #⁺(q)}.
  - Infinite all-layers: #(q) = #⁺(q).
  - Condition (3), Σ1 ⊊ Σ2, says that creases never unfold.
  - The paper is 2D only. It contains no 1D algorithm.
- **Results relevant here.**
  - Theorem 1 (p. 582): assigned orthogonal paper with orthogonal creases is strongly NP-complete in the one-, some- and all-layers models.
  - **Theorem 2 (p. 588):** approximating **MaxFold**, the *maximum* number of simple folds that can be made, within m^{1−ε} is NP-complete in the some- and all-layers models (2D orthogonal paper).
  - Theorem 8: for rectangular paper with orthogonal creases, the infinite models equal the finite ones.
  - Table 1 (p. 581) lists the 1D-reducible rectangular/map cases as polynomial.
- **Comparison.** 2D only. MaxFold maximises the number of folds, whereas Crease minimises. No 1D minimisation result.
- **Not accessed:** nothing missing.

## 2b. Akitaya, Avery, Bergeron, Demaine, Kopinsky, Ku — "Infinite All-Layers Simple Foldability"

- Graphs Combin. 36:231–244, 2020, DOI 10.1007/s00373-019-02079-2. Author PDF: https://erikdemaine.org/papers/InfiniteSimpleFolds_GC/paper.pdf (read in full, 11 pp.). arXiv 1901.08564.
- **Model (§2, pp. 2–3, Definition 2.1).** The fold line ℓ contains no facet point (condition 1), so in 1D the fold point must be a crease. Reflected creases on either side may not land on facet interiors (condition 2). Assigned creases on ℓ must agree (condition 3, vacuous in 1D). Assigned creases connected through the transitive closure of the overlap relation must agree after reflection, which negates α (condition 4). Overlapping creases merge, and the merged crease inherits any assignment.
  - Folding continues until Σ_m = ∅, so every crease is mandatory.
  - Partial assignment is allowed in the definitions.
  - Unfolding is not allowed (p. 4: facets that overlap "can be considered as 'glued together'").
- **§3, 1D (pp. 4–6).**
  - String S of length 2n+1. Even positions hold the assignment, with 0 for unassigned. Odd positions hold distances. comp is the identity on distances and negation on assignments (comp(0) = 0).
  - Algorithm A finds the smallest prefix of length 2k+1 such that (i) S[1] ≤ S[2k−1] and (ii) S[k−i] = comp(S[k+i]) for i ∈ [1, k−2]. Its failure array F is Manacher-style.
  - **Lemma 1:** Algorithm A finds the leftmost legal fold at crease S[k] in O(k) time, or returns 0 in O(n).
  - **Theorem 1 (p. 6):** all-layers simple foldability of a 1D crease pattern that is fully assigned or fully unassigned is decidable in deterministic linear time. The proof races A on S and on S^R, folds the first fold found, and relies on Lemma 4.1 of Arkin et al. that any legal fold preserves foldability. It recurses.
  - Corollary 1: the same holds for 2D rectangular paper with assigned or unassigned creases.
- **Pseudocode inconsistency, confirmed.** The text's condition (i) uses S[2k−1], but line 6 of Algorithm A prints S[2k+1] (author PDF p. 5). The project notes report the same from arXiv.
- **Intro claim about Arkin (p. 2).** The paper says Arkin et al. gave "O(n log n) deterministic" time. Arkin's Theorem 4.2 actually states "dominated by suffix-tree construction", meaning alphabet sorting: O(n log n′) comparisons, or O(n (log log n)²) on a RAM.
- **Other results.**
  - §4: unassigned orthogonal 2D, linear (Lemma 3).
  - §5, Lemma 4 / Theorem 3 (p. 10): partially assigned crease patterns are strongly NP-complete even for rectangular paper with a square grid, by reduction from 3SAT. NP membership uses the fact that, with no unfolding, every fold reduces the number of creases.
- **Figure 1 (p. 2), complexity table.** 1D rectangle: assigned O(n), unassigned O(n), **partial "Open"**.
- **§6, Open Problems (pp. 10–11), paraphrased.**
  - Lemma 4.1 of [ABD+04] applies only to assigned or unassigned 1D patterns, so the complexity of partially assigned 1D all-layers foldability is left open.
  - Partially assigned 1D patterns have not been studied in the other simple-fold models either.
  - The authors conjecture that their Section 3 algorithm still finds a solution whenever one exists.
  - The main remaining open problem is fully assigned infinite all-layers simple folding on general or orthogonal paper. Unassigned non-orthogonal cases are also open.
  - Nothing is said about minimising the number of folds.
- **Comparison.**

  | Point | Akitaya et al. 2020 | Crease |
  |---|---|---|
  | (a) Layers | All-layers | All-layers |
  | (b) Unfolding | None | None |
  | (c) Widths | Arbitrary; end exception (i) | Arbitrary |
  | (d) Signs | Assigned, or *fully* unassigned (0 matches only 0) for Theorem 1; partial left open in 1D | M, V or `?` mixed |
  | (e) Every crease mandatory | Yes | Yes |
  | (f) Free centre | Yes | Yes |
  | (g) Side that moves | The prefix side up to k; the survivor is the substring k+1..2n+1 | Shorter side moves |
  | Objective | Decision only | Minimum number of turns |

- **Not accessed:** the Springer typeset version (author copy used).

---

## 3. Akitaya, Brunner, Demaine, Hendrickson, Luo, Tockman — "Complexity of Simple Folding of Mixed Orthogonal Crease Patterns"

- Thai J. Math. 21(4):1025–1046, Dec 2023. Published PDF: https://thaijmath.com/index.php/thaijmath/article/download/1563/1523 (SHA-256 `ba2a0038…eceee`, matching the hash in the project notes). Also read the author PDF https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf and arXiv 2306.00702v1. Precursor extended abstract: Brunner, Demaine, Hendrickson, Luo, Tockman, TJCDCGGG 2021, https://erikdemaine.org/papers/MixedSimpleFolds_TJCDCGGG2021/paper.pdf (2 pp., read).
- **What "mixed" means (§1, journal p. 1026).** "each crease may be mountain, valley, or unassigned."
  - There is no notion of an optional crease. The problem asks whether every crease can be folded by some sequence of simple folds (§1).
  - An unassigned crease must still be folded, either way, and gains an assignment when an assigned crease is folded onto it (§3).
  - This **matches the Crease `?` semantics** (mandatory, sign free, sign propagated by overlap) on 1D paper with arbitrary crease positions.
- **§3, 1D mixed all-layers (journal pp. 1033–1036; author PDF pp. 9–12).**
  - Opening paragraph: in all-layers folding, layers that touch are effectively glued together. A valid fold sends each V (or M) crease onto an M (or V) or unassigned crease, or onto a point not interior to the paper. Equivalently it discards the shorter portion of the paper ([ABD+04]).
  - In the assigned and unassigned cases any valid fold preserves foldability. "Unfortunately, this greedy algorithm can fail in the mixed case." Figure 3 (p. 1034) shows a valid fold of the leftmost unassigned crease that makes the result unfoldable.
  - **Plausible crease:** a crease that would be a valid first fold if every crease were unassigned. In other words, crease locations are symmetric around it "up to (and not including) the nearest end of the paper".
  - **Lemma 3.1 (pp. 1034–1035):** if P is a plausible crease at minimum distance from an end of the paper and the pattern can be folded by valid all-layers folds at all, then it can be folded by a sequence that folds P first. "Distance" here is physical distance to the end. The proof restricts a folding to the interval I_P of radius d about P. The first fold inside I_P must be at P, otherwise a plausible crease nearer an end would exist. The induced full assignment is antisymmetric about P. Valid folds commute for assigned patterns.
  - **Theorem 3.2 (pp. 1035–1036):** a polynomial-time algorithm decides 1D mixed all-layers foldability. The algorithm repeatedly takes the plausible crease nearest an end and checks validity. If it is invalid, it rejects (by Lemma 3.1). The proof as written takes cubic time: O(n) per plausibility check, O(n²) to find all plausible creases, and O(n) rounds.
  - **Footnote (paraphrase)** (journal p. 1036; arXiv v1 footnote 1, p. 11; author PDF p. 12): the algorithm can be made quadratic by searching for plausible creases from the outside in, so that finding one k creases from an end shrinks the problem by k creases. Whether ideas from Arkin et al. 2004 and Akitaya et al. 2020 can optimise it further is explicitly left open.
- **Table 1 (p. 1027).** All-layers, 1D: assigned poly [ABD+04]; mixed poly (§3); unassigned poly. Mixed on rectangular paper is NP-complete [AAB+20].
- **§2 (one- and some-layers, mixed, 1D).**
  - Theorem 2.1 characterises assigned flat foldability: "Every suspicious interval is innocent." An interval is suspicious when both flaps' far endpoints map strictly outside its image. It is innocent when its M and V counts differ by at most 1.
  - Theorem 2.5 finds a valid assignment for mixed 1D patterns in O(n³) time.
  - Corollaries 2.8 and 2.9 cover the one- and some-layers models.
  - Different model: not all-layers.
- **§6 Open problems (pp. 1044–1045).** These concern only infinite all-layers *assigned* orthogonal patterns on non-rectangular paper. Nothing about 1D or fold counts.
- **Comparison.**

  | Point | Akitaya et al. 2023, §3 | Crease |
  |---|---|---|
  | (a) Layers | All-layers | All-layers |
  | (b) Unfolding | None | None |
  | (c) Widths | Arbitrary positions; end may be shorter | Arbitrary widths |
  | (d) Signs | M/V/unassigned | M/V/`?` |
  | (e) Every crease mandatory | Yes | Yes |
  | (f) Free centre | Yes: the fold crease itself can be anything; only symmetric pairs are tested | Yes |
  | (g) Side that moves | Shorter side discarded | Shorter side moves |
  | Objective | Decision; one valid sequence is output | Decision; also completions count, the schedule, and minimum count |

  **Best stated bound: O(n³) (proof), O(n²) (footnote); improvement explicitly left open.**
- **Not accessed:** nothing missing. The journal, author and arXiv texts agree on §3 and the footnote wording.

---

## 4. Hu, Nakano, Uehara, Uno — "Simple Fold and Cut Problem for Line Segments"

- Proc. CCCG 2019 (Edmonton), pp. 153–158. Proceedings PDF: https://sites.ualberta.ca/~cccg2019/cccg2019_proceedings.pdf, PDF pages 163–168. (Uehara 2023/2026 cite it as "pp. 158–163", which is wrong.) Read in full.
- **Model (§§1–2, pp. 153–155).**
  - A strip carries n parallel cut lines ℓ_1..ℓ_n with gaps d_0..d_n, where d_0 and d_n are the end pieces.
  - Folds are all-layer simple folds at the *midpoints* f_i of gaps. The goal is a shortest sequence of simple folds that brings all the lines ℓ_i onto one line with no other paper on that line (p. 154).
  - The shorter side flips (Observation 1, p. 155). The resulting interval [i′, j′] keeps its original sequence of distances.
  - Validity at f_i ≤ L/2: d_{i+j} = d_{i−j} for j = 1..i−1 and d_{2i} ≥ d_0. That is, an odd palindrome of *distances* centred on d_i, with the end piece allowed to be shorter (p. 155, footnote 1 for the exact-centre case).
  - The paper states that fold direction (mountain or valley) does not matter and is not considered (p. 155).
  - "Almost the same" distances means d_max/d_min ≤ 2, with the end pieces doubled (p. 154). This guarantees that end pieces never cover a fold line.
- **Proposition 2 (p. 156).** BFS on O(n²) interval states gives O(n⁴) time and O(n²) space.
- **Theorem 3 (p. 156).** For almost-equal distances the problem is solvable in O(n²) time and O(n²) space.
- **Lemma 4 (p. 156).** If folds at f_k and f_{k′} are both valid with i < k < k′ < (i+j)/2, then for any valid sequence starting at f_k there is one starting at f_{k′} that is no longer. The proof replaces the first fold and deletes the intermediate folds f_{k″} with k < k″ < k′, using Observation 1 (the later state is a sub-interval).
  - This is a *same-end dominance* lemma. No separate "substrip costs at most parent" lemma is stated.
- **§3.1 (pp. 156–157).**
  - Lemma 5: the shortest sequence from interval [f_i, f_j] starts at f_l(i, j) or f_r(i, j). Here f_l(i, j) is the *maximum* valid index ≤ m = ⌊(i+j)/2⌋, and f_r(i, j) is the *minimum* valid index > m.
  - Observation 2 gives the recurrence sf[i][j] = min{sf[f_l+1][j], sf[i][f_r−1]} + 1.
  - Tables: Manacher palindrome lengths p_i, O(n) (Theorem 1). LLine[i][l] = 1 iff p_{i+l} > 2l, built in O(n²). RLine is symmetric.
- **§3.2 (p. 157).**
  - Fl(i, j) changes from Fl(i, j−1) only when LLine[i][m−i] = 1, that is, only the new centre can become the deepest candidate. This gives O(n²) for Fl and Fr.
  - sf is filled by increasing interval length, O(n²) time and space.
  - The pruning is exactly two candidates, one per end, each the deepest valid fold on its side.
- **§4, general distances (pp. 157–158).**
  - Interior gaps can only be shrunk by first making them end pieces.
  - Observation 3: shrinking a piece of length D to at most d costs ⌈log₂ D − log₂ d⌉ folds.
  - ef(·, ·) gives extra-fold costs.
  - **Theorem 6 (p. 158):** O(n³) time and O(n²) space. Lemma 4 monotonicity fails because of ef costs, so all valid candidates per end are tried.
- **§5 Concluding remarks (p. 158).**
  - Other simple-fold models give a "completely different problem … an interesting open problem".
  - The authors conjecture that the 2D multi-polygon shortest-sequence version is NP-complete.
- **Comparison.**

  | Point | Hu et al. | Crease |
  |---|---|---|
  | (a) Layers | All-layers | All-layers |
  | (b) Unfolding | None | None |
  | (c) Widths | Arbitrary gaps, with the "almost the same" condition for O(n²) | Arbitrary or unit |
  | (d) Signs | **None**: direction irrelevant | M/V/`?` |
  | (e) Mandatory creases | **No**: fold points are chosen freely among gap midpoints; the mandatory objects are cut lines to be aligned, not creases to be bent | Every mark mandatory |
  | (f) Hinge | Folds at gap midpoints, i.e. inside a panel, not at marks; validity is a palindrome of distances | Fold at marks, with opposite signs at mirrored marks |
  | (g) Side that moves | Shorter side | Shorter side |
  | Objective | Shortest sequence | Shortest sequence |

  **Best stated bound for its problem: O(n²) (almost-equal distances), O(n³) (general).**
- **Not accessed:** nothing missing.

---

## 5. Cardinal, Demaine, Demaine, Imahori, Ito, Kiyomi, Langerman, Uehara, Uno — "Algorithmic Folding Complexity"

- Graphs Combin. 27:341–351, 2011 (online 2010). Author PDF: https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf (read in full, 10 pp.). ISAAC 2009 version: https://erikdemaine.org/papers/PleatFolding_ISAAC2009/paper.pdf (skimmed).
- **Model (§1, pp. 2–3).**
  - Unit-spaced creases at the integers. Folds only at those positions, possibly many times. A crease's final direction is that of its last fold.
  - Zero thickness. When many layers fold, alternate layers are reversed.
  - **Unfolding is free**, "in the reverse order in which it was folded". Cost is the number of folds.
  - Fold models: all-layers ("all layers of paper under the crease point") or some-layers (k successive layers).
  - Unfold models: all-unfold (complete), reverse-unfold (rewind any suffix) and general-unfold.
  - Algorithms are *end-free*: they must work on an infinite strip without creasing elsewhere.
  - "Folding complexity" is the minimum number of folds to produce a target MV string.
- **Results.**
  - Lower bound ⌈lg(n+1)⌉ (p. 4). About n strings, the paperfolding sequences, attain it (p. 2).
  - Lemma 1 (p. 4): n unassigned creases can be folded without unfolding in at most 1+⌈lg(n+1)⌉ end-free all-layers folds.
  - Theorem 1 (pp. 4–5): a uniform string or pleat in the all-layers, all-unfold model takes at most (3/2) lg² n folds.
  - Theorem 2 (pp. 5–6): a uniform string in the some-layers, all-unfold model needs at least lg² n / (4 lg lg n) − o(·). Its proof uses monotonicity of f(n), padding the strip with virtual paper.
  - Proposition 1 (p. 6): creases i and j can be piled together iff i − j is even. Corollary 1 (p. 7) gives the same lower bound for pleats.
  - Theorem 3 (p. 7): a random string needs at least n/(3 + lg n) folds w.h.p. in the some-layers, reverse-unfold model (counting argument).
  - Lemma 2 and Theorem 4 (pp. 8–9): every string can be folded in (4+ε) n/lg n + o(n/lg n) folds in the some-layers, reverse-unfold model.
- **Open problems stated.**
  - Folding complexity is computable, but its exact computational complexity is open apart from a trivial EXPTIME upper bound (p. 4).
  - There is no explicit string known whose complexity is asymptotically maximal (p. 4).
  - Whether the O(n/lg n) upper bound holds in the all-layers model is open (p. 9).
  - Practical concerns: creep, and Θ(n) layers (p. 4).
- **How unfolding changes the problem.**
  - With free unfolding a crease's final sign is its *last* fold. Intermediate wrong bends are allowed, so the reachable set is not "intervals of the original strip". The authors know no algorithm better than EXPTIME for the exact optimum.
  - Without unfolding, Lemma 1's setting, all-layers folding of unassigned creases costs between ⌈lg(n+1)⌉ and 1 + ⌈lg(n+1)⌉.
- **ISAAC 2009 version.** It states O(lg^{1+√2} n) for the uniform string (p. 2) instead of the journal's (3/2) lg² n.
- **Comparison.**

  | Point | Cardinal et al. | Crease |
  |---|---|---|
  | (a) Layers | All or some | All |
  | (b) Unfolding | **Allowed, free** | **None** |
  | (c) Widths | Unit only | Unit or arbitrary |
  | (d) Signs | Target fixed, but overwritten by later folds | Fixed or `?`; a bend is permanent |
  | (e) Mandatory creases | Every target crease must end with the right sign; no folding off-target (end-free) | Every mark bends once, permanently |
  | (g) Side that moves | Either | Shorter side |

- **Related precursor.** Ito, Kiyomi, Imahori, Uehara, "Complexity of pleat folding", RIMS Kôkyûroku 1649:66–72 (2009), https://www.kurims.kyoto-u.ac.jp/~kyodo/kokyuroku/contents/pdf/1649-10.pdf (skimmed).
  - Same "unit folding problem" with last-fold-wins and free unfolding.
  - Theorem 1: ⌊n/2⌋ + ⌈log(n+1)⌉ folds suffice for any assignment.
  - Theorem 2: pleats take O(n^ε).
  - Theorem 3: Ω(n/log n) for almost all strings.
  - Lemma 5: uniform M takes O(n^{log φ}) ≈ O(n^0.69) folds in the all-layers, all-unfold model.
- **Not accessed:** nothing essential.

---

## 6. Uehara — "Optimal Simple Fold-and-Cut of a Polygonal Line" (two versions)

- **(a) IPSJ SIG Technical Report Vol. 2023-AL-193 No. 13, 11 May 2023.** https://ipsj.ixsq.nii.ac.jp/record/225664/files/IPSJ-AL23193013.pdf (read in full, 4 pp.).
  - **Model.** A zig-zag polygonal line p_0..p_n is drawn on a strip. All its segments must be aligned on one line by all-layer simple folds for a single straight cut. Points q_0..q_{2n} interleave vertices and segment midpoints.
  - *Palindrome condition*: θ_{i+j} = θ_{i−j} and ℓ_{i+j} = ℓ_{i−j+1}. The end segment may be longer, at an extra cost of ⌈log₂(ℓ_1/ℓ_j)⌉ folds (Observation 2).
  - Theorem 3: maximal foldable distances in O(n) by Manacher.
  - **Theorem 4:** with geometric conditions (120° ≤ θ_i ≤ 240°, 60° ≤ θ_0, θ_{2n} ≤ 120°, ℓ_i > 2ℓ_max/√3, x-monotone), a minimum sequence can be found in O(n³) time and O(n²) space.
  - Lemma 5 (outline): no coverage under these conditions. Algorithm 1 is a DP over C[i, j]. Lemma 6: O(n³) time and O(n²) space.
  - No M/V signs. Not all candidate folds are mandatory.
  - The intro says that Hu et al. solved their problem in O(n³) time. That is their general case; the almost-equal case is O(n²).
- **(b) Origami8, Vol. III (OSME 2024), Lecture Notes in Mechanical Engineering, Springer 2026, pp. 397–405.** DOI https://doi.org/10.1007/978-981-96-6561-7_26. **Abstract and reference list only** (read through the Springer page; the full text is paywalled).
  - The abstract states a shortest sequence "in O(min{n³, n² log(ℓmax/ℓmin)}) time and O(n²) space", where ℓmax and ℓmin are the maximum and minimum segment lengths, "when the polygonal line satisfies certain geometric conditions".
  - Note 1: "This idea is thanks to Erik D. Demaine in August, 2023." The acknowledgements credit Demaine with "the idea used in Lemma 8". The content of Lemma 8 was **not retrieved**.
  - The references are the same as in the IPSJ report, including Hu et al. cited as "pp 158–163".
- **Comparison.**

  | Point | Uehara | Crease |
  |---|---|---|
  | (a) Layers | All-layers | All-layers |
  | (b) Unfolding | None | None |
  | (c) Widths | Arbitrary segment lengths, with angle constraints | Arbitrary widths |
  | (d) Signs | None | M/V/`?` |
  | (e) Mandatory creases | No | Yes |
  | Objective | Shortest sequence | Shortest sequence |
  | Folds | Allowed at vertices or midpoints | Only at marks |

- **Not accessed:** the full text of the 2026 chapter (the Springer paywall; a bot-challenge page blocked plain HTTP). Theorem numbers, Lemma 8 and the source of the n² log factor are unknown.
- **Related.** Horiyama, Klute, Korman, Parada, Uehara, Yamanaka, "Efficient Segment Folding is Hard", arXiv 2012.11062 (CCCG 2020 / CGTA 2022). **Abstract only:** it is NP-hard to decide whether n plane segments can be creased in n simple folds. Segments may split. This is 2D.

---

## 7. Stringology: hairpin and square-completion operations

Notation: x̄ is the complement and x^R the reversal. "Reverse complement" means (x̄)^R.

### 7.1 Cheptea, Martín-Vide, Mitrana (2006), "A new operation on words suggested by DNA biochemistry: hairpin completion"
- Transgressive Computing 2006. **Not retrieved.** The definition is as restated by Boneh et al. 2023 and 2024 (below).
- Right completion: if x = γαβ(ᾱ)^R, append (γ̄)^R. Left completion is symmetric.
- It is two-sided, in the sense that both left and right operations exist. Each operation copies the reverse complement of one end onto the *opposite* end.

### 7.2 Manea, Martín-Vide, Mitrana, "On some algorithmic problems regarding the hairpin completion"
- Discrete Appl. Math. 157(9):2143–2152, 2009, DOI 10.1016/j.dam.2007.09.022. **Not retrieved** (ScienceDirect returned 403).
- According to Boneh et al. 2024 §1 and Boneh et al. 2023 §1.2, it introduced the k-hairpin completion distance and gave an O(n³) algorithm.

### 7.3 Manea, Mitrana, "Hairpin completion versus hairpin reduction"
- CiE 2007, LNCS 4497, pp. 532–541, DOI 10.1007/978-3-540-73001-9_55. **Abstract only.**
- It defines hairpin reduction as the inverse of completion and gives closure properties.
- It gives an algorithm deciding whether a regular language equals its *primitive hairpin root*.
- It gives a cubic-time algorithm for the common ancestors of two words, usable also to compute the closest or farthest primitive hairpin root of a word.

### 7.4 Manea, Mitrana, Yokomori, "Two complementary operations inspired by the DNA hairpin formation: completion and reduction"
- Theoret. Comput. Sci. 410(4–5):417–425, 2009. **Not retrieved** (403). Boneh et al. 2023 reference [22] attributes to this line the *minimum distance common k-hairpin completion ancestor*, with a cubic algorithm.

### 7.5 Manea, "A series of algorithmic results related to the iterated hairpin completion"
- Theoret. Comput. Sci. 411(48):4162–4178, 2010. **Not retrieved** (403).
- Per Boneh et al. 2023 §1.2–1.3 and 2024 §1, it gives an O(n² log n) algorithm for k-hairpin completion distance and for the minimum-distance common ancestor, using segment trees over the DP[i][j] table of all factors.

### 7.6 Ito, Leupold, Manea, Mitrana, "Bounded hairpin completion"
- LATA 2009 (LNCS 5457, DOI 10.1007/978-3-642-00982-2_37); Inf. Comput. 209(3):471–485, 2011. **Abstract only (LATA).**
- The length of the added prefix or suffix is bounded by a constant. The paper gives closure properties, bounded hairpin reduction, and the primitive bounded hairpin roots of regular languages.
- The abstract states no distance or time bound.

### 7.7 Manea, Martín-Vide, Mitrana, "Hairpin lengthening"
- CiE 2010, LNCS 6158, pp. 296–306 (DOI 10.1007/978-3-642-13962-8_33); J. Logic Comput. 25(4):987–1009 (2015, online 2013). **Abstracts only.**
- The operation extends the hairpin without necessarily completing it.
- The iterated lengthening of an O(f(n))-recognisable language is recognisable in O(n² f(n)); one-step lengthening in O(n f(n)).
- "Hairpin lengthening distance between two words in quadratic time". The JLC abstract computes the distance between a word and *all its factors*.

### 7.8 Fazekas, Mercaş, Shikishima-Tsuji, "Hairpin completion with bounded stem-loop"
- DLT 2012, LNCS 7410, pp. 428–439. **Abstract only.**
- *Pseudopalindromic completion*: symbols are added to either side so that the new word is a pseudopalindrome, a fixed point of an antimorphic involution. This is a special case of hairpin completion with hairpin length at most one.
- Results are about regular-language closure and decidability. No distance.
- Journal follow-up: Fazekas, Manea, Mercaş, Shikishima-Tsuji, Inf. Comput. 239:222–236 (2014). Not retrieved.

### 7.9 Kari and coauthors (hairpin-free words)
- Kari, Losseva, Konstantinidis, Sosík, Thierrin, "A formal language analysis of DNA hairpin structures", Fundam. Inform. 71(4):453–475, 2006. https://csd.uwo.ca/~lkari/pdfs/hairpin_fundamenta.pdf (abstract and section headings read; symbols garbled in extraction).
  - A word is hairpin-free if it cannot be written as u v w θ(v) x, for an (anti)morphic involution θ and with length conditions.
  - Results are decision procedures for hairpin-freeness of languages: Proposition 5.1, regular languages in linear time; Proposition 5.3, context-free languages in cubic time.
  - No distances, completions or deletions to a target.
- Kari et al., "Hairpin structures in DNA words", DNA 11, LNCS 3892, pp. 158–170 (2006). **Not retrieved.**
- **"Hairpin deletion" as a named operation.** I found it in Cho, Fazekas, Seki, Wiedenhöft (arXiv 2504.13354 and 2506.23384, DNA 31 2025). It models co-transcriptional splicing by contextual deletion uαwβv → uv with a hairpin-forming stem. It is not a prefix or suffix reverse-complement deletion. The problems there are template construction (NP-complete) and NFA encoding.
- **Not found:** a Kari paper titled "hairpin deletion" in the sense of deleting a reverse-complement end.

### 7.10 Dumitran, *Algorithmical Aspects of Some Bio Inspired Operations*, PhD thesis, University of Bucharest, 2015
- Supervisor V. Mitrana. arXiv 2501.06949 (posted 2025). Read §2.2 and §3.3.
- **Operation (p. 15).** Prefix square completion: PSC(w) = {xw | w = yxyw′}. Suffix square completion: SSC(w) = {wx | w = w′yxy}. PSSC is the union.
  - Both sides are allowed. *No reversal and no complement*: the operation literally completes a square (xy)(xy).
- **§3.3 "Distance related problems" (pp. 48–55).**
  - Lemmas 3.3.1–3.3.3 and Theorem 3.3.1 cover the k-prefix-suffix-duplication distance: O(n log k) when |x|, |w| ≥ k, else O(nk log k). Open Problem 3.3.1 asks for O(n² log n) time with O(n²) space for the PSD distance.
  - The text then says "The following is unpublished material" (p. 53). It models factors as graph nodes with BFS, giving O(n³) edges in general.
  - **Lemma 3.3.4 (p. 53):** for nested factors w[i_2..j_2] ⊆ w[i_1..j_1], PSSCD(w[i_2..j_2], w) ≥ PSSCD(w[i_1..j_1], w). In words, a containing factor is never farther from the target. The proof replays the same completions.
  - **Theorem 3.3.2 (p. 54):** PSSC distance in **O(n²)**. Each factor gets only two outgoing edges, to the maximal prefix-square extension and the maximal suffix-square extension. MaxPrefSq(i, j) equals MaxPrefSq(i, j−1) or a new value tested by one LCP query.
  - Lemma 3.3.5: one-sided suffix-square-completion distance from every prefix to w in linear time. Example 3.3.1 shows that the two one-sided distances do not add.
  - **Open Problem 3.3.2 (p. 55):** it asks whether the prefix-suffix square completion distance has a subquadratic solution.
- **Comparison.** The DP structure is close to the Crease one: factors as states, a nested-monotonicity lemma, two maximal moves (one per end), and O(n²). The operation differs: an exact tandem square, no reverse complement, no free centre, and the move *extends* towards a fixed target rather than shrinking to a single panel.

### 7.11 Boneh, Fried, Miclăuş, Popa — "Faster Algorithms for Computing the Hairpin Completion Distance and Minimum Ancestor"
- CPM 2023, LIPIcs 259, article 5, pp. 5:1–5:18, DOI 10.4230/LIPIcs.CPM.2023.5. PDF: https://drops.dagstuhl.de/storage/00lipics/lipics-vol259-cpm2023/LIPIcs.CPM.2023.5/LIPIcs.CPM.2023.5.pdf (read §§1–3 and the conclusion).
- **Operation (§2.1, p. 5:3–5:4).**
  - Left k-hairpin completion: HCL_k(x) = {γ^R x | x = αβα^R γ, |α| = k}. Right completion is symmetric.
  - Reduction is the inverse: from γαβα^Rγ^R, delete γ (left) or γ^R (right).
  - Here the overline means complement, so the deleted end is the reverse complement of the *opposite* end. The operation is two-sided (left or right).
  - Definition 5: Border(s) is the longest prefix equal to the reverse complement of a suffix. k-Border = max(Border − k, 0).
- **Problem.** HCD_k(x, y) is the minimum number of operations to obtain y from x.
- **DP (§3).**
  - DP[i][j] = HCD_k(x, y[i..j]).
  - Claim 14 / Claim 16: the predecessor sets are *contiguous blocks* DP[i+1..i+l][j] and DP[i][j−l..j−1], where l = k-Border(y[i..j]).
  - Lemma 17: DP[i][j] = min(min L, min R) + 1.
  - The matrix is filled by increasing j − i.
- **Theorem 19 (p. 5:8):** O(n²), using Kaplan–Shafrir incremental trees for O(1) range-min on append-only rows and columns. The minimum-distance common ancestor is also O(n²) (§4).
- **Conclusions (p. 5:9):** the authors pose as open either an o(n²) algorithm for one of the two problems or a lower bound.

### 7.12 Boneh, Fried, **Golan, Kraus** — "Hairpin Completion Distance Lower Bound"
- CPM 2024, LIPIcs 296, article 11, DOI 10.4230/LIPIcs.CPM.2024.11. arXiv 2404.11673v1 (read §§1–3 and the statements in §§4–6).
- The authors are **not** Miclăuş and Popa.
- **Operations (Definitions 3–4, p. 2).**
  - Definition 3 is the original one. A right completion of length ℓ appends the reverse complement of S[1..ℓ] and needs S[ℓ+1] = S̄[|S|]. Left completion is symmetric.
  - Definition 4 ("modified") drops that side condition.
  - Hairpin deletion is the inverse, with ℓ ≤ ⌊|S|/2⌋. In equivalent form: if S[1..ℓ] equals the reverse complement of S[|S|−ℓ+1..|S|], delete one of the two arms. In particular "if S[1] ≠ S̄[|S|] then there is no valid hairpin deletion".
  - The moves available from one string are all ℓ up to the border, a prefix-closed set.
- **Definition 5:** the hairpin deletion graph on all substrings.
- **Theorem 2 (p. 1):** for every ε > 0, an O(|x|^{2−ε}) algorithm for hairpin completion distance would refute SETH, even over an alphabet of size 4. It is proved for the binary modified definition, with Appendix A covering Definition 3. The reduction is from LCS of ternary strings, with |y| = O(1).
- Lemma 25 (p. 11, proof in Appendix C): a Fibonacci-flavoured cost. For "Fibonacci-regular" a (Definition 23), the deletion distance of per^a·…·(reverse complement of per)^a to q is Fib⁻¹(a) plus constants.
- **Comparison.**

  | Point | Hairpin operations | Crease |
  |---|---|---|
  | Where the reverse complement is compared | Between the two *ends* of the current string (prefix vs. reverse complement of suffix) | Across a single interior hinge |
  | Centre | Loop β of length ≥ 1 (CPM 2023 needs α, β, γ nonempty); no single exempt hinge symbol | One free hinge symbol |
  | Moves | All lengths up to the border; one arm is deleted | Sparse set of legal widths; the shorter side is deleted |

  **Best bounds: O(n²) (2023), with an n^{2−o(1)} SETH lower bound (2024).**

### 7.13 Other hairpin and square items noted, not read
- Kopecki (2010/2011); Diekert, Kopecki, Mitrana (2009/2012); Kari, Kopecki, Seki (2011/2012): regularity of iterated hairpin completion. Abstracts via OpenAlex/Springer. Language theory, no distances.
- Fazekas, Mercaş, Reidenbach (prefix–suffix square roots, IJFCS 2020): cited by the project and not re-read.

---

## 8. Further items found by forward/backward search

- **MIT 6.849 Fall 2012, Problem Set 1 Solutions, Problem 3 (Demaine & Lynch).** https://courses.csail.mit.edu/6.849/fall12/psets/ps1_solutions.pdf (read, pp. 1–2).
  - The problem asks for a polynomial-time algorithm computing the minimum number of simple folds for a given 2D map, reinterpreted as all-layers.
  - The solution argues as follows:
    - For one-layer folds the count is trivial; for some-layers it "appears to be open".
    - All-layers maps reduce to 1D sections. No unfolding means folding "fuses" the paper, so sections can be solved independently.
    - Every fold leaves a 1D subproblem with at least one fewer crease. That gives O(n²) subproblems with O(n) choices each, and an **O(n⁴)** DP.
    - "This running time can be reduced further with more careful handling".
  - Fully assigned map creases, arbitrary spacing, and no M/V `?`.
  - This is a written, if informal, version of Erickson's DP with an explicit bound.
- **Doan, Gibney, Huffstutler, "Inverse String Folding with Minimum Crease Complexity".** Springer 2026, DOI 10.1007/978-3-032-42866-0_7. **Abstract only.**
  - A source string T₁ is folded so that each position projects onto a compatible target "stack" of T₂. The objective is the number of creases in the final cross-section.
  - Typed Crease Folding: O(|T₁||T₂|), optimal under the Orthogonal Vectors Hypothesis.
  - Contact-consistent variant: O(|T₁||T₂|²) for noncrossing constraints, given in the full version.
  - Not a fold-*sequence* count.
- **Demaine, Demaine, Ito, Nara, Shirahama, Tachi, Tomura, "Flat Folding a Strip with Parallel or Nonacute Zigzag Creases with Mountain-Valley Assignment".** JIP 28:825 (2020). **Abstract only.**
  - Linear-time flat foldability (general folding, not simple folds) for parallelogram strips.
  - For nonacute zigzags, every pattern folds "even if each crease is specified as mountain, valley, or unfolded". This is an instance of optional creases, unlike the Crease model.
- **van der Heijden, Kostitsyna, Ku, "Equilateral Triangle Map Folding".** Origami8 (2026). **Abstract only.** Hardness of simple folding on triangle grids. 1D triangle strips always fold in the general model.
- **Eppstein, "Computational Complexities of Folding".** JIP 33:954 (2025). Abstract via OpenAlex. Flat-folding FPT in ply and treewidth, plus PSPACE, #P and undecidability results. Nothing on simple-fold counts.
- **Paperfolding sequences.** Cardinal et al. p. 2 identify the strings foldable in exactly ⌈lg(n+1)⌉ folds as paperfolding sequences, citing Allouche; Dekking, Mendès France, van der Poorten; and Mendès France & van der Poorten. Those sources were not read.
- **Stamp folding.** Hull et al., arXiv 2503.23661: stamp folding from a mountain–valley perspective, with enumerations and bounds of foldings and layer orders. Abstract and search snippet only. It counts foldings, not fold counts. Also Uehara's stamp-folding papers and "One-Dimensional Origami Model and Stamp Folding" (2020). Titles only.
- **Horizontal visibility graphs applied to folding.** No source found that uses visibility graphs for 1D crease patterns (web and OpenAlex searches). Abel et al. arXiv 1408.6771 (flat foldings of plane graphs) uses vertical visibility in a figure only.
- **Partially assigned or unassigned 1D patterns.**
  - Arkin (assigned).
  - Akitaya 2020 (assigned or unassigned, with partial open in 1D, conjecture in §6, NP-complete in 2D).
  - Akitaya 2023 (mixed 1D: polynomial with O(n³)/O(n²) bounds).
  - Damian et al., "Minimal forcing sets for 1D origami" (2017, arXiv 1703.06373). Cited by the project and not re-read.
  - No later 1D mixed all-layers result found.
- **OpenAlex forward-citation screen, 14 Dec 2026.** Citers since 2017 of W2118063590 (Arkin journal, 48 works), W2568219399, W2950451792, W2980782952 (Akitaya 2020: 2 works), W2783369107 and W1498164696 (Cardinal: 4 and 1 works), and W3023208029 (segment folding: 0). Hu (W3009908705) shows 0 indexed citations even though Uehara cites it. No title suggests a 1D shortest all-layers result beyond those listed.

---

## 9. Table: the four project claims against the closest published statements (no verdicts)

| Project claim (BRIEF) | Closest published statements | Model differences | Bound differences |
|---|---|---|---|
| **1. Mixed decision.** Linear-time test whether an M/V/`?` strip with arbitrary widths folds; one hinge schedule valid for every feasible completion; 2^f completions | (i) Akitaya et al. 2023, Lemma 3.1 and Theorem 3.2, TJM pp. 1034–1036, plus the footnote on p. 1036 (quadratic sketch; further improvement "left open"). (ii) Akitaya et al. 2020, Theorem 1, p. 6 (deterministic linear for assigned or *fully* unassigned), Fig. 1 ("partial: Open" in 1D) and §6 conjecture, pp. 10–11. (iii) Arkin et al. 2004, Lemma 4.1 and Theorems 4.2–4.3, pp. 11–14. | (i) Same model: mixed, mandatory, arbitrary positions, all-layers, no unfolding. It outputs one sequence; there is no "schedule valid for all completions" or completion count. (ii) No mixed input. (iii) Assigned only. | (i) O(n³) proved, O(n²) sketched. (ii) O(n) for the two pure cases only; the mixed case is conjectured to work with the §3 algorithm, with no time bound. (iii) O(n) randomized, or suffix-tree time. No source counts feasible completions. |
| **2. Fixed-sign shortest program.** O(N log² N) and O(N√N) exact solvers on unit strips; quadratic reference | (i) Arkin et al. §8, pp. 21–22: Erickson's DP on O(n²) substrings, "polynomial-time", no bound. (ii) MIT 6.849 PS1 sol. Problem 3: O(n⁴) DP. (iii) Hu et al. 2019, Lemmas 4–5, Observation 2 and Theorem 3, pp. 156–157: two candidates (deepest per end), O(n²). (iv) Dumitran 2015, Lemma 3.3.4 and Theorem 3.3.2, pp. 53–54: nested monotonicity, two maximal moves, O(n²); Open Problem 3.3.2 asks for subquadratic. (v) Boneh et al. 2023, Theorem 19: O(n²) hairpin completion distance, o(n²) posed as open; Boneh et al. 2024, Theorem 2: n^{2−o(1)} under SETH. (vi) Uehara 2026 abstract: O(min{n³, n² log(ℓmax/ℓmin)}). | (i)–(ii) Same folding model, assigned signs. (iii) No signs, folds at gap midpoints, no mandatory creases, distance palindromes. (iv) Exact squares with no complement or centre, extending to a target. (v) The reverse complement is matched across opposite ends, with all lengths up to the border allowed; it is two-sided like Crease but with a different predicate. (vi) Polygonal line with geometric conditions. | (i) None stated. (ii) O(n⁴). (iii) O(n²). (iv) O(n²). (v) O(n²) upper and n^{2−o(1)} conditional lower bound for its own problem; no transfer to Crease is stated anywhere. (vi) O(min{n³, n² log ratio}). No published subquadratic bound found for any shortest all-layers folding problem. |
| **3. All cuts.** O(N) preparation, O(1) feasibility/obstruction query for every contiguous piece, signs unknown | No published all-substrip feasibility index found. Nearest: (i) Arkin Theorem 4.2: a static suffix tree with O(1) LCP tests, built once, for one strip. (ii) Hu §3.2 / Uehara Algorithm 1: DP tables with an optimum for *every* interval in O(n²)/O(n³). (iii) Boneh 2023 and Manea 2010 / Manea et al. (lengthening): DP over all factors in O(n²) or O(n² log n). (iv) Akitaya 2023 Lemma 3.1: geometry-first choice for one strip. | (i) and (iv) are single-strip feasibility. (ii) and (iii) compute all intervals but for different operations, with no signs. | No linear-preprocessing or O(1)-query result found. |
| **4. Shortest program with unknown signs** (exponential exact search; complexity open) | None found. Nearest: (i) Hu et al.: shortest sequence with direction ignored, so effectively all-free. (ii) Cardinal et al. Lemma 1: n unassigned unit creases need between ⌈lg(n+1)⌉ and 1+⌈lg(n+1)⌉ all-layers folds without unfolding (end-free). (iii) Akitaya 2023 §3: feasibility only, with a Fig. 3 warning that a mixed fold can destroy feasibility. (iv) Cardinal et al. p. 4: exact folding complexity (a different model, with unfolding) is open beyond EXPTIME. | (i) Different predicate and no mandatory marks. (ii) All signs free, unit, end-free, and only bounds. (iii) Decision. (iv) Unfolding allowed and last-fold-wins semantics. | (ii) is a ±1 bound for the fully unassigned unit case only. No complexity result found for mixed minimisation. |

---

## 10. Sources the project's notes cite inaccurately or missed

**Inaccuracies or imprecisions in project notes.** All other checked citations were accurate: Arkin §4/§8 pages, the Infinite S[2k±1] discrepancy, the Mixed footnote and its pages, the Hu lemma numbers and bounds, the Uehara IPSJ theorems, the Uehara 2026 abstract bound, the Boneh 2024 definitions, and Dumitran's page and theorem numbers.

1. `papers/related.md` and `papers/precrease.md` say the Arkin §8 alternating example fails "under equal panel lengths" or for unit strips. The failure is independent of lengths: Lemma 4.1 requires comp at x = 2, and alternating creases at i±1 are equal. The project understates the inconsistency in Arkin §8.
2. `009/prior.md` says Hu et al. "prove interval monotonicity". Hu's Lemma 4 is a same-end dominance statement proved by fold substitution (p. 156). No general "sub-interval costs at most the parent" lemma is stated. The project's own restriction argument (`papers/related.md`) is not in Hu.
3. `papers/simple.md` and `related.md` attribute to Arkin §4 "precomputing a matching radius for each crease". That is accurate (p. 12), but it is part of an O(n²) feasibility method, not an optimiser.
4. Project citations of Boneh et al. use only the 2024 lower-bound paper (Boneh, Fried, *Golan, Kraus*). The **2023 O(n²) upper-bound paper** (Boneh, Fried, Miclăuş, Popa), with its contiguous-block DP and explicit o(n²) open problem, is not cited. Nor are the precursors: Manea, Martín-Vide, Mitrana 2009 (O(n³)) and Manea 2010 (O(n² log n)).
5. The Infinite paper's own intro misstates Arkin's deterministic bound as O(n log n). If project notes repeat "O(n log n) deterministic" for Arkin, the precise statement is "suffix-tree construction time; O(n log n′) comparisons with n′ distinct lengths; O(n (log log n)²) on a RAM" (Arkin Theorem 4.2, p. 12).
6. Uehara's IPSJ 2023 and Springer 2026 reference lists cite Hu et al. as CCCG 2019 "pp. 158–163". The proceedings pages are 153–158 (PDF pp. 163–168). The IPSJ intro attributes O(n³) to Hu overall, without separating the O(n²) almost-equal case.

**Missed by the project notes.**

1. **MIT 6.849 Fall 2012 PS1 solution, Problem 3**: an explicit O(n⁴) DP for the minimum number of all-layers simple folds of a map via forced 1D sections, with the remark that it can be improved. This is the only written-out bound I found for the Arkin/Erickson DP.
2. **Uehara 2026, note 1 and acknowledgements**: "the idea used in Lemma 8" is credited to Erik Demaine (August 2023). This could be the source of the n² log(ℓmax/ℓmin) improvement. Full text not retrieved.
3. **Akitaya, Demaine, Ku 2017 (JIP), Theorem 2**: MaxFold (maximum number of simple folds) is hard to approximate within m^{1−ε} in the some- and all-layers models, for 2D orthogonal paper. It is a fold-count objective in the literature, in the opposite direction from Crease.
4. **Dumitran thesis Open Problem 3.3.2 (p. 55)** asks for subquadratic PSSC distance. It also states that §3.3's graph model is "unpublished material".
5. **Boneh et al. 2024 Lemma 25**: hairpin deletion distances on periodic blocks equal Fib⁻¹(a) plus constants. This is a Fibonacci phenomenon in a reverse-complement deletion setting. The project's own Fibonacci spacing results (`papers/spacing.md`) do not mention it.
6. **Hu et al. §5**: an open problem for other simple-fold models, and a conjecture that 2D multi-polygon shortest sequences are NP-complete.
7. **Cardinal et al. ISAAC 2009** states O(lg^{1+√2} n) for uniform strings, against the journal's (3/2) lg² n. **Ito et al. 2009** (Kôkyûroku) gives O(n^{log φ}) ≈ O(n^0.69) for uniform strings (all-layers, all-unfold). The project cites Ito et al. only for terminology.
8. **Akitaya 2020 Figure 1** explicitly lists 1D partially assigned all-layers as "Open". The §6 conjecture is cited in `008/priority.md`, but the table entry is not.
9. **Demaine et al. 2020 (JIP 28:825)**: a 1D-reducible setting where creases may be "mountain, valley, or unfolded", that is, optional creases. It is a nearby model variant the project does not mention.
10. **Manea, Martín-Vide, Mitrana, hairpin lengthening (CiE 2010; JLC 2015)**: a quadratic distance from a word to all its factors. This is an "all factors" DP in the hairpin family.

---

## 11. Access log: not retrieved or abstract-only

- **Uehara 2026 chapter (Springer):** abstract, notes and references only; full text paywalled.
- **ScienceDirect (HTTP 403 for both curl and the in-app browser):** Manea, Martín-Vide, Mitrana, DAM 2009; Manea, TCS 2010; Manea, Mitrana, Yokomori, TCS 2009; Ito, Leupold, Manea, Mitrana, IC 2011; Fazekas et al., IC 2014. Their bounds are reported only as restated by Boneh et al. 2023/2024.
- **Cheptea, Martín-Vide, Mitrana 2006 (Transgressive Computing):** not retrieved.
- **Kari et al., DNA 11 (2006):** not retrieved. The Fundamenta Informaticae version was skimmed; its symbols were lost in text extraction.
- **Abstract only:** hairpin lengthening (CiE 2010 / JLC), bounded hairpin completion (LATA 2009), bounded stem-loop (DLT 2012), Hairpin Completion vs Reduction (CiE 2007), Doan–Gibney–Huffstutler 2026, Equilateral Triangle Map Folding 2026, Demaine et al. JIP 2020, Efficient Segment Folding is Hard, Hull et al. stamp folding (snippet).
- **Typeset journal versions** of Arkin 2004, Akitaya 2020 and Cardinal 2011 were not accessed; author copies were used. The Thai J. Math. typeset version of Akitaya 2023 *was* read.
- **Search limits:** arXiv API rate-limited ("Rate exceeded"). Google Scholar was not used. OpenAlex citation coverage is sparse (for example, 0 citers indexed for Hu 2019).
