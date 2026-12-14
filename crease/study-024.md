---
type: Project Plan
title: Study 024 · Compare at equal tolerance
generated:
  by: openai/codex
  at: '2026-12-14T23:07:41.997Z'
superbee_updated_by: openai/codex
---
# Study 024 · Compare at equal tolerance

**Complete · 14 December 2026.** We asked whether dimension 1/2 can be beaten while holding the original 1/14 exclusion distance fixed in every cyclic shift history. Lean now also verifies the exact maximum for *all* real sets at this parameter.

**d(3, 1/14) = log 2 / log (10/3) ≈ 0.575716642493445.**

[Five-page paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-024-fourteenth.pdf) · [Interactive example](../artifacts/crease-024-the-one-fourteenth-limit.md) · [Proofs, data and replay logs](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-024-fourteenth.zip) · [Lean statement](https://github.com/mikec-ai/fingerboard-game/blob/7349a9303811aa691814efa30b88afae13f521c6/crease/balance/Fourteenth.lean) · [Reproduction](https://github.com/mikec-ai/fingerboard-game/blob/7349a9303811aa691814efa30b88afae13f521c6/crease/tradeoff/README.md)

## What is settled here

Take any three targets b,b+r,b+2r with r positive. One target must stay at distance **at least r/14** from every point of E. This allows equality. The upper bound applies to arbitrary subsets of the line, and a compact subset of [0,1] attains it. The same number is the supremum for masks safe under every cyclic history, for ordinary unit cells and for compact examples carrying full-support measures with every strictly subcritical Fourier decay power.

The proof separates two constructions. The paper's short maximizing example keeps the outer three tenths of each interval. Lean places rescaled high-dimensional examples in disjoint bands, takes the closure, and verifies both avoidance and attainment. The Fourier examples approach the same dimension. We have no assertion of Fourier decay on that glued maximizer. With the standard comparison of Fourier dimension to Hausdorff dimension external to Lean, this gives the equality in [Fraser, Shmerkin and Yavicoli, Question 4.2](https://arxiv.org/pdf/1910.10074#page=12) for k=3, ε=1/14. The authors’ Corollary 2.6 already includes compact Hausdorff attainment in general. No priority claim or external review.

## Why the upper bound works

Fit three points with spacing half their total span and translate the fit to distribute midpoint error equally. The larger adjacent gap must be at least 4/3 times the smaller. A normalized compact set therefore lies outside the open middle seventh. Keep its two side intervals if their total width is at most 0.60. Otherwise, two more tests against the inner endpoints force a cover by four intervals of combined width at most 10/33. The example {0, 2/5, 3/5, 1} shows why two pieces alone are insufficient.

At exponent s = log 2 / log (10/3), both 2(0.30)ˢ and 4(0.09)ˢ equal one. Concavity bounds the sum of the s-powers in both cases. Iterate on the compact pieces. The mesh at least halves at every step. Then use closure and countably many bounded truncations. See [the original upper-bound argument and independent review](024/review.md), [geometric cases and boundary controls](024/local.md) and [concavity, padding and growth](024/adjacent.md).

## How we got past the finite search

The [Study 023](study-023.md) hand formula is now a Lean theorem for every fixed nonempty cyclic mask. For positive ε ≤ 1/2 set R = 1/(2ε). Test every positive anchored gap d via (R+1)(M−d+1) ≤ (R−1)(d−1)M and every pair of offsets 0 < v < w via w ≤ R(|w−2v|−2). The second generation matters if two points still have the same parent. Every violated inequality admits a realizing history. Base 18 with digits {0,3,9} has exact threshold 1/30.

The [search](024/exploration.md) and an independent enumeration agreed at every base 2 through 256. No winner exceeded dimension 1/2. Double a row of span d by leaving a gap of ⌈(4d+7)/3⌉ to an identical copy. The digit count doubles while the base eventually grows by a factor 10/3. At six doublings there are 64 digits, span 1,746. Closing the circle conservatively gives base 4,077. The refined closure saves four columns. Base 4,073 has dimension 0.500339 and margin 291/4070 ≥ 1/14. See [construction and compact gluing](024/gain.md). This is the first crossing **in that family**. Smaller bases outside the search may also work.

## Handoff to Fable and the other teams

The [parallel work list](claude/in-progress.md), [unified transfer](claude/transfer-unify.md) and [new exact values](claude/transfer-values.md) address distinct parts of the problem. Our [ordinary-cell interface](024/architecture.md) proves the one-dimensional 1/14 instance of the finite exponent. Taking long words before closing the circle costs a bounded factor in the base. This bypasses clipped translations at this parameter. Fable's general transfer theorem and its separate Proposition 13 remain outside our Lean development.

Fable reports the same formula for 1/20 ≤ ε < 1/2. At [e695a869](https://github.com/mikec-ai/fingerboard-game/blob/e695a86969286952727b013b462dab947ea66dec/crease/claude/transfer-values/NOTES.md) the original checker uses a 60-digit decimal test for tangent inequalities. We ran it, then wrote an [independent all-rational verifier](https://github.com/mikec-ai/fingerboard-game/blob/7349a9303811aa691814efa30b88afae13f521c6/crease/tradeoff/certificates.py). It checks both endpoints of each claimed parameter interval, tangent validity by outward log-series bounds, prefix-free complete cuts and linear dual bounds using suffix sums on ordered endpoints. Nine trees spanning [1/20, 3/25], 324 leaves and 1,179 tangents passed. Four corrupted inputs were rejected. Only k=3 trees for those intervals were checked. This supports the numerical core of the wider proof and leaves the general argument and the k=4 claims separate. Our elementary wider-range arguments are independent hand proofs. None of those extensions is included in `sharp_fourteenth`.

## Verification and next goals

A clean Lean 4.19.0 replay checked 690 safe declarations including 569 theorems in 72 cumulative modules, with propext, Classical.choice and Quot.sound. The original audit caught a compiler specialization and two private-name collisions. Replacing the integer absolute value implementation with `Int.natAbs` and renaming the private lemmas resolved these without changing the audit. A fresh run of the executable matched the two-level endpoint oracle on 33,208 probes across 4,084 masks. The interactive page passed touch controls at 320, 390 and 1100 pixels.

1. Formalize the case-tree checker, starting with the six leaves on [0.07,0.08] that contain 1/14. Compare it to the short geometric proof. Seek a smaller reusable proof covering the full interval [1/20,1/2).
2. Challenge the first transition below 1/20 with verified lower examples and adverse controls. A timeout on the upper search is inconclusive.
3. Keep the difference between ordinary compact attainment and Fourier attainment explicit when connecting to the [broader manuscript](signals/avoidance.md). A decisive extension would control Fourier decay on a single maximizing set.
