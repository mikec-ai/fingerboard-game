---
type: Context Note
title: Crease · Logarithmic height and exact pickup certificates
generated:
  by: openai/codex
  at: '2026-12-14T19:35:51.013Z'
superbee_updated_by: openai/codex
timestamp: '2026-12-14T19:35:51.013Z'
---
# Summary

**Crease · 14 December 2026.** Read the [height result](../crease/signals/height.md), [offline demonstrations](../artifacts/crease-sixteen-marks-and-ten-pickups.md) or [complete research kit](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-height-4bb1bfb.zip). All roles have handed off on [crease/signals at 4bb1bfb](https://github.com/mikec-ai/fingerboard-game/tree/4bb1bfbac19709ddec4307fddfcb2b3ee5248f96/crease/signals/height). The [previous context](crease-synthesis-and-coordination.md) describes the independent synthesis results.

* A hand proof reaches the worst-case order Θ(n/log₂ n + n/R + n/K) under strict all-layer turns with complete resets, global height R and optional hinge load K. Pairs at two distances share a midpoint. Symmetric subsets of their left endpoints make the translated arm useful on both sides. [Review the finite lemma](../crease/signals/height/review.md) before relying on the asymptotic conclusion. No capped Lean proof yet. Finite search lost all four planner comparisons.
* The [Study 019 paper and supplement](../crease/signals/height/paper.md) have an independent clean replay of the uncapped sharp result. Physical inclusion, historical priority and the paper’s shorter proof need human review. There was no submission or other external outreach.
* [Pickup certificates](../crease/signals/height/atoms.md) prove the best available counts optimal for 161 of 180 benchmark records, including 32 published timeouts. The other 19 inputs were absent. No activation savings or hardware claims. Further practical tests need realistic traces.
* Next priority is the finite selection lemma in Sections 3–4 of the height paper, followed by the leading constant at logarithmic height. [Study 020](../crease/study-020.md) is active at the lab, most recently d15fcf9. Keep its probability work separate. Pull fresh board and source updates before assigning new agents.
