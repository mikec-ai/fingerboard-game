# Offcut Bench

A mobile-first Three.js fingerboarding prototype on a miniature workbench.

```sh
npm ci
npm run dev
npm test
npm run build
```

In landscape, quick-tap either marked tip and lift to pop. For more pop, pull the tail outward and lift when the guide says “Lift to pop”. Pull farther for more strength or slide back to cancel. The Guide button hides the prompts and markers. A missed landing resets automatically, with the last run available to export until the next attempt. To level a tail pop, keep the front finger on the deck and slide it toward the nose after takeoff. To scoop, pull back along the tail, then sweep sideways before releasing. Flick the nose to add roll and tap the grip as it comes around to catch the board. Change practice speed from ¼× to 1× and choose regular, goofy, or switch. On desktop, Space pops or catches, Q/E adds a flick, and R resets.

The model and studio lighting are editable in `art/teak-34.blend`. The runtime model and studio image live in `public/boards/teak-34/`. The published width and component specifications come from the 34 mm Teak Tuning PROlific Gen2 Out of the Woods complete. The unlisted dimensions are estimates from the product references. [Teak Tuning reference](https://www.teaktuning.com/collections/all/products/34mm-prolific-gen2-fingerboard-complete-out-of-the-woods)

## Where to make changes

- **Board behavior** lives in `src/simulation.ts`. It advances at 120 Hz, consumes normalized input, and emits snapshots and contact events. Shared coordinates and input units live in `src/contracts.ts`.
- **Run rules** live in `src/skate-session.ts`. This owns starting and finishing a run, line assistance, scoring, retry behavior, and replay capture. It runs in Node so changes can be exercised before opening the game.
- **Touch and screen** live in `src/direct-input.ts`, `src/skate-camera.ts`, and `src/main.ts`. The camera projects pointer positions onto the deck mesh. Three.js interpolates snapshots for display.
- **Trick recognition** lives in `src/trick-recognition.ts`. It names landings from measured movement, the actual pop end, and stance.
- **Tabletop presentation** lives in `src/scene.ts` and `src/bench-finish.ts`. The bench finish uses resized, cropped CC0 material maps. [Poly Haven plywood material](https://polyhaven.com/a/plywood)

Use **Export run** to download the current or last attempt. It stays on the device until shared. Replay it with the matching build and tune.

```sh
npm run replay -- path/to/offcut-bench-run.json
npm run replay -- test/fixtures/scoop-touch-quarter.json
npm run --silent physics:bench
```

The physics bench reports deck strike, front-finger guide, flick, airtime, apex, peak pitch, roll and yaw, first contact, and recognized outcome from synthetic inputs. Replay records the last deck point under a flicking finger and the resulting change in roll rate. A point on the raised nose gives the same swipe a longer lever arm than a point farther inboard. Flatground uses the starter deck profile and rounded wheel tread to distinguish wheel contact from deck contact. The landing time is estimated between simulation ticks. Pop impulse, restitution, guide strength and flick leverage are provisional. Replay can reproduce the previous tunes' saved traces as well.

`popDiagnostics` also shows snap inputs that never leave the ground. It reports the point used for the impulse, its lever about the supporting axle, whether that impulse starts a pivot, and whether the pivot stalls before the deck hits. After a strike it reports the projected strike lever, rebound speed, and clearance at the next tick's separation check. Distances are in meters, speeds and impulses per unit mass are in meters per second, and pitch rates are in radians per second. These are simulator estimates. The pivot samples a longitudinal cross section, and the release impulse comes from touch motion and timing.

The [Superbee board](https://github.com/mikec-ai/fingerboard-game/tree/board) tracks the design, implementation, and phone playtests.

### Compare physics on a phone

Open the same game in landscape with `?tune=bench-12` for the previous physics or `?tune=bench-13` for the current tune. Both use the new camera and touch controls. Keep your practice speed and stance consistent between versions. **Export run** saves the active tune, input ticks, frame timings, and outcome from that attempt.

Run a saved attempt through both physics versions with the same input ticks. The report includes the first tick where the board moves differently, the first changed set of events, and the measured trajectories and outcomes for both versions.

```sh
npm run --silent physics:compare -- exported-run.json bench-12 bench-13
```

### Calibration from footage

Use FFmpeg with its `drawtext` filter and FFprobe to review an original clip by frame. The range is zero-based and inclusive. Include an output directory to create numbered contact sheets and a timestamp report. Omit the directory to print the report by itself.

```sh
npm run --silent physics:frames -- original.mov 60 95 /tmp/board-frame-review
```

The frame report includes the file's SHA-256 and its playback timestamps. Verify the acquisition rate and any retiming before using those times for calibration. For an original recording with variable frame spacing, use `captureTimesMs` to supply verified acquisition times for each frame at the ends of the labeled intervals. For a constant acquisition rate, `frameRate` supplies the intervals.

Run the scorer with a corpus of labeled attempts and a frozen replay paired to each attempt. The example contains synthetic labels and exercises the report format.

```sh
npm run --silent physics:score -- test/fixtures/calibration-synthetic.json
npm run --silent physics:score -- test/fixtures/calibration-synthetic.json bench-12
```

Use `kind: "real"` for independently labeled original captures. Record the filming session, source, permission, original frame rate, and a calibrated scale as lower and upper millimeters per pixel. For each event, use frame bounds in the original recording. Label the start of the front finger's level correction as `guide` and the release from the grip that starts the flip as `flick` when visible. Use `"absent"` for an event that did not occur and `"occluded"` when it could not be observed. Measure apex height in pixels above the deck center at rest. Record signed pitch, unwrapped roll, and unwrapped yaw using the simulation's axes. Measure roll and yaw from takeoff. Label the first ground contact as `landing` on successes and misses. Include the first wheels that touch and whether the deck touches at that moment when visible. Use `recognized: null` for a failed trick.

Assign entire filming sessions to the fitting or held-out split. Freeze the paired replay inputs before scoring. Each relative trace path points to one attempt, with a matching flatground stance and switch setting. The scorer replays those inputs with the current tune. It reports the input and corpus digests so the same evidence can be used with a different tune.

If the flick point is visible, add `flickMm` with the lower and upper coordinates in millimeters from the deck center. Use positive `x` toward the nose and positive `z` toward the right wheels.

Use the same coordinate bounds in `catchMm` when the catch point can be seen. Touch catches are applied in the tick that samples the tap and replay records the point and change in angular velocity. The grip friction and stabilization used during a catch are provisional.

For pop calibration, use `frames.pivot` for the first visible rotation about the supporting wheels during the sharp snap. Exclude the slower loading movement. Use `popMm.x` for the finger position along the deck at that instant, or at the strongest visible press if the board never pivots. Add `popMm.z` if a view resolves the point across the deck. The report compares pivot, strike, and takeoff separately, including attempts that stay grounded, and reports the time between each pair of observed phases. Use a replay containing at most one snap for those comparisons. Phase timings in the simulator are sampled at 120 Hz.

Use `frames.scoop` and `scoopMm` for a visible rear-finger sweep and its last contact point. The replay logs the estimated lateral impulse and yaw-rate change. To compare how far the board travels in the air, use `landingTravelMm` with `x` and `z` intervals measured from the takeoff position, along the deck's heading and sideways toward its right wheels at takeoff.

The report compares each simulated value with the midpoint of the measured interval. For successful held-out ollies, nollies, and kickflips, the initial targets are at most 10% median airtime and apex error and at most 15 degrees median orientation error. Orientation is aggregated per attempt before calculating the median across attempts. Missing measurements leave the corresponding target unverified. Failed attempts are scored for false trick names. Synthetic corpora can exercise these calculations without contributing to the real calibration targets.
