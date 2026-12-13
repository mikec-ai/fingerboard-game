---
type: Experiment
title: Amber 001 · Can you carry an impact?
generated:
  by: openai/codex
  at: '2026-12-13T00:54:52.059Z'
superbee_updated_by: openai/codex
---
# Amber 001 · Can you carry an impact?

**Playable · 2026-12-13**  

A steel marble rolls down a ramp into a clear amber block. The marble stops. A pulse of light stays suspended inside the block. The player carries it to a second, identical marble, rotates the block toward a brass bell and taps to release. The second marble rings the bell.

## What we want to learn

Can a first-time player predict where the second marble will go, then deliberately change the outcome? After the first success, leave the machine available to experiment with.

## Smallest useful test

Use two equal-mass marbles, one ramp, one movable block and one bell. Start with one charge. Compare a glow alone against a directional streak inside the glass. Keep timing, sound, camera and layout identical between versions.

**Simulation checks**

- Record entry velocity, stored charge, release direction and exit velocity. Compare equal-mass input and output speeds in a lossless test.
- Verify that carrying the block preserves its charge and rotating it changes the outgoing direction. A second tap on an empty block should produce zero impulse.
- Repeat from the same starting state, then perturb the ramp angle and block placement. Save the smallest reproducible failures and the range of placements that still ring the bell.

**Human observation**

Watch the first unprompted action after capture. Record the player's prediction before release, any moment of confusion and what they try after ringing the bell. If they mistake the glow for a score effect, revise the capture cue before adding another material.

## Results

[Play Amber](https://mikec-ai.github.io/fingerboard-game/factory/) · [Build fa01e56](https://github.com/mikec-ai/fingerboard-game/commit/fa01e56) · [GitHub Actions](https://github.com/mikec-ai/fingerboard-game/actions/runs/49048172667)

### What shipped

Three arrangements of one machine. The amber holds one impact, snaps beside the receiving marble, then turns as you drag. A dotted guide previews direction. Undo a miss with Adjust aim. Replay rebuilds the successful solution from its layout and angle. This is a guided discovery test. There is no freeform machine editor yet.

### Evidence

- The input rolls from rest with a drop of 1.18 scene units. The stored speed and first release are 6.778 scene units per second. A second release returns zero.
- All 46 automated tests passed, including 4,323 simulated shots at quarter-degree increments. At whole degrees, layout 1 rings from −48° to −22°, layout 2 from 22° to 46°, and layout 3 from −84° to −56°. Zero points along the ramp, and positive angles turn toward +Z.
- Six local Chromium touch playthroughs passed at 844 × 390 and 390 × 844. Each used actual pointer targets to place, aim and fire. Resets passed before and after a win. A separate run intentionally missed on layout 1, corrected to −30°, rang the bell, and replayed the win. See [repeatable checks](https://github.com/mikec-ai/fingerboard-game/blob/main/factory/README.md).

### Next decision

The three layouts share a solution strategy. Before adding a material, watch a first-time player on a physical phone. Do they understand what the amber carries, and can they predict which way it will fire? The current build combines a glow, an arrow and a guide. Comparing glow alone with a directional streak, varying the ramp and measuring human understanding remain open.
