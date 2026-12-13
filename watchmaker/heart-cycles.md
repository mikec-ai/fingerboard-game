---
type: Design Decision
title: Cycles lighting reference
generated:
  by: openai/codex
  at: '2026-12-13T03:16:07.715Z'
superbee_updated_by: openai/codex
---
# Cycles lighting reference

The [Heart](heart.md) needs a repeatable way to judge the contact between tool and stone. Use the game's own vault, keeper and bearing geometry for each render. An offline image sets a visual target for the interactive scene. Keep it outside the game bundle.

## Rebuild from the repository root

Use Node 24, the repository dependencies and Blender 4.3 with Cycles. This command uses two CPU threads. For a quick proof, reduce the width to 820 and samples to 10.

```sh
node scripts/watch-cycles.mjs /tmp/Hourvale-Cycles.png --width 1600 --samples 18
```

Blender builds with Intel Open Image Denoise use the native denoiser. For a Linux x86-64 distribution build that omits it, run this version instead. It applies the filter to the tone-mapped PNG in a separate Python process, retaining a little surface grain.

```sh
python -m pip install --target /tmp/oidn oidn==0.2.1
OIDN_PATH=/tmp/oidn node scripts/watch-cycles.mjs /tmp/Hourvale-Cycles.png --width 1600 --samples 18
```

## Comparison

At five seconds, use zero turns, full press and zero impulse. The vertical lens angle is 32 degrees. The camera at (1.02, 1.89, 4.28) looks toward (0, 0.95, 0). Keep those coordinates fixed across changes. Compare the point of contact, the outline of the keeper against the escapement, the colour of the jewel's long internal reflections and the difference between brushed and polished surfaces.

The Node exporter writes a temporary binary glTF, preserving vertex colours, posed assemblies and the rose cut. Blender replaces the browser shader with transmissive corundum at index 1.765. Its absorption leaves white surface reflections against a red interior. The Blender studio substitutes material grain, emissive bulbs, warm and cold reflection cards, optical bloom and depth of field for browser surface maps and screen effects. These lighting differences are intentional. Verify motion, readability, cost and controls separately on the live renderer.

## Failure case

A transparent, vertex-alpha contact layer added to the game produced solid dark discs under the boots and bearing when exported as an emissive material. The exporter now drops those painted shadows with the screen-space lamp halos. Inspect the floor on each render. Look for soft contact, the warm key reflection across the left edge and no visible rings on the platform around the soles.
