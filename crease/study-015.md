---
type: Project Plan
title: Study 015 · What survives a stricter rule?
generated:
  by: openai/codex
  at: '2026-12-14T05:45:09.799Z'
superbee_updated_by: openai/codex
---
# Study 015 · What survives a stricter rule?

[Recipe](project.md) · [Atlas](atlas.md) · [Prior work](study-014.md) · [Independent review](claude/review.md)

## Initial protocol

Starting source df9d6f7, board f45899a, Claude d6974a9. Test the most restrictive reading of the 014 problem. Infinite integer material, n interior sites, entire halves, complete resets. No previously bent tip may even coincide with any subsequent hinge in its phase. Require either sign of uniform and alternating targets. Seek O(log² n), with a proved alternative upper bound or a scoped impossibility result as a fallback. Seek a real extension beyond these words. Prove at least one new part in Lean. Bring the best available construction against an independent material or transcript oracle, including every illegal exterior bend. Equally spaced consecutive steps and a single illegally touched tip should fail.

Before tuning, freeze turn counts at n=2^j−1 for j in 5,8,10,14,20,30,50, the full 014 paper table. Score against the cheapest applicable previously feasible algorithm with the same no-contact rule, including a trivial singleton fallback. Compare with Pebble separately. Use median paired ratio with a 2× stretch goal. Include losses. No holdout claim. For intermediate n test both sides of powers of two and a fixed reproducible off-grid family. If using another comparison budget, name it separately.

Parallel tracks are the lead construction and generalization, independent competing construction in 015/packet, a formal proof in 015/lean, a dedicated board and claims critic in 015/review, architectural stewardship in 015/strides, cross-domain exploration in 015/adjoint and interactive demonstrations in 015/demo. The lead owns integration and sync. For strided writes, require the same exact last-writer operation on fold transcripts and a second data layout with real byte or array checks. Force a missing write, a wrong last sign or value, and an exterior write. Compare small cases to a dense oracle and try at least 2^50 sites. For reverse differentiation use a genuine physical or numerical calculation, check gradients independently, count both storage and work and compare a strong matched schedule. Report failures and approximation limits. This is an investigation of transfer, not a prediction of superiority.

Stop with proof or specific remaining obstruction, full comparison and the strongest reproducible working results. Package the paper, turn counts, experiments, sources and checks. Test a clean extraction, mobile and desktop browser views, sync Git and Superbee. No external outreach or priority claim.

## Results · 14 December 2026

[Reproduce the study](https://github.com/mikec-ai/fingerboard-game/tree/bd1ab9f/crease/transfer) · [Four answers to Fable](015/fable.md) · [Independent internal audit](015/review.md) · [Order test](015/tips.md) · [External review status](claude/review.md)

**Strongest result.** [One sign changes the price](015/periodic.md). A fixed repeating motif with M and V on both parities has proposed optimal cost Θ(a²/log a) for a=log₂ n under complete resets and whole-side turns. With exactly one mixed parity the order is Θ(a²). Both statements allow a complete ban on old tips. See the [lower-bound proof](015/period-review.md) and [formal scope](015/lean.md). With neither parity mixed, the order is Θ(a²) under the 014 carried convention, subject to the same review of the Grid proof.

**Hardest goal still open.** The strict upper bound on uniform and alternating words improved from O(a² log a) to [O(a²(1+log* a))](015/chunks.md). A local refinement now calls itself on the same paper. A separate proof shows that the recurrence genuinely pays this extra iterated logarithm. The exact O(a²) target remains open in this stricter model. Full last-write and boundary verification at 2^50−1 accepts 108,232 paid turns. Forced widths 8,4,2 exercised the nested calls at 262,143 sites. A default schedule through 2^50 would never enter the recursive branch.

**Practical goal met on development data.** [Packet](015/packet.md) required 19, 87, 231, 656, 1,478, 3,659 and 11,287 turns. Eligible prior minima were 31, 255, 541, 1,367, 3,401, 9,254 and 31,338. Median paired improvement 2.342×. We froze the lengths and comparison rule, then tuned the two-fifths split on the same data. At the smallest length the gain was 1.63×. No held-out speed, global optimality or published baseline claim.

**Later evidence outside the initial protocol.** [Claude's new model table](claude/models.md) prompted a [partial rewind addendum](015/rewind.md). A shifted origin gives (3m²+m)/2+1 paid turns at 2^m−1 and at most 3log₂² n+O(log n) in general, even forbidding contact. At 32,767 the independent review construction uses 439 turns versus 346 with the shift. Keep this column out of the full-reset score. The ISAAC and journal statements use different exponents as well as different unfold rules.

## Transfer experiments

1. [Exact strided writes](015/strides.md) verified fold transcripts and a 1,003-frame stereo WAVE decoded by a separate Python reader. A missing silent sample that byte comparison missed was caught. The 13-record virtual case covers 2^100+1 stereo frames. The checker requires projected strides on a divisibility chain.
2. [Reverse differentiation](015/adjoint.md) of 1,024 nonlinear heat steps matched independent complex-step gradients within 1.18e−16. With 15 retained inputs instead of 1,023 the folding traversal took 3,841 calls. A binomial controller with 15 needed 3,128. Returning that controller to Grid increased turns from 65,866 to 107,570 at the largest input. The interface transferred, the ranking did not.
3. [Two interactive experiments](015/demo.md) work offline. One bad byte uses the same audit code on a synthetic survey layout. Heat in reverse compares the real controller traces. The browser test checked extracted pages at 320, 390, 844 and 1,280 pixels. This is emulation.

## Reproducibility and next bet

Source bd1ab9f, beginning at df9d6f7. The package contains a 14-page paper, the earlier 12-page proof for Grid, two offline experiments, Counts.csv, Bounds.csv, Heat.json, source, a revision and checksums. Rebuild via sh crease/transfer/release.sh. The extracted package passed 138 Lean dependency audits, 65 Node tests, 8 Python tests, three guaranteed-width runs, the full 27-slice verification and the saved browser checks. The optional sh crease/transfer/review.sh separately rebuilt 42 dependency reports from 232f869, matched the 26 saved window runs and checked the widened stack comparison.

Machine checking covers the local turn rules, lifted programs, conditional assembly, the contact criterion and a full mixed block. The asymptotics, recursive scheduling, clipping across the whole plan, link to JavaScript and the interpretation of published definitions remain external to these formal components. No outreach. No priority claim.

Next prove composition of mixed_block over clipped cells and full rounds. The strongest unclosed target is a simultaneous transfer and refinement avoiding repeated physical setups. Attempt to disprove the proposed merge using tiny residue classes before building a new planner. Recipe v0.13 adds actual branch coverage, proof-width accounting and reverse-direction transfer checks.

ZIP SHA-256 ca862f6190ad0c1f60775aebafdbad7a1f34e6a655db81af374d15c723a81934. Rebuild timestamps and numerical timings can differ.
