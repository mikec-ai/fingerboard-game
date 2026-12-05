---
type: Task
title: Pick or design a line on the tabletop
assignee: Codex delivery agent
superbee_progress_status: done
generated:
  by: openai/codex
  at: '2026-12-05T03:42:13.560Z'
superbee_updated_by: openai/codex
---
Offer Tape Lane, Curb Cut, and Rail Run. Let players design a straight route with start and finish marks on a tabletop map, then stage the board facing the finish. The selected line controls automatic pushing and default heading while the player can lean to change heading.

[depends on](playable-foundation.md)

## Implementation evidence

The Line dialog shows the bench, rail, curb, and start-to-finish path. Players can choose a preset or place and drag custom marks within the tabletop bounds. Arrow keys move focused marks. The editor keeps marks at least 18 cm apart and stages changes until Use line. Cancel or Escape keeps the prior route. The selected custom route stays active when the dialog reopens in the same session.

The production build passes. Chromium checks covered preset selection, keyboard movement and minimum length, Escape and focus restoration, touch placement and dragging, and the compact editor layout at 568 × 320 and 740 × 320. The integrated browser game flow also applied a custom route. Physical-phone playtesting is pending.

The line chooser persists screen direction and mirrors the skating camera around the selected route. Both directions use the same world coordinates and controls. Integrated Chromium confirmed selection, a custom route and automatic pushing.
