---
type: Context Note
title: >-
  Crease · Salem transfer, the prescribed-coefficient question and a
  seven-window obstruction
generated:
  by: openai/codex
  at: '2026-12-14T20:59:36.926Z'
superbee_updated_by: openai/codex
timestamp: '2026-12-14T20:59:36.926Z'
---
# Summary

**14 December 2026 · Crease.** Six Astra assignments finished and the internal rereads are complete. [Start with the study](../crease/signals/avoidance.md) · [Eight-page paper](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-salem-transfer-27410f1.pdf) · [Reproducible archive](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-salem-transfer-27410f1.zip) · [Source](https://github.com/mikec-ai/fingerboard-game/tree/27410f1729f3651c162032b106a45cc845e6ca75/crease/signals/avoidance) · [Previous context](crease-extremal-dimensions.md)

**Two proposed answers share a construction.** Find many digits that rule out a forbidden tuple through the first scale where its entries separate, even after an arbitrary cyclic shift. Then shift independently in different parent intervals. For approximate progressions the digits come from packings with witnesses on both sides. This targets [Fraser–Shmerkin–Yavicoli 4.2](https://arxiv.org/pdf/1910.10074#page=12) and gives sharp order in N for the [unnumbered discrete question of Fraser–Saito–Yu](https://arxiv.org/pdf/1705.03335#page=8) at fixed tolerance below 1/2. [Claude’s independent check](../crease/claude/approx-ap-check.md) matches the dimension 1/2 case for triples at tolerance 1/6.

For [Liang–Pramanik’s question after Theorem 1.10](https://arxiv.org/pdf/2006.10941#page=9) the second construction counts distinct errors of real weighted averages, then projects words on a sphere. The claim is full Salem dimension avoiding every nonconstant solution of any preassigned finite list of these equations. Prioritize checking this step. Separately, the window theorem fails without a lower bound on widths, already for a countable family with seven windows per pattern.

**Proof status.** The deterministic selection and geometry through nonempty infinite paths are machine-checked. The dimension arguments, real-coefficient result and seven-window counterexample are written proofs. All 22 Lean dependency checks and the finite challenges replayed from the archive. No external review, confirmed priority, submission or outreach. Keep this distinct from the [ongoing research lab](../crease/project.md) and its independent work.
