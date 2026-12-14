# Review of the global layer bound

Run the following from the repository root. [Review.lean](Review.lean) imports only Lean's standard library. I checked it with Lean 4.19.0. The printed theorem dependencies are subsets of `propext`, `Classical.choice` and `Quot.sound`.

```sh
lean +leanprover/lean4:v4.19.0 crease/signals/stack/Review.lean
```

## From a turn to a profile

After the first turn the two unbounded arms point in the same direction. Measure distance into the occupied ray from its endpoint. A later all-layer turn at distance a maps x to |x−a| in the next ray, whichever side moves. In integer coordinates h(i) counts layers above the open interval (i,i+1). Its update adds h(a+i) and, only if i<a, h(a−1−i). Old tip positions map by the same absolute value on vertices. The new endpoint is a tip. A strict hinge has positive distance, no old tip and equal positive height on its two adjacent intervals. In the infinite strip each strand at such a hinge crosses straight through, since material has no finite ends and every change of direction occurs at a tip.

These observations connect the physical coordinates of the mathematical model to the recurrence. Lean starts with that recurrence. It does not derive it from a material embedding, track layer order, check exterior marks or signs, or formalize a density or tiling theorem.

* **Lower bound.** A hinge with q crossings puts 2q layers at the endpoint. The first fold writes one site and starts the ray at height two. `reset_lower` proves 2n ≤ R times the paid turn count for any list of such strict phases with at least n total writes and final height at most R per phase. Coverage is a necessary hypothesis. It allows repeated and incorrect writes. This gives Ω(log n) layers if O(n/log n) paid turns cover the word. For an all-equal target the alternating orientations in [CAPS.md](../CAPS.md) give a stronger constant for later turns by hand.
* **All intermediate heights.** Every previous layer contributes to some output interval. By `fits_prefix`, bounding the final ray bounds each prefix of that phase. No comparison across resets is needed.
* **Local transfer.** For a child with sum of jump distances s, the first 2s+1 intervals and matching vertex indicators suffice for `slab`. It preserves strictness and loads and bounds the peak by the larger of the incoming bound and the flat-input result. If the input never exceeds the local height B anywhere, `bounded_slab` needs just the first s+1 intervals and indicators. This last version uses pointwise monotonicity of the height update.
* **Successive branches.** Suppose height is B from interval L onward, no tip lies beyond L and the global bound is R. Open at a > L+2s, measured from the current endpoint. By `open_branch` the child behaves locally as on a flat ray of height 2B. The opener has load B. After the child the tail condition holds at a−s. Where the child cannot reach, a previous peak gains at most B. For k ≥ 1 such branches whose flat child peaks are bounded by T, `bursts_correct` gives the global bound max(T+(k−1)B, R+kB). The bound includes every old peak.
* **Increasing tails.** `increasing` proves u strictly increasing positive increments on flat input B have load B each and height at most (1+u)B. Thus on a prepared ray of height B/2, k groups of at most u tails obey the bound (1+u)B+(k−1)B/2 under the separation and slab conditions above. For the grouped layouts in [plan.md](plan.md), each first radius is at least w and successive radius increments grow by at least w, where 2s < w. After a group the new L is its actual opening increment minus s. Substitution gives the strict clearance inequality for the next radius. The total span stays inside the prepared band. This application to the layouts is a hand check.
* **Binary tree.** `fork_absolute` converts absolute radii g₁,g₂ into increments g₁ and g₂−g₁−s₁. It suffices that g₁>0, 8sᵢ≤gᵢ and 4g₁≤g₂. The subtree span is g₂+s₂. `block_exists` constructs a tree at every depth. By `block_correct` and `terminal_count`, from height B a depth-d tree takes 3·2ᵈ−2 turns, with exactly 2ᵈ turns of load B·2ᵈ. The global upper bound is B(3·2ᵈ−1). Taking B=2 and including the first whole-line turn gives 3·2ᵈ−1 paid turns and at most 6·2ᵈ−2 layers. A count of crossings alone cannot promise a prescribed sign pattern.

## Independent signed check

I also passed the seven final uniform programs from [plan.py](plan.py) through the existing JavaScript [column and landing checker](../../transfer/tips.mjs). All matched [plan.csv](plan.csv) on paid turns, phases and bends, with zero old-tip contacts. At R=256 the totals were 9,248, 574 and 225,090. Flipping the last sense preserved both counts of turns and bends and changed exactly one final sign. The script below checks this distinction. Global height and hinge maxima have their own checks in [plan-check.py](plan-check.py).

```sh
PYTHONPATH=crease/signals/stack python3 -B -c '
import json
from plan import compile_word
for r in (32,64,96,128,256,512,1024):
    print(json.dumps((r,compile_word("M"*100000,32,r))))
' | node --input-type=module -e '
import {auditTips} from "./crease/transfer/tips.mjs"
import {createInterface} from "node:readline"
import assert from "node:assert/strict"
for await (const row of createInterface({input:process.stdin})) {
  const [r,raw] = JSON.parse(row)
  const phases = raw.map(p => p.map(([h,s,sense]) => ({h,left:s==="L",sense})))
  const check = () => auditTips(100000,phases,{strict:true,visibility:"swing"})
  const result = check()
  assert.equal(result.word,"M".repeat(100000))
  console.log(r,result.cost,phases.length,result.crossings,result.contacts)
  if (r===256) {
    const last = phases.at(-1).at(-1)
    last.sense = last.sense==="V" ? "M" : "V"
    const bad = check()
    assert.equal(bad.cost,result.cost)
    assert.equal(bad.crossings,result.crossings)
    assert.equal(bad.word.replaceAll("M","").length,1)
  }
}'
```

## What the checks rule out

* The simple two-jump profile [1,1] hits a previous tip, as `old_tip` proves. A height budget alone does not make an action legal.
* A mirrored branch may hit a solved residue even if all its final target leaves are correct. For example, with residue 2 modulo 6 active, a setup centered at −1 and half-gap 3 can write 2. A construction using this residue must restrict the parity of the full gaps or change its residue bookkeeping. Count every setup and mirrored write.
* A tree on a flat ray gives a local capacity result. Choosing many branches on only one side may lose a factor of two in useful addresses at each branching depth. A cost proof must include these losses. A pair of dense sibling cells guarantees approximate symmetry only. An aligned intersection can still lie entirely on one side of a fixed parent center.

## Arbitrary-word construction

I checked the [arbitrary-word argument](any.md) separately. The following points matter for the unbounded factor in that result.

1. **Room to select.** With log-density defect a, a successful single opening leaves defect at most 2a+2. A branching stage adds at most one. Pairing a stage with the next single therefore gives the recurrence a′ ≤ 2a+4. After i singles the defect is at most (a₀+4)2ⁱ−4 before any following stage. Including the charge for remote cells, O(2ᵈ(a₀+1)+d²) subdivisions suffice on any one path. Different children can make independent choices inside their separate cells. They do not need one common translation.
2. **Price.** There are k=d children at a stage, each using one arm. The height charges 2H+k−1 in units of incoming height because the selected and unused arms both exist. The price divides by the number of requests on the selected arms only. At each stage the increase in turns per terminal is at most 2 divided by the child's terminal count. That count grows by factors at least five, so the setup charge per terminal is bounded. The height multiplier per selected request still includes 2ʳ for r branching stages.
3. **Addresses.** The stride 2q makes every ordinary half-gap a multiple of q. A chosen branch may lead left or right. Its signed displacement always adds one modulo q, its mirror subtracts one, and the terminal obeys the same rule. `chosen_residue` verifies the modular implication for any prefix of this representation. The hand argument converting tree positions to the signed sum is essential. The strict inequality q>2(r+1) excludes the all-mirror path as well.
4. **Coverage.** Treating both parities of the quotient separately finishes the entire active residue. The 10W margin in lane indices covers the 4qW material extent and the possible q center error. For q of order log L, the prescribed J levels use J·lg q=o(L) bits. The qᴶ rounding error is then o(n/L²). Charging each batch by the density at its start underestimates the integral on the same density drop. Each lane length is charged once, so the overhead does not multiply by q.

I found no counterexample to the stated upper estimate. Both the density selection and the global cost estimate remain written arguments. The profile theorem alone cannot close the factor between logarithmic height and the arbitrary-word bound.

### Small forced test for the residue guard

Here is a two-level example with both left and right choices. It exercises the address mechanism, using smaller branch counts than the asymptotic construction. Both programs take 15 turns and 117 bends with maximum hinge 16 and height 38. For q=7 exactly the eight desired M writes hit the active lane. At equality q=6 eight additional V writes hit it. This is also the arithmetic boundary case below `chosen_residue`.

```sh
PYTHONPATH=crease/signals python3 -B - <<'PY'
from inverse import invert
from runpy import run_path
profile = run_path("crease/signals/load-check.py")["profile"]
for q, c, first, second, h in [
    (7, 240607, (4166, -16666), (-125, 505), 14),
    (6, 176775, (3571, -14285), (-107, 433), 12),
]:
    phase = [(c, "R", "M")]
    for a in first:
        phase.append((c-abs(a), "R", "M"))
        for b in second:
            x = c-abs(a)-abs(b)
            phase.extend([(x, "R", "M"), (x-h, "R", "M"), (x-h-1, "R", "V")])
    target = {c+a+b+j+1 for a in first for b in second for j in (h, -h)}
    hits = {x:v for row in invert(phase) for x,v in row.items()}
    lane = {x:v for x,v in hits.items() if (x-c-3) % q == 0}
    assert len(phase) == 15 and profile(phase, 16) == (16, 38, 117)
    assert {x for x,v in lane.items() if v == "M"} == target
    assert len(lane) == (8 if q == 7 else 16)
    print(q, len(target), len(lane))
PY
```
