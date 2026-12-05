---
type: Design Brief
title: Fingerboarding game design brief
generated:
  by: openai/codex
  at: '2026-12-05T02:56:01.160Z'
superbee_updated_by: openai/codex
---
A landscape-first fingerboarding game for mobile browsers, built with Three.js and HTML. Use the scale, materials, and tactile feel of real fingerboarding. Develop an original game title, deck artwork, obstacles, and sounds. Track the source and license for any third-party assets.

## Physics and controls

The first milestone is a board that feels alive and rewards repeatable technique. Explore simple thumb gestures that give the player intent-level control over tail pop, flick direction and strength, and the catch. Preserve linear and angular momentum in flight and through contact. A centered landing should roll away cleanly. A late catch, crooked landing, or wheel clipping a ledge should have a readable physical consequence. Start with an ollie, kickflip, and 50–50 as probes of the same underlying mechanics.

Use a fixed-step simulation with interpolated rendering and timestamped touch input. Begin with a rigid deck and explicit tail, nose, wheel, and truck contact geometry. Spike and compare a rigid-body engine and custom contact handling before committing to a solver. Define what each assist does and when it applies, and use captured input traces to see how assists affect repeatability and the skill ceiling.

## Mobile play

Design for landscape Safari on iPhone and Chrome on Android. Playtest thumb reach, interrupted gestures, safe areas, frame pacing and responsiveness on actual phones. Use portrait orientation to show how to rotate into play. Keep the first spot small so physics, animation, audio and frame pacing can be tuned together.

## Asset pipeline

Use Blender for original deck, truck, wheel and obstacle models. Export scene-ready GLB assets for Three.js and keep visual meshes independent of simulation contact geometry. Blender 4.3.2 passed a headless uncompressed GLB export and reimport in this workspace. The installed exporter reported unavailable Draco support. Measure asset cost on phones before choosing compression or adding visual complexity.

[gameplay design](gameplay-design.md)
