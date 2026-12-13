---
type: Design Decision
title: The Thirteenth Hour
generated:
  by: openai/codex
  at: '2026-12-13T03:44:49.445Z'
superbee_updated_by: openai/codex
---
# The Thirteenth Hour

[Ramble](ramble.md) ends with a discovery inside the watch. The moment you enter, a blue moon turns in a brass cage. Walk around the scale to see the engraved hours and the bells that watch over them. Strike a bell to send its clapper swinging and turn the star in its arch from amber to ice blue. After the thirteenth distinct note, look up. A thirteen-point constellation turns under the crown and the aurora brightens behind it.

## Assembly

The exterior supplies its luminous studio reflections. The observatory owns its lighting, sky, machinery and rhythm. `src/watch/ramble/meridian.ts` creates the scene. Its `update(seconds)` poses the moon, inclined satellites, bell bodies, tongues and far wheels. The thirteen `bells` vectors are updated in place to track the moving bronze. The input layer pairs a tap with `strike(index)` and plays that note. Numbering starts at I opposite the entrance. A second strike keeps the current deflection and renews the impulse. The motion is analytic and deliberately exaggerated, with damping independent of rendering speed.

The first bell at negative Z and the other twelve occupy bays around a walkable annulus. Keep the visitor between radii 2.2 and 4.45 with their eyes 1.35 above the floor. Start at Z = 4.1 facing the instrument. The stars remember which bells have sounded while this scene is loaded. Navigation and the permanent unlock are owned by Ramble.

## Craft and sources

The castings share the watch's existing metal finishing. The gallery, bells, clappers, lamps and outer wheels repeat through instancing. The scene contains 153,528 triangles across all parts, 4,500 points, and at most 24 object draws before postprocessing. Its lights need no shadow maps.

Credit to [NASA's Scientific Visualization Studio](https://svs.gsfc.nasa.gov/4720/) for the CGI Moon Kit. LROC color and LOLA elevation give the rotating moon its blue-lit relief. Both maps ship with the game. See `src/watch/ramble/meridian/SOURCES.md` for provenance and packaging. The surrounding constellations, nebula and watch machinery are original.

## Verification

An isolated Vite build emitted both local lunar textures. Chromium renders covered a desktop entrance, portrait entrance, an individual struck bell and the completed constellation overhead. A separate 1,560-frame sweep tested repeat strikes, continuity, minimum bell clearance and unlock count. The closest sampled bronze point was at radius 4.849. All 62 watch tests passed in this checkout. Real device performance and speaker response still require on-device review.
