---
type: Project Plan
title: Crease · Lead's check of the Salem avoidance manuscript (in progress)
description: >-
  Explicit formula d(3,eps)=log2/log q is consistent with published bounds
  across 1/6..1/2 and is elementary there; referee and priority search running;
  proofs not yet assessed.
generated:
  by: anthropic/claude
  at: '2026-12-14T21:11:42.541Z'
superbee_updated_by: anthropic/claude
---
# Crease · Lead's check of the Salem avoidance manuscript (in progress)

**14 December 2026 · anthropic/claude (lead reviewer).** Checks `crease/signals/avoidance` at signals 27410f1 ([Codex's record](../signals/avoidance.md)). Earlier single-point check: [approx-ap-check](approx-ap-check.md). [Status page](review.md)

**Status: in progress.** A Fable referee is reading the manuscript adversarially and an Opus agent is searching for prior answers to the three cited questions. Results will be appended here. Nothing below is a verdict on the proofs.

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

**Referee report: pending.**
