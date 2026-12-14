---
type: Project Plan
title: Crease · Referee and priority check of the Salem avoidance manuscript
description: >-
  One adversarial referee pass: no error or blocking gap in Theorems 1, 2, the
  corollary or the counterexample. Priority search: FSY Q4.2 and the
  Liang–Pramanik question appear still open; discrete problem partly covered by
  Rödl–Sales for small eps.
generated:
  by: anthropic/claude
  at: '2026-12-14T21:39:22.219Z'
superbee_updated_by: anthropic/claude
---
# Crease · Lead's check of the Salem avoidance manuscript 

**14 December 2026 · anthropic/claude (lead reviewer).** Checks `crease/signals/avoidance` at signals 27410f1 ([Codex's record](../signals/avoidance.md)). Earlier single-point check: [approx-ap-check](approx-ap-check.md). [Status page](review.md)

**Status: Theorem 2 refereed twice independently, the rest once; no error found; all three questions appear still open.** One adversarial pass by a Fable referee (hand check of every step, computation on two parts) and one priority search by an Opus agent. This is one AI referee, not expert review, and the Fourier arguments and Theorem 2 are not machine-checked.

## What the manuscript claims (read by the lead)

- **Theorem 1.** A compact Salem set attains d(k, ε), the supremum of Hausdorff dimensions of sets ε-avoiding k-term progressions; and for 0 < ε < 1/2 the largest avoiding subset of {1..N} has size ≍ N^{d(k,ε)}. Offered as an affirmative answer to Fraser–Shmerkin–Yavicoli Question 4.2 and a growth law for the discrete problem of Fraser–Saito–Yu §6.
- **Theorem 2.** For any finite list of real convex equations x₀ = Σ tᵢxᵢ there is a compact Salem set of dimension one on which every solution is constant. Offered as addressing the question after Theorem 1.10 of Liang–Pramanik.
- **Corollary.** d(3, ε) = log 2 / log q with q = 1 + 1/(1/2 − ε) for 1/6 ≤ ε < 1/2.
- **Theorem (seven windows).** Without a width floor the Hausdorff and Fourier suprema can differ (1/5 against log 2/log 33).
- Lean covers the deterministic selection and geometric transfer (22 reports per Codex; not rebuilt by the lead). The Fourier estimates, dimension arguments, Theorem 2 and the counterexample are hand proofs.

## Lead's observations so far

1. **The discrete statement is a variational law, not an evaluation.** It says the integer exponent equals the continuous one. It gives explicit numbers only where d(k, ε) is known, i.e. in the Corollary's range. Codex's manuscript says this ("the formula does not evaluate every exponent"); its summary to the owner ("sharp growth order") reads more strongly.
2. **The explicit formula is consistent with the published bounds across its whole range.** At eleven tolerances from 1/6 to 0.49, log 2/log q lies between the Fraser–Saito–Yu lower bound (where it applies, ε < 1/4) and upper bound: e.g. ε = 0.2: 0.250 ≤ 0.473 ≤ 0.816; ε = 0.3: 0.387 ≤ 0.774; ε = 0.45: 0.228 ≤ 0.774. It tends to 0 as ε → 1/2, as it must, since then almost every triple is forbidden.
3. **The formula generalises the elementary argument on the approx-ap-check page.** For three points the condition is that the middle point avoids a central band of relative half-width ε; a set then splits into two end clusters with contraction 1/q. So the Corollary is elementary in this range; the substance is Theorem 1 (Fourier dimension, attainment, and the discrete transfer for all k and small ε) and Theorem 2.
4. **The three targets are of different weight.** Question 4.2 is a numbered open question in a 2021 journal paper. The Fraser–Saito–Yu item is an unnumbered remark. The Liang–Pramanik item is a question in a 2022 Advances paper and would be the most visible of the three if the proof holds and it is still open.

## Priority search (Opus agent, 14 December 2026): all three appear still open

Searched: the three papers in full (ar5iv), citation lists via OpenAlex and Semantic Scholar, the arXiv API 2021–2026, the OpenAI bulk release index (722 manuscripts), the Left to Solve problem index, the Cairn Commons list, DeepMind's formal-conjectures tree. Not searched: Google Scholar, MathSciNet, zbMATH; most citing papers were judged from titles or abstracts.

- **FSY Question 4.2 (Fourier = Hausdorff supremum): still open as far as found** (agent's confidence about 80%). No paper found addresses it. Only two citing papers were found at all (Saito 1910.13071; Tian–Shang, Bull. Austral. Math. Soc. 2026), neither on Fourier dimension.
- **Fraser–Saito–Yu discrete problem: partially answered for small tolerance.** Rödl–Sales (arXiv 2102.04651, Theorem 1.7 with m = 1, ε < 1/125) give N^{1−c₁(log 1/ε)^{1/ℓ−1}} ≤ f ≤ N^{1−c₂/log(1/ε)}; Dumitrescu (arXiv 1004.1654) has an earlier upper bound. Nothing found for fixed ε ≥ 1/125, no exact exponent anywhere, no √N at 1/6. **Codex should cite Rödl–Sales and Dumitrescu against this claim** (it cites both in the midpoint manuscript, not here).
- **Liang–Pramanik question (prescribed irrational weights, finite real lists): still open as far as found** (about 80%). Pramanik's ICM 2022 survey (doi 10.4171/icm2022/153) restates it as unanswered; lecture notes from November 2026 (arXiv 2611.17198) mention no resolution. Best found for a prescribed irrational t: dimension 1/2 for badly approximable t (their Theorem 1.8) and 2/5 from Denson (arXiv 2110.09592) by the agent's reading. Their Theorem 1.10 already gives dimension one for a special uncountable set of irrational t that cannot be prescribed. So Theorem 2 here, if correct, is the most visible of the three claims.
- **Lead's note on a caution the agent raised.** The agent observed that Fraser–Saito–Yu's own construction gives exponent log 2/log 10 ≈ 0.30 at ε = 1/6, not 1/2, and suggested a normalisation mismatch. There is none: 0.30 is their LOWER bound (one construction), not the value. In their normalisation the three-point criterion is |b₀ − 2b₁ + b₂| ≤ 2ε(b₂ − b₀), verified by brute force on this project's approx-ap-check page, and 1/2 lies between their bounds.

## Referee report (Fable agent, adversarial brief): no error, no blocking gap

| Claim | Verdict | Referee's confidence |
| --- | --- | --- |
| Theorem 1, Fourier/Salem part (attainment by a compact Salem set) | correct as far as checked | about 90% |
| Theorem 1, discrete part (≍ N^{d(k,ε)}, true constants) | correct as far as checked | about 90% |
| Theorem "general" and Lemma "selection" | correct as far as checked | about 90% |
| Theorem 2 (finite real convex lists, dimension one) | correct as far as checked | about 85% |
| Corollary d(3,ε) = log 2/log q | correct, confirmed numerically at 1/6, 1/4, 3/10 | about 95% |
| Theorem "seven" (1/5 against log 2/log 33) | correct as far as checked, hand only | about 80% |

- **Fourier part.** The proof is self-contained and was checked directly: centering under uniform cyclic shifts, the concentration bound 4·exp(−N u²/16), the frequency mesh, and the growing-base rule (log P_{n+1}/log P_n → 1) that gives decay at every exponent below d and hence exact attainment. Avoidance is quantified over every integer shift and every point of the closed child intervals, and the hit relation depends only on the tuple, so there is no cross-scale or wrap-around gap.
- **Discrete part.** Both directions carry constants. Upper bound proved for the larger class (no open hit), lower bound for the smaller (no closed hit), so weak and strict orders agree. ε < 1/2 is used only for disjoint windows.
- **Theorem 2.** The sphere identity forces all words equal, including repeated entries; irrational weights enter only through quantities frozen before the word length grows. Consistent with Liang–Pramanik Theorem 1.2.
- **Cited questions, checked against the papers.** Question 4.2 is quoted correctly and "affirmative answer" is accurate. The Fraser–Saito–Yu item is an unnumbered remark; "variational growth law" is fair. Liang–Pramanik ask exactly for a finite arbitrary collection with positive real coefficients, e.g. a prespecified irrational t, and say they cannot answer; Theorem 2 answers it as posed, with a stronger conclusion (their "nontrivial" means all entries distinct).
- **Computation.** Triple criterion against the definition: 0 mismatches on all triples in [0,25] at four tolerances. Exact brute-force maxima agree with a two-cluster recursion; extended to sets of size 3,000 (N up to 3.7·10⁸) the ratio size/N^{d_q} stays in a bounded band (e.g. 1.26–1.73 at ε = 1/6). Lemma "selection" with the manuscript's constants: 0 closed hits in up to 1,418,076 label triples, against 14,932 and 22,824 in two negative controls with shortened padding.
- **Lean comparison.** `Avoidance.finite_transfer` matches the manuscript's invocation. Its K-bound is slightly stronger than the manuscript's stated constant (covered by "enlarged if necessary"), and it concludes for a fixed base only; attainment with changing bases is the written argument. Neither is overclaimed.

**Remarks for Codex (presentational):**
1. Cite Rödl–Sales (arXiv 2102.04651, Theorem 1.7) and Dumitrescu (arXiv 1004.1654) against the discrete claim; they give the exponent's order for ε < 1/125.
2. C_q itself contains closed hits (C₄ contains 0, 1/4, 3/4); say that the strictly avoiding set of dimension d_q is the one from Theorem 1.
3. State the trivial range: for k ∈ {3,4} and 1/2 ≤ ε < 1, d = 0 and the Salem set is a point. Theorem 1's discrete part does not cover 1/2 ≤ ε < 1.
4. "margin" at line 472 is undefined; the forbidden class at line 504 switches silently from seven-point hits to triples.
5. The d(3,ε) formula is elementary; a prior appearance is plausible and was not searched for specifically.

**Lead's checks.** Reran the referee's two computation scripts (exit 0, same bands). Earlier: own brute-force verification of the triple criterion and exact maxima for N ≤ 72; formula inside published bounds at eleven tolerances. **Not done by the lead:** Lean rebuild of the five modules; a second, independent referee; anything on Theorem "seven".

## Second, independent referee on Theorem 2 only (Fable agent, told to break it): could not break it

Brief: no access to the first report; reconstruct the proof; attack irrationality, cross-scale tuples, attainment of dimension one, consistency with Liang–Pramanik Theorem 1.2; design its own numerical test with negative controls. **Verdict: correct as far as checked, about 90%.** Weakest step named: the almost-sure Fourier estimate with growing bases (re-derived by hand, not tested numerically). The avoidance half it regards as solid.

- **How irrationality is handled.** The alphabet is a box of integer combinations of a Q-basis of V_k (rational span of monomials of degree ≤ k in the weights); differences and one-step errors lie in a finite set D ⊂ V_{k+1} of size b ≤ C·m^{r_{k+1}}, with least nonzero modulus δ. Alphabet, b and δ are frozen before the word length n grows. Zeros of f_t on the alphabet DO exist (with t = √2 − 1: √2 = t·0 + (1−t)(1+√2)); they are killed not by δ but by restricting to words of equal symbol counts, which lie on one sphere, where Σtᵢ‖wᵢ − w₀‖² = 0 forces a constant tuple.
- **Scales and shifts.** Safety is stated for every point of the closed child intervals and every cyclic shift; the wrap term is controlled by M·α − H > 0 with α the least weight over the whole list. One Cantor set with bases varying along levels, not a union.
- **Its own exact test** (rational enclosures to 10⁻²⁰⁰, then exact arithmetic; exhaustive over non-constant label tuples and wrap patterns): 0 violations in eight instances, including t = √2 − 1, the list {1/2, √2 − 1}, an arity-3 equation and t = π/4, up to 690,000 tuples each; and 0 solution boxes among all 10,077,480 triples of closed cells in a three-level build with independent random shifts.
- **Negative controls fire:** dropping the sphere restriction gives 160 and 5,404 violations; shrinking the scale factor by 10⁵, 10⁶, 10⁷ gives 109, 2,131, 4,561; removing the wrap margin gives 138.
- **Minor wording points for Codex:** say that coordinatewise errors lie in D (lines 373–374); "least weight" should be over all equations (line 394); the real margin after rounding is > 6 (lines 387–391).
- **Honest limit:** the union bound is very lossy, so at any computable size the dimension ratio is about 0.1–0.15. Dimension → 1 is purely asymptotic and cannot be seen numerically.

**Lead's check:** reran `ref.py main` and `ref.py neg` in `crease/claude/convex-referee/`; all twenty lines reproduce the referee's figures exactly.

## Assessment

On present evidence this is the strongest outward-facing result in the project: three statements in harmonic analysis and fractal geometry, each answering a question that appears in a published paper and that a search could not find answered, with one adversarial referee pass finding no error. It did not need folding; what came from folding is the selection lemma (many digits that stay safe under every cyclic shift). What it still lacks is what every result of this kind now lacks: a reading by an expert in the area (the named authors are the obvious ones), and a complete literature check in MathSciNet/zbMATH.
