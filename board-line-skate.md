---
type: Design Decision
title: 'Board, line, and direct skating'
generated:
  by: openai/codex
  at: '2026-12-05T03:42:10.294Z'
superbee_updated_by: openai/codex
---
The initial flow is Board, Line, then Skate. **Board** opens a studio view and rotatable model of one real reference setup, with named deck, grip, trucks, wheels, and bushings. **Line** starts with Tape Lane, Curb Cut, or Rail Run. Design a line by placing start and finish marks on the map. It is a straight route in the first version.

**Auto Line** is the default. The camera follows from a high three-quarter angle and keeps the projected deck reachable. Touch the deck to roll. A grounded nose drag leans and steers. Pull down and release the tail to pop. While the tail is loaded or the board is airborne, a fresh sideways nose movement applies flip torque. Touch the deck in flight to catch. Automatic pushing maintains forward speed and softly corrects toward the route after you release the lean. Free Skate and 30s Run provide the original independent push and trick inputs for comparison.

The initial truck response is neutral. The simulation accepts `truckTightness` from 0 (loose) to 1 (tight), with 0.5 as the default. The value is part of each replay. Player-facing adjustment can become part of Board when we know how much range feels useful on a phone.

The next playtest should look for finger occlusion, accidental flicks when turning, catch timing, and whether the player can intentionally vary the same line. Use a revision-stamped replay when a run tells us something about the feel.

[Direct controls task](tasks/direct-controls.md)
[Line designer task](tasks/line-designer.md)
[Board workbench task](tasks/board-workbench.md)

Players choose left-to-right or right-to-left screen travel when applying a line. The camera orbits to the selected side of the route. Touch targets stay on the deck, and the underlying path, obstacles and physics stay the same. The browser remembers the choice.
