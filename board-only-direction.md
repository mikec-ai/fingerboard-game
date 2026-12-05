---
type: Design Decision
title: The overhead board is the game
generated:
  by: openai/codex
  at: '2026-12-05T04:07:36.317Z'
superbee_updated_by: openai/codex
---
## Product focus

One large fingerboard fills an overhead view. The board stays centered on screen and the plywood beneath it can drift very slowly. The current priority is lean, pop, flick, catch, and landing on the same board. The park, line editor, and board workbench are available in the codebase or its history for future expansion. Work on their expansion is deferred.

Players set practice speed from quarter to full speed. Slow motion scales the amount of simulated time per real second. The same fixed tick and force calculations apply at each speed. Players also choose regular or goofy and can explicitly ride switch. The selected stance, switch and pop end are separate from camera direction and can be replayed.

## Controls and physics

Project each touch through the camera onto the visible deck. Record the longitudinal and lateral point on the board in meters. Use the point and gesture timing to influence forces and torque. A finger near the tail tip and one nearer the center should produce measurably different motions. Favor contact behavior that teaches transferable timing instead of binding gestures to trick names or locking the board into an animation.

Trick recognition observes the landed result. It should inspect takeoff contact, actual signed roll and yaw, landing support, and stance. A nollie needs a nose pop. Switch comes from the player's active stance selection. A 360 flip needs the relevant measured flip and full yaw rotation. Failure to complete that motion or land should prevent the trick from being recognized.

## Parallel ownership

- Physics owns movement, collision, and angular response in simulation.ts.
- Touch mapping owns screen-to-deck projection and gesture intent in skate-camera.ts and direct-input.ts.
- Trick recognition owns measured landing categories in trick-recognition.ts.
- The session owns replay, stance, practice speed metadata, and run rules in skate-session.ts.
- Presentation owns material, framing, shadows, and feedback in scene.ts, bench-finish.ts and the HUD.

Record real-phone traces for different contact points, front and rear pops, and catches at quarter, half, and full speed. Prove that one set of tick inputs yields the same output at each speed. The first physics prototype contains explicit approximations for finger pressure and board dynamics. A 360 flip is a benchmark to validate against experienced riders.

[Original board and line loop](board-line-skate.md)
[Playtest plan](playtest-and-publishing.md)

[calibration method](physics-calibration-goal.md)
