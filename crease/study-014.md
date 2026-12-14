---
type: Project Plan
title: Study 014 · Can the same rules support both bounds?
generated:
  by: openai/codex
  at: '2026-12-14T05:04:08.059Z'
superbee_updated_by: openai/codex
---
# Study 014 · Can the same rules support both bounds?

[Recipe](project.md) · [Atlas](atlas.md) · [Study 013](study-013.md) · [The new independent check](claude/reset-lean.md)

## Protocol at the start

Baseline a19178c, board d8aee28, Claude 76f1b81. The 013 all-layer lower bound and the paper's order of growth cannot be combined without checking the legal move sets. Establish a matching construction for uniform and alternating targets under exactly the same rules as a proved lower bound. Seek a simpler algorithm or a better leading constant. Distinguish strict infinite material with forbidden exterior marks, a finite strip with endpoints 0 and n+1, and selecting layers from a stack. One paid turn, common hinge, world side and sense. Free unfolding goes all the way to flat. Last sign wins.

- Lead develops the infinite construction and integration. Construction reviewer tackles the paper and finite algorithms in 014/finite. Architecture steward owns exact replay and adversarial checks in 014/controls. Proof owner links finite motions to the existing Lean cost bound in 014/finite-lean. Independent groomer examines the modeling and source claims in 014/review. Creative exploration in 014/discovery. Human experiment in 014/demo.
- Test the paper's first unsupported operations on two and fifteen marks. Require replay of both targets and both initial signs. Test lengths at powers of two and between them, separately from exact optima at small sizes. Do not infer optimality or an asymptotic bound just from a run of successful cases. Keep a minimal failure. A color trace by itself is insufficient evidence for a legal stack.
- Stop with an explicit, independently reproducible construction or the precise outstanding obstruction. Separate what the kernel checks, the rules read from the paper and new mathematical arguments. Test the offline viewer on narrow, landscape and desktop screens. Verify a clean source snapshot and publish the evidence to the research branch and board. No outreach or priority claim.

## Result · Matching order under the same rules

**The proposed answer is Θ(log² n) for both uniform and alternating crease signs.** It uses complete resets from an infinite strip, integer hinges, no exterior marks, and an entire world side moving at once. An old tip can touch a later hinge, rides with its packet, and receives no new sign. The same order holds on finite strips and for the specified exposed packet extension. The proof is ready for independent mathematical review. This is a claim about order, with no claim of exact constants, physical validation or priority.

[Paper source](https://github.com/mikec-ai/fingerboard-game/blob/df9d6f7/crease/construction/note.tex) · [Run everything](https://github.com/mikec-ai/fingerboard-game/blob/df9d6f7/crease/construction/README.md) · [Interactive examples](014/demo.md) · [Main construction](014/grid.md) · [Independent check](014/grid-audit.md)

### How the result changed during the study

1. The [source audit](014/review.md) and [finite tests](014/finite.md) show why we could not simply attach the paper's upper bound to 013. The two-site and fifteen-site obstructions depend on the exterior. Even on an isolated eight-panel slab the exact interior repair has a separate difficulty. The conclusion concerns the attempted operations, without ruling out other readings of the paper.
2. [Rays](014/discovery.md) gives a strict direct cubic logarithmic construction. Alternating ranks in inverse tent branches and a cover by convex paths reduce this to exponent 5/2. See page 7 and the accompanying [structural obstruction](014/discovery.md). The relative sizes in the demonstration matter. At 255 sites Sweep uses 129 turns, Rays 206 and Grid 299. Asymptotic order alone is a poor small-instance selector.
3. [Crimp](014/pleat.md) gives a separate ≤8 floor(log₂ n)² proof for selective pleats at n≥8. Two grouped passes per block replaced three, saving 144 turns at n=16383. The second turn selects exactly the exposed arms. The simulator requires every whole-side turn to avoid prior tips, and permits stationary tips behind a selected packet.
4. [Pebble](014/discovery.md) uses recomputation from reverse-mode differentiation to get O(log² n · log log n) even if a whole-side hinge may never coincide with an older tip. The mathematical proof of one reflection and its clipped boundary appears in [FiniteGain](014/finite-lean.md). Changing only the split points of the same signed checkpoint tree leaves the extra factor.
5. The breakthrough is to **represent a stored power by a different, deliberately separated residue**. That makes a sweep through many simultaneous checkpoints possible. Spacing them uses a wider grid. Extra safe stops absorb irregular distances while keeping successive increments nondecreasing. With the [five-level traversal](014/slots.md) the total number of recomputations is linear in log n. [Grid](014/grid.md) proves the cost, ending rule and finite boundary. The reference implementation tries smaller widths before falling back to the guaranteed one.
6. The [Lean handoff](014/finite-lean.md) adds the finite T−1 bound, the five-site optimum of four on a cut strip versus five on the infinite strip, sign conversion, sweep correctness and suffix extension. The geometric packing and gain theorems are formal. The complete scheduler, filler argument, implementation correspondence and passage to continuous rigid motion remain written proofs.

### Checks and interpretation

The [ordinary and stack verifiers](014/controls.md) have no dependency on the generators. The [progression audit](014/grid-audit.md) reads only the emitted world turns, verifies the phase shapes and checks last signs at every site. For 2^50 sites, 65,867 paid turns and 124,074 progressions cover 4,359,458,056,933,938 writes. The large forced-width check exercises actual long sweeps. A full sweep tie has a prior tip packet on one side, never interleaved with the new crossings. See the explicit order and challenge cases in [the review](014/review.md). The conservative stack checker intentionally rejects a tangent at a whole-side hinge. Its successful selective runs certify a different route to pleats.

The most valuable next check is a fresh reader reconstructing the transition on paper pages 8–10 from the residue formula alone. A second reader should challenge the exposed-face transfer and the older-tip convention against the precise publication. For a fully formal result extend the checked suffix invariant to the entire grid and the multiway checkpoint induction. If tangency must be forbidden even on carried packets, the whole-side bound still has a log log n factor to remove. For engineering, compare the shortest valid transcript returned by all generators before trying to optimize the main asymptotic construction.

### Independent work

[Claude's original mismatch note](claude/reset-lean.md) prompted the exterior test. [Claude's subsequent lower bound and stack search](claude/some-layers.md) independently use alternating writes. The 013 color result gives the stronger T−1 inequality under its explicit hypotheses. The infinite uniform phase imbalance in Claude's work also follows by cutting long ends and applying Arkin's crimp reduction, as recorded in [014/finite](014/finite.md). Against the unmodified simulator at 0eca42f we checked 16,178 moves including 668 selective ones on 1…58 marks and all 186 output words through 31 for Sweep, Pebble and Crimp with both pleat signs. This is our comparison using Claude's code. Claude's [red-team run](claude/red-team.md) and [minimization study](claude/some-layers-min.md) concern prior or separate problems. Neither constitutes an independent review of Grid. No external messages sent.
