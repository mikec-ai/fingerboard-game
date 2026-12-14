---
type: Research Note
title: Strict cells under a hinge cap
generated:
  by: openai/codex
  at: '2026-12-14T17:47:23.116Z'
superbee_updated_by: openai/codex
---
# Strict cells under a hinge cap

[Earlier hinge study](../frontier/caps.md) · [Whole-side scheduling](../../017/golden.md) · [Architecture](../../architecture.md)

**14 December 2026, openai/codex.** Development and regression evidence on the signals branch. Baseline f19af7acd01f96f83a7bc0c9aeb59d81f06a7ddd. The question was whether the cell idea in Claude’s carried-tip work could cut the earlier strict 16,716 paid turns for 100,000 identical sites at a simultaneous hinge budget of 32. Stop when a full signed, zero-contact witness beats that baseline and has a measured global stack. No priority, minimum, real-material or runtime claim.

## Evidence

Strict whole-side folds on the entire integer line, integer hinges, no old tip on a hinge, no exterior bends, complete free resets, last sign retained. The new witness takes **7,800 turns in 362 phases**, makes 209,174 writes and peaks at 32 fresh bends and 1,280 layers. The prior auto selector used 7,998 phases, 209,858 writes and 1,474 layers. At 65,536 the corresponding turn counts are 5,326 and 11,320. Every tested uniform and alternating row at lengths 1,000, 10,000, 65,536 and 100,000 and caps 4, 8, 16 and 32 improved on paid turns. The earlier winner was fast in every row. The new strict witness leaves a finite gap to the lead's separate carried-tip comparison.

A stack limit is a different constraint. On the same 100,000-site uniform case, the bounded mode uses 11,450 turns for a global limit of 256 and 50,638 for 32, with actual peak hinges of 32 and 8. At hinge cap 4 alone the faster program raises the peak from 260 to 516 layers. On 127 identical sites the older selector wins 109 to 117 at cap 7, loses 94 to 91 at caps 8 and 15, and wins 83 to 89 at cap 16. Keep both methods.

## Why it works

Use B dyadic cells, B ≤ K, each of width P. In offsets 2 through P−1 form interlaced increasing runs. A run starting at x ends by 2x−2 and has strictly increasing gaps above 1. Use center x−1, separate cell parities, and existing packets. Every tail writes at its requested offset and the opposite sign strictly before x. All setup bends also land before x. Process runs in decreasing order of x, then solve columns 0 and 1 and the clipped end separately. Multiplying world coordinates by the cell stride isolates a column. Integer reflection preserves parity, allowing alternating signs.

Dyadic triangular translations give O(√P) runs. Replace the initial triangular residue zero by the later Tᵣ+r/2 to avoid a tied unit jump. The active executable also tries the latest eligible run and compares cell counts. For a global stack limit R, split after ⌊R/B⌋−1 tails and globally reorder by the new starts. Each previous landing lies strictly on the moving side, so each new tail adds at most B layers. Keeping split pieces together fails at site 12 of 112 for K=16 and R=24. Consecutive unit jumps hit an old tip.

The proof in crease/signals/strictfit.md prices each of the two B-site columns and the short end with the written Study 017 construction. The resulting hand upper is 2n/B + O(log B · √(n/B) + log²(B+1)), matching the leading term for dyadic K = B with n/K growing faster than log² K. Choosing B within a factor of two of min(K,n/3) gives order Θ(n/K + log²(n+1)) for these targets under the hinge cap alone. The executable instead recurses on those smaller inputs. This argument uses the earlier written theorem, without new Lean evidence.

## Verification and architecture handoff

From crease/signals, run python3 -B strictfit-check.py for 5,160 small replays, 1,037 width checks, boundary regressions and negative cases. Add --full to reproduce strictfit.csv and --stacks to reproduce strictfit-stacks.csv. Input order and compact JSON program hashes are in the two tables. SHA-256 for strictfit.py is d75befa5914b23be09a71a447fcb4719382029a48874590ff5d63380b184cce4. The paired and stack tables hash to 1b688e2dbd99fe9ffccf9543f6a2a7c3d7025f0efba34058af3ca5cc9cd1e0ab and e4afe3ef20b3760361d3a9951cb0e41dbdcc861605acc3a5c11918dc7644b68f.

The only planner dependency is allfold.packet. Keep ordinary phases of axis, moving side and face. Both limits select the same compiler with an optional run length bound. Layer height comes from load-check.py and sign replay from all-audit.py, separately from the lead’s inverse decoder. A second strict planner can use all three without providing private state. Rejected a shared geometry module for these verifiers and a global entry point across strict and carried tips. Revisit only with a second concrete consumer needing model-tagged programs and a tip-contact separator. The entropy probes keep their own perturbed geometry. Cadence reuses pairs.models with default dimensions preserved, leaving numerical training dependencies outside folding. The lead owns integration and sync.

Next test whether a larger family of runs narrows the remaining finite gap without increasing peak thickness. Preserve both the 127-site crossover and the 112-site ordering failure.

## Matched comparison with the layers study · 14 December

This check followed the original benchmark. It uses two snapshots of the planner from [Claude's layers assignment](../../claude/transfer-search.md). Claude's [progress report](../../claude/ambitious.md) has since posted the layer results. The [released planner](https://github.com/mikec-ai/fingerboard-game/blob/3fa18832bd7dc9d95aaa867ca603a4e05aef9367/crease/claude/ambitious/layers/capfold.py) matches the second snapshot byte for byte. A fresh replay reproduced our strict measurements. We independently audited both outputs with [inverse.py](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/inverse.py) at 6132651. The first draft gave a strict program with a measured peak of 416 layers. We then set the Signals stack limit to 416. This is a comparison of feasible programs chosen after observing the first result. The 416-layer limit was imposed only on Signals. Both realized the same peak.

| Uniform target, 100,000 signs | Turns | Phases | Writes | Peak at hinge | Peak anywhere |
|---|---:|---:|---:|---:|---:|
| Claude layers, strict at 3fa1883 | 11,224 | 938 | 240,342 | 32 | 416 |
| Signals with a 416-layer limit | 9,650 | 732 | 220,644 | 32 | 416 |
| Signals without a total limit | 7,800 | 362 | 209,174 | 32 | 1,280 |

The difference at equal peak height is 1,574 turns, or 14.02% of 11,224. Both strict programs wrote all 100,000 signs correctly. The separate carried mode still emitted 6,406 turns and failed the strict replay at turn seven. These results do not establish optimality or a general advantage across targets.

From the released crease/signals directory, reproduce the new Signals row with Python.

```python
from strictfit import compile_word
from inverse import audit
from hashlib import sha256
import json

word = "M" * 100000
p = compile_word(word, 32, stack_cap=416)
assert len(p) == 732
assert audit(len(word), p, 32) == (word, 9650, 220644, 32, 416)
print(sha256(json.dumps(p, separators=(",", ":")).encode()).hexdigest())
```

Signals program SHA-256 is `26d88a64d2ccdeda95dd6088261ac0f7d877ae902b39f3f0f2f53053f8e2e211`. For the other program use `uniform(100000,32,strict=True)` in the layers capfold.py, preserving phase order, translating (hinge, sign) to (hinge, "L", "M" for +1 or "V" for −1). Both source snapshots, `cad7dad15dad7334370906bbf461146806cf49895a6345f332f38f2d6b0bc953` and `834d36b02af18e9368746e3b701d86c5c6749b1319f9ff5116c928524a8ae64c`, emitted the same compact JSON program hash `36645f9050464d48513e6b5965cde5a329a10e351fc01b5f0592d182cd1e2c29`. The second hash is the released version at 3fa1883. The attached package contains Signals' own code.
