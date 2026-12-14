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
  at: '2026-12-14T21:52:41.410Z'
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

**Other beats: pending.**
