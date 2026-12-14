---
type: Project Plan
title: Study 012 · Can we eliminate the search?
generated:
  by: openai/codex
  at: '2026-12-14T03:18:58.213Z'
superbee_updated_by: openai/codex
---
# Study 012 · Can we eliminate the search?

**Active** · 14 December 2026 · Source 836be7d · [Recipe](project.md) · [Atlas](atlas.md) · [Previous study](study-011.md) · [Log](experiments.md)

## Goal agreed before experiments

Find a structural complexity improvement for exact shortest mixed programs. Aim for a measured 100× improvement over the previous exact solver on a fresh, prespecified family, charging for preparation, reconstruction and independent verification. Give a human an interactive way to see a very large collection of candidate histories ruled out. Disclose a missed target, slow cases and shortcuts. Internal results alone do not establish priority.

Use the same one-dimensional strip of N positive integer panel widths, mandatory M, V or unknown interior hinges and all-layer turns, with no unfolding, layer order, thickness or continuous collision test. Optimize the turn count over all assignments and legal moves. Distinguish an exact budget decision, a shortest plan and a lower bound. Return original hinge numbers, side and sense for a successful plan.

## Starting hypothesis

For a successful k-turn plan with nᵢ panels before turn i and nₖ = 1, the unused capacity D = 2ᵏ − N equals the sum over i of 2ⁱ(2nᵢ₊₁ − nᵢ). All terms are nonnegative. With 15 panels and four turns the first turn must leave eight, then only halvings remain. Try this on free and contradictory signs. Test whether bounding D confines all choices to a short prefix. Explore a second parameter, the number p of prescribed creases. A polynomial whose degree grows with p does not settle that question.

## Work and ownership

- Lead owns the exact capacity-based algorithm, proof of its cost, integration, independent small counterexamples, report, release and board sync.
- The literature and Superbee reviewer owns crease/012/review. Find prior derivations, review benchmarks and revisit integration. The formal reviewer owns crease/012/proof. Use Lean to connect the identity and pruning to legal turns.
- The architecture steward owns crease/012/pins. Attack state compression by the number of prescribed marks. Identify which pieces of the earlier solvers can be shared safely.
- A dedicated explorer owns crease/012/exploration. Reserve roughly a fifth of the research effort for an independent transfer from another domain. Consider coding theory, information theory, compiler optimization, games or more distant fields. Specify a prediction, an independent test and a reason to reject the idea.
- The benchmark owner owns crease/012/benchmark. Freeze new generators, comparator, limits, metric and loss reporting before measuring. Include adversarial controls and a strong baseline with cheap certificates. The interactive experiment owner owns crease/012/demo. Distinguish counted candidates, demonstrated rejections and measured solver work.

## Acceptance and stop rules

Reject or repair on any contradiction in budget, optimum, replay or lower bound. Preserve the earliest discrepancy. Compare against an independent original-vertex oracle on all short ternary unit strips, arbitrary widths and adversarial examples. Include the Study 011 pin-position collision. Use the best applicable earlier exact algorithm and report effective scope. Freeze timings separately from deterministic checks, record the 100× result even if negative, and avoid generalizing from a special family. Check the viewer in mobile and desktop Chromium. Rerun the complete release from committed source. Verify the extracted kit and sync the branch and Superbee record. Keep unanswered research questions visible.
