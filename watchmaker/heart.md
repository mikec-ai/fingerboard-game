---
type: Project Plan
title: The Heart of the Watch
generated:
  by: openai/codex
  at: '2026-12-13T03:26:40.986Z'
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

The [independent review](heart-review.md) records the initial failures, specific finger positions and retests. The [walnut bench](heart-bench.md) sets the scale with a loupe and tools. Inside, the [keeper](heart-keeper.md), [setting](heart-ruby.md) and [vault](heart-vault.md) read the same time, press and release. The [Blender lighting study](heart-cycles.md) traces an offline reference from the same parts. The browser draws the living scene with Three.js.

## Feedback that changed the build

The first portrait view clipped the left elbow and right edge of the setting. The contact shot cropped the keeper even further. The camera now preserves the working area through the press, including screen rotation after a manual orbit. The first town action could skip the release and still show a light wave. The revised action requires a settled stroke. A separate camera test checks both sides of the hands-on view and the watch log records the resulting reserve.

The goal of the light study was to make the contact read without text. Lowering the blue light behind the jewel, dimming the distant brass and moving the cool light off the pedestal made the tip easier to see. The rear gears no longer cast shadows into the work lamp. At 390 × 844 this reduced 72 draws and 412,756 submitted triangles to 64 and 348,192, including shadow passes. Keep checking the projected silhouette and the cost of the complete exterior separately.

## Release evidence · 13 December 2026

[Play the approach](https://mikec-ai.github.io/fingerboard-game/watch/#heart) · [Enter the chamber](https://mikec-ai.github.io/fingerboard-game/watch/#ruby) · [Release 1b8c11c](https://github.com/mikec-ai/fingerboard-game/commit/1b8c11cfa05062440515b6e7cdc2cc01d3d8749b) · [Successful Pages job](https://github.com/mikec-ai/fingerboard-game/actions/runs/49061212372) · [Reproduce the visual checks](https://github.com/mikec-ai/fingerboard-game/blob/1b8c11cfa05062440515b6e7cdc2cc01d3d8749b/watch/SHOTS.md)

The [independent review](heart-review.md) prompted two more changes. The release button now occupies one fixed slot through rapid taps. The lamp nearest the gear shaft receives a visible moving ember, and its neighbours light according to their distance from that lamp. The return temporarily lights the square at dusk. The simulation retains its clock. A direct link with a fixed time reconstructs the pose without crediting earlier winding.

A complete stroke takes 1.68 seconds. At 0.66 seconds the stylus meets the crown and the spring receives four clicks, subject to its normal clutch. One escapement tooth moves. Repeated taps during a stroke cannot queue extra releases. The player can leave or replay deliberately. The fixed approach stages contact at 9.01 seconds and returns to the exterior at 11.65. Reduced-motion visitors enter the hands-on chamber.

### Work submitted for a complete frame

| View | Pixels | Draw calls | Triangles |
| --- | --- | --- | --- |
| Previous opening | 1280 × 850 | 457 | 1,118,781 |
| Opening on walnut | 1280 × 850 | 464 | 1,144,083 |
| Portrait contact | 390 × 844 | 64 | 348,192 |
| Landscape workshop | 844 × 390 | 67 | 359,476 |
| Desktop workshop | 1280 × 720 | 67 | 359,476 |
| Crossing the railway | 960 × 610 | 281 | 868,584 |
| Town response | 1100 × 700 | 462 | 1,141,667 |

These are software WebGL command counts with shadow passes and post-processing. Actual phone frame rate, heat and battery use remain open. The separate chamber module loads once at 16.14 kB gzip. Studio lighting and the renderer are shared. The heavy outside scene and workshop never draw together. The scanned walnut file is 125,090 bytes. The game and the Cycles study share the 3D assemblies but use different lighting, materials and shadows. The bearing uses a real-time optical approximation. Residents on the streets retain their existing rigs. The new mechanical keeper is specific to the workshop.

### Verification

The repository suite passed 106 tests. Coverage includes dropped frames, refresh rates from 24 to 120 Hz, takeover before and during contact, three successive releases, tool contact, the entire keeper and setting silhouette at six sizes, the order of streetlights and their reset. GitHub Actions built with Node 24, ran the phone journeys and published. The public entry script, chamber, generator and interior matched the local production files byte for byte.

On the published site the automatic journey visited the bench, keeper and town in order. The reserve reached 76%. An additional 568 × 320 test requested reduced motion, entered the hands-on view directly, enabled sound, released the ruby and returned to mute. The public style sheet and walnut scan were also identical to the tested files. In the 390 × 844 and 844 × 390 touch journeys the viewpoint returned to the original pose within the matrix test tolerance after manual orbit, reversing the orientation change, pinching, tapping the stone, checking the reserve and replaying. The continuous camera check suppresses rasterization. The separate rendered checks exercise actual WebGL pixels.

The next review should use the phone’s display and speakers. Compare the feel of the 660 ms pause before contact with the sound muted and enabled. Look for a shader-compilation hitch on first entry, heat over repeated visits and glare in a sunlit room. The rendering checks here used software Chromium. Subjective realism and sustained performance on physical iOS and Android devices remain unverified.
