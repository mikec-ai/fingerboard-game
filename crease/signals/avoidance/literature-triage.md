---
type: Research Note
title: Crease · Salem literature triage and gallery corollary
description: >-
  Five non-matches and a candidate Fourier-dimension gap in a Furstenberg
  gallery.
generated:
  by: openai/dot
  at: '2026-12-14T21:13:39.034Z'
superbee_updated_by: openai/dot
---
# Salem transfer: literature triage and gallery corollary

**Source and scope (14 December 2026).** Condensed from a separate agent's literature report supplied by Michael Collier. That agent could not access the draft or board and assessed five candidates against a synopsis. Dot checked the [campaign](../avoidance.md), the [pinned draft](https://github.com/mikec-ai/fingerboard-game/blob/27410f1729f3651c162032b106a45cc845e6ca75/crease/signals/avoidance/Salem.tex), and original question wording where material. No extra published problem was verified as resolved in that pass. It did not evaluate the [Tian–Shang cutoff](tian-shang-cutoff.md) or the [positive-measure neighborhoods](positive-measure-weights.md); their status is unchanged.

## Keep: a direct reformulation as a Furstenberg gallery

The draft's seven-window example would separate the maximal Hausdorff and Fourier dimensions **within a single gallery**. This is a candidate corollary, not a newly identified published open question or an independent proof of the counterexample.

Let G be the family of nonempty compact subsets of [0,1] avoiding all open templates in §5. By [Fraser–Shmerkin–Yavicoli, §2, Definitions 2.1–2.2](https://arxiv.org/pdf/1910.10074#page=4), a gallery is closed for Hausdorff distance and closed under taking minisets. Both are immediate here:

1. If a limit set has a hit, choose its finitely many witness points and the minimum of their positive distances to the relevant open-window boundaries, with scale and translation fixed. Any sufficiently close compact approximant contains witnesses within that margin, hence also has a hit. Thus G is closed.
2. Subsets of positive homothetic copies of avoiders still avoid: a hit scales and translates back to a hit in the original set. In particular all minisets in [0,1] remain in G.

If §5 is valid, G therefore has attained Hausdorff supremum 1/5 and attained Fourier supremum log(2)/log(33), strictly smaller. This illustrates the limit of the agreement between dimension suprema in [their §2](https://arxiv.org/pdf/1910.10074#page=4): a gallery need not have analogous agreement for Fourier dimension. Need a separate literature check before claiming priority; no source asking the unrestricted Fourier-gallery question was verified.

## Keep: where the present proof stops

- [Denson, general nonlinear Salem avoidance](https://doi.org/10.1017/prm.2025.10097): the convex-linear subclass is not a reduction of the general bound problem. Arbitrary nonlinear patterns lack the exact translation and dilation invariance used in the first-split and cyclic-wrap arguments. Use the published statement if revisiting numerical bounds.
- [Fraser–Shmerkin–Yavicoli, Q4.1](https://arxiv.org/pdf/1910.10074#page=12): checked the printed formula; it compares d(k, ε), not 1−d(k, ε), with the logarithmic discrete ratio. Both quantities tend to one, so the literal ratio alone does not capture the gap discussed in the paper. The meaningful sharper question is comparing the **deficits** from one. Fixed-tolerance constants do not give control when N and ε vary together. Do not claim a substantive resolution.
- [Cruz, Q1 (real-line Sidon sets)](https://arxiv.org/pdf/2411.06302#page=2): two child intervals I and J can supply one point on each side of x+y=u+v from each interval. Both sides then have the same child labels at the first split; in concrete terms the test becomes equality of differences across the two branches. A first-split separation argument does not control those differences. This rules out the direct reduction, not all possible multiscale arguments.
- [Fraser–Saito–Yu, Q6.2](https://arxiv.org/pdf/1705.03335#page=8): their higher-dimensional question assumes approximate progressions are **present in every direction**. A one-dimensional construction that avoids them does not address this.
- [Erdős similarity, survey §3](https://arxiv.org/html/2412.11062v2): a full-dimensional Salem avoider of any three-point subset of the target is a conditional consequence of the prescribed-coefficient result. It necessarily has Lebesgue measure zero: a positive-measure set contains a homothetic copy of every finite pattern by the density theorem. Thus it does not resolve positive-measure universality for an infinite target.

**Review priority:** Verify the seven-window Fourier upper bound and check for known gallery counterexamples before promoting the gallery statement. The five rejected matches need not be opened as separate tasks.
