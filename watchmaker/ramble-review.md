---
type: Design Decision
title: Independent review · Can I find my way home in the thirteenth hour?
description: >-
  A complete touch journey through Hourvale with reproducible mistaken inputs,
  art direction and acceptance criteria.
generated:
  by: openai/codex
  at: '2026-12-13T03:46:34.016Z'
superbee_updated_by: openai/codex
---
# Can I find my way home in the thirteenth hour?

Independent play and art review of [The Thirteenth Hour](ramble.md), 13 December 2026. This records the first integrated production build served locally at /watch/#walk, bundle index-eRVy1ykh.js. Each reproduction below is a regression case for subsequent builds.

**Keep the walking mode.** Standing on the service bridge gives the watch a convincing scale in one glance. The giant drawers, rails, distant clock and much smaller houses establish where I am. The winding arbor underfoot is the best example of a part I want to touch. At the other end, the pale moon suspended in warm brass against the blue night is a worthy secret. The weakest stretch is between those views. The bridge points toward a building that offers no action, and the real repair instructions live behind a map icon.

## Block release on mistaken inputs

1. **A stop can become an entry.** At 390 × 844, choose Ruby. Press Stop at (342, 798), keep the finger down until Visit the keeper replaces it and let go. The keeper opens. An ordinary tap during arrival at Spring produced the same surprise. Keep the pressed action and target stable across pointerdown and click, or separate Stop from the destination button. Pass when a held stop can only stop, including when arriving in a room where the replacement action is Step outside.
2. **Touching the idle stick can move the player.** At 844 × 390, arrive at Square. Drag down from (368, 100) to (368, 308). Tap the center of the resting joystick at (69, 327) without dragging. The map arrow moved from (50%, 47.63%) to (47.05%, 46.04%) and turned about 60°. The release was interpreted as tapping the street. A neutral contact on the visible stick must leave the position and view unchanged. Retain tap-to-walk elsewhere on the floor.
3. **The moon plays bells hidden behind it.** At the initial 844 × 390 Meridian view, tap (422, 189), (340, 191) and (513, 191). These moon and rim taps registered bells 1, 2 and 13. The only four visible bells were near x = 39, 212, 632 and 805. At 390 × 844 the instruction to tap a bell appears over a portrait of the moon with no bell in frame. Block picks through the moon, invite a turn, then test ringing all thirteen from visible angles. Preserve the portrait moon reveal. Give muted visitors a direct cue to turn on sound.
4. **One roof sends the player to the wrong stop.** At 320 × 568 the center of h8 resolves to Orrery. That label occupies 23 × 10 pixels of a 23 × 22 house target. At 390 × 844 the centers resolve, but the same pair overlaps by 28 × 9 and Bakery overlaps Square by 10 × 24. Spread the labels and offer a named list for the thirteen doors. Pass when each pin center and comfortable nearby offsets resolve to the intended place. Test with large text and a short landscape viewport too.

## Give walking a purpose

- **Follow the first sight line.** The tower at Market square fills the view with a handsome pair of doors. Tapping them ought to reveal the mystery. Put the dial clue on that threshold or let the player inspect its missing hour. Test a fresh player who follows the bridge without opening the chart. They should be able to name one repair and point to a way there.
- **Aim at the doorway.** The Bakery arrival shows a wall and an awning under the Step inside invitation. Back up the arrival camera and face the entrance. Check the actual approach and the settled frame at each door. When I leave, a visited room deserves a name or a memory. Reserve Restored for completed repairs.
- **Let the finishing touch travel.** The circle, the pair of waveforms and the ruby stroke are sufficiently different. Let me see the spring store tension in its coil, watch the regulator free a tooth, then see one household light up. Keep the map checks as a record of changes that were first apparent in the world. After all thirteen bells, carry one sign back into the streets. The map continued to instruct me to walk to XIII after the final ringing.

## Two interiors, one floor plan

The glowing oven and wheat made the Bakery immediately recognizable. Elsa’s red stitch had a beautiful lit window, yet the red work itself was hard to see. Side by side, both rooms repeat the same window, rear bookcase, wall lamps, dark painting, rug and long center table. Neither let me inspect the work. Keep the shared materials, lights and furnishings. Give each trade a different path through the room and one unmistakable object in the light. Put a torn red banner under Elsa’s needle. Hang the mended banner over the square after the watch runs. Pass when the rooms can be identified without titles and a visitor can explain a change they caused outside.

## What passed and what remains unmeasured

I wound the crown with a clockwise touch circle, tuned the regulator by touch, tapped the ruby, visited the town view and returned to the same keeper with all three jobs recorded. I entered Elsa’s room and the Bakery, rotated the viewport inside, used both exits and got back to the correct doors. Dragging to look and moving the stick both took over an automatic walk. Closing and reopening Walk the watch preserved map position and heading. I received all thirteen distinct bell events and the final message via taps and turns, including the three occluded strikes. An unobstructed repeat is still required.

I checked rendered WebGL frames at the overview, service bridge, square, arbor, bakery threshold, both interiors and the Meridian in both orientations. I used Chromium touch events and accelerated simulation with drawing omitted between selected frames. Map checks covered 320 × 568, 390 × 844, 568 × 320, 667 × 375, 844 × 390 and 1280 × 800. These tests cannot establish real thumb comfort, audio timing, iOS viewport behavior, sustained frame rate or battery cost.
