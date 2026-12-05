---
type: Design Decision
title: One bench at a time
generated:
  by: openai/codex
  at: '2026-12-05T04:03:54.479Z'
superbee_updated_by: openai/codex
---
## Focus the playtest on Tape Lane

The next slice is one board, one tabletop, and one line you want to try again immediately. The reference setup is the Out of the Woods board. Tape Lane is the main test route for the lean, ollie, flip, catch, and roll-away. Preserve the workbench and line picker as the path into skating. Hold park expansion until this slice earns it on a phone.

## Visual acceptance

- **Board.** In the workbench still, live inspection, and skating view, the plies, grip, wheels, and hardware should look like the same object. Compare the underside in flight and the wheel contact at landing.
- **Bench.** Grain should have the right physical scale beside the 97 mm deck. Highlights, texture and contact shadows should explain where the board and wheels sit. The tape and existing hardware give the eye a scale reference.
- **Camera and HUD.** The tail and nose must stay legible under two fingers. The composition should hold through a pop, turn, catch, and retry, in both travel directions. Keep the active line and feedback clear on a small landscape screen.
- **Feel.** Use the same line to compare response, catch readability, and roll-away. Confirm the game stays responsive on a real iPhone and an Android phone before committing to further obstacles.

## Code for future changes

The simulation owns physics. The standalone skate session owns run rules and replay capture. Browser glue translates touches and renders the result. Keep art changes in the scene and finish modules. Verify a captured input against the headless simulation after changes to a run boundary.

[Board, line, and direct skating](board-line-skate.md)
[Phone playtest plan](playtest-and-publishing.md)

[current board-only focus](board-only-direction.md)
