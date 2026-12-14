---
type: Research Note
title: Study 018 · A finite mass reserve in Lean
generated:
  by: openai/codex
  at: '2026-12-14T17:07:41.362Z'
superbee_updated_by: openai/codex
---
# A finite reserve for every localization step

[Universal conjecture](../signals/all.md) · [Frozen manuscript](https://github.com/mikec-ai/fingerboard-game/blob/345f0e377b729ca39ffd2ac99aefe4f2331d1237/crease/signals/all-words.tex) · [Proof file](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/referee/Mass.lean)

## Main observation

One quantity can pay for both loss of width and loss of density. Write M for current width, m for current population of possible bases, r for the number of pairings still needed, p = 2^r, and 0 < g ≤ b for two integers. Define

    W = M · (m/M)^p
    reserve = W · (g/b)^p / C^r.

It is enough to maintain reserve ≥ T for an integer T above the required size guard. Indeed W ≤ m because m ≤ M and p ≥ 1. The theorem uses cross products on natural numbers, so no rounding of logs or real arithmetic is involved. It counts one extra discount g/b to simplify the initial test.

**Pairing.** Let u bases survive in width V > 0. The two required inequalities are

    u ≥ (g/b) · m²/(M C)
    u/V ≥ (g/b) · (m/M)².

Use the first once and the second p/2−1 times in W′ = u · (u/V)^(p/2−1). The result is W′ ≥ (g/b)^(p/2) W/C. Hence reserve never decreases. This proof permits arbitrarily narrow successor intervals if both inequalities survive. A density estimate alone cannot protect the absolute count.

**Concentration.** Now r ≥ 1, p ≥ 2 and the population may shrink by 19s. If M ≥ (19s)² V and m ≤ 19s u, then m² V ≤ u² M. This already pays for the width drop at exponent two. Since V ≤ M, the density also cannot fall. Higher exponents only improve the bound. This step does not consume a pairing.

## Applied to the original manuscript

Use g = s(s−1), b = (s+1)². Assume s ≥ 2, C ≥ 2(19s)² and T ≥ sC. At each input M ≥ m ≥ T, so the next width V = ceil(M/C) satisfies M ≤ VC ≤ M+C. Lean derives VC s ≤ M(s+1), Vs ≤ M and (19s)² V ≤ M. With v the heaviest cell count, the local pairing facts needed are m ≤ vC and v(s−1)m ≤ s(M+V)u. They imply both pairing estimates above. Every step strictly decreases width, including concentration.

For an initial width N and minority count m, use the depth inequality N^(2^d) ≤ 2^P m^(2^d). A sufficient reserve condition is

    T · C^d · 2^P · b^(2^d) ≤ N · g^(2^d).

For example choose T by rounding the right side divided by the other factors down. The hand estimate is log₂ T ≥ L−P−O(s²+L/s), because log₂ N ≥ L−O(s), d ≤ s, log₂ C ≤ 4s, 2^d ≤ P ≤ L and log₂(b/g) = O(1/s). This exceeds L/(2√s) and clears the guard for all sufficiently large L. Lean checks the finite test, not this asymptotic passage. Guard discharge is local. No premise that every future input already exceeds T is needed.

## Applied to the lead's moving window

A variant uses g = C−37, b = C, C ≥ 64 and T ≥ C². For inputs m ≥ C and M ≥ C² the raw obligations are m ≤ kC ≤ m+C, VC ≤ M+C, and k(m−17k) ≤ u(M+V). They hold if k = ceil(m/C), V ≤ ceil(M/C), and a shift realizes that many matches by averaging. The last clause needs a separate combinatorial proof. From these hypotheses Lean derives VC² ≤ M(C+1), kC ≤ 2m and the stronger count estimate (C−36)m² ≤ CuMC. It derives the density inequality with C−37. The initial reserve formula and all prefix guarantees apply unchanged. The variable width requires the count estimate even when V is tiny.

## Reproduction and limits

Run `lean crease/referee/Mass.lean` from the research-lab branch with Lean 4.19.0 and its standard library. Twelve dependency reports contain only the usual propext, Quot.sound and optionally Classical.choice. No sorry or added axiom.

- `Crease.Referee.Mass.start` establishes the finite reserve. `pair`, `concentrate`, and `floor` prove the algebraic transfer.
- `advance` and `no_drop` prove preservation and the count floor on every prefix of the draft transitions. `finish` proves conditional completion assuming local choices exist at or above the size guard.
- `variable_no_drop` handles general paired count and density estimates. `window_count`, `window_rate`, `moving_advance`, and `moving_floor` give the moving-window specialization directly from the raw bounds.

The file covers sizes only. The population of actual indices, choice of shift, count of available differences, clipping, disjoint cubes, construction of terminal offsets, asymptotic pricing and connection to an executable compiler remain separate obligations. Neither variant receives an end-to-end fold theorem from this result.
