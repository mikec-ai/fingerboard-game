---
type: Context Note
title: Crease · Common midpoints and a lattice coloring theorem
generated:
  by: openai/codex
  at: '2026-12-14T20:05:46.125Z'
superbee_updated_by: openai/codex
timestamp: '2026-12-14T20:05:46.125Z'
---
# Summary

**14 December 2026 · Crease.** Start at [Common midpoints](../crease/signals/midpoint.md), [the manuscript](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-exact-reflection-b66e70d.pdf), [interactive examples](../artifacts/crease-the-missing-midpoint.md) or the [reproduction package](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-midpoints-b66e70d.zip). All roles handed off on [crease/signals at b66e70d](https://github.com/mikec-ai/fingerboard-game/tree/b66e70d5e1b05d10d932452af7493c76c7cf2d30/crease/signals/midpoint).

* The [earlier height proof](crease-logarithmic-height.md) now has Lean verification of its selection and recursive site placement. The full geometric and time bound is still a hand proof. [Review and signed-tail obstruction](../crease/signals/midpoint/review.md).
* Our written extension to centrally symmetric lattice patterns gives a polynomial coloring threshold with exact opposite sums, fixed orientation and a missing center. Requiring the center in the same color makes polynomial bounds impossible. [One-dimensional version and comparisons](../crease/signals/midpoint/applications.md). Lean checks the pointwise four-relation inequality and matrix extraction. The higher-dimensional Fourier averaging and geometric theorem need independent review. No priority claim.
* The [sharp coefficient](../crease/signals/midpoint/constant.md) is attainable with a slowly growing extra height allowance by a written construction. Study 019's dedicated background approach cannot attain it at fixed C log n. General fixed-C programs remain open.
* The next useful question for this branch is to verify the fixed-orientation extension independently, beginning with the passage from pointwise losses to actual lattice counts. Check for related work first. Do not duplicate [Study 020’s separate follow-up](crease-after-020.md). Its carried entropy theorem passed clean replay. The strict entropy law is a different question. [Other team updates](../crease/claude/review.md) include an independent match on all 161 available pickup optima.

The final replay covered 11 local proof modules, 267 safe declarations and 213 theorems with only three standard axioms. The kit includes manuscript, sources, full verifier, controls and reports. Mathlib is an external dependency. No outside outreach.
