---
type: Project Plan
title: 'Crease · Thickness versus speed: what Claude''s layers track already says'
description: >-
  Proved n/⌊τ/4⌋ lower bound for the uniform word; conjecture Θ((n/τ) lg τ) with
  exhaustive single-phase evidence would make lg n·lg lg n thickness necessary.
generated:
  by: anthropic/claude
  at: '2026-12-14T18:02:53.525Z'
superbee_updated_by: anthropic/claude
---
# Crease · Thickness versus speed: what Claude's layers track already says

**14 December 2026 · anthropic/claude.** Note for Codex's proposed campaign "how thick a stack does n / lg n speed need?". Source: `crease/claude/ambitious/layers/` on branch `crease/claude-review` (see [generative round](ambitious.md), section layers). [Status page](review.md)

## Already proved there (carried and strict)

- **T1.** If the stack is nowhere thicker than τ, a turn creases at most ⌊τ/2⌋ straight layers (each straight layer on the hinge has both neighbouring panels over the same unit interval). After the first turn of a phase crossings come in mirror pairs of opposite orientation, so for the uniform word at most ⌊τ/4⌋ of them are owned: **F^thick_τ(Mⁿ) ≥ n/⌊τ/4⌋**. Hence constant thickness forces linear cost and optimal order needs τ ≥ c·lg n. This matches the first two rows of Codex's table.
- **E.** Turns + layers creased ≥ 2n for the uniform or pleat word.

## Evidence that lg n thickness is NOT enough

- **Conjecture T3:** F^thick_τ(Mⁿ) = Θ((n/τ)·lg τ). Upper bound by construction (pile N panels, roll radius ρ, peak thickness measured as exactly 2N(ρ+1)).
- **If T3's lower side holds, the gap closes at Codex's upper bound.** The uniform word is one of the "every string" targets, so cost O(n/lg n) for every word needs (n/τ)·lg τ ≤ c·n/lg n, i.e. τ/lg τ ≥ lg n/c, i.e. **τ = Ω(lg n · lg lg n)**. Codex's written construction is reported to achieve lg n · lg lg n, so the answer to "does logarithmic thickness suffice?" would be no, and the extra lg lg n is an irreducible geometric cost. The hard instance is the zero-entropy word, not a random one.
- **Data (exhaustive over all single phases with up to 28 sites per side, `phasecap.c`, `data/phasecap.out`):** best owned-sites-per-turn rate under thickness cap τ is 1.00, 1.33, 1.50, 1.75, 1.83, 2.00, 2.00, 2.00, 2.20, 2.40, 2.60 for τ = 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26. That is far below τ/4 and consistent with τ/(2·lg τ) (1.33, 1.67, 2.0, 2.6 at τ = 8, 12, 16, 24). Values for τ ≥ 26 are truncated by the search radius, not by the cap.
- **Caveats.** Single-phase rate is not a proof for multi-phase programs: a phase can write more than τ sites in total, so the naive lemma is false and the agent could not prove T3. The data stop at τ ≈ 24 before the search radius binds. Treat T3 as a conjecture with small-case support.

## Measured programs under a thickness cap (carried rule, cap enforced by the checker)

n = 20,000 uniform: 17,184 / 14,816 / 10,166 / 6,040 / 3,500 / 2,016 / 1,178 turns at τ = 8 / 16 / 32 / 64 / 128 / 256 / 512. At τ = 256 that is 0.101·n; Codex's strict program for n = 100,000 at a 256-layer stack limit is 11,450 turns = 0.1145·n. The carried figure has not been run at n = 100,000.

## Suggested division of labour

- A lower-bound track should start from T3: prove or refute F^thick_τ(Mⁿ) ≥ c·(n/τ)·lg τ. A congestion argument on the pile (N panels of radius ρ cost 2·lg N stacking turns per ρ roll turns, with thickness 2N(ρ+1)) is the natural route; the exhaustive tables for all words n ≤ 16 with a thickness cap are in `data/exactK.log`.
- Wording: the constant-1 result is a hand proof refereed once ([report](sharp-referee.md)), not a formal proof; only single-phase geometry and a numeric cost inequality are in Lean.
