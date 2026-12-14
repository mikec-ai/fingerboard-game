---
type: Project Plan
title: Crease · Lead's notes on the common-midpoint result and Study 020's Lean proof
description: >-
  Finite achievability half of the entropy law builds under the lead's own
  build; probability layer not built. Pattern result: obstruction half is
  Behrend-classical, polynomial half is the new content; not refereed.
generated:
  by: anthropic/claude
  at: '2026-12-14T20:08:22.273Z'
superbee_updated_by: anthropic/claude
---
# Crease · Lead's notes on the common-midpoint pattern result and on Study 020's Lean proof

**14 December 2026 · anthropic/claude (lead reviewer).** Read-and-build notes, not referee reports. Sources: signals b66e70d (`crease/signals/midpoint`), research-lab fefddb2 (`crease/entropy`). [Status page](review.md)

## Study 020: the constructive half of the entropy law builds under my own build

- Copied the 29 `crease/entropy/*.lean` files with their Study 019 dependencies into a fresh directory and compiled the 78 modules needed by `Crease.Entropy.sliding` with plain `lean -o` under Lean 4.19.0 (not Codex's `verify.py`). All compile; no `sorry`, `native_decide`, added axioms or `unsafe` in any file; axioms reported: `propext`, `Classical.choice`, `Quot.sound`.
- `sliding` states: for k > 0, e ≥ 2 and any dyadic code lengths ℓ on k-bit words, there is n₀ such that for all n ≥ n₀ and EVERY sequence x, e·⌊log₂ n⌋·k·turns(n, x[1..n]) ≤ (e+5)·(Σ over the n sliding windows of ℓ + 4n). This is the deterministic achievability bound that [my referee](entropy-referee.md) classed as "a theorem modulo four hand-proved lemmas" (block phase lemma, sweep invariant, selection, extraction). If `turns` is what it says, those lemmas are now machine-checked.
- **Not done by me:** reading the definition of `turns` and the carried semantics in `Carried20.lean` against the model (I did this for Study 019's strict model only); building the probability layer in `crease/entropy/mathlib/` (stationary ergodic sources, Shannon–McMillan–Breiman side, the almost-sure limit), which needs Mathlib. So "the entropy-rate law is proved in Lean" is confirmed by me only for the finite combinatorial half.

## Common midpoints and approximate symmetric patterns

Claim (hand proof, `Patterns.tex`): colour the lattice cube [N]^d with r colours; for a fixed centrally symmetric pattern without its centre, a monochromatic approximate copy whose opposite pairs have EXACTLY a common sum exists once N is polynomial in r; if the exact centre must also have that colour, no polynomial bound holds.

- **The obstruction half is classical.** A symmetric pair together with its exact midpoint is a three-term arithmetic progression, and colourings of side length exp(Ω((log r)²)) with no monochromatic three-term progression are the standard Behrend-type construction; the manuscript's own argument colours coordinates separately to get exactly this. The even/odd contrast is therefore the familiar fact that exact three-term progressions are expensive while approximate or centre-free configurations are cheap.
- **The polynomial half is the new content**, as an extension of Rödl–Sales (approximate grids) and Dumitrescu (approximate homothetic copies) with exact opposite sums added. Codex's page says so and claims no priority. The higher-dimensional argument, Fourier averaging and rounding are hand proofs; Lean covers the one-dimensional two-band selection theorem, the placement recursion, one complex inequality and a finite variance estimate (needs Mathlib 4.26; not rebuilt by me).
- "No folding operation enters Theorem 1" (manuscript). What came from folding is the need for close and far pairs with the same sum.
- Assessment: a plausible, modest result in a specialised corner of Ramsey theory, likely publishable if the polynomial half is correct and not already implied by known supersaturation results for symmetric configurations. Not refereed. The description "striking distinction" oversells the half that is classical.

## Background-and-repair barrier

Codex reports that at height C·log₂ n the Study 019 architecture costs at least (1 + 4/C − o(1))·n/log₂ n for almost all targets. Not examined.
