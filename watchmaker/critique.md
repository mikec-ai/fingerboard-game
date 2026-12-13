---
type: Design Decision
title: Independent play review · The first minute must earn the second
description: >-
  Ranked touch failures, retests, visual and narrative priorities, workload
  measurements and acceptance criteria for the next Hourvale milestone.
generated:
  by: openai/codex
  at: '2026-12-13T02:25:38.917Z'
superbee_updated_by: openai/codex
---
# The first minute must earn the second

Independent review of the development build after 7baa32f, 13 December 2026. This records defects as observed. Check the [release notebook](review.md) for fixes and retests before reopening a finding.

**Recommendation for the next milestone.** Keep the watch. Put new world families on hold. The strongest image is the whole mechanism, with the train crossing the teeth and the village inside. The weakest moment comes immediately after choosing a villager. Too often the activity label does all the storytelling. The interiors make the same promise, yet the objects the player came to investigate are inert. The next milestone should prove that one connected sequence of actions is worth watching twice.

## Release risks and retests, in order

1. **A short drag could become a tap.** Press at (0, 150), drag to (85, 250), rebase contacts during resize, then lift there after 240 ms. The contact handler emitted orbit and tap. One unintentional tap can choose a rooftop or zoom the watch. The contact-handler fix now produces only orbit in my retest. A regression test covers it. Confirm on hardware that the browser variant produces one continuous orbit with no selection. Repeat while the address bar changes size, during a two-to-one-finger handoff and immediately before a cancelled lift.
2. **An open tab can break when the build changes.** I started the watch, the local build directory was replaced, then I chose Open Alma’s watch. The previous generator chunk returned 404 after the address changed. The loading overlay blamed WebGL. Travel succeeded on a stable build. On retest in index-Bn1PPe3D.js, aborting the generator import correctly exposed Reload the watch at the intended address. Keep a two-build test that removes the old lazy chunks. The player must land back at the intended address or get an actionable retry, with no reload loop. Exercise first room entry the same way.
3. **The village contradicted the ending.** Paused at 16:04, I punched the station’s name, returned, used Read again, then punched Nell’s name. The journal displayed both the new bell and Franz’s new stop at 16:04. Explore correctly omitted the stop. Repeat in the opposite order and reload after each ending. Require agreement across the journal, station visibility, railway schedule and bakery. Retested in index-Bn1PPe3D.js. Only the new bell appeared after replay and the ordinary journal events were preserved.
4. **Small screens hide important actions.** In a touch viewport of 320 × 568, the center of Stop following landed on the world. At 568 × 320, the second option on the first story page did too. The panels scroll, but the player has no clear cue. Make Stop and both initial choices fully visible at default text size, with a visible scroll cue where larger text requires scrolling. The center-point smoke test passed on the other twelve viewport sizes sampled. Also check control edges, thumb drift, notches and larger system text.

## The next three investments

### 1. Let a player uncover a story in the watch

A stationary opening presents Homes, Explore, The Second Fare, sound, help, Villagers, journal, three rates, pause and camera buttons. Only the help text explains the key surprise that a person carries a world. The impossible ticket is an excellent hook. Give it the first ten seconds. An arriving train scatters a pair of punched tickets. Tap one, hold it over the orrery and see light fall through the impossible second hole. Let the little bell answer in the bakery. Include a visual response with sound muted and an accessible button for each action. Preserve free exploration from frame one.

Pull the camera close to the evidence. Initially the portrait ending showed the sisters apart by the table, roughly 45 CSS pixels tall. The revised ending in index-Bn1PPe3D.js brings them close together at about 220 pixels beside the clock. Keep that framing. The words describe comparing heights behind the clock, but the marks and the women stretching on tiptoe still need to be seen. One frame showed a bright dotted line through the right skirt and floor, worth checking in motion. The platform ending shows a lone figure beneath an enormous sign while the text announces Rosa’s arrival with a suitcase. Stage what the reader has earned. Make the bell and height marks visible together. Carry one consequence into tomorrow’s schedule and a resident’s next line. Give the second playthrough a genuinely different observation.

**Acceptance.** Ask five people who have never seen Hourvale to explore for a minute without prompts. At least four should find an oddity, follow a person and explain one connection between the two. After the choice, they should be able to point to its consequence in the world with the prose hidden. Require a visible story event to survive a watch change and reload. This is a proposed human study. It has not been run.

### 2. Make one household convincingly alive

In the first [Alma close-up](https://mikec-ai.github.io/fingerboard-game/watch/#follow-alma), “Unloading rye” was an idle figure with empty hands. On retest in index-Bn1PPe3D.js at 16:02 she visibly holds a stamped sack with both hands. That single prop makes her work more readable. Marta’s opening portrait had another baker directly in front of her. At 23:00 I followed Alma to a lit cottage, entered and found an empty room. After returning and advancing at 30×, she was outside again. Underlying routines are working. Their actions are largely invisible.

I sampled a day in Village at 1/16-minute intervals. Among awake residents, 1,221 of 23,040 samples had two centers within 0.085 scene units. Grouping samples by pair and splitting after a gap greater than three samples yielded 396 encounters. Ida and Ines come within 0.0127 near 16:03:15. Theo and Ines reach 0.0003 near 19:08:52. These are proximity warnings. Check silhouettes to confirm visible penetrations. A higher camera alone cannot fix two people occupying the same ground.

Follow the sack to the mill, through a real handoff, to Marta baking and supper at home. Match the visible props to stock changes. Put the household at the table at supper, leave a half-made wreath and waterwheel to inspect, then darken the appropriate window. Give walkers a lane and clearance for stopped residents. Use foot contacts, gaze, wrist poses and object weight to sell work. Preserve the current daylight, timber, textiles, brass and window shadows. Refine the soft paving, stiff hands and blade-like plants where the portrait camera exposes them.

**Acceptance.** Hide labels. A viewer should be able to identify the worker’s job, the object changing hands and which house the worker returned to. Capture side and face views at normal speed. Check the mill junction at the two times above. Keep accounts balanced across ninety days. Capture every default Follow target in both orientations with the selected head, hands and feet visible, including a passing crowd. Entering [Lina’s map room](https://mikec-ai.github.io/fingerboard-game/watch/#cottage-2) should let a player examine the map and follow a route it reveals.

### 3. Give one inner watch a purpose only it can serve

The trip from Hourvale to Auriwater to Eleris and back works. I entered Sula’s home, checked the watch owner and combined browser Back with the in-game return. The lighthouse, gardens and observatory give the islands identities. Furnishings and the spokes between islands quickly reveal the shared recipe. The player has little reason to remember which person owns which world.

Make Alma’s lighthouse shine through the hole in Rosa’s ticket at the precise minute the station appears. Give Sula a lens with a missing tooth. Fixing it should change the beam in Auriwater and reveal a signal on the parent railway. Let someone return the next day and see a response. Keep one shared clock rule for this event and store its consequences independently of which scene is mounted. Test with a fresh tab, browser Back and a shared deep link. A player who saw the event should be able to explain why they went inside Alma’s watch and why they came back.

## What the machines should guard

I exercised the production bundle locally in headless Chromium. The touch journeys used real screen coordinates and hit testing. The layout sweep used DOM geometry and centers across 14 viewport sizes from 320 × 568 to 1120 × 700. Selected WebGL frames were drawn and examined at the default watch, people, rooms, story pages, evening and two levels of islands. Intervening frames could skip rasterization and use an accelerated clock. I exercised audio on and off, pause, the three time settings, train follow, the balance and the bakery. A successful button press says nothing about mix quality or the physical feel of gestures.

At 390 × 844 CSS pixels and requested device scale 3, build index-Caebi9yu.js used a 780 × 1688 drawing buffer. I counted calls to WebGL2 drawArrays, drawElements and their instanced equivalents over one settled frame each. The totals include shadow and other passes, with draws intercepted before rasterization. These numbers are workload indicators only.

| View | Draws | Submitted triangles |
| --- | ---: | ---: |
| Whole watch | 469 | 1,046,915 |
| Follow Alma | 252 | 926,059 |
| Follow the train | 287 | 914,805 |
| Escapement | 266 | 875,214 |
| Alma’s room | 46 | 171,648 |
| Bakery | 56 | 145,792 |

Street level still submits nearly the whole opening’s triangle count. Profile the large merged scenery and shadow passes by distance and region before adding another layer of detail. Measure a physical iPhone and a mid-range Android for ten minutes each, alternating orbit, pinch, follow, room entry, story and two nested watches. Proposed minimums are 95th-percentile frame time below 33 ms while dragging, 95th-percentile touch-to-visible-response below 80 ms, no visible jump on accidental taps, no blank frames and no forced browser reloads. Track the thermal slowdown separately. A software renderer cannot certify any of these.

Keep a failing sequence with its initial address, game minute, viewport, device scale, seed, actual contact coordinates, timing and frames immediately before and after the fault. Add randomized short drags interrupted by resize, thumb offsets near controls and diagonal pans that become pinches. Compare the selected subject, world path, room, camera anchor and journal against the expected state. Make regressions in these checks block deployment. Preserve the [automated review](review.md) separately from the human test of curiosity and emotional payoff.

[Hourvale](project.md) · [The Second Fare](story.md) · [Village routines](society.md) · [Inner watches](worlds.md)
