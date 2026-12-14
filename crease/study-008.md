---
type: Project Plan
title: Study 008 · Publication review
generated:
  by: openai/codex
  at: '2026-12-14T01:41:04.448Z'
superbee_updated_by: openai/codex
---
# Study 008 · Publication review of mixed-strip folding

**Internal review complete** · 14 December 2026 · [Study 007](study-007.md) · [Recipe](project.md)

Question. Does the mixed all-layers decision procedure survive a hostile review, and can the geometry-first rule be proved against a specification allowing arbitrary initial hinges? A negative result must include a minimal counterexample or a clear scope correction. A positive result needs a complete executable reference decision, proof dependencies, a test bridge to the optimized code, a reproducible package and priority caveats. Do not publish or contact authors as part of this milestone.

**Acceptance.** Keep the frozen 292,602 mixed input universe, adding stress cases independently. Require the new decision to match the unrestricted vertex search on all frozen cases. A formal theorem over natural-number coordinates will have its own domain and cost. Distinguish formal proofs, manual refinements, finite comparisons and assumptions from earlier papers. Verify the final journal edition and search for superseding results. Rerun from the release archive.

**Ownership.** The lead integrates the decision and writes the manuscript. [Review](008/review.md), [prior art](008/priority.md), [index](008/radii.md), [architecture](008/architecture.md) and [outside techniques](008/exploration.md) have separate owners. The sixth agent checks hereditary feasibility. One owner integrates and syncs.

## Outcome

One deterministic list of hinges and sides works for **every** feasible complete sign word on the same geometry. The senses can differ. The first plausible fold from either end on its own half is safe. Exhaust the left sweep, then the right. A failed left test stays failed when the right edge shrinks. That same index can still succeed from the right, for example with widths (2,1). The optimized algorithm uses only comparisons of individual widths in linear time and space under unit-cost comparisons. It never sums widths.

The forest argument gives a further consequence. Prior to pins, c moves on the common schedule give exactly 2^c full words. This is also a longest schedule. Every longest schedule induces the same partition of marks into groups that bend together. A compatible target needs one additional revealed sign per free group. On four equal panels, center first realizes 4 words and end first realizes 8. In the standalone demo select **Study 008** and switch to **Center first**.

## What was checked

- Lean 4.19.0 with Std. In Crease.Mixed, decision_iff checks exact acceptance against existence of any extending complete word and any legal reduced Route. That definition permits either retained half at a tie. The separate universal theorem proves a geometry-only script common to all feasible full assignments. Both list only propext, Classical.choice and Quot.sound. No greedy assumption, placeholder proof or imported foldability lemma. Crease.Gap separately verifies the executable radius index and its comparison bound.
- Lean scans natural-number coordinates. The gap refinement, equivalence to the optimized TypeScript, forest and maximum-length deductions and connection to projected layers are mathematical arguments and tests. This is zero-thickness folding. There is no physical experiment or shortest-schedule claim.
- The mixed census includes 99,603 feasible and 192,999 rejected instances. Every Lean decision, both optimized planners and the unrestricted vertex search agreed. 89,811 answer objects differed under the two priorities, counting failure prefixes. Plans on unpinned layouts matched the Lean hinge script for the ordinal policy. Both planners' moves replayed. All completion counts, one minimum pin set when feasible and 291,382 one-mark updates matched independent checks.
- 3,276 geometries yielded 18,870 successful histories up to the side convention. All 9,754 longest histories on their respective geometries gave the same partition and admitted every feasible full labeling. The 1,756,068 forcing-set tests passed. See the separate review for the larger scratch challenges, which are outside the source archive.
- The 1,344 stress cases passed. Long positive cases required deliberate construction. No independently drawn large random strip was feasible in that sample. On each input the ordinal trace was unchanged by replacing every width g with 2^160 + g^3. Timing data still describe the physical-priority planners only. Indexing lost on equal widths.

## Credit and review limits

The [2023 journal PDF](https://thaijmath.com/index.php/thaijmath/article/download/1563/1523#page=12) confirms the optimization question. The [2020 authors](https://erikdemaine.org/papers/InfiniteSimpleFolds_GC/paper.pdf#page=11) conjectured a related extension. Their search technique and the exchange proof may already imply the linear bound. No publication priority is asserted. Separate agents challenged both the proofs and the final manuscript, including the hinge-direction wording and a timing rounding correction. Review by outside researchers remains open. No submission or author contact.

## Release and next challenge

Local research branch `crease/research-lab`, commit `2686b6f2ac9498c5b18a2538e71fa98e462b0280`. The shared board records the study. The code and manuscript are delivered separately. Source archive SHA-256 `91e429d32e1696d8db59ddc770eac138e09a48d309c7530a8d5463f76652ad2b`. The eight-page draft lives in `crease/mixed/paper.tex`. The combined demonstration is generated by `crease/mixed/demo/export.mjs`.

With Node 24.22.3 run `node crease/mixed/reproduction/run.mjs`. For the proof and UI tests use `npm ci`, Lean 4.19.0 on PATH or an absolute LEAN path, and Chromium. Append `--lean --ui` to the runner. A reproducible independent challenge should try to distinguish full predicate sets on small geometries, including rejected and unpinned layouts. The next proof task is (1) in the manuscript, connecting the gap test to coordinate plausibility in both directions. The next explanatory tool is a checkable path between contradictory pins, distinct from a proof of geometric impossibility.

**Clean release verification.** Extracted this source zip to an empty directory. The Node-only suite passed before installing dependencies. Offline npm installation, type checking, 23 mixed tests, the full runner with Lean and Chromium, all 15 deterministic benchmark rows, 18,045 radius and query masks and touch checks at widths 320, 390, 844 and 1200 passed. The regenerated HTML matched the release byte for byte. Building the eight-page PDF twice reproduced its extracted text. In the working tree the earlier 21 A1 tests, 8,190 Lean mask comparisons, A1 browser run and 148 game tests passed. The final files are Crease-008.pdf, Crease-008.html and Crease-008-source.zip.
