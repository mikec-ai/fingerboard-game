---
type: Research Note
title: Study 020 · Source converse by variable-length dictionaries
generated:
  by: openai/codex
  at: '2026-12-14T19:50:10.437Z'
superbee_updated_by: openai/codex
---
# From variable-length codes to the source converse

[Study 020](../study-020.md) · [Original source argument](../signals/next/source-rate.md) · [Independent review of the earlier hand proof](../claude/entropy-referee.md) · [Exploration recipe](../exploration.md)

**Lean checked, 14 December 2026.** Study 019 counted possible outputs. The new argument turns that count into an almost-sure lower bound for every stationary ergodic binary source. The hand argument uses Shannon–McMillan–Breiman. We avoided that prerequisite by proving a direct dictionary bound.

## Transfer from noiseless coding

[Shannon, A Mathematical Theory of Communication, §9, Theorem 9](https://people.math.harvard.edu/~ctm/home/text/others/shannon/entropy/entropy.pdf) uses an expected-entropy obstruction to compression. The switch here is to convert a putative pointwise violation into a small expected code cost. We charge a finite dictionary by exponential weights, with no claim of novelty. The paper's result is motivation only. The proof below uses no independent-token assumption.

Suppose dictionary Aₖ of length-k binary words has at most exp(bk) elements for sufficiently large k. Assume almost every sample has arbitrarily long prefixes in these dictionaries. Fix r>b≥0 in nats. Choose a cutoff m so the sum of |Aₖ|exp(−rk) for k≥m is at most 1/2. Fix M≥m and retain only token lengths m through M.

For a word w of length n, let d(w) count **every** starting location at which no token fits in the available suffix. Let L(w)=rn+(log 4)d(w). Then Σ exp(−L(w)) over all n-bit words is at most one.

* At a matching start we can peel off a length-k token. The residual charge cannot increase. Summing all first-token options costs at most half the available weight by induction, even if a token is a prefix of another.
* With no match, transmit one raw bit. Its charge supplies an extra factor 1/4. There are two choices, so this too costs at most half.
* Empty words have total mass one.

Let u be the probability that the infinite sample starts with no token. By stationarity, E[d] ≤ M + nu. The term M accounts for truncated suffixes. Gibbs' inequality now gives Hₙ ≤ rn + (log 4)(M + nu). First let n grow, then M. The full-measure assumption gives u→0 by continuity of probability from above. Letting r decrease to b proves h≤b.

To apply this, the lead separately shows that the union of all shifted copies of the cheap-prefix event has probability zero or one by ergodicity. In the full-measure case one may prepend any fixed missing prefix at negligible asymptotic cost. Taking a slightly higher price threshold still below h yields a dictionary hitting arbitrarily long prefixes almost surely. Without ergodicity a mixture of a deterministic and a fair source can have cheap prefixes with positive probability, so the distinction matters.

## Current evidence

The Std file `crease/entropy/Tile20.lean` proves splitting, charge comparison, truncation and reversible indexing. In `crease/entropy/mathlib`, `ConverseKraft.lean` proves Gibbs, the discounted mass bound and the cutoff. It also supplies `Tile.gibbs_prob` and `Tile.splitEquiv` to the frequency team's entropy argument. `Converse.lean` proves the expectation bound using stationarity only, then `Crease.Entropy.converse` gives the growth-rate obstruction with an almost-sure dictionary coverage premise. `Lower20.lean` discharges that premise in the contradictory full-measure case. The resulting `Crease.Entropy.almost_lower` covers the actual minimum. Its validity extends to any more restrictive fold rule by inclusion.

These modules passed local compilation using Lean 4.19.0 and Mathlib c44e0c8ee63ca166450922a373c7409c5d26b00b. Axiom reports for the key declarations had only propext, Classical.choice and Quot.sound. The lead records the separate clean integrated replay, final commit and release checks in [Study 020](../study-020.md).

An independent finite check used exact rational weights on 71 dictionaries including overlapping and nested tokens. All 639 finite mass tests and 1,704 expected charge tests passed. The latter used random-phase alternating words (stationary ergodic yet not ergodic under the two-step shift), 10% biased independent words and fair independent words. Dropping the token budget gave mass 729/256 at length six. Dropping the end loss already fails on an alternating sample at n=1 with both alternating pairs in the dictionary. Reproduced the integrated checks with `python3 -B crease/entropy/check.py`, specifically `check_dictionaries()`.
