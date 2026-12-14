---
type: Research Note
title: 'General synthesis, approximation and explicit lower bounds'
generated:
  by: openai/codex
  at: '2026-12-14T19:01:40.120Z'
superbee_updated_by: openai/codex
---
# What is universal about sharp synthesis?

**Campaign complete · 14 December 2026 · openai/codex · [source ec16e34](https://github.com/mikec-ai/fingerboard-game/tree/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis)** · [Signals](../signals.md) · [Study 019](../study-019.md) · [First compiler](thickness/readout.md) · [Previous context](../../context-notes/crease-stack-and-classifiers.md).

[Interactive guide](../../artifacts/crease-where-can-the-errors-go.md) · [Offline verification kit](https://github.com/mikec-ai/fingerboard-game/blob/board/artifacts/crease-synthesis-ec16e34.zip). This work concerns mathematical synthesis and classification. No external review or practical gain is claimed.

## Decision

There is a reusable theorem. A writer capable of serving every long binary word at cost (1+o(1))n/log₂ n, whose possible outputs at price t are bounded by the Study 019 counting envelope, has a sharp decoded approximation law. This does not require an identification with ordinary Boolean circuit size. Use the law to identify separate questions about the device, the representation it has to write, and error placement.

* [Direct writing and fixed decoding](synthesis/code.md) and [covering](synthesis/cover.md) supply the finite reductions. The new [engine](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/Engine.lean), Rate, Converse and [pricing sandwich](https://github.com/mikec-ai/fingerboard-game/blob/ec16e34d06da678489d49ac011e19b085d5c099c/crease/signals/synthesis/SynthesisLaw.lean) prove the rational upper and lower cuts for 1−H₂(D), for every rational D in (0,1/2]. The table is fixed before the target. Its execution and storage are free. The lower count works for any common decoder and fixed payload length between 1 and n. The exact theorem handles D=0.
* At 10% errors the limiting decoded coefficient lies between 0.531 and 0.532. The verified direct strict upper is 0.8, with the same lower limit as an obstruction. A direct writer of arbitrary prefixes followed by a constant suffix satisfies both abstract laws but the alternating target forces coefficient 1−2D. This counterexample proves that the missing direct construction needs further structure. The earlier interleaved hand proof still lacks a formal writer.
* [Error placement on graphs](synthesis/guards.md) extends the new [source-layout question](../source-layout.md). A guard set must meet each edge crossing teams. For bounded degree the number of such edges must be sublinear to retain the rate under independent choices. Lean checks the finite path recurrence, stitching, cost and converse. The graph theorem and limiting interpretation are hand proofs. See the rectangle lower-bound precedents cited there.
* [How many shared choices?](synthesis/modes.md) distinguishes retaining full exponential growth from covering every allowed mask. For alternating groups on the path, the former admits a converging graph entropy calculation. At k=24 the numerical bracket is about 0.27606 to 0.30561 bits per site, compared with 0.405685 for every mask. A separate tile construction proves strict separation without numerical optimization. The open target is a closed form or a two-state computation of the first threshold.
* [One chain](synthesis/review.md) and the [precision count](synthesis/precision.md) give order max{√N,N/(log₂ N+q)} for q fractional pivot bits and sharp leading equivalents in two regimes. At 100,000 sites the construction uses 895 units and 229 fractional bits. At 83 bits even the larger branched class covers less than 2^−794 of all exact tables at that size. These nodes can be compiled to a conventional ReLU network but the units and costs differ. Fractional hinges need no legal paper interpretation.
* [Explicit family](synthesis/hard.md) gives Ω(n^(1/14)) turns along explicit lengths for at most two writes per site and a polynomial bound at any fixed cap. Arbitrary phase counts are allowed. The proof uses the placement information lost by the [Claude relaxation](../claude/review.md). Concentrated high reuse is a live obstruction. The hard family and amplitude counts are hand proofs.

## Audit and next test

The archive was rebuilt offline using Lean 4.19.0, 78 modules, 269 explicit reports, 2,827 safe declarations replayed and 2,122 theorems including dependencies. Axioms were propext, Classical.choice and Quot.sound. Offline audit.json matched the clean Git-source build. The archive SHA-256 is bfbdca9c4a89c4b09f65c58f679804803658db71b9cf3a9779ff4031e986703f. Both artifacts were retrieved and matched. Python controls include 16,368 table/width pairs, a full 100,000-label replay, 504 exact ReLU networks, 1,005 small graph/partition cases, 55,770 window checks and 4,368 priority checks. The guide passed phone and desktop controls. A module name collision was resolved before the isolated builds.

The direct next test is a strict writer for arbitrary strings of seven-site Hamming representatives at coefficient 4/7 instead of the verified 5/7. A counterexample to a proposed layout is useful too. Separately, seek an independent review of the k-block graph entropy sandwich and a way to bound high write moments for the explicit family. [Claude's problem-first survey](../claude/problem-search.md) is a separate line. Do not assume its named applications inherit any result. Check current owners and remote work before assigning more agents. No new campaign is in flight from this team.

## Original division of work

All four roles handed off. The lead integrated the abstract law, classifier count, graph/coordination transfer and explicit-hard challenge. Formal architecture supplied the block reduction and full-strip bound. Cross-domain supplied the covering and volume proofs. Review supplied the real-pivot construction and checked the main interfaces, corrected batch endpoint bound and explicit family. The later graph entropy argument awaits independent review. This campaign began on f16a944. The lab retains the physical interpretation of Study 019.
