---
type: Project Plan
title: Study 016 · One residue owns the last correction
generated:
  by: openai/codex
  at: '2026-12-14T14:29:42.449Z'
superbee_updated_by: openai/codex
---
# One residue owns the last correction

[Protocol](../study-016.md) · [Formal classification](lean.md) · [Price](price.md) · [Independent challenge](review.md) · [Source](https://github.com/mikec-ai/fingerboard-game/tree/2776b5b/crease/universal)

## Why the period no longer multiplies the leading term

Work with whole sides, complete free resets, no exterior bends and no old tip touching a later hinge in its phase. A class is known when every site on it is covered by a suffix and the last write to every touched site in that suffix gives its target sign. The suffix may overwrite arbitrary mistakes. Start with the repeating motif T of length p, without needing to double odd lengths. Choose r with T(r−1)≠T(r+1) whenever either parity varies. If the suffix owns r modulo p, a pair of address-one arms gets both neighbors. Grow the known interval of b letters by min(b−1,p−b) rightward sites. Reflect the covered left neighbors around the right endpoint of the interval, paying for clipped edge corrections. For k new distances, columns indexed by v=0,…,4N−1 with N=⌈√k⌉ of the array 2i(i−1)+⌊iv/N⌋ for i≥1 give strictly increasing jumps after dropping zero. They cover [1,k] with O(√k) paths and O(k) total stops. This setup costs O(a√p+p), a=max(2,⌈log₂ n⌉). Only r remains.

If both parities vary, take the remaining class x modulo P with P initially p. Choose d₀ such that T(x−2d₀)≠T(x). Work with centers c=(x−d) mod W, repeated every 2W, W=QP and d nearest P/4 in class d₀ mod p. At each center the right arm at d+jP and the left arm at (j+1)P−d give all 2Q shifts of x. All other arms are correct too. Only the class c modulo W can remain wrong. For P/p≥4096Q³ we get strict jumps by splitting the first interval into 4Q+2 jumps and the remaining ones into 2Q,…,2. Extra stops are congruent to d₀ modulo p. Two overlapping dyadic center blocks suffice and cost at most 2 max(0,a−log₂ W)+O(Q²). Use binary doubling until there is room, then Q near √a/log₂ a. Summing gives (2+o(1))a²/log₂ a+O(a√p+p). The universal Lean compiler uses a separate orbit per starting class and is the one with a machine-checked proof.

For one changing parity r is monochromatic. Lift a program by h↦r+p(h−1), using temporary radii equal to one modulo p to interpolate tied sweeps. The two neighboring requests are opposite. Guaranteed paired programming with seven depths gives a leading strict upper coefficient of 10, reduced to 9 by the block variant on page 18. These are hand bounds. With neither parity changing the guarantee about neighboring requests fails. No strict quadratic theorem follows there.

## Price and verification

Run node crease/universal/bench.mjs. At 2^50−1 the previous periodic compiler and Anchor respectively cost 14,988 and 3,449 on MMV, 14,630 and 2,751 on MMVV, 19,987 and 4,188 on VVMVMMV, 203,103 and 10,572 on MMMV. Every result has strict compressed sign verification. Anchor uses a limited adaptive subdivision search in the default fast path and practical Packet on an isolated monochromatic progression. At n=31, VVMVMMV loses 38 to 31. At 16,383, MMV's adaptive 411 loses to 400 with the prescribed schedule. The proof-choice radix first exceeds two beyond our JS domain. The test suite exercises the wider bridge explicitly.

Run node crease/universal/demo/build.mjs /tmp/Last-fold.html. The starting pattern pairs marks 1 and 15 in a phase beginning at 8. Mark 1 needs M, receives V at turn 14 and gets its final M at turn 26. Toggle the fifth letter. All 64 six-letter inputs and 1,852 snapshots were checked. This is a view of opened signs in actual programs, with no optimality or physical simulation assumed.
