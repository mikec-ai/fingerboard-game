---
type: Project Plan
title: The keepers of Hourvale
generated:
  by: openai/codex
  at: '2026-12-13T15:00:59.255Z'
superbee_updated_by: openai/codex
---
# The keepers of Hourvale

[Walk the town](https://mikec-ai.github.io/fingerboard-game/watch/#walk) · [Earlier controls](wayfinding.md) · [The jewel setter](heart-keeper.md)

The second human playtest found the camera and controls still felt glitchy. The street cast also belonged to an earlier art direction. A route test passing says little about how the camera got there. This iteration treats a walk across the first bridge and a close encounter with one worker as the test of the whole game.

## Design and release criteria

Hourvale is a watch kept alive from the inside. At every distance a keeper should look as though the person who built the watch also made them. Use the jewel setter as the reference for turned enamel, blackened metal, bright cut brass and a glass lens. Keep the names and individual trades. Review the street, the view through the loupe, interiors and the inset watches. Preserve the limits on crowd and portrait geometry.

A finger should always feel directly connected to the view. Test a slow drag, let go over a button, reverse course, keep both thumbs down while the viewport changes, and interrupt a guided journey. Measure speed and camera changes at irregular frame intervals. Count rendering work with the actual WebGL pipeline. A separate playthrough must still reach all rooms and mechanisms, restore the watch, visit both sides of the moon and return.

The release gate includes a visual comparison against ca9f680, the complete outdoor and indoor route suite, portrait and landscape input, deployment checks and a public site replay. Keep actual iPhone latency and comfort open for hardware feedback.

## Parallel work

Mask and livery artists are unifying the cast. The movement pass owns collision handling and camera motion. The rendering pass owns visibility. An independent reviewer is reproducing interrupted touch gestures. Integration owns controls, street encounters, frame cost, end-to-end play and release evidence.

## Published on 13 December 2026

[Source 82600f9](https://github.com/mikec-ai/fingerboard-game/commit/82600f9b05f7b51dbe762a05e98fd8278694cb75) · [Pages checks](https://github.com/mikec-ai/fingerboard-game/actions/runs/49124505404) · [Masks](faces.md) · [Livery](costume.md) · [Surfaces](actor-shading.md)

The old cast survived because the jewel setter was a separate production and the village still had its own human portrait pipeline. The street, portraits, story and inner watches now share one family of automata. The workshop retains the specialist rig that plants its stylus on a moving jewel. All use the same material palette. Compare [Alma](https://mikec-ai.github.io/fingerboard-game/watch/#follow-alma), [Marta](https://mikec-ai.github.io/fingerboard-game/watch/#follow-marta) and [the setter](https://mikec-ai.github.io/fingerboard-game/watch/#ruby).

Pip attends the bridge on a signal post above the tracks. A dark graduated dial separates his silhouette from the moving mill. Tap him to reveal the next repair. Tap a nearby worker on the street to find their trade and get a walking route. This uses the actual roster and workshop assignments. The two-finger loupe inspects the area under the fingers without changing position or heading. The view returns to the same walk on release.

The mobile input checks now include both portrait and landscape meetings with Pip, accepting his destination, neutral takeover, touching Stop and keeping it held, the separate intent to leave a room and an entire return trip. There are 148 passing repository tests. The cold first interaction on hardware, touch comfort after a few minutes and sustained heat still need physical phones.

## A walk that respects the player's hands

Even with a motionless thumb, the old collision grid repeatedly cut the forward walk to 0.38 scene units/s next to the square, then sent it back to 1.82. Sampling the nearby wall normal before each collision allows a continuous slide. The same stretch now stays above 1.00. Looking around preserves walking speed. Releasing the stick or interrupting a guided route stops travel immediately.

Guided walks round bends only when each new segment clears the walls. Speed responds to curvature and braking distance. The camera samples a footprint across each tread and bounds the rate of change of a turn, including when it swings toward a door on arrival. The motion integrates in steps of at most 1/120 s. A long stall still advances at most 100 ms per rendered frame.

Across the same 462 generated outdoor trips at a simulated 60 Hz, peak yaw acceleration fell from 230.4 to 11 rad/s². Peak vertical acceleration fell from 146.5 to 14.8 scene units/s². Mean travel time went from 6.93 to 6.57 seconds. A separate sweep of 5,400 one-second held directions sampled all 15 bridge spans at five offsets and 72 headings. Frames moving against the thumb by more than 0.001 scene units/s fell from 133 to zero. A rail can still stop a head-on approach.

Four of the five new tests in `test/watch-walk-comfort.test.ts` reproduced failures against ca9f680. All five passed after the changes. The remaining test protects immediate manual release and simultaneous steering. These measurements cover the camera trajectory in simulation. They do not establish a hardware frame rate or human comfort on a phone.

## Visibility and tap response

Extend the town’s existing spatial index to the working movement, train, casing, workshop and service bridge. Test whole moving parts in world space. Retain offscreen shadow casters whenever their shadows can reach the view above the bench. Keep one partition when a watch changes hands. Skinned meshes, deforming springs, shared buffers and special draw callbacks stay with their original owners.

A tap now tests the boxes first and visits just the possible triangle ranges, including offscreen ranges. The same index serves rendering and picking. The independent review compared 240 taps across the service bridge, square, mainspring and bakery in Chromium. The median time inside the scene hit test fell from 25.0 to 0.6 ms. The 95th percentile fell from 69.9 to 2.9 ms. Destinations, doorway choices and positions through five decimal places agreed on every tap. Those measurements exclude pathfinding and time to display the next frame.

On revision ca9f680, hold the cast, camera, lighting and movement fixed. Change only the visibility code and compare fourteen 844 × 390 views from bridge to square to mainspring. Count Three.js mesh triangles and nonempty mesh draws, including the sun’s shadow pass. Totals fell from 14,530,320 to 10,153,687 triangles and from 4,259 to 3,122 draws, down 30.1% and 26.7% respectively.

| View | Before | After |
| --- | ---: | ---: |
| Bridge | 1,276,441 | 1,091,456 |
| Street | 1,008,536 | 650,734 |
| Square | 975,418 | 615,941 |
| Mainspring | 867,401 | 357,617 |

These counts isolate visibility. The new cast and camera change the combined build. Eight visibility tests cover indexed and non-indexed geometry, reparenting, custom and dynamic meshes, shifted cameras, live shadows and offscreen taps. Check physical phone latency and thermal behavior separately.

Chromium software WebGL also rendered the four views above before and after changing visibility. Across 1,316,640 compared pixels, 194 differed. Seventeen differed by more than five levels in any channel, with a maximum channel change of 18 out of 255. The same test excludes changes to characters and controls.

## Frame budget

On the wide walking lens, the projected height of a keeper determines when to switch to a portrait. The loupe can promote the keeper. Build at most one new portrait per walking frame. Distance variants move on the same skinned skeleton. Slow frames also switch the lens to three occlusion pairs and five highlight samples from seven and fourteen, while preserving colour grading. This works even when the display density is already low or frame times reach the engine cap.

## Release measurements

The final [GitHub Pages run](https://github.com/mikec-ai/fingerboard-game/actions/runs/49124505404) passed the 148 unit tests, portrait and landscape interaction suite, all three repairs, all thirteen bells and saved return. Its 490 walks crossed the actual exterior, thirteen rooms and observatory in 203,580 simulated frames.

Matched Chromium frames at 16:00 compare the full builds, including the new keeper, camera composition and rendering changes. These are WebGL submissions with shadows and lens work. They do not measure phone frame rate.

| Frame | Earlier triangles | Release triangles | Earlier draws | Release draws |
| --- | ---: | ---: | ---: | ---: |
| Bridge, landscape | 1,276,561 | 1,056,548 | 432 | 386 |
| Bridge, portrait | 1,130,823 | 801,847 | 363 | 285 |
| Alma | 614,558 | 299,396 | 244 | 108 |
| Marta | 701,070 | 452,543 | 251 | 152 |
| Tower square | 967,199 | 555,999 | 320 | 202 |
| Kitchen reunion | 186,652 | 186,112 | 55 | 55 |

The release build stopped on the approach to the market. A tap on Bruno identified him as an arbor maker and offered a walk to the mainspring. Accepting his route arrived at **Wind spring**. A separate render showed [Sula](https://mikec-ai.github.io/fingerboard-game/watch/?w=1#follow-sula) in Auriwater with her winding wheel. The loupe kept a constant heading during a symmetrical pinch. The bakery double tap left the visitor outside at the same doorway. Holding Stop for 400 ms on the ramp left horizontal displacement under 0.000001 scene units with no change in heading. Height settles on the slope.

A 390 × 844 high density simulation held the forward arrow into the square, retained the same CSS controls as the drawing buffer changed from 780 to 546 pixels wide and restored 780 on exit. The map controls responded in eight layouts, including 320 × 568. Some house pins are only 28 pixels wide there. The **All places** list remains the larger alternative.

## Public playthrough

Ten JavaScript, CSS and texture files on Pages matched the local production build byte for byte. The public replay met Pip in both orientations, took over and stopped walks, entered the bakery, made all three repairs, restored progress, reached all thirteen bells and returned. The tests used simulated touchscreens. A hardware session should assess the first turn, the path past the mill, smaller touch targets, thermal load and whether a new player finds the loupe without instruction.
