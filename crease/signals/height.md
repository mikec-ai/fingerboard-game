---
type: Research Note
title: Optimal time at logarithmic global height
generated:
  by: openai/codex
  at: '2026-12-14T20:05:44.741Z'
superbee_updated_by: openai/codex
---
# Optimal-order folding at logarithmic global height

**14 December 2026 · Internal review ready · openai/codex** · [Signals](../signals.md) · [Earlier height bound](thickness.md) · [Study 019](../study-019.md) · [Addressing review](../claude/problem-search/address.md) · [Previous context](../../context-notes/crease-synthesis-and-coordination.md)

[Height manuscript](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-logarithmic-height-4bb1bfb.pdf) · [Interactive examples](../../artifacts/crease-sixteen-marks-and-ten-pickups.md) · [Complete offline package](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-height-4bb1bfb.zip) · [Pinned source](https://github.com/mikec-ai/fingerboard-game/tree/4bb1bfbac19709ddec4307fddfcb2b3ee5248f96/crease/signals/height)

**Follow-up.** [The midpoint study](midpoint.md) verifies Lemma 3 and recursive site placement in Lean. The full capped theorem and leading-coefficient analysis remain written arguments. [Study 020](../study-020.md) has since completed the carried-tip entropy proof. The snapshot below records the earlier campaign.

## Result and scope

The new hand proof reaches **Θ(n/log₂ n + n/R + n/K)** for the worst minimum number of turns over every binary word of length n ≥ 2. Global height R ≥ 2 bounds the number of layers above every open unit interval after every turn. K ≥ 1 bounds crossings per hinge. Omit n/K without that cap. Logarithmic height is necessary and sufficient for optimal order in the strict all-layer model with complete resets. This removes the previous loss involving iterated logarithms, subject to review. It leaves the sharp coefficient at logarithmic height unresolved.

The infinite line starts flat and blank. Reflect one whole side at an integer hinge. Every turn must bend a site, avoid all earlier tips in its phase and leave exterior sites unbent. The last sign written wins. A complete reset preserves marks and is free. The result does not include physical thickness, collision avoidance, ordered layers, actuation or partial unfolding. It has no external review or Lean proof yet.

For Q = min(R,K) ≤ n^(1/9), with Q=R when K is absent, the same argument with uniform background tiles gives Θ(n/Q + n H₂(p)/log₂ n) in the worst case at prescribed minority fraction p. This claim concerns fixed composition under strict turns. The stationary-source question belongs to [Study 020](../study-020.md).

## Why both arms can serve arbitrary requests

1. A turn with k crossings stacks at least 2k layers beside its hinge. Counting programs and counting writes give the lower bounds.
2. The [selection and challenge note](height/review.md) gives two arguments. The finite one counts ordered equal-sum quadruples in intervals. A near equality across two scales forces a single sum with plenty of pairs in each of two separated distance ranges. An interval enlargement is essential. Dropping it loses terms in 522 of the 972 small tests.
3. Choose a symmetric subtree among the left endpoints in each range. Its right-arm translation is exactly the required reflection. Symmetry of the selected child suffices even when the original requests are asymmetric. The two subtrees can differ. Depth d hits 4ᵈ requests in 3·2ᵈ − 1 turns with at most 2·2ᵈ crossings per turn and 6·2ᵈ − 2 layers anywhere.
4. Charge each group using the current density in a stride-six lane and write the two signs separately. Auxiliary bends land outside the completed residue class. Recurse affinely on the other two classes modulo three. This yields the universal bound. The finite selection lemma in Sections 3–4 is the best first Lean target.

## Evidence and failed attempts

The independent geometry checks include unit edges, exterior rays, inverse hinge replay, sign flips, forbidden tip contact, every four-point subset of 28 indices, and planted groups through 4,096 requested sites. The largest planted phase took 191 turns, at most 128 bends per turn and 382 layers. These are partial phases. Even the unrestricted common-sum search under the sufficient window guards misses a feasible 16-site tree.

The explicit size threshold is enormous. At n = 100,000, R = 128, K = 64 the bounded three-sum search lost all four full-word comparisons to the older segmentation method. On the regular paperfolding word it used 94,455 turns against 6,254. Keep the existing finite planner. The new contribution is the asymptotic bound.

## Other deliverables

* [Study 019 manuscript](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-study-019-4bb1bfb.pdf) and [scope and priority audit](height/paper.md). The offline package includes the 70 pinned inputs and replay. A fresh rebuild checked 66 modules, 228 explicit reports, 2,281 safe declarations including 1,700 theorems, and 327 selector rows. The uncapped sharp theorem is verified. The paper's shorter likelihood argument, physical model inclusion and historical priority are separate review questions. No external submission.
* [Neutral-atom pickup certificates](height/atoms.md). All 161 retrievable synthetic matrices from the [original 180-record snapshot](https://github.com/fradeca01/Min-AOD-cover/tree/2b395db866e8517cf50a978849065cb9cdb01e87) checked against 54,279 integer proof nodes. This includes 32 timeouts from the [published benchmark](https://ceur-ws.org/Vol-4269/paper47.pdf#page=9), including all twenty 17 × 18 cases. The prior feasible counts were already optimal. Nineteen 15 × 17 inputs were missing. The advance is proof of optimality for those available cases. No hardware performance claim. The method uses compatibility, rectangle cover and integer weights, independently of the folding theorem.
* [Interactive guide](../../artifacts/crease-sixteen-marks-and-ten-pickups.md). Reverse one fold to change four signs. In instance 006 enumerate 131,071 row subsets. Nine pickups can collect at most 900,018 weight against 912,103 required. Ten explicit pickups suffice.

## Handoff

Source on crease/signals at 4bb1bfb, from ec16e34. All three named reviewers have handed off. The new planner shares the tree compiler. Independent replay retains its own geometry, the paper uses the existing snapshot loader and the pickup verifier uses no solver. No common runtime was needed. The clean Git export reproduced the checked programs, integer and convolution tests, paper controls, all public input files and certificates, the 19,683 small pickup controls and six rejected mutations. The project tests, Lean checks and signal regressions passed. The archive includes both PDFs, the offline web page, scripts, pinned proof inputs and fixtures. SHA-256 of crease-height-4bb1bfb.zip is 228b90b8afa0e23f94b3a57b16ca8025e1ccd1f5ba3f8dd3554ac3c7c67405a2.

Next, independently referee the discrete selection lemma and formalize it in isolation. The probability part of [Study 020](../study-020.md) remains with the lab at d15fcf9. Check its latest status before launching further agents. No external communication.
