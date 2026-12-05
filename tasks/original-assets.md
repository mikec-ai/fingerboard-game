---
type: Task
title: Model an original board and tabletop skate spot
superbee_progress_status: todo
generated:
  by: openai/codex
  at: '2026-12-05T03:33:15.674Z'
superbee_updated_by: openai/codex
---
Create the board, trucks, wheels, curb and rail in Blender. Keep editable source files and check GLB scale, pivots, material count and on-phone rendering. Record asset provenance.

## First playable scene

The first playable uses original procedural Three.js meshes and generated materials for the board, curb, rail and workshop props. The board is 97 mm long. Bench, curb and rail meshes share the simulation's dimensions and the view consumes the shared BoardPose. The scene uses texture-backed contact shadows and caps device pixel ratio at 1.7 for mobile rendering.

The production build passes. Headless Chromium rendered the combined game at a touch-enabled 844 × 390 viewport with WebGL2 and retained the canvas through portrait and landscape resizes. Blender source assets and real-phone rendering checks remain the next work for this task.

## Reference board for the Workbench

The board source is `art/teak-34.blend` with packed, original procedural textures, a separate editable assembly and a Cycles studio scene. The Blender script is `art/build_teak_34.py`. The workbench and gameplay renderer share `public/boards/teak-34/board.glb`.

The model uses the 34 mm five-ply maple popsicle shape, silver Gen2 truck styling, warm-smoke CNC Lathe wheels and pale bushings shown in the official TK34COMPLETE0003 product listing. The 97 mm length is inferred from an official 34 mm PROlific deck variant. Wheel diameter and other unpublished component measurements are modeled estimates. The wood grain and surface details were generated from scratch. The assembly uses unbranded foam and wood.

Headless Blender reopened the source and imported the final web model. The 1,153,304-byte GLB has 42 batched meshes and 24,960 instantiated triangles. It provides Deck, Grip, Trucks, Wheels and Bushings groups, with four axle-aligned wheel pivots. The measured deck length is 97 mm and the center rests 14 mm above the wheel contact plane. The next source asset work is the tabletop, curb and rail.
