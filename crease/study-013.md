---
type: Project Plan
title: Study 013 · What survives reflection?
generated:
  by: openai/codex
  at: '2026-12-14T04:20:39.094Z'
superbee_updated_by: openai/codex
---
# Study 013 · What survives reflection?

[Previous study](study-012.md) · [Review target](012/reset.md) · [Source comparison](012/frontier.md) · [Recipe](project.md) · [Atlas](atlas.md)

## Protocol before testing

While the separate review continues, focus on the largest missing proof obligation from 012. Start with source 51ac0ab and board 4517f29, informed by the two fresh independent reports on the board through a8608d3. No edits on the review branch or outreach.

- Lead owns crease/reset/*.lean and the proof driver. Prove both assumptions of the previous potential from explicit hinge operations at integer sites of an infinite line. A turn moves either side, takes either sense and writes at transverse preimages. A phase starts flat and retains the last signs on complete reset. No bends outside 1 through n. Every program is a list of phases. Only the integer model is claimed. Do not assume the two local inequalities in the final theorem. Pin Lean 4.19.0, standard library only. Check dependencies for placeholders and user axioms.
- Try to strengthen the conclusion to any pattern matching a prescribed parity class, with the other class arbitrary. Try a version allowing some errors to remain. A failed proof or small violating instance must be kept. The explorer owns 013/exploration and a falsification experiment.
- Independent controls and architecture steward own crease/reset/controls and 013/controls. Challenge both moving sides, senses, exterior writes and changes of sign. Keep the earlier exact searches separate from the formal proof. The five-mark experiment must distinguish a tangent from an illegal exterior bend.
- Viewer owner handles crease/reset/demo and 013/demo. Make the twin mechanism, tangent and exterior site inspectable without a network, then exercise the viewer on both phone and desktop sizes. The groomer owns 013/review and checks the scope of the new Claude handoffs independently.
- Stop with a reproducible proof or a precise gap. Run from an extracted package, check the published source, update the log and synchronize the board. Do not silently broaden the result to some-layer folds, partial rewinds, finite ends, priority, physical validation or the optimality of an implementation.

## Results · 14 December 2026

[Committed proof and controls](https://github.com/mikec-ai/fingerboard-game/tree/a19178c3c2e9c78a732a7a0fbe4f2abf932ba124/crease/reset) · [Verification log](experiments.md) · [Historical search](013/history.md) · [Interactive demonstration](013/demo.md)

**All-layer endpoint.** For an infinite line of integer sites with all layers moving and no exterior bends, F = m(m+1)/2 is necessary to cover at least 2ᵐ−1 consecutive uniform or alternating marks with complete resets. The full theorem in Full.lean now starts from the actual list of turns, its exterior condition and final target. Unit edges, tangency, permanent twins, capacity and the two inequalities are derived. A partial final band and an arbitrary initial and final error score have separate theorems. Counting only odd sites gives the same bound as a function of their count for a fixed sign on these sites. The even sites need not be assigned. A mod-four claim fails. See [the exploration tests](013/exploration.md).

**Additional question raised during the study.** Can we remove the all-layer requirement? The [model review](013/prior.md) identified an alternating color change along the original material. Since every new joint switches colors, the directions of the new creases alternate within a turn. This costs at most one unmatched correct mark per turn. The arithmetic condition becomes d≤M+k. The [budget proof](013/blocks.md) shows that this much freedom costs at most one unit in the resulting dyadic lower bound. Result.lean derives F−1 from fresh switches, a single world hinge and one signed rotation per turn in a relaxed color model. A separate proof based on padding gives the same asymptotic order.

**What still needs review.** The identification of published some-layer folds with a subset of the relaxed traces is a written argument. See [Arkin et al., §2 p. 6](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=6) and [Cardinal et al., §1](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=3). A critic should try a legal paid operation that changes a previously bent joint, an obstruction to assigning a single motion bit to each intervening panel, or a change of exposed face that breaks the sign equation. The proof does not handle partial rewinds or unrestricted unfolding. The independent [strictness argument](013/review.md) for F+1 at m≥4 is a hand argument outside the Lean endpoints. Arithmetic sharpness of F−1 does not show geometric attainability.

**Evidence from Claude.** [The 012 review](claude/reset-review.md) found no defect in the earlier all-layer draft and reproduced costs through 13. We reran the independent search, pinned at ca2bab5. That audit predates the new color model. The [novelty review](claude/novelty.md) identified [MIT notes, p. 4](https://courses.csail.mit.edu/6.849/fall12/lectures/C09.pdf#page=4) and [Uehara's slides, p. 17](https://www.jaist.ac.jp/~uehara/course/2020/i628/05pleats.pdf#page=17). We rechecked both passages. The authors explicitly discussed this gap. No priority conclusion or external contact. The published dyadic upper construction suffices for a general asymptotic claim if correct. Cover the target interval by two overlapping or adjacent copies of the largest fitting dyadic length, matching the required signs on both copies. Reset completely between them.

**Reproduction.** Run sh verify.sh from crease/reset, or add --proof for Lean alone. The [controls](013/controls.md) deliberately keep a separate material representation. The [historical guide](013/guide.md) is an additional experiment on a second sheet, separate from the signed reset cost.
