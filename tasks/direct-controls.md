---
type: Task
title: Play the line with fingers on the board
assignee: Codex controls agent
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-11T20:04:36.134Z'
superbee_updated_by: openai/codex
---
Project the tail and nose from the actual board model. On a phone, use two direct touches to load and pop with the tail, flick and lean with the front finger, and catch on the airborne deck. Let the route handle forward speed. Use a near-overhead camera and a neutral truck setting. Verify two simultaneous fingers and interrupted gestures and retune on physical phones.

[depends on](playable-foundation.md)

## Two-finger input verification

The direct adapter uses projected nose and tail hit regions. A grounded nose drag across the deck produces held steering in both directions and release returns the input to neutral. Loading the tail suppresses steering. A fresh cross-deck movement can stage a flip for tail release or drive an early airborne flip. Steering displacement accumulated before loading does not count as a flick. A separate airborne contact anywhere on the deck catches.

Chromium touch emulation verified off-board rejection, left/right lean, the lean-to-flick transition, two simultaneous contacts, loaded release, staged and early-air flicks, deck catch, cancellation and disabled input. Physical-phone ergonomics and truck profile tuning remain open.

Auto Line is the default. A high camera follows the rendered deck. The 0.5 default tightness is a replayable simulation input; a unit test verifies that a looser setup leans and turns more. A two-finger Chromium trace exposed a narrow catch window. Replaying that input after widening the window produced a catch and a landed heelflip. Physical-phone feel remains open.

## Flatground practice update

The board now occupies about half the width of an 844 × 390 landscape viewport. End labels track stance and the gold marker identifies the tail. Guide cues above the hands show when to lift, how much the tail is loaded, and when contact needs to move toward the tip. A pull can be cancelled by sliding back to the start. A second finger released after a paired gesture can no longer trigger a stray nollie. Guide visibility persists on the device.

The camera allows more space through turns. The original browser gesture initially landed short after enlarging the deck. Adjusting the flick and scoop travel restored the measured 360 flip. Bench-13 remains the physics baseline. Failed landings recover automatically after 900 ms and retain the previous run for export. The next physical phone check should start with a first-time rider attempting a tap, a deliberate pull, and a cancelled pull without coaching from another person. Check whether the release cue stays visible and whether the new board size fits the rider's natural finger spacing.

All 44 tests and the production build passed. Browser checks use emulated touches. The physical calibration goal still requires high-speed reference footage and phone exports.

[Practice update](https://github.com/mikec-ai/fingerboard-game/commit/be7ebb1)
[GitHub Pages deployment](https://github.com/mikec-ai/fingerboard-game/actions/runs/48864814628)
