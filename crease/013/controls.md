---
type: Project Plan
title: Study 013 · Testing world motion at an infinite boundary
generated:
  by: openai/codex
  at: '2026-12-14T04:06:58.645Z'
superbee_updated_by: openai/codex
---
# Testing world motion at an infinite boundary

[Study 013](../study-013.md) · [Earlier reset controls](../012/reset.md) · [Finite contrast](../papers/precrease.md)

## Protocol

The architecture steward owns crease/reset/controls. Freeze the output of the Study 012 backward search, require byte-identical regeneration through 15 sites, and rerun the independent world-coordinate forward search through 12. A new check uses centers of unit panels with explicit face orientations and both infinite rays. Keep its geometry independent of the vertex oracle and of the proposed bound.

- For each length 1 through 15, enumerate every nonempty legal phase from flat with either moving side and either world sense on every turn, including every prefix. Use the panels to find the next hinges. Test the resulting legal hinge set against the normalized reach rule. Check for new writes at old tangencies, exterior hits, broken parity, missing opposite partners and failure of the proposed phase inequalities. Include both uniform and both alternating targets.
- Through seven sites, start every such phase with every assignment of blank, M and V on the flat sheet. Compare the actual progress and potential drop after last-writer updates to the claimed bounds. Do not prune by those bounds.
- Reject the five-site finite witness at its second turn under the infinite rule. Show how a complete reset changes the outcome. Replay all archived optimal witnesses on the new geometry.
- Stop on any discrepancy. This is a bounded cross-check of the model, separate from checking any Lean theorem. The source revision for the frozen input is the 012 reset note on board at 4517f29.

Add a projected check for each complete parity class alone, for both choices of its constant sign. Drop the other sites from the score. Include an incomplete-class counterexample. This extends only the score, leaving the ban on exterior creases intact.

## Results

With Node 24.22.3 run from the repository root

    node crease/reset/controls/test.mjs

The original backward program regenerated its output byte for byte. The forward program agreed on costs 1 through 12. The independent panel replay accepted all 15 archived mountain programs and their 15 alternating conversions, with resets and last signs carried explicitly. The three historical files match the 012 kit.

The panel search examines every nonempty phase with at least one newly bent site on every turn for n from 1 to 15. A complete phase and its shorter prefixes count as separate histories. There are no symmetry reductions. The side and sense remain distinct. Counts are totals across all lengths.

| Quantity | Count |
| --- | ---: |
| Effective phase histories | 781,216 |
| Rejected candidate hinges with a crossing on at least one exterior ray | 885,728 |
| Phase and score pairs | 6,249,728 |
| Phase, score and incoming memory triples through n=7 | 14,858,880 |
| Triples where the number of errors increased | 1,876,272 |
| Triples with potential drop exactly the number of paid turns | 114,784 |

Each phase has eight labeled scores including both signs on both complete parity classes individually. At length one, some scores coincide. Incoming memories allow every M, V or blank at each site. All are reachable by complete resets between single writes. Counts include old mistakes that remain and old successes that become mistakes. All phase inequalities held. A verifier that assumes every phase helps would discard valid histories.

## Counting independently

For a first hinge c, the remaining travel radius is r = min(c−1, n−c). Each further effective hinge chooses a positive distance from the last hinge along the ray containing the sheet. The cumulative distances must be strictly increasing and at most r, since the outermost preimages are c plus and minus the accumulated distance. Conversely the two outer rays always supply crossings at those sites. Each subset of 1 through r therefore describes a shape. With no side or sense choices we get 2ʳ shapes at c. With four choices on each turn and four on the first hinge we get 4 × 5ʳ histories by the binomial theorem. Both sums over c matched the enumerations at each length. This formula is a check after traversal. The panel generator never uses reach or a bound to select its moves.

## Three guards

- The old finite MMMMM program at 2,4,5 then full reset then 3 (left moving, M) fails precisely at 4 because it would write site 0. Reflection gives the other forbidden site 6.
- Fold left at 3 then 4 on five marks, both M. Site 3 already lies bent at world coordinate 5. Folding left there with sense V writes only the two sites 1 and 5. Resetting first would allow site 3 to change.
- On three marks fold left at 2 M, then 3 V. The result is MMV. Scoring only sites 1 and 2 against mountains gives a drop of two with zero mistakes left, violating d ≤ M+1. Scoring all three against MMV gives a drop of three in two turns, violating d ≤ 2^(k−1). Whole constant parity classes are important.

## Executable Lean comparison

Use Lean 4.19.0 with Geometry.olean built in the directory named by LEAN_PATH. The checker accepts an absolute LEAN path or defaults to lean on PATH.

    LEAN_PATH="$build" LEAN="$lean" node crease/reset/controls/compare.mjs

The adapter Observe.lean evaluates phase on the input turns and prints positions and written signs on original integer sites −n−1 through 2n+1. An independent run on extended panels checks each entry. Through n=7 this covered 1,239 effective histories including empty phases, plus 1,280 illegal last hinges (one side and sense each). Four directed reruns included the finite witness's illegal second move, a tangent between two active crossings, a tangent with no crossing, and a whole-sheet reflection followed by a negative hinge. All 55,137 site observations across 2,523 inputs agreed. An initial adapter included one extra observation at the right endpoint in JavaScript. The flat one-site case caught it, and the two requested observation windows now match. This checks a bounded sample of the definitions. The Lean allowance for arbitrary ineffective turns is broader than the exhaustive effective-history controls.

## Architecture handoff

The reference programs run as separate processes. The new panel model stores doubled centers and face orientations. Adjacent panels moving differently determine writes. Continuing the two boundary panels affinely decides exterior intersections without guessing a truncation length. Last signs are merged only after a phase. The bounded checker for Lean uses an extended sheet to inspect even illegal exterior writes. Keep masks small, and do not share a move generator with either solver or extract a common rule for selective layers. A selective move would require a stack model with extra information.

### SHA-256 of the controls at handoff

    367692f0a10674d766d691b4435a5fd10f3ae909e055fcd00fe3eef845090889  Observe.lean
    ff36ccf85cb7d90208cd265af6ec01d71d3b319ae74cde298b5a495c59374e09  check.mjs
    e01aa182a7da6387702198b10fdc7d5ab89eeea07b469c806fb4008e606f54c8  compare.mjs
    604ae5c5a5bafa0153050feda2d91ae0dd62cfa234839ff42a137513fea5b689  forward.mjs
    6829cd260f6687ee0da5c865dd416bb1c248c865ea58c16efe909c2d9ddaf60a  panels.mjs
    e54a37c46beb99f5fe88cdaaf3466007f0f61d4e2cfd90975e85b170b7e90e27  results.jsonl
    d453303a452bad3fd4c21f2aa9b2d34b126566dff5fe9d2bbe85c79fdbd537e9  test.mjs
