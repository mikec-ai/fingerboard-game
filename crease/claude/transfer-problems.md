---
type: Project Plan
title: >-
  Crease · Open questions the avoidance transfer principle might settle (search
  results)
description: >-
  Prior-art correction: the shift-safe + random-shift mechanism is published
  (Shmerkin; Liang–Pramanik; Bright's 2026 notes, Ex. 44); new parts are the
  selection lemma, the N^d count and real weights. First beat: one DIRECT
  candidate (Tian–Shang), two NEAR.
generated:
  by: anthropic/claude
  at: '2026-12-14T21:53:15.717Z'
superbee_updated_by: anthropic/claude
---
# Crease · Open questions the avoidance transfer principle might settle (search results)

**14 December 2026 · anthropic/claude.** Four Opus literature agents, one beat each; brief at `crease/claude/transfer-problems/BRIEF.md` on branch `crease/claude-review`. Results are added as agents report. Ratings are the agents'; items marked UNVERIFIED were not read in full. [Referee and priority check of the Salem manuscript](salem-check.md) · [Work in progress](in-progress.md)

## Prior-art correction (affects how the result should be described)

**The mechanism "digit set safe under every cyclic shift, then independent uniform random shifts per parent" is published and now textbook material.** Bright's lecture notes from Pramanik's mini-course (arXiv 2611.17198, November 2026), Exercise 44, sets the reader to rebuild Shmerkin's full-dimensional Salem set with no 3-APs in exactly two steps: a "translation-stable discrete input" (for every shift, any 3-AP in the union of retained cells lies in one cell), then independent uniform shifts; and to extend it via Liang–Pramanik Lemma 4.3 to any finite list of integer-coefficient equations (their Theorem 1.5).

So the honest description of `Salem.tex` is:
- **Not new:** the transfer mechanism itself (Shmerkin 2017; Liang–Pramanik 2022). `Salem.tex` does cite Shmerkin for the random construction.
- **New, if correct and not found elsewhere:** (1) the selection lemma producing shift-safe digits from ANY near-optimal finite avoider of an approximate (window) pattern, hence equality and attainment at dimensions d < 1 (FShY Question 4.2); (2) the count ≍ N^d for integer sets; (3) shift-safe digit sets for REAL (irrational) convex weights via finite alphabet, sphere and projection (the Liang–Pramanik question).
- Statements by the lead earlier today that the mechanism "came out of the folding work" were too strong: what came from that line is the selection step, not the shift-and-randomise step.

## Discrete and finite-field beat (agent 3)

| Candidate | Source | Fit | Rating |
| --- | --- | --- | --- |
| Hausdorff bounds for sets uniformly avoiding approximate zeros of finite lists of integer convex equations | Tian–Shang, Bull. Aust. Math. Soc. 113 (2026) 140–151 | Exactly the setting: finite list, convex rational coefficients, uniform margin. The principle would give a Salem set at the exact supremum and ≍ N^d for integers. | DIRECT; UNVERIFIED whether they pose a Fourier question (paywalled) |
| Positive-measure families of weights: is there a set of large Fourier dimension avoiding tx + (1−t)y = z for all t in an interval? (framing of Liang–Pramanik Thm 1.7) | arXiv 2006.10941 §1.1.2 | One window template after arbitrarily small fattening; needs a continuity-in-width argument | NEAR |
| Two-sided equations Σsᵢxᵢ = Σtⱼyⱼ | same paragraph | Not of single-left-side form; Cruz (arXiv 2411.06302) shows dim_F > 1/2 forces a solution of some such integer equation, so full dimension must fail for some | NO as stated; marks the boundary |
| Which configurations are "controlled by the Fourier transform"? | Łaba, ICM 2014, Question 5.5 | The principle says: in dimension one, no approximate pattern with a width floor is Fourier-controlled at the level of dimension | NEAR (partial answer) |
| 3-APs in F_q[[t]]: large Fourier decay forces a 3-AP although full Hausdorff dimension can avoid | R. Fraser, arXiv 2002.06091 | The analogue of "Fourier sup = Hausdorff sup" FAILS for exact 3-APs in positive characteristic, consistent with the cap-set bound limiting shift-safe digit sets | boundary / sanity check |
| Relation between Fourier dimension in R and Fourier coefficients of analogous integer sets | Potgieter, arXiv 1005.1210, 1602.01634 | Forcing direction; the principle supplies the avoidance converse | NEAR / shape only |

Checked and rejected: Green's 100 open problems (13, 16, §11), Hametner–Solymosi arXiv 2609.13972, finite-field Salem sets (Chen; J. Fraser), Burgin et al., Li–Wu–Xiong, Yavicoli 1706.08118, Elsholtz–Hunter–Proske–Sauermann, Conlon–Lim. Not searched: erdosproblems.com (blocked), Ruzsa I/II in full.

## Salem sets and avoidance beat (agent 1)

Scanned every paper citing Liang–Pramanik (14) and Shmerkin (about 56) on Semantic Scholar. **No answer to the irrational-weights question found up to December 2026**; it is restated as open in Pramanik's ICM 2022 survey §4.2.2 and still absent from the November 2026 lecture notes. Few new DIRECT targets: most stated questions in this literature fail a hypothesis in an identifiable way.

| Candidate | Source | Fit | Rating |
| --- | --- | --- | --- |
| Tian–Shang (same as above, found independently) | Bull. Aust. Math. Soc. 2026 | Exact hypothesis match | DIRECT; question UNVERIFIED |
| Salem version of Keleti's theorem for one pattern: a dimension-one Salem set containing no similar copy of a given finite set A, |A| ≥ 3, irrational ratios allowed | Keleti, Anal. PDE 1 (2008); remark in arXiv 2611.17198 §1.2 that the memory construction is hard to adapt to Fourier dimension | Avoiding similar copies of {0, t, 1} is the finite convex list {t, 1−t}; follows from Theorem 2 of `Salem.tex` | DIRECT, as a corollary of an existing target |
| Exact Fourier dimension for intervals of forbidden t (Liang–Pramanik Thm 1.7) | arXiv 2006.10941 | Sandwich between floored window families gives sup dim_F = sup dim_H for all but countably many widths κ | NEAR; a short extension, question not stated by the authors |
| Maximal Fourier dimension of a Sidon set in R; sharpness of 1/2 | Cruz, arXiv 2411.06302, Question 1 | Signed coefficients, exact pattern with no finite capture; discrete Sidon bound N^{1/2} caps any digit transfer at 1/2 although Hausdorff dimension 1 is possible (Keleti) | NO; a boundary example where the two suprema plausibly differ |
| Countable subfamilies avoidable at full dimension | Pramanik ICM survey §4.2.1 | Countable list | NO |
| Two-sided convex equations; x₃ − x₁ = (x₂ − x₁)² | Liang–Pramanik §1.1.2 | Signed / not scale-invariant | NO |

Possible avenue noted: new deterministic Salem constructions (Lai–Shi–Xie, arXiv 2609.22772, September 2026) combined with shift-safe digit selection might give explicit, non-random Salem avoiders.

## Running summary after two of four beats

- **Direct consequences found:** (1) Salem set and integer count for Tian–Shang's finite rational approximate-zero problem; (2) a Salem version of Keleti's single-pattern theorem. Both are corollaries of what `Salem.tex` already proves, not new reach.
- **Near:** exact Fourier dimension for intervals of forbidden weights (needs a sandwich argument).
- **Boundaries, all consistent with the principle:** countable lists; two-sided/Sidon equations (cap 1/2); positive characteristic (cap-set bound); no width floor (the seven-window example).
- **Reading:** in dimension one, for one-sided convex linear patterns, the principle looks close to the complete answer: wherever the hypotheses hold the two suprema agree, and at each named boundary there is a known obstruction. It is a sharp theorem about one class, not yet a tool that reaches outside it.

## Adjacent harmonic analysis beat (agent 4): few hits

Independently reached the same three items (Tian–Shang DIRECT but unverified; Liang–Pramanik interval families NEAR for two variables, needing a degenerate-shape extension for three or more; Cruz's Sidon question NO). New boundary noted: Shmerkin's own remark that it is unclear whether Keleti's dimension-one sets avoiding "rectangles" x, x+r, y, y+r can be made Salem is the same signed-coefficient obstruction. Restriction-sharpness, Diophantine-approximation and "Fourier decay forces patterns" literatures ask containment or regularity questions, not avoidance: no qualifying targets. Consistency check: the positive-characteristic analogue predicts Salem 3-AP-free sets at the cap-set exponent, compatible with R. Fraser's theorem.

**Remaining beat (approximate/blurred patterns): pending.**
