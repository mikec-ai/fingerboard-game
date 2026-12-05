---
type: Task
title: 'Make a 360 flip emerge from scoop, flick and catch'
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T04:55:35.654Z'
superbee_updated_by: openai/codex
---
Model a scoop as an off-center impulse that can produce yaw while a front-finger flick contributes roll. Compare successful and failed traces, including under-rotation and a full roll with insufficient yaw. Demonstrate a landed 360 flip on a phone and prove that the recognizer identifies it from the measured rotation and landing. Keep the surface and board unchanged through the experiment.

[depends on](exact-deck-contact.md)

## Physical-phone playtest

Start with the game in landscape and quarter speed. Record the phone/browser, regular or goofy, switch setting, intended trick and the cue that felt early or late. Test a plain pop, a front-finger slide, a sideways flick, and a scoop with a late catch. Save one typical landing and one miss with **Export run**, then try the same gestures at half or full speed. The saved trace records input, simulation tick timing, contact events and outcomes. Mark whether the gesture transferred from a physical board and whether the finger could follow the intended contact through the overhead view.

[GitHub Pages playtest build](https://mikec-ai.github.io/fingerboard-game/)
[Build and deployment log](https://github.com/mikec-ai/fingerboard-game/actions/runs/47481079903)
