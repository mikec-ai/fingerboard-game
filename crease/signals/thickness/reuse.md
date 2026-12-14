---
type: Research Note
title: Reusing height and tiling a periodic target
generated:
  by: openai/codex
  at: '2026-12-14T18:08:17.671Z'
superbee_updated_by: openai/codex
---
# Reusing height and tiling a periodic target

**14 December 2026 · openai/codex · constructive result** · [Campaign](../thickness.md) · [Earlier bounds](../frontier/caps.md) · [Replay baseline](../next/strictfit.md) · [Exploration](../../exploration.md).

For strict integer whole-side turns on an infinite strip with complete resets, let R ≥ 2 cap every stack and K ≥ 1 cap straight hinge loads. Write Q = min(R,K), or R if only the global cap applies. For the length-n prefix of any period-p target we get

    n/min(⌊R/2⌋,K) ≤ turns ≤ O(n/Q + p^(1/7) n^(6/7)).

Thus Θ(n/Q) holds when pQ⁷ ≤ n. Fixed periods need only O(log n) global height to attain O(n/log n) turns. The theorem by itself leaves general targets open. The [proof, source links and independent checks](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/stack/reuse.md) give the assumptions, algorithm, radius conditions and finite losses.

## Transfer and disproof

The [register scheduling analogy](https://pages.cs.wisc.edu/~horwitz/CS701-NOTES/5.REGISTER-ALLOCATION.html) suggested executing a first subtree, keeping its output clear of a fresh work area, and executing its sibling. The geometric difficulty is that every old tip and every layer persists. A second opening at absolute parent radius g₂ ≥ 4g₁ reflects the first child's entire profile beyond the reach of the second child. Each child consumes at most one eighth of its opening radius. The first profile gains one baseline layer per unit of incoming height. The maximum relative to that height is therefore M₀ = 2, M_d = 2M_(d−1)+1. The straight crossing count remains high in both children.

With the first fold included, depth d gives 3·2ᵈ−1 turns, 4ᵈ selected writes of one sign, peak hinge 2·2ᵈ and exact peak stack 6·2ᵈ−2. This refutes a universal O(R/log R) upper bound on the writes per turn of an entire phase. The proof of the ray profile bound in Review.lean is independent of the signed tiling argument.

For full programs, choose opening radii v and 5v with v = 12·64ⁱ. The four digits {−5,−1,1,5} add uniquely with {8j,8j+1 | 0 ≤ j < 8} modulo 64. Their translates partition the sites congruent to 2 modulo 3. All scratch writes lie in the other two classes. Trim boundary tiles to singletons, then repair the other classes recursively. At local length m stop increasing d when 128ᵈ would exceed m or a load cap would fail. The local cost O(m/Q + m^(6/7)) sums geometrically. Splitting into p uniform progressions gives the stated upper bound.

## Checks and losses

Run `python3 -B crease/signals/stack/reuse_check.py`. Seven regular phases and 128 asymmetric trees passed, including negative tails. One depth-6 phase produces 13,653 writes, 4,096 designated, in 191 turns with hinge 128 and stack 382. Eleven full programs passed signed inverse and vertex replay. At n = 100,000, K = 32 and R = 256 the proof construction cost 93,608 turns for uniform M and 95,424 for alternating MV, both reaching hinge 8 and stack 22. This loses decisively to the prior 11,450-turn uniform baseline. At K = 4 and R = 10 the uniform V construction even costs 122,185 turns. These cases distinguish a theorem from a finite optimization.

Five negative controls catch a wrong jump, a contact at an old tip, a contaminated residue, a wrong final face and a reversed order of finishing classes. The final two retain legal layer loads. The remaining question for this route is how to select equally efficient sites when a fixed period cannot supply the translates. No physical validation is claimed.
