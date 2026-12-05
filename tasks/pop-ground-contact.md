---
type: Task
title: Model fingerboard pop from wheel pivot and deck strike
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T04:30:41.151Z'
superbee_updated_by: openai/codex
---
## Model

Use the real deck profile, wheel locations, mass, and inertia. At application input, record the finger's deck-local contact point, motion, and release timing. Most touchscreens do not report reliable force, so estimate a continuous load from motion and contact timing. Never use the gesture to request a trick or select a takeoff speed.

Apply load where the finger touches. The board should rock on the rear wheels, rotating the tail down until the deck contacts the bench. Resolve the ground reaction at the actual hit point. Track the subsequent loss of support independently. Let a releasing finger stop applying downward load, and let the second finger guide, flick, or catch through its own moving contact. Use equivalent geometry at the nose for nollies.

## Verification

At first record onset of loading, last wheel support before the strike, tail contact, liftoff, apex, catch, and first wheel touchdown. Record pitch at contact and takeoff alongside height and time in the air. First compare a weak press, tip press, inboard press, early versus late release, and centered versus offset press. A held-down press should settle and rapid loading can pop. Include misses and compare regular, goofy, and nose-pop mirrors. Use a continuous sweep of positions to catch discontinuities at zone boundaries.

Measure timing, pose, and repeatability from calibrated high-speed side and overhead footage. Label contact uncertainty and keep held-out runs. Synthetic replay first checks that the contact sequence is causal and repeatable across playback and render rates. Later compare mobile playtest feedback about when the board feels loaded and whether the same technique transfers from the real board.

## Current state

The bench-06 prototype corrects the sign of tail preload. It still applies lift from input strength on release, so tail strike and flight do not yet emerge as separate contact events.

[Prototype revision](https://github.com/mikec-ai/fingerboard-game/commit/c06d797)

## Bench-07 prototype

Flatground now models a wheel-supported pitch rotation, queries the starter deck's underside profile, and applies the resulting normal contact impulse at the strike point. The takeoff event is emitted on the next simulator tick if the board clears both wheel and deck support. The resulting one-tick strike-to-takeoff interval is a measurement limit of the prototype. The pop sound follows the deck strike. The geometry is a side profile and the fingertip impulse and restitution are provisional. The original airborne pitch guide still acts after takeoff.

A loaded tail without a snap stays grounded. A snap inside the wheelbase does not generate a tail strike. Nose and tail profiles both strike before liftoff in the test suite. Browser-emulated taps produce recognized ollie, nollie, and switch ollie landings. The recorded two-finger 360 flip at quarter speed replays exactly on bench-07, and the bench-06 trace can still replay with its original tune. All 24 tests and the production build passed locally.

The synthetic tail-tip probe reaches a 154 mm apex, with 45 degrees of pitch at strike and a 73-degree peak. Measure those values and pitch near apex in side footage, then determine how the front finger changes the rotation. Pressure, yaw and roll during strike, and richer front-finger contact remain open calibration work.

[Physics revision](https://github.com/mikec-ai/fingerboard-game/commit/11045fd)
[Browser touch trace](https://github.com/mikec-ai/fingerboard-game/blob/11045fd/test/fixtures/deck-strike-scoop-quarter.json)
