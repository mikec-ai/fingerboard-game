---
type: Task
title: 'Make a 360 flip emerge from scoop, flick and catch'
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T05:22:38.131Z'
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

## Bench-12 scoop and flight

The scoop trace records the last rear-finger deck contact, the estimated lateral impulse, the induced yaw rate, and the part of the impulse carried into flight. The flatground board keeps its horizontal launch velocity as the deck rotates. At touchdown, the wheels carry the component along their heading. The grip and ground-contact transfer are provisional estimates.

The bootstrapped Chromium touch run landed a 360 flip, with 3 mm forward and 36 mm sideways displacement from takeoff to touchdown. The synthetic full-scoop and weaker-scoop probes landed with 36 mm and 16 mm of sideways displacement respectively. The weaker probe finished with insufficient yaw for a 360 flip. A regression also compares the same shift of the rear finger at different positions and verifies that the point changes yaw torque while launch velocity stays constant. The production build and all 37 tests passed locally, and all seven browser traces replay exactly on their recorded tunes. This candidate is on the physics branch.

[Scoop and flight revision](https://github.com/mikec-ai/fingerboard-game/commit/87bda70)
[Synthetic scoop replay](https://github.com/mikec-ai/fingerboard-game/blob/87bda70/test/fixtures/scoop-flight-quarter.json)

## Compare two tunes on the same phone

The two links load the same application and touch controls with different physics. The page keeps the same saved stance and practice speed. Open both in landscape on one phone. Start with a tail pop, then try a scoop and late catch. Export a land and a miss when available. Include what trick was intended and whether the pop, sideways travel, or catch felt early or late. A replay filename and its JSON both identify the physics tune and build.

Run `npm run --silent physics:compare -- exported-run.json bench-10 bench-12` to play the same input ticks through both versions. It reports the first different pose and event tick, plus each trace's airtime, height, rotation, travel and landing. The frozen Chromium 360 attempt lands on both versions, with 1 mm of sideways motion on bench-10 and 36 mm on bench-12. The first different pose is one tick after takeoff. These are simulator observations.

[Previous phone-playtest physics](https://mikec-ai.github.io/fingerboard-game/?tune=bench-10)
[Current phone-playtest physics](https://mikec-ai.github.io/fingerboard-game/?tune=bench-12)
[Playtest and replay comparison revision](https://github.com/mikec-ai/fingerboard-game/commit/176dc15)

GitHub Actions passed all 39 tests and published build 176dc15. Both live comparison links were verified in mobile-emulated Chromium. Each landed a two-finger 360 flip and the exports replayed exactly on their selected tunes. Actual touch timing and responsiveness on a physical phone remain to be tested.

[Verified Pages CI run](https://github.com/mikec-ai/fingerboard-game/actions/runs/47483383684)
