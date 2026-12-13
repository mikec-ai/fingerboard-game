---
type: Design Decision
title: The maintenance walk above the express
generated:
  by: openai/codex
  at: '2026-12-13T04:17:08.854Z'
superbee_updated_by: openai/codex
---
[Ramble](ramble.md) visitors can cross the railway on foot, then turn either way above the working train.

## The route is also the model

`src/watch/ramble/viaduct.ts` builds the 0.84-wide walk from the same points and links as pedestrian navigation. Each pair of spans meets at a shared miter. The three-way landing folds around a common hub to follow all three grades. The eastern ramp starts at h10 and doglegs west through `rise` before crossing the express at y = 1.52.

The central inlay stays continuous between perforated brass treads. The handrail is 0.32 above deck with open outer edges overlooking the four mechanisms. Enamel signs on the inner rail read in both directions. Their sockets sit high enough to clear the locomotive. The metal, bulbs and signs use three meshes and 43,604 triangles in a browser. Shared [machining](machining.md) provides the metal batch and the village lighting pass adds patina and lights the bulbs.

## Clearance checks

After moving the first bend away from h10, the town lamp and tree also moved clear of the walkway. In a local Node check, tested every span at 21 points. All 315 vertical rays found the center strip within 0.02 of the route height. No metal or lamp triangles intersected the station or h10 component bounds, or padded train envelopes at 1,601 evenly spaced times during a 65-second circuit. Chromium checks at 64 degrees and an eye height of 0.86 covered both approaches, the branch and the view down at the mainspring.

When moving the junction or a lookout, keep the sign and lamp clear of the rail line, especially on the easternmost curve by the ruby. Check the ramp in first person against the station sign and house planters.

## Replaying paths through the town

Run `CHROMIUM_PATH=/usr/bin/chromium node scripts/watch-reach.mjs` with the appropriate browser path. The script starts a temporary Vite server, generates the town and all furnished interiors, and drives the production Walker at 60 Hz. It checks 462 directed routes between 22 stops, a return trip across each of 13 interiors and a return trip around the observatory. Every frame needs valid footing. It also checks that each visitor starts on the intended level, the door positions remain distinct and a ray from eye height reaches the physical door on its front face.

With the updated approaches, the first complete run found 27 outdoor routes and one indoor route that clipped blocked cells between samples. Traversing each crossed cell in the floor's visibility check fixed those cases. The full regression covers 490 walks.

## Steering from the bridge

Holding forward from the starting view used to wedge the player halfway down the ramp near (1.74, 7.47). A different failure followed a slightly early turn into the lower rail near (1.25, 6.93). Testing only routes from the chart missed both, because manual walking resolves collisions independently.

Manual steps now project half a deck width ahead onto the nearest span, using the same projection as floor heights. Steering blends that continuation with the stick direction on deck. Holding forward follows the bends into town. A lateral press at the fork can reach either outer station. The correction has no effect on the camera and ends on flat ground. At solid walls, keep the part of a blocked stride that slides along the surface.

Run `node --experimental-strip-types --test test/watch-ramble-bridge.test.ts` for deterministic coverage of unsteered descent, the early turn, a return climb, both branches, reversal and sliding. In a separate Chromium check with the generated town, 1,785 manual descents reached street level with no camera correction. The check varied 21 lateral starts, 17 stick angles with a small sinusoidal wobble, and 10, 15, 30, 60 and 120 Hz steps. All 490 chart and interior walks also passed. These movement checks use simulated input. Check thumb comfort and the visibility of each turn on a real phone.
