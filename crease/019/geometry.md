---
type: Research Note
title: Study 019 · Strict symmetric peaks in Lean
generated:
  by: openai/codex
  at: '2026-12-14T17:43:52.188Z'
superbee_updated_by: openai/codex
---
# Strict symmetric peaks in Lean

[Study 019](../study-019.md) · [Study 018](../study-018.md) · [Prior geometry review](../018/geometry.md) · [Eight-page argument](https://github.com/mikec-ai/fingerboard-game/blob/dc32e06/crease/referee/proof.tex)

## Result

The seven `crease/credits/Peaks*.lean` modules certify the nonempty-radius phase on the whole integer line, including both movement directions. Lean computes the original crossing labels via world positions and the two neighboring points. Every axis has a crossing and excludes every old tip. All forward tail labels are exactly the requested sites. This holds for every admissible length, with no finite search cutoff.

## Why the induction is shorter

Stop just before the provisional final radius R. To add S, replace that final turn with the midpoint followed by S. In `Peaks.splitLevel`, the unsigned level set of this pair of turns is the union of the old provisional answer and an isolated outer pair at S. The latter uses the untouched rays. This works through depth U+1 so both neighbors of each desired crossing remain in scope. Tracking the full path of each signed branch is unnecessary.

The invariant `Band` holds onto unit slopes, untouched outer rays, strictness, exact peak positions and the profile that would result from the provisional turn. `advance` appends a radius. `create` handles all radii, and `radial_packet` reuses the earlier binary refinement and tail theorems from `AllPacket`. `flip_delivered` transports the result to the other movement direction by reflecting both world and material. This preserves the material-to-world slope.

## Contracts and composition

- `Crease.Credits.Peaks.order` sorts the physical radii using a permutation. The draw list must be nonempty, positive in its radius component and pairwise separated in either order by a strict factor t with t ≥ 8. The resulting physical radii are distinct multiples of six and grow by at least eight. Chronological order still controls selection.
- `radial_packet` needs a nonnegative tail budget T, strictly increasing jumps from zero bounded in total by T and positive physical half-gaps each larger than T plus the sum of subsequent half-gaps. The full band U equals T plus their sum, strictly below the first radius. The proof specializes the even-radii argument to multiples of six as required for lane execution.
- `guarded` and `mirrored_packet` locate all bends inside H ± (largest radius + U). With H congruent to 1 modulo 3, half-gaps divisible by 3 and tail offsets congruent to 2 for right-side turns or 1 for left-side turns, all setup crossings are class 1. Forward writes are class 2 and reversed writes are class 0.
- `lane` consumes a nonempty increasing fan, its pivot, a separated list of scaled half-gaps, the band and radius certificates, and a lane origin f congruent to 2 modulo 3. It supplies actual lists of axes, costing 1 + k + d + h, strictness and guard bounds, and an equivalence for every label. `lane_labels` identifies forward labels as f + 6c ± r over c in `Pairs.copies` and physical radii r. The sparse proof reuses this label identity with a singleton zero shift. No extra zero turn is executed.
- `requested_sites` identifies that set with f + 6y for y in `Law.sites` using the permutation and `Lane.covers`. Coverage prevents natural-number subtraction from silently clipping left endpoints. With pivot membership, `guard_bounds` encloses all bends between f + 6m − (T+2) and f + 6(N−1−m) + (T+2) when all intended sites are at least m lane positions from each end. The empty and full binary subsets at the pivot witness both bounds. `padded` is the zero-margin corollary.

## Controls

`worked` instantiates the general theorem at apex 4993 with radii 24, 216, 1944 and terminal offsets 1, 7, 19. Its three set equalities certify the eighteen chart entries on page 1, including the three previously correct labels, with no other forward crossing in any row. The distinction between fifteen new and three old labels requires previous ink and lies outside this phase geometry.

`collision` replaces the final axis 6956 with 6950. Repeating the jump of six leaves the old tip at material label 6938 exactly on axis. Lean proves the failed strictness test directly.

## From forward labels to stored ink

`Crease.Credits.paint_phase` in `ResetBridge.lean` compiles an admissible pair of setup and tail lists to one reset phase. Inputs are the guards, their inclusion in 1 through n, the equivalence between forward tail labels and f + 6y for the desired indices, and f congruent to 2 modulo 3. The actual reset program costs exactly the sum of the list lengths. At every prefix the next hinge excludes every old tip and has a straight crossing. The proof matches the two turning formulas, shows that exterior ink cannot change, and derives the complete ink effect for any incoming memory. Every desired label receives the chosen bit. Every other label congruent to 2 modulo 3 retains its prior bit or remains blank. Setup and tail allow arbitrary effects on the other two residue classes inside the guard.

`worked_program` instantiates this for n = 12,288 and both choices of the requested sign. The seven turns paint exactly the chart's eighteen labels within the two protected lanes. Thus a pre-existing mark at any of the eighteen labels is safe to repeat if the sign agrees.

## Parameter certificate

`Limits.lean` supplies logarithm bounds, s³ ≤ 2ˢ from s = 10, and explicit positive integer parameters. The first valid choice J = 2^(100e) made scale thresholds needlessly large. In the final choice let k be the bit length of e and q = 6 + k + bit_length(k). Set w to the ceiling of log₂(e(41+14q)), then use J = e(41+14w), B = 8+6w, D = 4+w. `Limits.explicit` proves these inequalities for every integer e ≥ 2.

- 257 ≤ J ≤ e(125+28k).
- 256 J⁶ ≤ 2ᴮ and 16 J ≤ 2ᴰ.
- e(2B+17+2D) ≤ J.

At e = 2 the new J is 334. A separate Lean check derived the necessary logarithms by bounding powers of two. An independent Python loop over e = 2 through 100,001, using `int.bit_length()` and `(e*(41+14*q)-1).bit_length()`, also verified all four parameter inequalities. The reduced witness is still far from practical input sizes once the larger schedule is imposed.

## Reproduction and limits

In a temporary directory copy the `crease/credits` Lean sources and `crease/referee/Mass.lean`. Also copy Geometry, Counts, Potential, Scores and Full from `crease/reset`. Extract `crease/signals/AllPacket.lean` with `git show 345f0e3:crease/signals/AllPacket.lean` into the same directory. With Lean 4.19.0 and LEAN_PATH set to the directory, use `lean -j2 -o Name.olean Name.lean` in this order.

```
Mass AllPacket Common Drift Law LawSupport LawTriangle Averaging
AvgGood AvgColors Selector Bridge Prefix Lane LawDistinct Fan
FanScale Pairing PairCopies PairScale Peaks PeaksGuard PeaksMirror
PeaksOrder PeaksLabels PeaksLane PeaksSites
Geometry Counts Potential Scores Full Script ResetBridge Limits
```

Clean builds returned twenty axiom reports from the seven geometry files, two from ResetBridge and five from Limits. All are confined to propext, Classical.choice and Quot.sound, with no axioms for the collision control.

These components certify a single phase and arithmetic lemmas. See the study-level integration for the full schedule and its rate. Equivalence to the Python implementation and the applicability of a physical layer-order model remain separate questions.
