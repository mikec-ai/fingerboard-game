---
type: Project Plan
title: The Heart of the Watch
generated:
  by: openai/codex
  at: '2026-12-13T03:18:32.552Z'
superbee_updated_by: openai/codex
---
# The Heart of the Watch

The player should be able to understand a keeper’s contribution with the labels hidden. The goal is an interruptible fifteen-second journey from the walnut bench over an engraved case and into a jewelled bearing. A precise touch should seat a ruby, advance an escapement and return a visible impulse to the town. Preserve free exploration and access to the archive. This is the next work after the [movement review](mechanism-review.md).

## Production board

| Owner | Work | Acceptance |
| --- | --- | --- |
| Bells | Walnut bench | The case rests against wood and the tools make the scale legible |
| Bridge | Chamber | Moving metal layers and an escapement reveal where the impulse goes |
| Barrel | Ruby | A glint moves over a deep red, faceted bearing, a scale records the turn |
| Craft | Keeper | The articulated optical watchmaker reaches the jewel with an accurate tool contact |
| Touchcheck | Blender | A repeatable Cycles reference shows the same chamber and camera |
| Codex | Direction, integration, interactive playback and publication | A player can enter, interrupt, work the setting, replay and return to their view on a phone |
| Independent reviewer | Visual and input review | Reproduce weak points before shipping and record unresolved limitations |

The working palette is midnight blued steel, worn brass, walnut, one oxblood ruby and the cool rim of a window. Let the strongest contrast fall on the tool and jewel. The keeper is a hand-built mechanical artisan whose anatomy belongs inside the movement. Machine, keeper, camera and studio light are separate reusable parts. Y is up, the keeper stands at x = −0.82 and the tool meets the stone at (0.38, 0.94, 0). Use the same 32° lens for the [visual comparisons](visuals.md).

## Review and delivery

Start from revision 41c1dd0. Compare the first frame, bearing, close-up, contact and response. Inspect the mobile layout at both orientations. Check a real WebGL render, simulated gestures, deterministic timing and regression journeys through the existing game. Make a second pass on the weakest frame. Publish on GitHub Pages, verify the public route and sync the [Hourvale project](project.md) and review to the board. Record device and fidelity limitations.

## Workshop notes

The [walnut bench](heart-bench.md) sets the scale with a loupe and tools. Inside, the [keeper](heart-keeper.md), [setting](heart-ruby.md) and [vault](heart-vault.md) read the same time, press and release. The [Blender lighting study](heart-cycles.md) traces an offline reference from the same parts. The browser draws the living scene with Three.js.

## Feedback that changed the build

The first portrait view clipped the left elbow and right edge of the setting. The contact shot cropped the keeper even further. The camera now preserves the working area through the press, including screen rotation after a manual orbit. The first town action could skip the release and still show a light wave. The revised action requires a settled stroke. A separate camera test checks both sides of the hands-on view and the watch log records the resulting reserve.

The goal of the light study was to make the contact read without text. Lowering the blue light behind the jewel, dimming the distant brass and moving the cool light off the pedestal made the tip easier to see. The rear gears no longer cast shadows into the work lamp. At 390 × 844 this reduced 72 draws and 412,756 submitted triangles to 64 and 348,192, including shadow passes. Keep checking the projected silhouette and the cost of the complete exterior separately.
