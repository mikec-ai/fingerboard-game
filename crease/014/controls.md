---
type: Project Plan
title: Study 014 · Independent all-layer replay and exterior controls
generated:
  by: openai/codex
  at: '2026-12-14T04:51:29.009Z'
superbee_updated_by: openai/codex
---
# Which material actually bends?

[Study 014](../study-014.md) · [Architecture](../architecture.md) · [Earlier panel model](../013/controls.md) · [Independent model mismatch](../claude/reset-lean.md)

## Question and contract

Do the claimed turns put the requested signs on the strip when all material at a hinge must bend? The two-site zig-zag should pass only with cut ends. A strict phase starting at 10 on 15 marks should never reach site 4. Reject any disagreement between forward geometry and reverse preimages before accepting larger examples.

This verifier starts with baseline a19178c and the problem identified on the separate review branch at 76f1b81. See [Cardinal et al., §§1–2, pp. 2–5](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=3). We test two explicit interpretations. Neither the numerical color relaxation nor a model permitting stack selection alone establishes feasibility here.

The source is in [crease/construction/verify.mjs](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/construction/verify.mjs) and [verify.test.mjs](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/construction/verify.test.mjs).

- n counts interior marks, numbered 1 through n. A program is an array of phases, each an array of turns. Each phase begins flat. Earlier marks survive and the last write at any site wins. Each turn has h, an integer world coordinate, left, a Boolean specifying the moving side, and sense, M or V for a crossing that rises with increasing material index. A falling crossing gets the opposite sign. Each turn costs one even if it writes nothing. Empty phases are free.
- replay(n, phases) requires an infinite line with no exterior bends. The finite option cuts at 0 and n+1. The effective option rejects a turn without a new crossing. The trace option includes original positions before each turn, sorted sites written, and the resulting word. Phase and turn numbers start at one. An EXTERIOR error includes the offending material indices, even if both rays would be hit. The returned word uses ? for blanks. The caller must compare that word to the target.
- The implementation rejects nonintegral hinges or stored coordinates outside JavaScript's safe integer range. It uses dense arrays. For k turns and p phases, time is O((n+1)(k+1)+p) and auxiliary space O(n+1) without tracing. A full trace retains O((n+1)k) more. No optimizer, solver policy, prior phase cost or lower bound enters replay.

## Two independent checks

**Forward.** Track just material vertices 0 through n+1. Until an exterior violation, the entire left ray through material 1 is affine with slope ±1 because no vertex outside the allowed set has bent and unit panels remain unit length. At index 0, the outward direction is its position minus the position at 1. Every hinge at or beyond 0 in that direction creates a prohibited bend. Its index is minus the absolute distance from the position at 0. The right ray is symmetric. This tests all exterior sites exactly with no padding. Equality matters. Inside the target, only material whose position equals the hinge and whose neighbors are at different positions can be written. Update all positions by reflecting the selected world side. A tangency remains one.

**Backward.** Start at the world hinge of the pending turn. Invert each earlier turn in reverse order. On the occupied side, each candidate has both an unchanged and a reflected predecessor. The latter reverses sign. On the other side there is no predecessor. At the earlier hinge itself there can be no transverse crossing because its two neighbors after folding must occupy the same position. Drop that branch. This produces a finite signed list of all fresh material crossings without interpreting the forward vertex array. The first exterior crossing is a rejection in the strict model. Finite replay uses only indices 1 through n.

## Controls and failures

Enumerate all effective prefixes from a flat finite strip, using every interior world hinge in increasing order, both senses and both moving sides. An invalid strict prefix still has its finite descendants checked. The strict error column counts only the first failing move from a legal parent. Counts include all nonempty prefixes and preserve all side and sense choices.

| Marks | Finite prefixes | Strict prefixes | Strict errors | Strict prefixes writing all sites |
| --- | ---: | ---: | ---: | ---: |
| 1 | 4 | 4 | 0 | 4 |
| 2 | 40 | 8 | 32 | 0 |
| 3 | 348 | 28 | 64 | 16 |
| 4 | 3,120 | 48 | 256 | 0 |
| 5 | 27,924 | 148 | 512 | 64 |

The two oracles agree throughout. In particular, at n=2 the world-left hinges 1 and 2 in the same phase produce MM on cut paper and hit site 0 illegally on infinite paper. A complete reset between turns fixes that violation. At n=5 the world-left sequence 2,4,5 followed by a reset and hinge 3 produces five mountains on cut paper. Infinite paper fails at the second turn. At n=7 a six-turn strict witness works for all four parity sign choices, with both mirrored moving sides.

At n=15 restrict the opening to 10, keep both moving sides and suppress senses since they have no effect on positions. Enumerate all effective strict prefixes and every first rejected continuation. There are 486 accepted prefixes and 3,888 rejected continuations. Zero accepted prefixes touch site 4. A finite example starting with world-left moves at 10 and 16 touches 4 on turn two. The other ray would also bend material site 16. Hence the [reviewer's conclusion](../claude/reset-lean.md) reproduces under independent forward and backward tests.

Additional controls cover simultaneous exterior hits, coordinates far beyond nominal padding, translated world frames, idle turns, a tangent coincident with active crossings, retained signs across empty phases and invalid inputs. None of these tests alone proves an asymptotic result.

## Reproduction and evidence

Run from the repository root with Node 24.22.3. The optional adapter uses the actual Crease.Finite.run on integer vertices, with Lean 4.19.0 and the freshly compiled Finite.olean and its dependencies available in the supplied folder.

```sh
node --test crease/construction/verify.test.mjs
LEAN=/absolute/path/to/lean LEAN_PATH=/absolute/path/to/build node --test crease/construction/verify.test.mjs
```

Eight standalone tests passed and all nine passed with the adapter. Both runs also passed after copying the two JS files to an empty directory. The 5,116 Lean cases comprise 3,512 one-phase finite prefixes through n=4, all 1,600 ordered pairs of the two-site phases, and four directed cases covering emptiness, the five-mark shortcut, idle translation and the disputed fifteen-site opening. All final words and prices agreed. This compares executable definitions on tested data. The JavaScript program has no machine-checked equivalence proof.

## Stack follow-up for the alternating construction

[Selective pleat](pleat.md) · [Motion rules in Arkin et al., p. 6](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=6) · [Independent source](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/construction/selective.mjs) · [Tests](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/construction/selective.test.mjs)

The alternating construction relies on a different motion rule. The all-layer API now rejects every turn carrying a layers field, even an undefined one. Passing a selective turn to it by mistake could erase exactly the distinction being tested. Its own all-crossings interpretation still allows prior tips at a hinge. The stack checker uses a stricter clearance condition for unspecified-depth turns. Neither verifier imports a planner or the other verifier. Their shared interface is a world-coordinate turn record, the output word and cost, and optional trace frames. Unifying their motion loops would make agreement on full turns weaker evidence. The earlier 013 panel oracle remains independent.

**Stack representation.** replaySelective accepts strict infinite paper and requires effective turns. Each unit material panel i runs from i to i+1. A column z is the open world interval from z to z+1. Its stack lists the material panels in order from the top. Keep all columns intersecting the span of vertices 0 through n+1 and just one extra column on each side. These two columns describe the entire exterior. Beyond that span both straight continuations either occupy a whole outward interval or miss it entirely. Their order on an overlap is constant because neither can bend or cross the other there. Give each continuation a single identity across columns. Its color equals the color of the adjoining finite panel since material 0 and n+1 must never bend. This handles two parallel rays as well as rays pointing in opposite directions. No clipping radius enters the test.

**Checks before a turn.** Identify actual material joints on both sides of the hinge. For a depth k the first k panels from the V face above or the M face below must meet in the same ordered list of transverse joints on both sides. An existing tip in this packet disqualifies it. Without an explicit depth require the entire stack and reject any coincident tip, even if other joints are transverse. Reject every selected exterior site. Along the original strip each selected hinge fixes opposite motion colors for its two neighbors. Propagate the color unchanged at every other joint. Reject color conflicts. Require all moving panels to be entirely on the nominated world side, and all of them exposed on the chosen face in every occupied column. This last test also checks the two unbounded columns. During the open interval of rotation the rigid moving material is in one open half-plane, away from all stationary paper except at the hinge. At landing, reverse the moving stack from column 2h−1−z and put it on the nominated face of the stationary stack in column z. This is a sufficient rule for the zero-thickness motions considered. The checker can reject other valid motions and says nothing about physical thickness, forces or tooling.

**Tests.** At two sites a move left at 1 below, then right at 2 above selecting one layer, produces MV. Taking both layers or the other face hits material 0. The mirror and both sign choices also pass. At seven sites two left-below turns at 3 and 5 followed by a one-layer left-below turn at 6 fail because the moving packet is trapped. Changing the first two hinges to 4 and 6 and taking three layers left-above at 7 fails because the material coloring conflicts. At five sites the all-crossings sequence 3,4,5 has a coincident old apex on the third turn and fails the stricter stack rule. At 31 sites the whole turns 14,18,20 left with signs MMV followed by 21 right below selecting four layers bend sites 7,13,15,21 on the last move. Resetting and writing 14 above changes just that sign.

Run the six stack tests with the following command. The extended run checks both initial signs at every n from 0 through 256, at powers 2^m and both nearest neighbors for m from 9 through 13, and at 16,383. All 546 plans passed for both the initial three-color grouping and its two-color replacement. At 16,383 marks this reduced each plan from 1,171 turns to 1,027, saving 144 turns for either starting sign. This is a finite sample. Typical replay takes O((n+1)(1+cost)+phases) time and O(n+1) extra space without traces. Materializing stack columns and faces makes replay more expensive than generating compressed plans.

```sh
PLEAT_LONG=1 node --test crease/construction/selective.test.mjs
```

With both PLEAT_LONG and the Lean adapter enabled, all 29 construction tests present at handoff passed. Repacking the existing demo from an isolated copy reproduced its HTML byte for byte. Handoff SHA-256 digests follow.

```text
9c192cf7d2f9c1c3853c06308f36b83902c1cd54a5d6a89d9a55326c9bf7c8a6  crease/construction/verify.mjs
a57abfcf677fe667cdfe1f9ec09c648bcfa80722f12eba088d07cc36d412a0b7  crease/construction/verify.test.mjs
9d292a07835ce9f3966a77738fae53c19700a3196aca721d5f8426eef377d6f2  crease/construction/selective.mjs
da77ae470fa24bdc05dd9c61e4d0728e296ee8cfc612d9cbed7d58107c1d6842  crease/construction/selective.test.mjs
ae995ed58686444ede64e16deba3c475e72f11c4b1602bd66e8fd5eb6ec35931  crease/construction/pleat.mjs
```
