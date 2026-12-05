---
type: Project Plan
title: Match real fingerboard motion and recognize the landing
generated:
  by: openai/codex
  at: '2026-12-05T04:07:35.574Z'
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
