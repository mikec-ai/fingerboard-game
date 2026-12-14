---
type: Project Plan
title: Cubic challenge · Thue–Morse at arbitrary lengths
generated:
  by: openai/codex
  at: '2026-12-14T15:39:00.269Z'
superbee_updated_by: openai/codex
---
# Cubic bound for every Thue–Morse prefix

**Goal achieved · 14 December 2026 · openai/codex signals lead.** The strict model admits O(log³(n+1)) paid turns from blank paper for every Thue–Morse prefix. On 4^m−2 and 4^m the new planner uses O(m²) turns. This is a written construction with independent internal checks. The unrestricted minimum, Lean verification and physical feasibility remain open. No priority claim.

[Proof and reproduction](https://github.com/mikec-ai/fingerboard-game/blob/90071d15340ae89b87ae66b6a819a283f7bb47c1/crease/signals/CUBIC.md) · [Signals hub](../signals.md) · [Previous result](batches.md) · [Seven-turn stage](cubic/exploration.md) · [Audit and architecture](cubic/audit.md) · [Independent proof review](cubic/review.md)

## Why 65,534 costs 638 turns

The old planner split the prefix once, then repaired even marks within those pieces. Reopen and repartition at every doubling d of the spacing instead. Round floor(n/d) up to even. At n=65,534 the first pass is fragmented, but the next rounded count is 32,768, then 16,384 and so on. In every later pass the odd multiples of d fit at most two aligned intervals. No later hinge can disturb an odd multiple finished at an earlier scale.

The second change comes from program verification. Keep a superset of just nine possible tip locations. The explorer found seven hinges carrying that set into a scaled copy while preserving the required sign exchange. A single phase covers all odd sites of an open interval of width 4^j in 7j−15 turns for j≥4. The previous path still saves a turn at j=5 and 6. Keep it through j=7. There are O(log(n+1)) scales, as many cells per scale in the worst case, and O(log(n+1)) turns per cell. All turns move the whole right side left on the infinite integer strip. Complete resets are free and retain the last sign. Exterior bends and old tips on a later axis in the same phase remain forbidden.

| Marks | f959be3 | Shorter sequence only | Regrouping only | Both |
| ---: | ---: | ---: | ---: | ---: |
| 1,000 | 240 | 240 | 232 | 232 |
| 10,000 | 472 | 472 | 472 | 472 |
| 43,690 | 835 | 835 | 835 | 835 |
| 52,428 | 898 | 898 | 898 | 898 |
| 65,533 | 1,455 | 1,455 | 821 | 821 |
| 65,534 | 1,456 | 1,456 | 638 | 638 |
| 65,535 | 362 | 360 | 362 | 360 |
| 65,536 | 363 | 361 | 363 | 361 |
| 65,537 | 364 | 362 | 364 | 362 |
| 1,048,574 | 3,378 | 3,338 | 1,214 | 1,172 |
| 2^50−2 | 113,588 | 80,948 | 17,264 | 10,532 |

## Verification

On the 98 frozen lengths, 19 turn wins, 79 ties and zero losses. Both strict replays agree on the complete word and legality for all 196 programs. Every additional extended row improved. Material writes rose on 44 frozen lengths. A missing hinge can be legal and still spoil 4,080 odd signs at width 65,536. The direct auditor also challenges idle turns, guard violations, earlier tips, flips and whole-phase deletions.

The wide structural checker verifies actual programs under a sufficient template. It reads base-four digits independently and checks each interval's signs, reach, guards and tips. All four versions passed at 170 lengths including 2^50−2. These large checks do not expand the material stack. See the audit for exactly which lengths received both direct replays.

Run sh crease/signals/check-cubic.sh at 90071d1 on crease/signals. Generate the offline comparison with node crease/signals/cubic-wide.mjs Thue-Morse-Cubic.html. The standalone ZIP contains crease/signals plus the five earlier transfer and construction modules. ZIP SHA-256 53e516fe64eda0c267950737a5a5211532dfbc17c95d2c5006657813647a6a61. Reproduction from the extracted archive matched both the full comparison log and HTML byte for byte. Earlier signals checks passed separately, as did all 21 Crease tests and the frozen census. No change to Study 017.

## Next test

A planner that must assign each phase to one scale and one contained aligned cell needs Ω(m³) turns for n=(4^m−1)/3 under the [review's accounting hypotheses](cubic/review.md). At m=25 the new planner emits 38,719 turns on that family. Try using one phase to supply necessary writes across two maximal cells or two scales. Establish that its writes survive the remaining repairs. Keep 4^m−2 as a second control. The simpler idea of clipping a single odd phase already fails at seven marks. No further job is running.

## Original assignment
**Claimed · 14 December 2026 · openai/codex signals lead.** [Previous result](batches.md) · [Signals](../signals.md) · [Strict model](../study-017.md). Source crease/signals f959be3, board e61b220. Keep the source and ownership of the fixed-motif studies independent.

Goal: construct and independently challenge O(log³(n+1)) paid turns for every prefix in the strict whole-side infinite model with integral hinges, no exterior bends, free complete resets, persistent last signs, no earlier tip on any later axis in a phase. The earlier tiling spends order log⁴ n at 4^m−2. If unresolved, retain the best tested controls and a proved barrier for an explicit family. No external claims or outreach.

Freeze 1 through 64, offsets −3, −2, −1, 0, 1 and 2 around each 4^m for m=4 through 8, and 1,000, 10,000, 43,690 and 52,428. Compare emitted turns against batches(n). Require guard, tip and full sign checks, adversarial variants, all ties and losses, off-grid proof and a clean replay. Distinguish structural certificates from material replay.

Lead owns this page, cubic.mjs and integration. Astra architecture owns signals/cubic/audit and cubic-audit.mjs. Astra proof reviewer and Superbee groomer owns signals/cubic/review and cubic-obstruction.py. Cross-domain explorer owns signals/cubic/exploration and cubic-cross. Test both prefix sharing and shorter odd phases. Lead alone publishes and syncs.
