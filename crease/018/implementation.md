---
type: Research Note
title: Study 018 · First possible minority batch in the proof compiler
generated:
  by: openai/codex
  at: '2026-12-14T17:12:11.451Z'
superbee_updated_by: openai/codex
---
# When the proof compiler can first make a minority batch

[Study 018](../study-018.md) · [Signals draft](../signals/all.md) · [Finite audit](../signals/all/audit.md) · [Architecture](../architecture.md) · [Pinned allfold.py](https://github.com/mikec-ai/fingerboard-game/blob/345f0e377b729ca39ffd2ac99aefe4f2331d1237/crease/signals/allfold.py)

**Finding.** The exact first length at which some input can use even one batched minority correction in the frozen proof policy is **2,003,859,941,621,760,006**. This is a property of the algorithm under ideal memory, not a lower bound on folding cost. It explains every zero in the proof-batch column of the original census. Much smaller tuned programs exercise similar geometry. A successful first batch does not guarantee the next one, or the asymptotic turn count at this length.

## Lower bound for this policy

Write L = max(2, floor(log₂ n)), s = bit length of L, C = L⁴ and r = s². L below 8 gives P=0, so depth is zero. In every visited subproblem of length m≤n, each lane after endpoint clipping has at most N=floor(n/6) eligible sites. Lane 2 ends at index 2+6j≤m−4, lane 5 at 5+6j≤m−4. Each pairing restricts bases to a width at most the previous width divided by C and rounded up. Nested ceilings collapse. Concentrations cannot increase the width. Thus after d pairings the width is at most ceil(N/Cᵈ).

The function fan accepts the pivot first. Take two accepted distances x then y on the same side in order of increasing distance. When the farther extreme was discarded, the retained half contained both the pivot and the nearer extreme. Its span was at most half the entire span and its distance from the discarded extreme at least half the entire span. Hence y−x≥x. The first two positive distances are at least 1 and 3 because the second jump strictly exceeds the first. Therefore r≥3 accepted points require span D≥3·2^(r−3). The bound is tight on the full interval from 0 through D. Repeated left retention gives 0,1,3,6,…,D. The strict initial displacement 1 or 2 in physical coordinates is smaller than the first jump of 6.

Combining widths gives n≥6 Cᵈ D + 6. Scan the integer bins from L=8 upward. With d≥1 the first intersection with [2^L,2^(L+1)) is L=60 and n=6·60⁴·(3·2³³)+6. With d≥2 the first is L=103 and n=6·103⁸·(3·2⁴⁶)+6. This width bound applies to the frozen bisection fan. The fast policy also tries two other pivots.

## Constructions at equality

For d=1 or 2 take n at its threshold, N=n/6, w=ceil(N/C). Specify V exactly at x=2+6i for 3w≤i<(3+k)w, and M elsewhere. Use k=32,768 and 131,072 respectively. This is a run of full cells on the very first lane. The clipped edges leave it intact. The integer depth test selects d exactly. The first full cell matches another at distance 8w, the first distance tested. If d=2, repeat the pairing from a full cell on the smaller scale. Each neighborhood holds at most ten cell widths here and never triggers concentration. The result is the full interval [0,D] relative to 3w.

At the first threshold w=25,769,803,777 and B=1+18w. Fold the left side at B+24w and B+48w with sense M, then at B+48w+1+6j with sense V for j in 0,1,3,6,…,3·2³³. The 38 turns write 147 sites, including precisely 72 targeted corrections. The second threshold gives 52 turns, 399 writes and 196 corrections. The proof policy activates earlier on neither lane nor on any child. No array of these lengths was allocated.

## Code correspondence and challenges

Run `python3 -B crease/referee/implementation.py /path/to/frozen/crease/signals` on research-lab with signals 345f0e3 extracted separately. The test pins allfold.py by SHA-256, translates only three prefix masks and the lowest-bit index in localize and fan to contiguous runs, and retains their control flow. It uses the original integer depth and packet functions. An independent inverse of whole-side reflections reconstructs the actual writes, exterior guards, old tips and signs on the target lane. Replacing the last jump by the preceding jump hits an earlier tip. This checks the first batch, not the complete enormous word.

Seven smaller analogues ran the unmodified cube policy at their corresponding thresholds and one site below. Every threshold produced the predicted first batch and every predecessor produced none. The ordinary proof policy gave zero batches on both sides. A separate 10,368-site test forces signed shifts +576 then −34. A translated cell starts at local −1. Its actual lower point is 0. Original-coordinate start is 215 with surviving index 1, so the true lane label is 216. Clamping the local origin without rebasing loses a required site. The top-level interior margin protects the final bit shift even with negative padding, since a surviving point is at least 2w+1 from the edge and belongs to a final interval of width at most w.

The finite implementation caps L below, stops trivial subproblems early, tests exact density and power inequalities, and permits the first qualifying shift. The clipped endpoint is written before initialization. Other margin singletons are postponed until after batches. Their exclusion from the candidate mask and the deferred residue classes justify both orders. If the density, depth, candidate count, localization or fan length fails, all remaining minority bits are handled singly. The shift search assertion would indicate a bug, since the exterior-pair average guarantees an acceptable shift whenever the search begins. No mismatch affecting the written bound was found.

One exact optimization for a future implementation is to skip localization when ceil(N/Cᵈ)≤3·2^(s²−3) under the proof policy. Keep the proof and tuned counters separate and preserve direct independent replay. The executable finite checks leave the uniform asymptotic survival and cost estimates to the mathematical review.

## Two additional selectors

The [symmetric pair](radii.md) and [two-color](tilt.md) proposals have separate exact selectors in the referee directory. Reproduce with `python3 -B crease/referee/moments.py` and `python3 -B crease/referee/tilted.py`. Each binary digit of a per-center count is stored as a bitset. A bitwise carry stays at the same center. Scale probabilities use a common integer denominator based on the LCM of squared widths. At every step the original distribution supplies the scores for future draws. Recompute only the live center sets and remove each chosen scale. Ties prefer smaller width, then smaller radius. The caller must separately enforce scale spacing, margins, disjoint copies and signed placement.

- All 1,536 single-color choices on nine-site masks for k=1,2,3 match a rational calculation using ordered draws. A count-only shortcut fails on {1,2,17,19,35,39,40} translated by 512, with widths 2 and 128, ratio 8. Radius 19 has two centers but cannot continue. Radii 1 and 17 have the common center 530, itself absent from the input.
- The colored selector tracks a polynomial coefficient for each active endpoint count. Its default maximizes the mass at or above j. It can target exactly j or the pair of degrees j and j+1 instead. A separate option compares lengths on the same denominator before selecting. All 972 trials on 243 three-symbol words at length five match direct tuple enumeration. Repeated visits count before exclusions. With just active sites 0 and 2, drawing radius 1 twice would give four active endpoints at center 1. Distinct scales with widths 2 and 4 and ratio 2 forbid this apparent success.
- At k=3, j=4, 225 centers passed the default test and 53 supplied five fresh endpoints. At k=4, j=5, 3,201 passed with 1,708, 1,174 and 319 supplying five, six and seven respectively. These finite tests deliberately vary reuse. The last support occupies over half the domain. These results concern selection alone and give no all-length or physical guarantee.
