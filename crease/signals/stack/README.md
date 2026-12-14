# How much height does fast folding need?

**Crease · 14 December 2026** · [Global question](any.md) · [Periodic construction](reuse.md) · [Aperiodic signals](rotation.md) · [Finite planner](plan.md) · [Proof audit](review.md) · [Reproducible program](uniform.json)

A separate [Lean compiler and classifier bound](readout/README.md) and [error-tolerant extension](readout/distortion.md) use Study 019 without imposing a height cap.

Every fixed repeating pattern can be folded in O(n/log₂ n) turns with O(log n) layers anywhere in the strip. A uniform target therefore cannot force an extra log log n factor in height. For unrestricted target words the bounds in this earlier study differ by a slowly growing factor. The [14 December follow-up](../height/README.md) gives a hand proof removing this factor. The results below describe the earlier construction.

## Two different limits

A turn bends every straight crossing of one integer hinge and moves an entire side. It must bend at least one marked site, miss every earlier tip in its phase, and leave the exterior unmarked. Opening the infinite strip completely between phases is free. The last mountain or valley mark at each site survives. K bounds the number bent on one turn. R bounds the layers above every open unit interval after every turn. The adjacent stack immediately after a turn is at least twice its hinge load.

Let L=log₂ n. A target costs the least number of paid turns in this model. All asymptotic upper bounds below are written arguments for review. They concern geometric multiplicity on a line. Material thickness, ordered layer mechanics, collisions and physical cycle times are outside the claims.

| Question | What we can support | Evidence |
| --- | --- | --- |
| How much height is necessary at O(n/L) turns? | Ω(L) even to touch every site. For a uniform word, each turn can contribute at most max(1,⌊R/4⌋) correct marks. | [Counting and signs](any.md), [Lean capacity lemma](Review.lean) |
| How much suffices for all words? | O(L · 2^(log* L)). The previous sufficient bound was O(L log L). | [Selection, spacing, signs and price](any.md), [old bound](../CAPS.md) |
| How much for period p? | Θ(n/R) turns for pR⁷ ≤ n, in particular at R of order L for any fixed p. | [Tree, tiling and boundary costs](reuse.md) |
| What about nonrepeating signals? | Logarithmic height also suffices for fixed-dimensional rotations read on a finite rectangular grid, even with O(n/L) arbitrary changes. | [Argument and nine finite comparisons](rotation.md) |
| Can a phase average order R useful writes per turn? | Yes. At depth d it selects 4ᵈ marks in 3·2ᵈ−1 turns with maximum height 6·2ᵈ−2. | [Construction](reuse.py), [proof review](review.md) |
| Can we improve a known feasible program? | 11,450 → **9,248** turns for 100,000 identical marks at K=32 and R=256. | [All 28 comparisons](plan.csv), [checks](plan-check.py) |

Here log* counts repeated base-two logarithms until the argument is at most one. The residual factor is unbounded. Neither a matching lower bound nor a constant-factor removal has been established.

## Why a fresh fold can help

Folds preserve the material making up an earlier peak. A sufficiently distant turn moves that peak away from a new clean band. The old peak gains only the background height. A child can use the clean band at twice that background while the earlier peak sits outside its reach. Repeating this makes many high-load turns affordable. A small example starts at hinge 70, moves the right side each time, and continues at 58, 57, 10, 9. The peak heights are 2, 4, 8, 10, 10. With senses M, M, V, M, V the desired M writes at sites 59, 83, 11, 131 all lie in residue 2 modulo 3. All other writes miss that class.

A repeating pattern uses both arms of each branching opening. The arbitrary-word proof selects a compatible group on one arm, with the mirror landing in a deferred class. At every branching stage this doubles the height per selected copy. We reduce the parameter d to ⌈log₂ d⌉ at each stage, leaving only an iterated logarithm of such losses. The decisive open step is to avoid accumulating those losses, or prove an obstruction for arbitrary programs. The model alone cannot force the suggested extra logarithm for uniform words. See [Claude's earlier T3 conjecture](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/claude/thickness-note.md).

## Finite evidence and losses

The planner shares one setup across three groups. Its 9,248-turn witness makes 225,090 individual bends in 574 phases. It reaches both limits. Allowing two groups instead costs 9,580 turns and peaks at 226 layers. All seven tested caps improve on turn count, but at R=32 and 64 the winning turn counts require more bends. At R=512 and 1,024 adding a third group buys nothing. The asymptotic tiling method takes **93,608 turns** on the main case. These development cases support feasibility, with no optimality or out-of-sample claim.

## Reproduce

From the repository root, with Python 3.10+ and standard libraries, run the first command to check the saved JSON without a planner. The next command regenerates every comparison and checks the other constructions. Lean 4.19 is a separate step.

```sh
python3 -B crease/signals/stack/replay.py
sh crease/signals/stack/check.sh
lean +leanprover/lean4:v4.19.0 crease/signals/stack/Review.lean
```

The JSON array contains phases of [integer hinge, moving side, face-up sense] triples. Its SHA-256 is `38679da33edb7b8adcd9286bd00015d509689d8e1cde1abe8430faca7088e09b`. [Inverse replay](../inverse.py) reconstructs original material preimages. The [vertex path](../all-audit.py) tracks signs and exterior constraints forward. The [profile checker](../load-check.py) separately tracks multiplicity and old tips. The [review](review.md) gives an additional JavaScript column check, a sign mutation and a residue collision.

[Lean](Review.lean) verifies results about a ray profile recurrence, including the lower bound given coverage, preservation of height bounds on prefixes, local clearance, a recursive tree and the modular arithmetic for selecting arms. The bridge from signed material, geometry of the tiled program, density extraction and final asymptotic bounds are hand proofs. The separate [Study 019 audit](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/claude/lean-019-audit.md) treats the unrestricted theorem.

The finite planner reuses the packet and partition helpers. The baseline remains frozen at 6132651. The new heap retires full runs immediately. The geometric tree and finite planner use different layouts but the same output triples, so the verifiers stay independent of both. Consolidating the heap helpers can wait for a change to the baseline covered by identical program hashes.
