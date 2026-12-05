---
type: Project Plan
title: Match real fingerboard motion and recognize the landing
generated:
  by: openai/codex
  at: '2026-12-05T15:56:45.895Z'
superbee_updated_by: openai/codex
---
## Goal

A player should see and feel a plausible response to their touch location and motion at both quarter and full speed. The board should reproduce the shape and timing of a measured real fingerboard maneuver. Recognize a trick from the resulting supported landing and the active stance. Use successful and failed attempts to measure both accuracy and false positives.

Start with flatground ollies, nollies, and kickflips. Establish independent references for apex height, time in air, peak pitch, signed roll and yaw, catch timing, and which wheels touch first. Use a 360 flip as the first combined yaw-and-roll benchmark once a measurable scoop can deliver the motion. Keep park expansion deferred until these feel good.

## Independent iteration

1. **Instrument.** Run `npm test`, `npm run --silent physics:bench`, and replay known input traces. Synthetic probes provide stable regression evidence for tip versus inboard leverage, off-center roll, nose versus tail pop, and caught versus over-rotated flips. Vary render cadence and playback rate while replaying the same tick inputs.
2. **Calibrate.** Record real fingerboarding at 120 or 240 fps with a known ruler or deck length in the shot. Use a near-overhead view for yaw and a side view for height and pitch. Label takeoff, apex, catch, and first wheel contact. Work from multiple successful and failed repetitions. Keep reference captures or extracted measurements linked to provenance and permission.
3. **Hold out.** Fit on one set of runs and score candidate tuning against another set that stays fixed. Start with median air time and apex within 10% of the real reference and orientation within 15 degrees at selected landmarks. Treat these as provisional acceptance targets until the first capture set establishes repeatability and measurement uncertainty. Track classification by trick along with mislabels and named bails.
4. **Check transfer.** Ask experienced riders to play at quarter, half and full speed, then repeat intended tricks. Observe which cues help them predict and correct misses. Use their playtests for timing comfort, finger occlusion, and whether the gestures transfer. Agents can independently run all replay and reference comparisons after the labeled captures exist.

## Terminology sources

Distinguish travel, selected home stance, active switch stance, pop end, actual board rotation, and landing. Tail ollie and nose nollie are separate even if their trajectories look similar. Switch describes the opposite stance. The 360 flip combines a backside full board rotation and the kickflip roll. A general skateboard study supports modeling tail contact and ground reaction separately from takeoff. Its measured loads are for full-size skateboarders and need fingerboard measurements for calibration.

[Olympic skateboarding terminology](https://www.nbcolympics.com/news/skateboarding-101-olympic-terminology-and-glossary)
[Skateboard judge manual](https://skateboarddeutschland.de/wp-content/uploads/2020/07/Judge-Manual-SKD-05-07-2020-lowres.pdf#page=21)
[360 flip definition and technique](https://www.redbull.com/us-en/how-to-tre-flip)
[Ollie kinetics study](https://pubmed.ncbi.nlm.nih.gov/16760565/)

[Deck contact task](tasks/exact-deck-contact.md)
[Measured trick recognition task](tasks/measured-tricks.md)

## Active multi-session objective

The Codex thread goal is active. It covers real-reference calibration, gameplay physics and outcome recognition, repeatable verification, then phone validation and a published build. Keep the work on the overhead board. Separate the real capture, scoring, and scoop implementation so they can advance independently where inputs are available.

The starting revision is `05839a6` with simulator tune `bench-05`. All 18 tests pass and CI reports eight synthetic probes. The tail-tip and inboard probes currently produce 112 mm and 88 mm apex heights. The caught flip rolls about 354 degrees and lands, while the uncaught version reaches about 479 degrees and bails. These are regression observations from the simulator. Establish real reference values before drawing conclusions about their accuracy.

[Collect and label real reference runs](tasks/calibration-references.md)
[Score against held-out runs](tasks/calibration-report.md)
[Implement and validate a physical scoop](tasks/flatground-scoop.md)
[Baseline deployment and CI report](https://github.com/mikec-ai/fingerboard-game/actions/runs/47477022197)

## Pop and replay milestone

Prioritize the real pop sequence. Log the wheel pivot, deck strike, and liftoff separately. Measure these events in calibrated high-speed side footage and use weak, held, and missed presses as controls. The bench-06 prototype tips the tail down during preload. It still uses release strength for lift.

The bench-06 synthetic Chromium touch trace yields a 360 flip with a supported landing. The replay reproduces the trace exactly and tick tests agree across render cadences and practice speeds. This establishes a regression fixture. Real phone feel, a measured footage corpus, and held-out comparisons are pending. The qualitative technique sources show the move, but their timing and scale have yet to be verified.

[Pop measurement and implementation task](tasks/pop-ground-contact.md)
[Prototype replay fixture](https://github.com/mikec-ai/fingerboard-game/blob/c06d797/test/fixtures/README.md)
[Tech Deck fundamentals](https://www.youtube.com/watch?v=Wh0R7kxIG3E)
[Fingerboarding ollie technique](https://fingerboarding.com/tricks/how-to-ollie/)

## Contact prototype update

Bench-07 calculates a grounded wheel pivot and normal deck-contact impulse for flatground. The replay reports strike, departure, catch, and first wheel contact. The newest synthetic Chromium 360 flip yields a 142 mm apex and 325 ms between recorded takeoff and landing. These values describe a simulator run. The next comparison needs unretimed high-speed side footage with a measured scale, especially at the strike, after release, and near apex. The real-reference task records a candidate 240 fps source and requirements for recording and labeling. Physical phone validation and publication are pending.

[Contact prototype and remaining work](tasks/pop-ground-contact.md)
[Bench-07 browser trace and verification](https://github.com/mikec-ai/fingerboard-game/blob/11045fd/test/fixtures/README.md)

## Published phone-test build

Bench-10 is live on GitHub Pages as build 77da473. The GitHub Actions run passed all 34 tests, the synthetic probes, and deployment. Chromium checked the live build ID, stance and speed settings, board contact, ollie, nollie, switch ollie, and a quarter-speed 360 flip. The exported live 360 trace replays exactly. These were emulated touch checks. Physical-phone feel, an independently labeled real corpus, and held-out physical scoring remain open.

[Live playtest](https://mikec-ai.github.io/fingerboard-game/)
[CI run](https://github.com/mikec-ai/fingerboard-game/actions/runs/47481079903)
[Physical-phone playtest notes](tasks/flatground-scoop.md)

## Side-by-side phone playtest

Build 176dc15 publishes bench-12 as the default and bench-10 as a comparison link with the same current app, saved practice speed, stance, and input controls. The exported JSON identifies the tune. A replay command runs the same tick inputs through both solvers and reports the first changed pose and event tick. Both deployed links were checked in mobile-emulated Chromium. All 39 tests passed and the live 360 exports reproduced on each tune. Physical-phone feedback, a calibrated real corpus, and held-out comparison are still open.

[Phone comparison instructions](tasks/flatground-scoop.md)
[Pages CI](https://github.com/mikec-ai/fingerboard-game/actions/runs/47483383684)

## Pop failure measurements

Saved inputs now show which stage of a simulated pop succeeds or fails, even when no airborne attempt is created. The inboard, weak tip and stronger tip cases distinguish insufficient leverage, a stalled pivot, and a measured strike followed by separation. The two saved browser 360 replays still match. Use this output to compare strike and release on calibrated footage and to interpret weak pops from physical-phone exports.

[Pop diagnostics and fixtures](tasks/pop-ground-contact.md)

## Calibration paused for physical evidence

Bench-12 is published in build `cb60c68`. CI passed all 41 tests and deployed the build. Synthetic mobile-emulated touch runs have landed and exactly replayed a quarter-speed 360 flip. The deterministic tick checks pass across distinct frame cadences and quarter, half and full speed. The latest scorer can compare pivot, deck strike, takeoff, and fingertip position, including grounded misses.

The public clips examined so far lack verified acquisition timing or scale. No qualifying held-out physical corpus or physical-phone export has arrived. Record those dependencies as the blocker on the thread goal. The archived synthetic cases remain available for regression checks.

Resume with an original 120 or 240 fps side clip with a ruler in the deck's plane and several clean and missed ollies. Collect separate sessions and calibrated views for the full ollie, nollie and kickflip score. For physical-phone feel, retain the intended trick, the phone and browser, and an exported game run from a pop or catch that felt especially good or off.

[Live game](https://mikec-ai.github.io/fingerboard-game/)
[Verified deployment](https://github.com/mikec-ai/fingerboard-game/actions/runs/47484063387)

## Bench-13 follow-up from user playtesting

The user described camera clipping on high pops and difficulty recognizing what triggers the snap. The new published candidate follows the board vertically, marks the release gesture in the interface, scales tail pull with the board on screen, and fixes an abrupt change in strike speed at a simulation tick boundary. The improvement was exercised in mobile-emulated Chromium and CI. The next physical-phone comparison should check if a quick tap and an armed pull are easy to distinguish by feel, whether the board stays visible during a strong pop, and whether the release timing is easy to predict. Calibrated fingerboard footage and a physical-phone replay export are still needed for the calibration objective.

[Pop research and implementation](tasks/pop-ground-contact.md)
[Current Bench-13 physics](https://mikec-ai.github.io/fingerboard-game/?tune=bench-13)
[Previous Bench-12 physics with the same controls and camera](https://mikec-ai.github.io/fingerboard-game/?tune=bench-12)
