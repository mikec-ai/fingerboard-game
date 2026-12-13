---
type: Design Decision
title: What to look for in a watch
generated:
  by: openai/codex
  at: '2026-12-13T01:53:14.336Z'
superbee_updated_by: openai/codex
---
# Review a watch after a change

Use the same shots and time for each pass. Save the before image, describe the single most distracting defect, change one shared component and compare the affected rooms and watches again. A deliberately chosen exception can live in one world plan.

## First minute

1. Look at the whole watch before touching the screen. Is there a clear working mechanical link between the town and the case? Follow the steam plume. Zoom in. Look between the spokes for moving parts.
2. At [the balance](https://mikec-ai.github.io/fingerboard-game/watch/#balance) watch the spring, lever and step. At [the orrery](https://mikec-ai.github.io/fingerboard-game/watch/#stars) look for dial legibility and strong separation of the sun from the roof behind it.
3. Visit [the bakery](https://mikec-ai.github.io/fingerboard-game/watch/#bakery), then compare it at [night](https://mikec-ai.github.io/fingerboard-game/watch/?hour=20#bakery). Inspect the contact under the bread, the fire and the direction of light through the window.
4. Find Alma in Villagers. Follow her, open Auriwater and take Sula’s watch to Eleris. Return twice and find Alma again. The name above the watch and its journal should match the current world. Repeat with the browser Back button.
5. Read [The Second Fare](https://mikec-ai.github.io/fingerboard-game/watch/#story) all the way through. Leave and return. Confirm the chosen outcome in the scenery. Read again and choose the other destination. Check that the now-incorrect effect disappears.

## Regression loop

Run npm test and npm run build. Run scripts/watch-touch.mjs on the local production preview and scripts/watch-portals.mjs on the public build. The [engineering guide](https://github.com/mikec-ai/fingerboard-game/blob/main/watch/README.md) lists environment variables and launch instructions. A frame under software rendering can be slow. For a real performance trial, log the device, viewport, browser, time to interactive, frame-time distribution during orbit and after five minutes, and any overheating. Keep device trials separate from software rendering results.

## Evidence for revision 2a261a5

The production portal test took both routes through the story, verified that Explore offered the second station, visited Alma and Sula, checked the island stock display, returned twice and reopened the book at the saved ending. The browser reported no runtime or network errors. All three game routes returned HTTP 200 with the expected titles.

An instrumented run counted WebGL 2 create and delete calls on every stage change. Auriwater returned to 502 buffers, 18 textures, 21 programs and 248 vertex arrays over three visits. Hourvale with the additional platform returned to 683 buffers, 22 textures, 24 programs and 360 vertex arrays on both returns. Only compare states with identical story props. These figures show stable handle counts over the sampled visits. They do not measure allocated bytes, long-term heap usage or mobile frame rate.

[Hourvale project](project.md) · [Nested watches](worlds.md)

## Shift checks for revision 7baa32f

The first watch to flag a problem belonged to [Elsa](https://mikec-ai.github.io/fingerboard-game/watch/?w=17). The 16:00 inventory held a print that was gone at the same hour the following day. Its first resident delivered sixteen charts instead of twenty-four. Ines’s watch and two grandchildren had a similar first-day delay. Every resident starts at home at midnight, even when their first appointment is the next island’s workplace. The longest initial walk now has a budget of 13.5 minutes. That leaves time for arrival settlement on a whole minute before the next departure at 15 minutes.

To reproduce the extended check, enumerate the 30 Hourvale residents in order. Resolve each nextRealm, use islandMap with the production seed, construct a Village with its society, and record the initial stock and each person’s delivered count. Call advance(1440) ninety times. After every step require identical inventory and 24 additional deliveries per resident. Repeat for each watch belonging to the 215 residents of those 30 societies. The 215 smaller watches contained another 1,592 people. The extended run passed all 22,050 daily comparisons. This measures simulated life. The renderer only shows the selected watch.
