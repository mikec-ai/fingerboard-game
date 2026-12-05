---
type: Task
title: Model fingerboard pop from wheel pivot and deck strike
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T15:56:45.206Z'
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

## Bench-08 front-finger guide

A held front finger can slide along the grip after a tail pop. Each tick that the finger remains on the deck applies an estimated downward impulse at the point under the touch. Its lever arm changes pitch and roll while its downward component changes height. The input distinguishes longitudinal contact from a sideways flick by checking the local deck coordinates as the nose rises. The current air model still has a passive pitch assist, and felt pressure is uncalibrated.

In the quarter-speed Chromium trace, seven guide contacts produced an ollie landing. Removing only those contacts from the replay kept the same takeoff and changed the apex from 84 to 117 mm and its pitch from 41.6 to 50.2 degrees. These are synthetic measurements. The full suite passed 31 tests, all three browser fixtures replay exactly, and the current browser build still supports the two-finger 360 flip, ollie, nollie and switch ollie. The next comparison needs original calibrated side footage showing when and where the front finger makes contact, followed by physical-phone feedback. The touch slide currently guides from the front finger after a tail pop.

[Front-finger implementation](https://github.com/mikec-ai/fingerboard-game/commit/6d74620)
[Chromium guide trace](https://github.com/mikec-ai/fingerboard-game/blob/6d74620/test/fixtures/guide-touch-quarter.json)

## Pop replay diagnostics

Bench-12 replays now record the longitudinal lever from the supporting axle to the point used for the fingertip impulse, the initial pitch rate, and whether the pivot started. If the deck strikes, the report includes the projected strike moment arm, approach speed, impulse per unit mass, and rebound velocity. It then records the board's clearance at the next tick's separation check. These are simulator quantities. The pivot still uses a longitudinal cross section, and pressure is inferred from touch motion and timing.

The synthetic inboard probe had no effective lever and never pivoted. The weak tip probe had a 15 mm lever, pivoted, and stalled before strike. The stronger tip probe used the same lever, hit the deck support, and cleared the support surface on the next tick. All 40 tests passed locally and the saved bench-10 and bench-12 mobile-emulated 360 exports replayed exactly. The real comparison needs the snap, strike and first clear frame from calibrated side footage, including weak and missed attempts. Physical-phone feedback is pending.

GitHub Actions passed the build and deployed revision `8e60d18`. Mobile-emulated Chromium loaded that revision from Pages, landed a quarter-speed 360 flip, and exported an exact replay with a pivot input at tick 5, deck strike at tick 6 and first separation at tick 7.

[Diagnostic implementation](https://github.com/mikec-ai/fingerboard-game/commit/8e60d18)
[GitHub Pages CI](https://github.com/mikec-ai/fingerboard-game/actions/runs/47483803903)

## Bench-13 response to playtest feedback

The user reported that high pops rose above the camera and that the release gesture was hard to discover. Reproduced a strong pop near the tip that clears the old camera height. The new overhead camera follows the interpolated board height and uses that same view for touch positioning. A 0.1 mm position sweep reproduced an abrupt change in approach speed when the old impact crossed a simulation tick. Bench-13 integrates decay during the approach and evaluates the pitch rate at the actual strike angle. This removes the discontinuity. The exact pop height still needs physical calibration.

The on-board control uses a quick tip tap and lift for the basic snap. A straight outward tail pull loads it, lights a ring, and applies a progressively stronger impulse when released. Placement is measured on the model. Pull distance scales with the rendered deck, and duration distinguishes a quick tap from a resting finger. A sideways drag alone no longer loads a snap. The original scoop, flick, guide and catch still compose with pop.

The W3C spec defines a constant `0.5` active pressure for hardware without pressure sensing. Raw capacitive research finds that touch size alone varies with finger pose and size. An ollie simulation for full-size skateboards supports measuring the pivot, release, and rebound separately. Use controllable touch movement as the input proxy and keep the actual bench strike in the solver. Duration and movement thresholds are provisional entries for a physical-phone comparison.

All 44 tests passed. A synthetic near-tip pull at the observed point reached 491 mm above rest on bench-12 and 390 mm on bench-13 with the same tick inputs. The new camera kept both end markers in the playable area for the entire browser flight. The scripted quarter-speed 360 flip landed on bench-13 and replayed exactly. Bench-12 traces still replay on their original tune.

[W3C Pointer Events Level 3](https://www.w3.org/TR/pointerevents3/#dom-pointerevent-pressure)
[Yu et al., IUI 2025 touch-force study](https://ivg.au.tsinghua.edu.cn/~jfeng/pubs/Yu_IUI25_TouchForce.pdf)
[Full-size ollie simulation](https://doi.org/10.1299/mej.21-00230)
[Bench-13 implementation](https://github.com/mikec-ai/fingerboard-game/commit/3288b7a)
[Verified deployment](https://github.com/mikec-ai/fingerboard-game/actions/runs/47538984661)
