---
type: Research Note
title: Study 025 · Which proof survives a change of alphabet?
generated:
  by: openai/codex
  at: '2026-12-15T00:43:33.000Z'
superbee_updated_by: openai/codex
---
# Study 025 · Which proof survives a change of alphabet?

[Study](../study-025.md) · [Feasibility sketch](architecture.md) · [Precision](precision.md) · [Independent review](referee.md) · [Architecture](../architecture.md)

**15 December 2026 · Handoff.** The original modules below compiled individually in Lean 4.19 before the cloud disconnect. The printed checks reported only propext, Classical.choice and Quot.sound. The reconstructed sources require a fresh build and replay to check the recovered text. See the study record for the final verification status.

## A closed-cell invariant for any number of inputs

The state is one Level, with N occupied integer labels in [0,P). In `Paired.lean` put A=Σ|wᵢ| for a real weight vector on h positions. A candidate Mask in base M has K digits. `PairedSafe` compares two ordered h-tuples of digits after arbitrary rotations. Within a coordinate the two digits receive the same rotation. Different coordinates may receive unrelated rotations. A weighted reading difference of magnitude ≤A must imply equality of the two digit tuples.

The earlier three-point endpoint analysis cannot justify a stronger all-label condition here. Two cells may hold two pairs with arbitrarily small changes that preserve the sum. Instead, `paired_step` uses a child difference vector M·p+r, where p is the parent difference. Each |rᵢ|≤M−1, so a child gap ≤A forces the weighted parent gap ≤A. The inductive invariant forces corresponding parents to match. Only now do the two shifts in each coordinate coincide. The mask rule then forces the digits to match.

At the limit, `paired_limit` allows a fresh choice of any containing closed cell at each depth. Equal readings imply a label gap ≤A by scaling. Thus the matching coordinates are at distance ≤1/P at every depth. Ambiguous endpoints need no branch uniqueness lemma. `paired_tower_levels` reuses `measure_tower` once on the scheduled sequence. The same probability measure works for every strictly subcritical Fourier power. No terminal power estimate follows from this quantifier.

The finite upper inequality is strict. `paired_strict` proves K^h<M. Shift the readings by their minimum and divide by A. The span lies in [0,M−1]. Use [0,1], (1,2], …, (M−2,M−1] as M−1 bins. Two readings in one bin are forbidden. A=0 permits only one tuple by direct comparison. Thus no fixed safe mask reaches 1/h, even though the growing family can. `reading_span` supplies the weighted diameter estimate also used in padding.

## Choosing the scale before the length

For 0<d<1/h, `receiver_rate` in `ReceiverRate.lean` first chooses k≥2 with k>(4k)^(hd). WordProjection can incur an arbitrarily large finite dilation L depending on this k and the weights. ReceiverPad adds a factor R. Only then choose n so

    (R L k (4k)^(hn))^d < k^n ≤ (R L k (4k)^(hn))^(1/h).

The first inequality follows by raising the fixed gain k/(4k)^(hd)>1 to the power n. This order permits extremely poor separation as k grows. No Diophantine bound uniform in k is used. The arithmetic proof is isolated from the shift and probability modules.

## A finite, nonnegative Fourier test

For `receiver_peak` in `ReceiverPeak.lean`, write e(t)=exp(−2πit). On a compact carrier with unique readings choose a>0 so |a L(x−u)|<1 for every pair. A phase z=e(a L(x−u)) can equal one only on the diagonal x=u. Fix a coordinate l and an integer modulation T. The real part of b=e(a wₗ T(xₗ−uₗ)) equals one on that diagonal. On the compact region Re b≤1/2, continuity gives a uniform δ>0 with |z−1|≥δ. Consequently

    (Re b − 1/2) |Σ_{j<N} z^j|² ≥ −N/4

for every pair as soon as N>6(2/δ)². Off the bad region the left side is nonnegative. On the bad region it is bounded below by −(3/2)(2/δ)² by the finite geometric identity. The scale a is fixed before T. Choosing T after N would not prove the same uniform contradiction. The implementation factors the finite product across arbitrary h inputs directly. The earlier two-input implementation is superseded.

## Why restricting a measure works

A restriction can increase individual Fourier coefficients. `restricted_fejer` in `ReceiverRestrict.lean` proves an inequality for the whole finite window. For finite measures ν≤μ, every real spacing b and every pair h,N of natural numbers, the sum over i,j<N of |ν̂(b(i−j))|^(2h) is at most the corresponding sum for μ.

Start with the nonnegative squared geometric sum at any translation. If two trigonometric polynomials are ordered and nonnegative pointwise, translating both by s·y then integrating the first against ν and the second against μ preserves that order. A pair of steps at s=−1,+1 multiplies each coefficient by the squared transform at its own frequency. Repeat h times and set the translation to zero. This proof uses no regular conditional probabilities.

The row-counting lemma in `ReceiverRows` transfers summability to the smaller measure. `ReceiverSubmeasure` chooses and normalizes a positive compact subset of a positive Borel set. Together `restrict_powers` gives one compactly carried probability retaining summability at **every** nonzero spacing. It asserts no pointwise power bound for that restriction. The pointwise peak proof concerns ordered collisions and allows repeats. The stronger all-distinct conclusion has a separate argument in the [review](referee.md).

## Independent triple check

For the (1,2,5) example, the ten supplied triples in F₅³ gave 100 distinct outputs x+2y. With two levels of the three base-five lanes plus a base-eleven index lane, direct integer enumeration gave 1,000,000 distinct weighted outputs. Using four binary index lanes gave the same result. A decimal index lane passed at one level but gave only 990,800 outputs at two. Without invertibility of 5 in the index radix the third symbol is unknown when its carry reaches the next position. This check validates a specific finite example. The exponent follows from a separate arbitrary-length proof.
