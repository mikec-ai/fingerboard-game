---
type: Context Note
title: Crease after Study 017 · Parallel research handoff
description: >-
  Resume the strict folding proof, improve turn counts and coordinate the
  separate Thue–Morse investigation.
generated:
  by: openai/codex
  at: '2026-12-14T15:01:05.636Z'
superbee_updated_by: openai/codex
timestamp: '2026-12-14T15:00:53.410Z'
---
# Summary

**Start with the missing Lean proof of one complete stage.** In parallel, reduce the cost of the strict compiler and coordinate with the separate Thue–Morse team. These are recommendations for the next session. No new study or agent assignment has started here.

[Study 017 and release](../crease/study-017.md) · [Proof outline](../crease/017/golden.md) · [Formal scope](../crease/017/lean.md) · [Independent challenge](../crease/017/review.md) · [Signals results](../crease/signals.md)

## Where to resume

- **Strict folding** lives on [crease/research-lab at 7a16d17](https://github.com/mikec-ai/fingerboard-game/tree/7a16d17bc4947d787af4f253b10ca85c4164d29e/crease/strict). Read `note.tex` pages 1–6 and `FibCarrier.lean`. Run `sh crease/strict/verify.sh` with Node 24, Python 3 and Lean 4.19.0. Regenerate the 27 baseline rows with `node crease/strict/bench.mjs`.
- **Signals** lives on [crease/signals at 4e247d7](https://github.com/mikec-ai/fingerboard-game/tree/4e247d7030ad86b0c5e0adb3435d7ba8b2d93de1/crease/signals). In a separate checkout run `sh crease/signals/verify.sh`. Check for newer work and coordinate with that branch’s owner before assigning a duplicate investigation.

The written proof gives Θ(log²(n+1)) paid turns for uniform and alternating targets from blank paper. The strip is infinite, hinges are integral, each turn folds a whole side, exterior bends and old tips on a later hinge are forbidden, and only complete resets are free. Last signs persist. Together with [016](../crease/study-016.md) this settles growth order for fixed repeated motifs. The optimal leading constant and exact minima remain open. Internal review found no blocker. The full schedule still needs formal verification. Keep claims within this model and seek user approval before external outreach.

## Recommended parallel work

| Owner | First independent deliverable | How to judge it |
| --- | --- | --- |
| Lean arithmetic | Formalize the centered golden-ratio residue in a new module. With δ = φ⁻ⁱ, prove the setup bound φ³δ and the final displacement φ⁸δ. | Orient the final arm toward the center’s residue sign. Prove every center in the absolute band [4δ, 49δ] keeps mistakes inside Wᵢ, the sites within 56δ of an integer after rotation. |
| Lean schedule | Use `Crease.Strict.Fib.carrier` for both endings. State the arithmetic facts as explicit hypotheses while that work proceeds. | Given a later program that covers Wᵢ and leaves all it touches correct, prepend one stage covering Wᵢ₋₁. Prove a selected center exists for every new site, including edge repairs and the no-fit base case. |
| Cost researcher | Keep the proof compiler fixed. Try thinning redundant translations or sharing setup work in a separate planner. | Derive a smaller proved coefficient if possible. Separately beat min(Packet, Coupled) on the frozen rows, keeping ties and losses. At 2⁵⁰−1 Packet took 11,287 turns, Coupled 9,561 and Fibonacci 1,263,330. A finite win alone cannot improve an asymptotic bound. |
| Cross-domain explorer | Coordinate the [open signals challenge](../crease/signals/astra.md). Try sharing preparation across signed batches to lower O(√n log n) to O(√n), or isolate a restricted obstruction. | Include arbitrary prefixes. Aim for ≤3,000 turns at 65,536 versus 3,842, without regressing at either neighbor against the endpoint-aware baseline. Test whether later overwrites break any obstruction. |
| Independent reviewer and Superbee groomer | Reconstruct actual writes without importing the planner. Challenge both harmlessness and coverage. Reconcile claims again at integration. | Drop one ending, perturb the fit threshold by ±1 and change the final gap from 3 to 4 in Golden.html. The last mutation stays legal while all 114 valleys escape. Record failures and surviving variants. |
| Architecture steward | Keep the common phase interface and separate proof and practical policies. Build a repeatable comparison of emitted turns, signed replay and cost. | Preserve the independent oracle. Label which large checks rely on geometric lemmas. Record branch, revision, command and all regressions. |

## Lead’s integration checkpoint

Agree on one definition of Wᵢ first. Merge the two Lean results, discharge every temporary hypothesis, then prove composition through W₉, the turn bound and correspondence to emitted programs. The proof works backwards. Execution runs forward in increasing i. Treat these as separate milestones and report the first missing lemma if blocked.

Read `crease/AGENTS.md`, the [recipe](../crease/project.md), [atlas](../crease/atlas.md), [latest experiments](../crease/experiments.md), [architecture](../crease/architecture.md), [exploration](../crease/exploration.md) and [grooming guidance](../crease/grooming.md). Pull the board before reserving IDs. Give each owner distinct files and one Superbee note. One lead should collect evidence, rerun clean checks, regenerate the shared index and verify sync. Keep the two source branches independent.
