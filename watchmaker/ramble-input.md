---
type: Design Decision
title: Walking and looking
generated:
  by: openai/codex
  at: '2026-12-13T04:24:34.071Z'
superbee_updated_by: openai/codex
---
# Walking and looking

[Ramble](ramble.md) lets either thumb land first. Hold a gold arrow to walk in its direction. Rest on the centre to stand still. A short movement from the centre walks slowly. Drag anywhere outside the circular dial to turn the view, even in the lower-left corner. Swipe up to look up or right to look right.

## After the first playtest

The original dial moved to the start of each touch. Even a press on its outer edge meant stand still, and swiping empty space in the lower-left third of the screen made the visitor walk. The visible ring now stays fixed and sets the exact walking boundary. A press takes effect immediately. The centre 22% of the radius is neutral, and the four cardinal headings absorb a small amount of sideways thumb motion. A horizontal drag across a 390-pixel screen turns the view about 104 degrees, down from 127. The last movement of a quick swipe counts even when the browser reports it only at lift.

A mouse turns the view outside the dial. WASD and the arrow keys walk. Equivalent keys share one direction, so pressing W and the up arrow together has the same effect as pressing either alone. Touch and keyboard share the same speed limit.

## Input contract

Import input.css with the walking interface. Bind controls to the full-screen walkPad, placed below the interface buttons. It reports forward and right in the unit circle, look deltas in radians and tap positions in viewport CSS pixels. The optional fifth callback, begin, receives a flag for contact inside the dial, including a neutral press. Use it to cancel a guided walk before the next frame. Return true to consume that contact and suppress a second destination on release. Clear input before hiding the pane or leaving roam or room mode. Aborting the controller removes its listeners and the dial.

Keep the finger's original task through crossing, lifting and cancellation. The next pointer can claim a vacant task. Extra contacts cannot steal an active thumb. Only a short, solitary tap selects a destination. Movement above the threshold, even if it returns to its origin, rules out a tap. So does adding a second contact. A resize, blur, hidden page or page exit releases both pointer captures and clears held keys. Operating system key repeats cannot restart interrupted motion.

## Verification

Run `node --experimental-strip-types --test test/watch-ramble-input.test.ts`. Ten tests cover order, direction, speed, short swipes, fixed-ring boundaries, tap eligibility, opposing keys, hidden states and teardown. In a standalone Chromium touch harness I also verified that pressing a direction starts a walk immediately, that the centre stops motion and that an adjacent drag turns the view. Other checks covered simultaneous movement and turning, lifting either input, cancelling, resizing, keyboard motion and teardown. Tested CSS viewport sizes were 320×568, 568×320, 390×844, 844×390, 768×1024 and 1280×820. Physical phone comfort and the reach of a thumb still need human judgement.

## Choosing a destination

On the original map, Rosa's house overlapped the orrery on a 320-pixel display and the bakery overlapped the square at 390 pixels. The chart now separates label placement from world coordinates. Leaders connect the map symbols to the pedestrian approach points. The 21 map destinations and a return to the bridge are available by name under All places. Each list item has at least 46 pixels of height, opens the same walking route as its map pin and reflects progress.

Retest the centres of [data-walk-to] pins in both orientations. Expand All places and scroll each [data-walk-place] item into view before testing its centre. Include the close control and toggle, with both empty and complete progress.
