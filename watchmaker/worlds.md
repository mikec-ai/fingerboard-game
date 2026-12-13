---
type: Design Decision
title: A watch for every inhabitant
generated:
  by: openai/codex
  at: '2026-12-13T01:46:20.626Z'
superbee_updated_by: openai/codex
---
# A watch for every inhabitant

Hourvale sets the visual standard. Keep reviewing the entire watch, a close-up of moving machinery and a room before adding scale. A new place must reward the same attention as the first, even when it shares parts.

The thirty inhabitants have thirty distinct first-level watch addresses. Alma carries Auriwater, where the lantern sweeps the islands. Pietro carries Luxlune, where the astronomers use their own islands as graduated dials. Greta carries Virlea, where the shoreline is gardened and lilies float beneath the glasshouses. Each community has six to nine people with homes, trades, movements, stocks and its own journal. Each of these people opens another watch.

## What changes

Fold one-based resident numbers into a seed in src/watch/realms/path.ts. A family never repeats on the immediate next descent. Keep address ordering stable. Generate one new street map together with island transforms. Both jobs and architecture come from the same seed. A shared link can resolve its destination without generating the intermediate towns. Layout families recur and finite seeds may eventually repeat.

## What stays

One renderer, case, movement, locomotive, reflection environment and lens survive a trip. Only the current world runs. Remove and dispose of the old stage, including furnished rooms. Restore a previously visited world to its recorded minute within the tab. Save the reader’s choices separately in local storage. The code guide in watch/README.md covers the asset interfaces, visual checks and browser scripts.

## Visual review

An early render made every island feel alike. Give the astronomers brass azimuth scales, the keepers a sweeping lantern with mist and the gardeners beds of flowers. Frame the destination close enough to see its identity on arrival. Check both orientations and the owner’s name. Further work should explore genuinely different terrain and a signature custom story for a specific tenant before multiplying families.

[Hourvale](project.md) · [The people](society.md)
