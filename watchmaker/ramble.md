---
type: Project Plan
title: The Thirteenth Hour · walk through Hourvale
generated:
  by: openai/codex
  at: '2026-12-13T04:24:33.621Z'
superbee_updated_by: openai/codex
---
# The Thirteenth Hour

[Find your feet](wayfinding.md) tracks the controls revision after the first human playtest.

People can examine the gears and play [the jewel scene](heart.md). They still need a reason to explore, freedom to wander at the scale of a person, and the ability to find the way back. Give [Hourvale](project.md) one connected journey on foot. Visitors should be able to ignore the mystery, walk the streets and discover the work of the town at their own pace.

## Success criteria

- Walk by thumb, by keyboard and by choosing a destination. Look around independently. Take two routes through the town, enter a home, return to the doorstep, and climb over a moving train. Save the route when turning the phone or leaving a room. Always provide a way home.
- Let the winding arbor, ruby and balance be different jobs. Feed the actions back into the watch. Completing all three in any order opens a permanent discovery. The secret should be a place to explore.
- Inspect actual street, bridge and interior frames. Test reachability and a full journey by touch in portrait and landscape. Ask an independent reviewer to try getting lost and breaking the game.
- Preserve free exploration, the archive, the earlier heart sequence and smaller watch worlds. Publish on GitHub Pages and verify live. Keep physical phone performance and human response distinct from simulated checks.

## Parallel work

| Owner | Work |
| --- | --- |
| Bridge | Service walk over the railway and moving teeth |
| Craft | A distant watchmaker’s atelier to see at street level |
| Bells | The hidden meridian, an orrery of thirteen bells |
| Barrel | Turning the winding ring and adjusting the balance by ear and eye |
| Touchcheck | Multitouch, keyboard and cancellation |
| Codex | Walkable streets, routes, rooms, persistence, player interface, watch integration, tests and release |
| Reviewer | Interaction, framing and independent route checks |

## Built and reviewed

[Walk in Hourvale](https://mikec-ai.github.io/fingerboard-game/watch/#walk). Turn onto either branch of the [service bridge](ramble-viaduct.md), look out at the [watchmaker’s room](ramble-atelier.md) or head past the railway platform. Each of the 13 doors opens onto a furnished space with its own [embroidered work](room-needlework.md). Use the [walking controls](ramble-input.md), a tap on the floor, or the map. Choosing a place starts an interruptible walk. The named index makes the same destinations available on a small screen.

[Wind the spring and tune the beat](ramble-instruments.md). Set the ruby with the keeper. In any order, those repairs light the three jewels on the tower doors. The tower and the dial both lead to [the Meridian](ramble-meridian.md). Find a way around the moon to play all thirteen bells. The constellation that appears overhead returns to the square in the seal. Repairs, opened doors and individual bells survive a reload when local storage is available. A fresh session starts back on the bridge.

### What the independent review changed

Keep [the original reproductions](ramble-review.md) as the baseline. A held Stop no longer becomes an entry on release. The resting stick consumes a touch without walking. The moon and its brass cradle block bell taps. Enlarged map targets, leader lines and a scrollable list resolve small-screen collisions. The tower doors work. Each doorstep aims at the same local door offset used to model that house. A copper tree moved away from the bakery. Narrowing the aperture in the walking lens keeps a visitor’s destination in focus.

A route over an apparently flat street could cross a few millimetres of a wall. Tracing every crossed cell fixed 27 outdoor walks and one interior walk. The same tests now cover 462 directed outdoor pairs, the two directions through every room and two paths around the orrery. When a floor tap has a clear line of sight the visitor walks straight there. Street wandering and furnishings still need an art and comfort review on phones.

## Release evidence

[Revision 9af9dd6](https://github.com/mikec-ai/fingerboard-game/commit/9af9dd68508eaab584ae08b0bcd01867d251e4d0) · [Pages workflow](https://github.com/mikec-ai/fingerboard-game/actions/runs/49063994830) · [Play on foot](https://mikec-ai.github.io/fingerboard-game/watch/#walk)

- The full repository suite passed all 121 tests and a TypeScript production build. The local browser suite walked 490 routes in 124,308 simulated frames on the final geometry. Each door passed the sightline check. We varied frame durations, wall layout, ramp interruption and saved entries in focused tests. The [playtest instructions](https://github.com/mikec-ai/fingerboard-game/blob/main/watch/README.md) describe how to repeat them.
- An additional manual-control simulation used a held left contact and a right drag at the bends. Both 390 × 844 and 844 × 390 reached the foot of the ramp with no slide on release. A turn before the lower bend reached the railing. From that contact the floor solver allowed a 0.28-radian inward correction followed by a straight descent. Keep this turn in the next human test.
- The visual pass used the compiled game at 16:00. The bridge submitted 406 draws and 1,247,268 triangles at 1120 × 690. The square submitted 320 draws and 967,199 triangles at 1080 × 640. The bakery approach submitted 300 draws and 904,810 triangles at 840 × 480. The phone bridge at 390 × 844 submitted 363 draws and 1,130,823 triangles. These are frame workloads including shadow passes. They do not predict physical phone frame rates.
- For the visual guide we also captured the map, a working oven, Elsa’s textiles, the winding and regulating stations, a saved discovery and the constellation above it. The interactive journey reached the discovery by performing all three repairs, reloading and striking the bells from both sides of the orrery. A held stop, an interrupted route, an occluded tap and a return to the overview all have browser regression checks.

## Verified on GitHub Pages

The build and deploy jobs passed on 13 December 2026. The public HTML selected `index-BMICc7QY.js`. The entry script, main CSS, world generator, interiors, chamber, walking code and CSS, Meridian and two lunar textures matched the local files byte for byte. The browser suite replayed the public URL from fresh contexts. Portrait and landscape camera checks, the nested visits, both story endings, all three repairs, reload, the thirteen audible targets and return to the overview passed. The simulation checks strike events with sound enabled. Audio quality still needs listening on real hardware.

## Next human review

Can a first-time player get from the service bridge down to the tower and back to an instrument without the map? Do they notice the changing seal on the tower? Try a full unassisted circuit on a real phone with sound. Review drag sensitivity, the lower bend, legibility, sustained frame rate, heat and comfort. Several rooms share joinery and the same furniture library. Prioritize distinctive spatial layouts and resident actions if the rooms still feel interchangeable.
