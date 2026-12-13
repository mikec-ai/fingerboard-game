---
type: Design Decision
title: Independent review · Let a player feel the watch answer
description: 'Touch accuracy, keeper duties and artistic direction for the mechanical watch.'
generated:
  by: openai/codex
  at: '2026-12-13T02:47:00.411Z'
superbee_updated_by: openai/codex
---
# Let a player feel the watch answer

Independent review of the mechanism-first build index-Ccy6-Cup.js. These are development observations from 13 December 2026. They supersede the story-first priority in the [earlier review](critique.md). Keep the book accessible through its explicit address. The default visit belongs to the watch.

**Verdict.** The pocket watch now has a clear first action and five views worth inspecting. The gold rim, blued steel, jewel bearings, exposed ratchet and enamel give the machinery a coherent scale. The more ambitious goal is to let a player infer how the parts depend on each other with every label hidden. The current tour connects the parts through arrows and explanatory text. Give a turn of the crown an unmistakable consequence in the mechanism.

## Fix in order

1. **Keep duties truthful.** In Alma’s watch, choose Keepers, Isla, then Testing the hour bell. I landed on Lantern reef. That world has four mechanical views and the log lacks an hour bell. Assign each keeper to an existing part or supply a real bell. Verify every generated assignment resolves to a working view, has a corresponding log row and can return to the same person.
2. **Honor the first press.** Wind the watch opened the mainspring at 72%. I had to press Wind again to start the stroke, which took the reserve to 76% and resumed paused time. Make the first press initiate the turn, or label it as an invitation to inspect. On the macro view let the thumb move the fluted stem directly and retain an accessible single-press option. At full wind give the slipping clutch a distinct response. A no-input test calling Village.advance(0.4) and crew.advance(1) once per second reached 0% at Day 5 around 01:57. The watch kept time. Tell the player what sustains it or make the reserve visibly affect the mechanism while keeping exploration available.
3. **Show where the power went.** Let the wind stroke snap the catch, pull the ribbon tight and send a glint along the driving shaft. Frame the engaged teeth as the player follows that motion. At the escapement watch a tooth escape. At the dial identify the corresponding advance. At the belfry see and hear a single strike. The current visual bell makes one test stroke per village minute and three at a quarter. The sound code schedules a separate four-note phrase on the hour. Drive both from the same events in the bell close-up, with a limit at 30×. Check on headphones and phone speakers.
4. **Protect the details on mobile.** The purpose text disappears on small portrait phones and landscape phones. At 844 × 390 Meet Flora sits over the VI edge of the time dial. Meet Berta also covers the lower escapement, hiding the release that the player came to inspect. Put secondary actions beside the component where there is space. On the 1120 × 746 gear view the title fades into bright metal. The opening gold icon is faint on its gold button. Check contrast on both bright and dark backgrounds.

The most revealing character is [Alma](https://mikec-ai.github.io/fingerboard-game/watch/#follow-alma). Her hands visibly hold a wheel and the street surface reads at close range, but her mill backdrop, fixed gaze and repeated gesture still feel staged. Let the last notch of the winding action finish in her hands. On a phone, separate her mechanical duty from the adjacent Visit action. The plain gold text between the name and home button looks like a status label. Give it an explicit destination such as See the mainspring. A player should know where each tap will take them, even when the status is Off shift.

## Reproducible evidence

On a 390 × 844 touch viewport I opened the spring, wound it, followed the wheel train, escapement, time dial and hour bell, met Rosa, returned through her duty, closed back to Rosa, opened the log, met Alma and descended into Auriwater. No book controls appeared on the default exploration path. Visible button centers in the mainspring and Alma views passed a 12-size layout sweep from 320 × 568 to 1120 × 700.

For direct world taps I paused on the default phone view and touched the object centers and eight CSS pixels to either side, resetting the camera between attempts. Spring (216, 507), wheels (279, 476), escapement (139, 509) and dial (75, 450) all passed. At the bell tower (197, 377), center and right succeeded, while left opened Lina’s home. That yielded 14 intended selections in 15 taps. Preserve an explicit way to choose either overlapping landmark at that scale.

These tests used Chromium with touch input and skipped rasterization for the interaction sweep. Art was inspected separately on WebGL frames. No device performance or human preference is implied.

[Hourvale](project.md) · [Keepers](duties.md) · [Spring](barrel.md) · [Gears](bridge.md) · [Dial](register.md) · [Bell](chime.md)
