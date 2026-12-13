---
type: Project Plan
title: The keepers of Hourvale
generated:
  by: openai/codex
  at: '2026-12-13T14:45:02.217Z'
superbee_updated_by: openai/codex
---
# The keepers of Hourvale

[Walk the town](https://mikec-ai.github.io/fingerboard-game/watch/#walk) · [Earlier controls](wayfinding.md) · [The jewel setter](heart-keeper.md)

The second human playtest found the camera and controls still felt glitchy. The street cast also belonged to an earlier art direction. A route test passing says little about how the camera got there. This iteration treats a walk across the first bridge and a close encounter with one worker as the test of the whole game.

## Design and release criteria

Hourvale is a watch kept alive from the inside. At every distance a keeper should look as though the person who built the watch also made them. Use the jewel setter as the reference for turned enamel, blackened metal, bright cut brass and a glass lens. Keep the names and individual trades. Review the street, the view through the loupe, interiors and the inset watches. Preserve the limits on crowd and portrait geometry.

A finger should always feel directly connected to the view. Test a slow drag, let go over a button, reverse course, keep both thumbs down while the viewport changes, and interrupt a guided journey. Measure speed and camera changes at irregular frame intervals. Count rendering work with the actual WebGL pipeline. A separate playthrough must still reach all rooms and mechanisms, restore the watch, visit both sides of the moon and return.

The release gate includes a visual comparison against ca9f680, the complete outdoor and indoor route suite, portrait and landscape input, deployment checks and a public site replay. Keep actual iPhone latency and comfort open for hardware feedback.

## Parallel work

Mask and livery artists are unifying the cast. The movement pass owns collision handling and camera motion. The rendering pass owns visibility. An independent reviewer is reproducing interrupted touch gestures. Integration owns controls, street encounters, frame cost, end-to-end play and release evidence.
