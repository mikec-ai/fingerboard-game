---
type: Task
title: Play the line with fingers on the board
assignee: Codex controls agent
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T03:42:14.244Z'
superbee_updated_by: openai/codex
---
Project the tail and nose from the actual board model. On a phone, use two direct touches to load and pop with the tail, flick and lean with the front finger, and catch on the airborne deck. Let the route handle forward speed. Use a near-overhead camera and a neutral truck setting. Verify two simultaneous fingers and interrupted gestures and retune on physical phones.

[depends on](playable-foundation.md)

## Two-finger input verification

The direct adapter uses projected nose and tail hit regions. A grounded nose drag across the deck produces held steering in both directions and release returns the input to neutral. Loading the tail suppresses steering. A fresh cross-deck movement can stage a flip for tail release or drive an early airborne flip. Steering displacement accumulated before loading does not count as a flick. A separate airborne contact anywhere on the deck catches.

Chromium touch emulation verified off-board rejection, left/right lean, the lean-to-flick transition, two simultaneous contacts, loaded release, staged and early-air flicks, deck catch, cancellation and disabled input. Physical-phone ergonomics and truck profile tuning remain open.

Auto Line is the default. A high camera follows the rendered deck. The 0.5 default tightness is a replayable simulation input; a unit test verifies that a looser setup leans and turns more. A two-finger Chromium trace exposed a narrow catch window. Replaying that input after widening the window produced a catch and a landed heelflip. Physical-phone feel remains open.
