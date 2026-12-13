---
type: Design Decision
title: Walking and looking
generated:
  by: openai/codex
  at: '2026-12-13T03:48:35.107Z'
superbee_updated_by: openai/codex
---
# Walking and looking

[Ramble](ramble.md) lets either thumb land first. Start in the lower-left third of the display, below its midpoint, or near the brass dial. The dial moves under the thumb. A short drag walks slowly, and the outer ring limits diagonal speed. The other thumb turns the view, even across the centre line. Swipe up to look up and right to look right.

A mouse turns the view outside the dial. WASD and the arrow keys walk. Equivalent keys share one direction, so pressing W and the up arrow together has the same effect as pressing either alone. Touch and keyboard share the same speed limit.

## Input contract

Import input.css with the walking interface. Bind controls to the full-screen walkPad, placed below the interface buttons. It reports forward and right in the unit circle, look deltas in radians and tap positions in viewport CSS pixels. Clear input before hiding the pane or leaving roam or room mode. Aborting the controller removes its listeners and the dial.

Keep the finger's original task through crossing, lifting and cancellation. The next pointer can claim a vacant task. Extra contacts cannot steal an active thumb. Only a short, solitary tap selects a destination. Movement above the threshold, even if it returns to its origin, rules out a tap. So does adding a second contact. A resize, blur, hidden page or page exit releases both pointer captures and clears held keys. Operating system key repeats cannot restart interrupted motion.

## Verification

Run `node --experimental-strip-types --test test/watch-ramble-input.test.ts`. The tests cover order, direction, speed, tap eligibility, opposing keys, hidden states and teardown. In a standalone Chromium touch harness I also verified simultaneous movement and turning, lifting either input, cancelling, resizing, keyboard motion and teardown. Tested CSS viewport sizes were 320×568, 568×320, 390×844, 844×390, 768×1024 and 1280×820. Physical phone comfort and the reach of a thumb still need human judgement.

## Choosing a destination

On the original map, Rosa's house overlapped the orrery on a 320-pixel display and the bakery overlapped the square at 390 pixels. The chart now separates label placement from world coordinates. Leaders connect the map symbols to the pedestrian approach points. The 21 destinations are also available by name under All places. Each list item has at least 46 pixels of height, opens the same walking route as its map pin and reflects progress.

Retest the centres of [data-walk-to] pins in both orientations. Expand All places and scroll each [data-walk-place] item into view before testing its centre. Include the close control and toggle, with both empty and complete progress.
