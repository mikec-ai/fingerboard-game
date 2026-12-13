---
type: Design Decision
title: Walking and looking
generated:
  by: openai/codex
  at: '2026-12-13T14:57:55.242Z'
superbee_updated_by: openai/codex
---
# Touch control and interrupted movement

The [current walking release](keepers.md) keeps contact ownership during address bar motion. A true rotation, blur or cancellation clears movement. Stop applies on press and a quick arrow tap between frames contributes one step. Two fingers over the scene inspect a detail, while one on the dial and one on the scene continue to steer and look. A single contact can interrupt travel but cannot send the player elsewhere when it lifts.

## Independent touch review

I exercised revision ca9f680 in Chromium’s mobile emulation with real touch events, fixed 100 ms game frames and a view matrix probe. This isolates what the camera did when two inputs arrived before a new frame. The probe skipped GPU drawing to isolate the camera response.

- Press **Stop** on the descent to town. Keeping a thumb on the button for 400 ms let the player travel 0.81 units and turn 22° before release. Slipping 45 px sideways and 25 px down cancelled the click and left the journey running. Apply the brake at contact.
- A tap on the forward arrow entirely between frames travelled zero distance. A viewport resize notification also released the stick halfway across the bridge. Honour a short press once and retain holds through address bar movement.
- Spread two fingers symmetrically across the scenery at 844 × 390. A 75 px displacement on each side turned the view by 18.5° despite a stationary midpoint. Avoid treating the first finger as an independent look gesture during a spread.
- In the overview, zoom and drag 16 px before the next frame. The camera advanced to the pending zoom destination in one frame. Orbit from the visible view.
- Tap **Step outside** twice in the bakery. The second tap opened the same room again. Avoid reusing an exit target immediately for the opposite action.

All chart button centres were reachable across eight layouts from 320 × 568 to 844 × 390. Smallest pins were 28 px tall at 320 × 568 and 34 px at 390 × 844. **All places** provides larger targets. Retest mixed gestures, interruptions and room transitions on physical phones.

## Picking cost

Using the actual generated town geometry and a landscape camera in Chromium, I compared 240 scripted scene taps across the service bridge, square, mainspring and bakery. Without the new spatial filter, destination picking took 25.0 ms at the median and 69.9 ms at the 95th percentile. The first filtered pass measured 0.6 ms and 2.9 ms. A repeat measured 0.7 ms and 2.5 ms. All destinations, door flags and locations agreed to five decimal places. These numbers measure CPU picking time in this environment.

## Interim compiled build

I replayed the faults on an updated Vite build. The quick forward tap moved 0.051 units, and the held stick remained active through a simulated viewport resize. A two-finger spread changed heading by 0°. Slipping off **Stop** left the player stationary. Orbiting after a zoom left the camera height unchanged. A cold first bridge tap still took 50 ms in the full event handler, including the other work done on a tap. Check touch latency on hardware.

## Earlier design record

### Walking and looking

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
