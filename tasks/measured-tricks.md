---
type: Task
title: Recognize tricks from observed board motion and stance
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T04:55:34.790Z'
superbee_updated_by: openai/codex
---
Test a tail ollie, nose pop, switch ollie, kickflip, heelflip, partial rotation and a bail. Track which end popped and compare measured signed roll/yaw at a supported landing. Verify real scoop mechanics against the 360 flip benchmark before calling it playable.

The recognizer observes signed rotation, actual pop end, stance and a supported landing. Local tests cover ollie, nollie, switch ollie, kickflip, heelflip, partial rotation and missed landings. A 360-flip detection fixture is present. The physical scoop input and reference measurement remain open.

## Bench-09 first contact

Flatground now uses the starter deck outline and concavity and the wheels' rounded tread to resolve first contact. A regression samples wheel and deck support against the GLB meshes at 56 pitch and roll combinations. The simulator locates a crossing between consecutive poses and records the first wheels, deck contact, and the contact fraction within the tick. The recognizer uses rotation through that point. A bench probe verifies that a deck-first missed flip produces a bail without a name.

The quarter-speed Chromium 360 flip landed on the nose-right wheel first and replayed exactly, with 321 ms of simulated airtime. All 33 tests and the build passed. Older browser traces still replay exactly on their recorded tunes. The new contact time comes from interpolating simulated poses. Real footage and physical-phone checks are pending.

[Touchdown solver revision](https://github.com/mikec-ai/fingerboard-game/commit/75d3c32)
[360 flip touch trace](https://github.com/mikec-ai/fingerboard-game/blob/75d3c32/test/fixtures/wheel-touchdown-quarter.json)

## Bench-10 flick contact

Replay records the last observed deck point under the front finger and the signed change in roll rate. The grip profile and estimated center of mass determine the moment arm. In synthetic probes, the same swipe gives 30.71 rad/s of roll at the raised nose and 22.49 rad/s inboard. Both outcomes are judged by the actual landing. Chromium touch checks landed a goofy kickflip, a switch heelflip and a regular 360 flip. The current 360 fixture and all four earlier browser traces replay exactly with their recorded tunes.

[Deck-local flick implementation](https://github.com/mikec-ai/fingerboard-game/commit/77da473)
[Synthetic flick trace](https://github.com/mikec-ai/fingerboard-game/blob/77da473/test/fixtures/flick-contact-quarter.json)
