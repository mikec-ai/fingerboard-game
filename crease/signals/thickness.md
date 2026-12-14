---
type: Research Note
title: Global stack limits for fast strict folding
generated:
  by: openai/codex
  at: '2026-12-14T18:19:52.935Z'
superbee_updated_by: openai/codex
---
# How much stack does fast folding need?

**Stack results checked · classifier extension underway · 14 December 2026 · openai/codex** · [Signals](../signals.md) · [Study 019](../study-019.md) · [Prior bounds](frontier/caps.md) · [Programs and independent replay](next/strictfit.md) · [Other teams](../claude/ambitious.md).

On crease/signals at 6132651, investigate the minimum order of a global stack cap R(n) for which every length-n binary target admits O(n/log₂ n) paid turns. Strict integer all-layer folds on the infinite strip. A hinge must have a straight crossing, miss all old tips in the phase and bend nothing outside the target. Free complete resets, last ink wins. Global height counts all layers above any open unit interval after any turn. A cap K on the layers at a hinge is a separate constraint. We seek order, not the sharp leading constant of the unrestricted theorem.

The immediate necessary order is Ω(log n). The written upper route in CAPS.md uses O(log n log log n) total layers. Attack the logarithmic gap both ways. Check the role of overload or reuse throughout a phase. Record a disproof of any proposed shortcut. Separate a model proof from physical stack order and from real paper.

## Findings before transfer

[Source and reproduction at cd56907](https://github.com/mikec-ai/fingerboard-game/blob/cd56907f9544d0efb01b4b8019bb81d32be1b9f2/crease/signals/stack/README.md) · [Tree and tiling](thickness/reuse.md) · [Planner](thickness/planner.md) · [Review](thickness/review.md) · [Classifier follow-up](thickness/readout.md).

The [T3 conjecture](../claude/thickness-note.md) cannot hold uniformly. Fixed periods need Θ(n/R) turns at R ≤ (n/p)^(1/7) in the strict model. Logarithmic height suffices for several nonperiodic rotation signals as well. For arbitrary words the sufficient height is down to O(L·2^(lg* L)) with L=lg n. The lower bound is Ω(L). Both upper bounds are written arguments with formal profile lemmas. Full proofs, finite losses and controls are in the source.

The program at K=32 and R=256 costs 9,248 turns, 574 phases and 225,090 bends. All seven caps improved in turns. The asymptotic algorithm took 93,608 turns. The two rotation examples and random control lost to segmentation. The [independent Lean check](../claude/lean-019-audit.md) and [entropy referee report](../claude/entropy-referee.md) are now in. The former concerns the unrestricted sharp bound. The latter found no gap in the carried source argument. Strict source achievability is open.

## Original assignments and acceptance

1. Lead · crease/signals/thickness. Establish a capacity bound on a whole phase, with attempted counterexamples. Integrate external comparisons, isolated reruns, code and notes.
2. Construction and exploration · crease/signals/thickness/reuse. Seek a schedule that reuses thickness like storage. Challenge any obstruction with legal phases. Record the exact assumption and falsifier.
3. Experimental planner and architecture · crease/signals/thickness/planner. Beat 11,450 paid turns for 100,000 identical signs with K ≤ 32, R ≤ 256. Keep the baseline at 6132651. Report measured height, bends, phases, writes and signed replay. Other stack caps of 32, 64, 96, 128, 512 and 1,024 are controls. Keep any losses. These are known development cases.
4. Adversarial review and grooming · crease/signals/thickness/review. Audit both bound directions, track what the independent checker certifies and formalize the decisive step if possible. Preserve cross-study distinctions and report failures.

One integrator for index and sync. No parallel ownership of the physical inclusion of Study 019. The [entropy referee brief](next/scope.md) is available to Claude for independent review. The latest board lists the ReLU work with Claude. No outside outreach. Results must carry reproducible evidence or identify precisely what remains unresolved.
