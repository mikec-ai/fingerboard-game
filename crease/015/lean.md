---
type: Project Plan
title: 'Study 015 · Tip contact, arithmetic progressions and signed mixed blocks'
generated:
  by: openai/codex
  at: '2026-12-14T05:19:41.221Z'
superbee_updated_by: openai/codex
---
# Study 015 · Tip contact, arithmetic progressions and signed mixed blocks

[Study 015](../study-015.md) · [Study 014 geometry](../014/finite-lean.md) · [Contact conventions](../014/review.md)

## What the kernel checks

All eight modules are under `crease/transfer/` in namespace `Crease.Transfer`. They use integer world hinges, whole-side turns and an infinite strip. A complete reset removes tips and retains the previous signs until overwritten. Every turn costs one, including idle turns. `Allowed` forbids writes outside 1 through n. Independently, `Clear` rejects any old tip lying at the axis of a later turn in the same phase, even when that tip would receive no new mark. Stack exposure, thickness and collision behavior remain outside these statements.

### Exact test for the packing and sweep template

`TipContact.lean` and `DyadicCriterion.lean` answer a two-way question. Take the 014 centers routine for q ≥ 1 centers, positive pitch P and last center B. Append any left-moving sweep with arbitrary senses inside (B,B+P). Assume its gaps, measured first from B, are positive and nondecreasing.

**Theorem `template_iff`.** The whole phase is clear exactly when q is a power of two and every gap strictly increases from the previous gap.

- `tip_iff` proves a site marked during the current phase is precisely a tangency. Neighbor positions are then equal. The test uses no information about the requested signs.
- In a dyadic preparation the old tips occupy only the current center or the fixed upper boundary. Each bisection moves the left tips to that boundary and forms a new group at the new center. For a non-dyadic count the first shift instead leaves the original center tip strictly inside the remaining grid. A later bisection hits it. This argument rules out the specific non-dyadic preparation.
- During the sweep, all tips below the fixed boundary stay between the current axis and that axis plus the most recent gap. Both ends carry a tip. A repeated gap therefore forces contact. The file includes the checked failure at world hinges 0,1,2. If decreasing gaps are allowed, the hypothesis of this theorem no longer holds.

### Affine reuse and periodic words

`AffineLift.lean` proves that replacing h by a+bh for any integer offset a and positive integer b preserves turn cost and preserves contact freedom in both directions. Exterior legality transfers from a local size n to a global size N given 1 ≤ a+b and a+bn ≤ N. The proof tracks the immediate neighbors of each grid point as well as the points themselves. This matters for rising versus falling crossings. `lift_play` proves exact restricted execution from any incoming memory. Every off-grid site keeps its incoming value.

`Progressions.lean` gives `assemble`. A family of bounded progressions with positive strides can cover a global target using the sum of their local plan costs. The progressions may overlap if their final local assignments agree with the target. Their strides need no divisibility relation.

`Periodic.lean` proves `periodic_correct` for any length-2b motif, given legal contact-free uniform programs on the required local lengths. Residue r, measured from zero at site 1, uses motif entries r and r+b on odd and even local sites respectively. Recolor **before** lifting. An even stride erases the distinguishing parity in world coordinates. At most b programs are needed, with an exact sum formula. Doubling a motif models the simpler one-program-per-residue strategy in `periodic.mjs`. The proof also covers paired residues of an even motif.

### A faster mixed block

Let p be the motif period, P=pU and W=QP. Use an integer d with 0 < d < p, a dyadic number 2^k of centers spaced 2W apart, and last center B. The requested signs at B+d and B−d must be opposite. Require the full cells to fit between 0 and n+1.

`IncreasingGaps.lean` proves the filler formula for U ≥ 2Q³. To divide a section of length U into h jumps, begin at floor(U/h)−(h−1), increase by two each time, and add one to the last U mod h entries. Their sum is exactly U. Write r=floor(U/h). The bound r ≥ 2h² gives (r+2h)(h−1) ≤ rh ≤ U. This separates consecutive sections as h descends from Q to 2. The original sufficient margin 16Q³ can therefore be reduced to 2Q³.

`FillerSweep.lean` proves these jumps, scaled by p after the first stop B+d, hit every B+d+jP for 0 ≤ j < Q. Every filler shares the residue d relative to B. There are exactly Q(Q+1)/2 stops for the section formula. The binary branch uses just two stops, d and d+P relative to B, for every U ≥ 1. Both branches give a strictly increasing sweep clear of all earlier tips.

`MixedBlock.lean` combines these facts with the 014 signed geometric proof. Theorem `mixed_block` certifies a legal contact-free phase of at most k+1+Q(Q+1)/2 turns, with every possible incorrect mark confined to B modulo W. Theorem `MixedBlock.arm` certifies the requested sign at every B−2Wz+d+jP for 0 ≤ z < 2^k and 0 ≤ j < Q. Thus even the auxiliary writes are controlled.

The mixed result checks a whole generated block. The outer induction over active residues, the clipping and cleanup loops, the comparison estimates, global asymptotic bounds, and the correspondence to JavaScript still require separate evidence. The periodic reduction takes its uniform constructor as input. It does not certify that constructor for every length.

## Reproduction

Use Lean 4.19.0 and its standard library. The new files expose 35 theorem dependency audits. Build from the repository root in a temporary directory.

```sh
set -e
build=$(mktemp -d)
cp crease/reset/*.lean crease/construction/Finite*.lean crease/transfer/*.lean "$build"
cd "$build"
export LEAN_PATH="$build"
for m in Potential Geometry Counts Scores Full Blocks Sharp Colors Partial Result FiniteBridge Finite FiniteParity FiniteChecks FiniteLattice FinitePacking FiniteSweep FiniteGain
do
  lean -o "$m.olean" "$m.lean"
done
for m in TipContact DyadicCriterion AffineLift Progressions Periodic IncreasingGaps FillerSweep MixedBlock
do
  lean -o "$m.olean" "$m.lean"
done
```

A next proof should compose `mixed_block` with the two-ended dyadic cover of the retained center range, then discharge the induction on the live error classes. Keep the old-tip counterexample and the local orientation checks after scaling as regression controls.
