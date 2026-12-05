---
type: Task
title: 'Make a 360 flip emerge from scoop, flick and catch'
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T05:02:49.412Z'
superbee_updated_by: openai/codex
---
Model a scoop as an off-center impulse that can produce yaw while a front-finger flick contributes roll. Compare successful and failed traces, including under-rotation and a full roll with insufficient yaw. Demonstrate a landed 360 flip on a phone and prove that the recognizer identifies it from the measured rotation and landing. Keep the surface and board unchanged through the experiment.

[depends on](exact-deck-contact.md)

## Physical-phone playtest

Start with the game in landscape and quarter speed. Record the phone/browser, regular or goofy, switch setting, intended trick and the cue that felt early or late. Test a plain pop, a front-finger slide, a sideways flick, and a scoop with a late catch. Save one typical landing and one miss with **Export run**, then try the same gestures at half or full speed. The saved trace records input, simulation tick timing, contact events and outcomes. Mark whether the gesture transferred from a physical board and whether the finger could follow the intended contact through the overhead view.

[GitHub Pages playtest build](https://mikec-ai.github.io/fingerboard-game/)
[Build and deployment log](https://github.com/mikec-ai/fingerboard-game/actions/runs/47481079903)

## Bench-11 touch-catch candidate

A mobile catch is a deck-local tap on the visible grip. The simulator applies the tap in its sampled tick and estimates the reduction in roll, yaw and pitch speed from the point of contact. A tap when the underside faces the player expires without a catch. The keyboard uses the buffered shortcut. The catch model includes a leveling assist, and the grip strength still needs physical calibration.

The quarter-speed Chromium attempt landed a 360 flip with a contact at tick 33. Replaying the same scoop, flick and deck contact two ticks earlier reduced the measured yaw at touchdown from 323.7 to 301.4 degrees in magnitude. The earlier attempt landed with no trick name. The later fixture replays exactly and all 36 tests passed. The candidate is on the physics branch. The published bench-10 build is the baseline for physical-phone feedback.

[Touch-catch candidate](https://github.com/mikec-ai/fingerboard-game/commit/7d56f1f)
[Bench-11 synthetic touch replay](https://github.com/mikec-ai/fingerboard-game/blob/7d56f1f/test/fixtures/catch-contact-quarter.json)
