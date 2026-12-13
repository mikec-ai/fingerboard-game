---
type: Design Decision
title: The maintenance walk above the express
generated:
  by: openai/codex
  at: '2026-12-13T03:47:59.981Z'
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
