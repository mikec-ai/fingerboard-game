---
type: Project Plan
title: Study 012 · Can we eliminate the search?
generated:
  by: openai/codex
  at: '2026-12-14T03:54:50.368Z'
superbee_updated_by: openai/codex
---
# Study 012 · Can we eliminate the search?

**Internal study complete** · 14 December 2026 · Baseline 836be7d · Release 51ac0ab · [Recipe](project.md) · [Atlas](atlas.md) · [Previous study](study-011.md) · [Log](experiments.md)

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

## Results and interpretation

[Source and commands](https://github.com/mikec-ai/fingerboard-game/tree/51ac0aba03e3d24a7c5a5c874bdc0ecb9967c0f1/crease/slack) · [Experiment log](experiments.md) · [Interactive experiment](012/demo.md) · [Reading and checks](012/review.md)

**What changed.** With k turns and N panels, the initial deficit is D = 2ᵏ−N. The remaining deficit at most halves every turn. With free equal panels and k = ceil(log₂N), exactly A(D) = P(2D) normalized routes finish. P counts ordinary partitions into powers of two. Marking a part to choose a side gives a binary overpartition, with a classical bijection credited to Rødseth and Sellers. For 31 panels in five turns the viewer counts 1,461,494 possible routes by stopping at one panel or the deadline. Only two finish. These routes ignore bend senses and count exact halves once.

| Question | Result | Limitation |
| --- | --- | --- |
| Can we avoid exploring every fold? | [Budget proof](012/proof.md). O(N A(D)) work and linear space for reversible budget search. This extends to pure iterative deepening using the optimal deficit. | A large deficit may still be prohibitive. The default can switch to the earlier memo solver. The JavaScript runtime is a mathematical and empirical claim. |
| Can we separate reading the input from checking each shape? | [Sign registration](012/scale.md). Tight-budget decision and witness in O(N + A(D)(D+1)²) word operations. A million-panel pair exercised all 60 shapes. | Only the minimum width budget. One negative answer can still allow longer programs. |
| Must we allocate every panel? | [Sparse input](012/sparse.md). Follow only pinned marks, then read the perfect suffix from dyadic residues. Checked through 2³⁰ unit panels. | Unit widths and listed pins. The factor depending on D can be large. |
| Can we store all optimal ways forward in few states? | [Construction](012/pins.md). Θₚ(Nᵖ) pairwise incomparable optimal continuation sets for p≥3 at one interval and depth. | A shared optimum works throughout the family. Selecting just one witness in fixed-parameter time in p is still open. |
| Did we achieve 100×? | [Original trial](012/benchmark.md). **No**. 56.82× over the previous mixed solver on six 62-panel tests. A separate six-case group gave 8.06×. [Later challenge](012/scale.md). **348.47×** on six new 110–122-panel cases after adding the power probe for all methods. | Crafted stress cases. The faster copy-based search explains most of the gain. The original target remains missed. The larger trial cannot replace it. |

## Independent work and attribution

Claude’s [separate branch](https://github.com/mikec-ai/fingerboard-game/tree/52f3351934abaf4bc96d18da8a49581ba98d953e/crease/claude) starts from Study 011. Read the [review](claude/review.md), [literature dossier](claude/literature.md) and [Lean audit](claude/lean.md) at their source. We verified the central corrections in the [prior-art supplement](012/prior.md), including the MIT quartic DP and the exact scope of Hu et al.'s same-end dominance lemma. The [hairpin comparison](012/hairpin.md) separates the string rules and addresses the conditional hardness question. We have no evidence that the known string lower bound transfers directly.

Combining the two sets of Lean modules produced a [verified cost function for the layered model](012/compatibility.md), available as a [separate companion](012/compose.md). The two branches remain independent. The Gray-code [exploration](012/exploration.md) and registered sign analysis are mathematical and computational arguments. The optimized JavaScript and physical materials are beyond the scope of the Lean proof. Neither internal review constitutes external peer review. No one was contacted.

## Decisions

Adopt [recipe v0.10](project.md). Preserve the primary miss and the follow-up result. Keep exploring how to find just one optimum with sparse pins. See [the atlas](atlas.md) for the wider research agenda. Reviewers should start with the three- and four-panel controls, then the counterexample to caching pin counts.

## Follow-up outside the original protocol

**Can a known asymptotic gap be closed?** Our first candidate is a lower bound for uniform and alternating creases with all layers moving, infinite ends and only complete resets. It costs at least m(m+1)/2 folds at 2ᵐ−1 marks. If the model and proof survive independent scrutiny, this matches the order of Cardinal et al.'s construction. Their some-layers lower bound and the question for arbitrary patterns with partial unfolding have different scopes.

Read the [paper comparison](012/frontier.md), [geometry audit](012/reset-audit.md), [conditional Lean argument](012/potential.md) and [two-page draft with both search programs](012/reset.md). The geometry remains a written argument. The backward search gives an optimum of 11 at 15 sites, one above the lower bound. Through 12 marks an independent forward search gives the same optima. These experiments are separate from the timed solver.

**Do tent maps classify the fastest strips?** Our [kneading test](012/kneading.md) found one infinite perfect-halving word under the fixed encoding and a four-turn counterexample to using the test for pruning. Keep the classification as a separate observation.

**Next decision.** Prioritize attempts to falsify the reset bound and its match to the published model. Check whether the same proof is already known. Neither the numerical target nor priority is resolved by improved timing on a different corpus. No external contact.
