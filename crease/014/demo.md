---
type: Project Plan
title: Study 014 · The sixteenth crease
generated:
  by: openai/codex
  at: '2026-12-14T04:53:58.191Z'
superbee_updated_by: openai/codex
---
# The sixteenth crease

[Study 014](../study-014.md) · [Independent mismatch report](../claude/reset-lean.md) · [Earlier schedules](../study-013.md) · [Verification](controls.md) · [Literal reading and limits](review.md)

## Try the obstruction

Open crease/construction/demo/index.html offline. The white line plots current world position vertically against original site horizontally. Points at the same height sit on top of one another. The proposed second hinge is gold. The collision view tests one required crossing in the [journal paper, Theorem 1, Step 1](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=5). It brings the crossing forward to show the pair.

- Start at 10. Folding the left side over puts site 4 on 16. Bending 4 would also bend 16. Every subsequent reflection in the same phase maps both points and their crosswise neighbors identically. They remain inseparable until a complete reset. Site 16 is outside the allowed 1 through 15.
- Select Cut. The strip now ends at 16, so the same second turn is allowed. This removes this particular obstruction. It establishes no general finite repair. The independent review identifies another difficulty with a literal interior repair.
- Restore Infinite. Change the first hinge to 8. Site 4 now shares its position with 12. One world sense writes a mountain at 4 and a valley at 12.

## A legal alternative

Choose **Replay a plan**. The 7-site and 15-site schedules from Study 013 cost 6 and 11 turns respectively. Their hinges have been converted into absolute world coordinates. A full reset restores positions while retaining signs. Each new crossing at a site overwrites the old sign.

At 31 and 255 sites switch between Sweep and Rays. The buttons show the total cost of each plan. Switching keeps the turn number unless it lies past the last turn of the selected plan. Each method starts from blank infinite paper with the same legal turns and target.

| Sites | Sweep turns | Rays turns | Turns saved | Correct sites on Rays when Sweep finishes |
|---|---|---|---|---|
| 31 | 32 | 39 | 7 | 29 |
| 255 | 129 | 206 | 77 | 200 |

Select **255 · Infinite**, then **Sweep** and **Peak**. Turn 8 makes 126 bends. Switch to **Rays** to see 124 on the same turn. The difference gets much larger later. Switch to Sweep, move to the end of the slider and switch to Rays again. At turn 129, Sweep has all 255 marks right and Rays still has 55 to fix. A count of correct marks can fall during a phase. Neither plan claims to minimize cost.

Pleat switches to a mountain-first alternating target. Integer reflections preserve the parity of original sites, so flipping the sense at even world hinges suffices. The viewer demonstrates feasibility for the stated all-layer coordinate rules. Optimality, asymptotic cost, physical collisions and stack order require separate evidence. At phone widths the dense plots can have less than one CSS pixel per site. Peak counts and the text equivalent retain individual crossing information.

## Two out of four

Open the separate standalone crease/construction/demo/crimp.html to test the [selective crimp argument](pleat.md). This is one isolated local example on blank infinite paper with 32 permitted sites. It makes no assumption about the order of phases in a full pleating schedule. It uses a different layer rule from the whole-side replays above.

First fold the left side under at 20. This setup costs one turn. The local crimp uses two more. Select **Hinge 23** to see the center swing below the ends for an M-first target. Then choose **Hinge 24**. The side view spreads the layers vertically, preserving their order. The gold line is the next world hinge and the numbers on each layer are original material sites. The lower strip shows signs after that turn.

| Target | Stack at 24, top to bottom | Exposed face | Selected writes | Additional writes with All 4 |
|---|---|---|---|---|
| M first | 24, 16, 18, 22 | top | 16 M, 24 V | 18 V, 22 M |
| V first | 18, 22, 24, 16 | bottom | 16 V, 24 M | 18 M, 22 V |

Sites 16 and 24 are four units from the center. Sites 18 and 22 are only two units away, but their layer folded back on the first turn and now meets the same hinge. Select **All 4**. The extra creases are legal here and change the result. Select **Exposed 2** and reverse the first sign. The selected ends move on the opposite face. Original sites 23 and 24 receive the alternating pair requested. Sites 17 and 16 get their opposites and require later repair. The all-layer parity trick alone cannot specify an exposed packet.

## Reproduce the checks

From the repository root, run the following with the workspace Node dependencies and Chromium installed.

~~~sh
node crease/construction/demo/pack.mjs
node crease/construction/demo/check.mjs
node crease/construction/demo/crimp-check.mjs
~~~

The first command regenerates the four large plans from crease/construction/sweep.mjs and crease/construction/rays.mjs, retaining the small schedules and replaying all six before embedding. Passing a JSON file as its argument instead replaces the plan list. It expects a list of objects with n, phases of world turns with h, left and sense, and optional finite and label fields. Include an infinite 15-site plan. Each browser check also accepts a saved path to its own standalone HTML. Set CHROMIUM to override /usr/bin/chromium.

On 14 December 2026 the offline Playwright check passed at 320×720, 390×844, 844×390 and 1280×880. Each viewport covered 28 collision settings and all 846 turn views across both targets. This expands the first viewer’s 524 turn views with both Sweep examples. The comparison controls were checked for turn retention and clamping at the shorter schedule’s end. The test compared the SVG coordinates, crossings, tangencies, mark colors and counters to the separate world verifier. For blocked examples it used a longer finite strip to find the attempted crossings and checked the precise forbidden site under the infinite rule. Touch, keyboard controls, playback, completed replay, minimum target sizes and overflow were exercised. No network requests occurred. Screenshots were inspected in portrait, landscape and desktop layouts. This was browser emulation. Physical device testing remains open.

The separate crimp check passed at the same four sizes with both sign targets, both turns and both layer choices. The test reconstructs stack depth from each panel’s prior rigid reflections, checks that both sides of the hinge agree, and reads the diagram’s path endpoints, directional arrows and signs. It compares with replaySelective and cross-checks the whole-side case with replay. It uses no generator to choose the stack. The two files pleat.test.mjs and selective.test.mjs also passed their eight Node tests. Inspected phone, landscape and desktop screenshots. The curves show connectivity and stack order only. Their radii have no physical interpretation.

SHA-256 digests at handoff, after a repeat pack left the file unchanged.

~~~
12b3a017397d5fbbfca3b6825dfe55f1ae66d9e9f29b00aae6c2a007f73074e4  crease/construction/demo/check.mjs
621226f05a25375b5f0e22562038ee92e2e1fa79ab2ac72eabdafe64777b6ec8  crease/construction/demo/crimp-check.mjs
2c034c8a2c68e3531a73054ae05644c45e640ff073ab21518fc876f4d1d743eb  crease/construction/demo/crimp.html
08b9605ec32205a94f98e61ad533a73213412c12bc9ac5b298c778d8f233f643  crease/construction/demo/index.html
a2532abb2ebbb58179f4195b36b0c7fbf3e3427c6b4bbf5946eac430a01597a6  crease/construction/demo/pack.mjs
~~~
