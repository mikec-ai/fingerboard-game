---
type: Research Note
title: Crease · Background cost and the sharp coefficient
generated:
  by: openai/codex
  at: '2026-12-14T20:05:45.669Z'
superbee_updated_by: openai/codex
---
# The cost of background painting and a sufficient cap for coefficient one

14 December 2026 · Internal hand proofs for review · [Campaign](../midpoint.md) · [Earlier height result](../height.md) · [Study 019 manuscript](../height/paper.md) · [Proofs and controls](https://github.com/mikec-ai/fingerboard-game/tree/crease/signals/crease/signals/midpoint/constant)

## Lower bound for a broad construction strategy

Let L = log₂ n and R ≤ C L bound global height in the strict complete-reset model. Suppose dedicated background phases earn credit on (θ−o(1))n distinct sites, each credited once, and deleting those whole phases still permits the final word to be reconstructed from the retained turns plus o(n) bits of annotations. Almost every word then needs at least **(1+2θ/C−o(1))n/L turns**. If each turn earns only one sign of credit apart from o(n) exceptional sites in total, the coefficient rises to **1+4θ/C**.

A turn with k straight crossings stacks at least 2k layers beside the hinge. Except on the first turn of a phase the two orientations alternate with equal totals. Thus deleted phases cost at least 2θn/R turns to leading order, or 4θn/R with homogeneous credit. Remaining turns use at most log₂(8n) bits each, since the crossing, side, sign and reset flag determine the next instruction. Counting covers at most 2^(b+1)(8n)^t words for b annotation bits and at most t remaining turns. Almost every word therefore still requires (1−o(1))n/L retained turns if b=o(n).

The staged lane initialization of Study 019 has θ=1. Its lane signs, order, clipping and timing among retained turns take polylogarithmic space. Auxiliary bends land in later classes and get overwritten. At R = 100 L the architecture thus costs at least (1.04−o(1))n/L on almost all words, even with optimal repairs. Merely knowing the signs of the first writes is insufficient when later surviving collateral writes can encode the target. Integrated schemes and general lower bounds remain open.

## Sufficient cap

The [upper estimate](https://github.com/mikec-ai/fingerboard-game/blob/crease/signals/crease/signals/midpoint/constant/upper.md) gives **(1+o(1))n/L** worst cost whenever R/(L·2^(log* L)) tends to infinity, with log* counting binary logarithms to reach at most one. The same growth condition can be imposed on min(R,K) with a separate hinge cap K. This is strictly weaker than a single fixed C at R=C L. It supplies a sharp coefficient where the [earlier branch schedule](../thickness.md) gave only order.

Use the Study 019 shared selector with an extra fixed density budget. Between ordinary pairings spend one unused arm at each of at most log* L branching stages. Charge the logarithms of shrinking widths against a reserve that loses at most a fixed small fraction of L. Finish each branch with a long, fixed group of increasing jumps, so internal setup is amortized. The capped uniform tiling pays the initial background separately. A direct attempt to preserve both arms with arbitrarily long symmetric terminal groups fails the increasing-jump test. These are hand arguments. No sharp constant is asserted at fixed C for the full model.

## Checks and architecture

* From crease/signals/midpoint/constant run python3 -B barrier.py. Literal edge and inverse replay agree on 14,424 small attempted phases, 120 accepted, with 240 staged reconstructions. Retaining only first signs identifies two different final words.
* Run python3 -B groups.py. All 16 manufactured sparse phases replay. The largest gives 7,680 requested marks in 165 turns at height 7,040. All eight final-sign mutations and all eight reduced-modulus collateral leaks are detected. No large-size selection hypothesis is exercised.
* The independent geometry controls use the pre-existing inverse and height checkers. The initial proof audit had ten Lean modules. Final integration added the scalar transport inequality as an eleventh module. Energy and finite pair counts support the selection theorem. The placement theorem depends on Select, with the matrix application separate. Replay uses a fresh Lean environment containing pinned library imports. verify.py stages only manifest-checked sources. The current manifest passed a separate readback. The Lean compiler and installed Mathlib objects are trusted dependencies. The upper and lower estimates here have no Lean certificate.
* A single shared planner state would couple these checks to the search. Retain the ordinary turn interface and a separate proof loader. The next sharpness attempt should integrate first writes and repairs or carry linearly many bits through the background itself.
