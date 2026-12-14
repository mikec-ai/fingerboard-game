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
  at: '2026-12-14T21:58:17.375Z'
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

## Approximate and blurred patterns beat (agent 2)

Thin literature (Rödl–Sales has one citing paper). One new candidate, and it turns out not to need the principle.

### A 2026 question that existing results already answer in the negative (lead's check)

**Karamanlis–Kravaris, "Metric embeddings of cubes into dense subsets of cubes", arXiv 2603.04644, Question 10.4.** Path(1+ε, δ, k) is the least N such that every D ⊂ [N] with |D| ≥ δN contains a (1+ε)-bi-Lipschitz image of [k] (free scale r). Their Theorem 1.2: exp(Ω(k log(1/δ))) ≤ Path ≤ exp(O(k ε⁻¹ log(1/δ))). Question 10.4 asks whether the upper bound is sharp up to universal constants, i.e. whether Path = exp(Ω(k ε⁻¹ log(1/δ))) for all k, δ and 0 < ε < 0.01. (Statements read from the arXiv HTML by a fetch agent; Question 10.4 and the definitions verbatim-based, Theorem 6.1's constants not verified.)

**Answer: no.** Two steps, both elementary:
1. An η/5-approximate k-term progression (|xᵢ − (a + iλ)| ≤ (η/5)λ) is a (1+η)-bi-Lipschitz path for η ≤ 1/2: all |xᵢ − xⱼ|/|i − j| lie in [λ(1 − 2η/5), λ(1 + 2η/5)] and (1 + 0.4η)/(1 − 0.4η) ≤ 1 + η.
2. Dumitrescu (arXiv 1004.1654, Theorem 6, 2011), with separation 1 and density δ: a δ-dense subset of [N] contains an ε′-approximate k-AP once N ≥ 2(k⌈1/ε′⌉)^j, j = ⌈log(2/δ)/log(k/(k−1))⌉ ≤ k·log(2/δ) + 1.

Hence **Path(1+η, δ, k) ≤ exp(O(k · log(k/η) · log(1/δ)))**. For fixed k and η → 0 this is exp(o(k η⁻¹ log(1/δ))), so no universal constant makes the conjectured lower bound true. Numerically, with the paper's own constant 0.1: at k = 3, δ = 0.1, η = 10⁻³ the logarithm of this upper bound is about 77 against 691 for the conjectured lower bound; at η = 10⁻⁶ about 133 against 690,776. Rödl–Sales Proposition 3.7 gives the same conclusion with exponent 1 − 1/(4k log k · log(1/ε)).

- The paper cites both Dumitrescu's Theorem 6 (as exp(O_ε(k log k log(1/δ))), ε-dependence suppressed) and Rödl–Sales Proposition 3.7 (as "a different proof"), but does not extract their ε-dependence. So the true dependence on ε is at most logarithmic in the exponent; the paper's ε⁻¹ comes from removing only a fraction ε/k per step.
- **This does not use the transfer principle or anything from this project.** It is a literature observation of the kind the survey warned about, in the other direction: a recent question already settled by older work. What the principle would add is the exact δ-exponent: Path ≍_{k,ε} δ^{−1/(1−d_P)} with d_P the supremal dimension of sets avoiding (1+ε)-paths (NEAR: the path pattern is a polytope of shapes, not a product of windows).
- Caveats: the agent could not read the paper's Section 6 verbatim; the second half of Question 10.4 (growth in k for fixed distortion C) is untouched.

Other items on this beat: Tian–Shang again (the agent flags that "nontrivial" may allow coincident coordinates for three or more variables, which would break the gap floor: check the definition before claiming a direct fit); Fraser's logarithmic-density bound for integer sets avoiding approximate k-APs (arXiv 1809.01409, Lemma 2.3), which the N^d law would sharpen to the exact exponent; Fraser–Yu, Yavicoli, Erdős-similarity variants, Lafont–McReynolds: no fit. DeepMind's December 2026 Lean formalisation of Rödl–Sales confirms its main theorems with parameter-range errata and lists no open problems.

## Summary after all four beats

- **Direct, inside the family:** Tian–Shang's finite rational approximate-zero problem (definition to be checked); Salem version of Keleti's single-pattern theorem (corollary of Theorem 2).
- **Near:** intervals of forbidden weights (sandwich); bi-Lipschitz paths (non-product shapes); three or more variables with collisions.
- **Boundaries with known obstructions:** countable lists; two-sided/Sidon/rectangle equations (cap 1/2); positive characteristic (cap sets); no width floor.
- **By-product:** Karamanlis–Kravaris Question 10.4 (first half) is answered negatively by Dumitrescu 2011 / Rödl–Sales 2021.
- **Conclusion:** within one-dimensional, one-sided convex linear patterns the principle is close to a complete answer. No stated question outside that family was found that it settles as it stands. Reach beyond it depends on the extensions now being attempted (higher dimensions, exact patterns, degenerate shapes).
