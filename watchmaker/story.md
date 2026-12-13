---
type: Design Decision
title: The Second Fare
generated:
  by: openai/codex
  at: '2026-12-13T01:46:20.017Z'
superbee_updated_by: openai/codex
---
# The Second Fare

Hourvale has one station. Rosa buys a return ticket and comes back with a punch from the other end. The reader can follow the sound of a fourth bell or sight through the hole in the ticket. Both paths bring them to the family height marks behind a bakery clock.

## A rule worth keeping

The watch saves every minute that anyone wishes away. Nell makes bread in that borrowed time. A choice should touch something the visitor can see again. Let the baker go home and two sisters stand beside a swinging bell. Open the station and the timetable itself changes. The last punch makes the reader decide who gets to keep the time.

## Editing

The script, camera coordinates and physical consequences live separately in src/watch/world/second-fare.ts, hourvale.ts and second-fare-effects.ts. Replaying a saved sequence of choices reconstructs facts. Use a new edition ID for a breaking change in choice order. The tests walk all eight paths to two endings. In the browser, read each ending, return to the watch, descend twice, come back and reopen the book. The menu and scenery should remember the result.

## Next experiment

Write one small observation in Alma’s lighthouse that gains a second meaning after the reader knows where the minutes go. Try the beam sweeping an empty stretch of sea at exactly the moment the train would stop. Let the player notice the relationship before writing an explanation.

[Hourvale](project.md) · [The railway](railway.md)
