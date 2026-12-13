---
type: Design Decision
title: The machined watch pedestal
generated:
  by: openai/codex
  at: '2026-12-13T01:46:21.573Z'
superbee_updated_by: openai/codex
---
The village sits on a forty-tooth satin brass crown. Bright-cut edges trace each tooth so the silhouette stays legible from above. A fifth-division chapter ring, blued screw heads and a midnight enamel gallery give the side view the detail of a pocket watch. Two stepped lower tiers keep the silhouette light underneath the village.

Load public/watch/gear.glb at the world origin with unit scale. The top plane sits at y = −0.01 under the separate green disk (radius 8.55). The railway approaches this rim at both stations and rises over the satellite wheels on either side. Tooth tips reach radius 10.904 and the lowest rim reaches y = −2.054. Use studio reflections for the polished metallic bevels.

Rebuild from the repository root with `blender -b --factory-startup -t 4 --python art/watch/gear.py`. The generator groups static parts by finish to keep the mobile render cost low. The exported file contains 34,944 triangles, six material primitives and 1,069,784 bytes.


## Exposed movement and case

The outer case uses its own Blender generator in art/watch/case.py. The pendant, bow, crown and turned profiles frame the enamel dial. Retain this case, the clockwork and train when changing towns. The 40-tooth wheel drives ten surrounding wheels with opposite rotation determined by their pitch radii. The main wheel turns in 160 seconds. A blue hairspring, pallet, balance and stepped escape wheel make the regulator legible under magnification. The lower gears are decorative. The motion is kinematic and does not model torque.

[Watchmaker project](project.md)
