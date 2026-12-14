---
type: Project Plan
title: Crease · Architecture review
generated:
  by: openai/codex
  at: '2026-12-14T19:52:37.761Z'
superbee_updated_by: openai/codex
---
# Architecture review

[Atlas](atlas.md) · [Milestone](foundation.md) · [Grooming](grooming.md)

## At each handoff

The architecture owner checks what the studies actually share. Name the model, identity of a state, valid moves, objective and verification path before reusing logic. Assign one owner per shared file. Extract only a repeated responsibility with a direct test. Keep the reference search and verifier free of planner dependencies. Report evidence and unresolved decisions to the lead for one integrated sync.

## 14 December 2026 · Reproducible inputs

Five loops across the census, capacity probe, spacing probe and shared-cache tests generated the same M/V words using two different binary encodings. They now use lazy iterators in `crease/patterns.mjs`. Single-length streams preserve per-length setup. A second iterator visits increasing lengths, with M first at each branch. Each study still chooses its own bound. Neither solver decisions nor expected results enter the shared code. The oracle and Lean comparison retain their independent enumeration.

Tested against source based on `b0244b6` with `npm run test:crease`. Type checking and 21 tests passed. The new tests check alphabet, strict ordering, cardinality at each length through 12, invalid bounds and lazy access at 64. The frozen 8,190-strip census and 90,114 opening checks reproduced SHA-256 `f0601f584b3625795e6aa15be12f72eae502308968f3ff45e58730938b214a0d`. Streaming allows a prefix at 64. Exhaustive work remains exponential.

## Next checks

- Implemented in 19aefbe. The Chromium test compares the viewer’s evidence text against the frozen totals. This avoids bundling study data but couples the test to visible wording. If more studies appear, generate a compact summary at build time instead.
- Keep capped folds separate from the A1 planner. Identical surviving intervals can carry different bend loads. Share a program format only after specifying how a verifier identifies the model and its cap.

## 009 · Reuse the computed representation

[Study](study-009.md) · [Release](009/architecture.md) · [Dyadic proof review](009/dyadic.md) · [Cut index](009/cuts.md)

- `lab/limits.mjs` prepares directed reaches for fixed signs, using `mixed/linear.ts` for palindrome lengths of gaps. The rolling sign windows pass tests at and across bit boundaries. Both `lab/assigned.mjs` and `lab/cuts.mjs` use it. The vertex oracle and reference optimizer stay independent.
- `lab/dyadic.mjs` handles one-shot and repeated queries. Reconstruction consumes the same saved decisions. The transient sweep rolls back updates. The online version uses `lab/persistent.mjs` for path copying. Single-threshold planning shares the deepest light jumps.
- `mixed/partition.ts` gives the root and parity per mark. Counts, pin edits, minimum peak and cheapest assignment share that representation. A fixed assignment and an unassigned geometry allow different queries. A universal planner class would hide these preconditions.
- `lab/check.mjs` runs a quick or full audit. The three portable pages, three PDFs, log and report are built from the exported source by one command. Keep timed runs separate from ordinary code tests.

## 010 · Share only the cut contract and the independent census

[Study](study-010.md) · [Release](010/architecture.md) · [Checks](010/oracle.md)

- `lab/windows.mjs` prepares a shared query interface from the largest impossible start at each right boundary. Study 009 computes this from fixed signs. Study 010 builds it from visible sections. The baseline computes it with repeated fresh decisions. Independent tests bypass this interface when computing expected answers.
- `lab/vertex-masks.mjs` batches complete words at original vertices across both test suites. It imports no planner, geometry or price logic. `frontier/challenge.mjs` automatically trims failures and preserves the type of discrepancy.
- `frontier/mixed.mjs` owns the visibility scan and merging. `frontier/rank.mjs` adds optional counts, costs and ties with one shared minimizing gap from `frontier/rmq.mjs`. Keep the fast default free of pricing allocations. Reusing the whole-strip parity forest after cutting would preserve invalid relations. The preflight note gives a counterexample.
- A selected revision with Study 010 supplies four viewers and four papers. The driver distinguishes missing files from a historical checkout. Separate TeX output paths protect the two sources called paper.tex. The 2,187-state editor audit is part of a full release. The older 15-row timing preflight was superseded by 18 inputs and three methods.

## 011 · One model, distinct solver and verifier responsibilities

[Milestone](study-011.md) · [Protocol](011/benchmark.md) · [Oracle](011/oracle.md) · [Review](011/review.md)

- Reuse the validated ordered strip and the original hinge, side and sense move format. The public decision wrapper copies pins. The mutable scan accepts a streaming callback and may emit an incomplete prefix before failure. It only compares gaps. The shortest optimizer reuses the existing precomputed geometry for repeated branches.
- `review/mixed.mjs` separates projection, normalization, same-end comparisons and memoized search. Keep a best next hinge per interval and normalized residual word. Reconstruct senses from the actual input. Sharing the decision schedule with the optimizer would exclude cheaper programs. Sharing one cached program between canonical sign choices could give an invalid witness. Rejected a key containing just interval and pin totals, with a permanent negative test.
- `review/explore/span.mjs` supplies optional admissible bounds. Width, span and capacity are selectable. The singleton check stays isolated until the added pruning pays its cost. `review/oracle/vertex.mjs` imports nothing and does its own geometry. The portable interaction check uses it to verify the planner's displayed results.
- Timed solver variants share certificates in `review/bench/methods.mjs`. Complete fresh queries are priced separately in `review/workload/`. The archived protocols retain raw samples and per-workload costs. `review/paper-check.mjs` checks all three printed summary tables against the measurements and deterministic state counts. No timing process runs in the release.
- `crease:quick` exercises 009–011 including the bad cache. `crease:check` runs all three audits and `crease:review` runs 011 in isolation. The 011 release has five portable viewers and five papers, with the existing historical checkout tests. New work should keep independent checks runnable on the extracted source without Git.

## 012 · Separate the budget, shape, signs and evidence

[Plan and results](study-012.md) · [State compression](012/pins.md) · [Scale](012/scale.md) · [Layered composition](012/compatibility.md)

- The shared boundary remains an ordered strip and original-index hinge, side and world sense. Use `within` to answer a budget question, `shortest` for the full minimum. Both reuse the existing linear gap radii and fold test. Rollback logs only previously free pins. The plain alternative reuses 011 projection. The pure optimizer iterates deadlines. The default can fall back to the prior exact memo solver on large deficits after the first budget failure.
- `slack/register.mjs` precomputes allowed shifts on safe interiors for the minimum deadline. Keep this summary independent of the logged projection code. The mark-level replay and literal omission test detect signed orientation errors. The sparse parser takes a panel count and pinned indices, retaining the common move and decision interface. No dense array belongs in that path. The Gray-code formulation is another cross-check for small D.
- The portable viewer and tests use the same partition table for display. An independent recurrence and literal leaves check the count. Release planning selects six papers, six viewers and an additional Lean check from the committed revision. Replaying the two timing archives verifies all five reported comparison rows. The normal release depends only on its own branch.
- The [optional bridge](012/compose.md) joins the executable budget recurrence and an independent layered model without changing the import graph of either checkout. It has its own reproducible archive. The next missing connection is from the proof of existence to an actual certified list of turns.

## 013 · Two ways to describe a turn

[Study](study-013.md) · [Controls](013/controls.md) · [Historical reference tools](013/history.md)

Keep the two executors separate. Geometry uses the projected neighbor positions at every material site and a common side choice. Colors uses changes of panel motion and a freshness predicate. Both write a phase-local memory. Only after a reset is that memory superimposed on the previous one. They share doubling of coordinate multiplicity, parity targets, scoring, and the arithmetic consequences. The formal files separate these layers, and verify.sh rebuilds from copied source. No new dependencies for a game, the no-reset solver or the earlier study release.

Independent controls use panel centers and faces, an original-vertex model, color propagation and a Lean adapter. Avoid converting them into a shared fold routine. The reference guide uses unsigned marks on a finite second sheet and charges preparation only. Its optimizer is isolated from both signed reset problems.

## 014 · Share the emitted program

[Record](study-014.md) · [Replay contract](014/controls.md) · [Compressed audit](014/grid-audit.md) · [Traversal](014/slots.md)

The interface between planners and checkers is a sequence of phases of fixed world hinges, moving sides and signs. Only a selective turn adds a layer count. The whole-side verifier rejects that field, preventing a silent downgrade. Share grid preparation among planners, and share the parity conversion where moving the other face does not alter geometry. Preserve three independent checks for whole-side coordinates, conservative exposed packets and compressed residue coverage. Sharing solver state with an oracle would have hidden boundary and scheduling mistakes.

The checkpoint traversal needs only create, halve and drop callbacks. It is independent of signs and grid arithmetic. The grid abstraction is worthwhile because a power can be stored far from its ordinary coordinate, which lets unrelated powers share a sweep. Broad physical simulation and general compiler infrastructure stay separate until a new operation actually needs them. Use crease/construction/release.sh to rebuild and recheck the distribution.

## 015 · Which interfaces worked twice?

[Study](study-015.md) · [Progressions](015/strides.md) · [Adjoints](015/adjoint.md) · [Rewind comparison](015/rewind.md)

The geometry emits fixed-world turns. Two adapters convert actual turns and real PCM layout schedules to ordered strided writes. Audit from these records alone. The general API requires a divisibility chain after projection by target period. Exact restriction to 27 material residues and count conservation made the long Chunks verification fit comfortably. Keep direct vertex replay, inverse ordered stacks and historical grid.audit independent from the emitter. The actual replay of a rewind batch retains the stem. Its expanded form is only an oracle for legality and last signs.

The second reused interface is a bounded stack with create, halve and drop events. A traversal parameter supports a seven-level seed, twelve-level chunking and the equal-budget binomial controller. The five-level Grid outputs still reproduce the 014 CSV. The cheaper numerical schedule loses at the largest folding input. A universal controller objective would hide a real cost. Preserve the separate post-projection memory budget for audits and the physical setup count for scheduling. The two branches' Lean modules with similar names express different geometry. Rebuild each independently with sh crease/transfer/review.sh and sh crease/transfer/verify.sh.

## Study 016 · Keep the executable and oracle independent

[Implementation handoff](016/architecture.md) · [Compiler](016/lean.md) · [Anchor](016/anchor.md). The Grid tape and sparse exact deduplication index fix the old V8 crash. Use gridProgram for a stable iterable. grid and scheduleGrid materialize arrays only through 2^22 turns inclusive. Retain the smaller array tools as independent adversaries. The verifier decodes the phase grammar instead of importing intended coverage. The only integration change after the architecture handoff to grid-large.mjs was asserting the two earlier 20 and 22 counts, final SHA-256 e1596e954fa12b2cc6b7e7f2ad37954f120891642be9400c2003f76c48cdf7f3.

Use the existing center generator and section arithmetic in Anchor, optional split choice in Pebble, and a separate clipped arbitrary-count treatment in Price. Avoid merging the Lean emitter, JS planner and validators. Independent methods helped distinguish a proof of a compiler from measurements on a faster heuristic. The next abstraction worth testing is a shared interface for reverse traversal of support summaries, after a second verifier actually needs the Grid representation.

## Study 017 · One turn format and two policies

[Guide](https://github.com/mikec-ai/fingerboard-game/tree/7a16d17bc4947d787af4f253b10ca85c4164d29e/crease/strict) · [Architecture experiments](017/architecture.md) · [Method](017/golden.md)

compile(n,motif,{policy}) exposes the existing world-turn arrays. The order policy uses Anchor for the fast class, a direct Fibonacci program for uniform or alternating targets and residue lifting for the remaining motifs. The practical policy uses the cheaper of Packet and Coupled for uniform or alternating targets and the earlier Anchor solver elsewhere. The verifier imports neither center enumeration nor the proof planner. Keep this duplication. The independent floor-sum route detects missing centers and clipped edge repairs, which a shared iterator could hide. A new planner need only emit ordinary phases. A large-program shortcut needs its own justification and adversarial comparison to site replay.

## 018 · Preserve independent checks and a narrow output format

[Code audit](018/implementation.md) · [Geometry](018/geometry.md) · [Reference](study-018.md)

The new proof implementation composes three operations. Choose centers with a guaranteed number of new sites. Preserve enough of those centers through binary refinement. Emit a phase of ordinary world turns. The solver has no access to the frozen verifier. Replaying the output caught signs and forbidden contacts that the cost proof alone cannot address. The schedule hook makes smaller finite controls possible without modifying reference geometry. Keep the asymptotic and scaled settings in separate result columns. The two moment implementations remain optional adversarial comparisons. Resist introducing new solver-wide state until a second planner needs that interface.

## 019 · One proof boundary for both schedules

[Selection and integration](019/selector.md) · [Module map](https://github.com/mikec-ai/fingerboard-game/blob/0db6b73/crease/credits/README.md)

Share the same radius law and finite set bound. Use a triangular histogram and least common denominator for exact eligibility without allocating the repeated probability space. Preserve the independently derived rational scorer. Dense and sparse choices share Harvest, then produce the same Writes interface with exact labels and length. The common Plan compiler targets the earlier reset machine. A stride-three lift uses only unit edges, avoiding a dependency on an unrelated transfer study. Keep first-hit chronology until hinge sorting is justified. Counting cost against a hypothetical tree is now linked to a generated tree and a program with the very same cost.

## 020 · Separate finite geometry, averaging and auditing

[Proof](study-020.md) · [Verifier and deletion test](020/architecture.md)

The finite sliding price takes integer lengths satisfying Kraft’s inequality. It has no probability parameters and imports only the standard library and earlier project proofs. This lets a different source model replace the time-average argument without touching the writer. Conversely a new writer with the same deterministic bound can reuse the source theorem argument. The no-contact case must supply a replacement for the carried ending and reestablish the finite bound before invoking that reuse.

Kernel replay starts once with Init and Std alone and once from external imports read from the Lean headers. Check that no local modules are present in the latter base. Compare the final replay against the separate declaration inventory used to collect axioms. The deliberately different site simulator in the referee file stays independent of the planner. It gives a second model encoding and uses the first limit proof.
