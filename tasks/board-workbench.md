---
type: Task
title: Build the board selection and inspection workbench
assignee: Codex interface agent
superbee_progress_status: done
generated:
  by: openai/codex
  at: '2026-12-05T03:42:12.372Z'
superbee_updated_by: openai/codex
---
Show one real starter setup with selectable part categories, a rotatable hardware view and a return-to-skate equip action. Develop the screen in parallel with the Blender model using the agreed asset paths and groups. Verify model loading, the dialog and its focus state on landscape phones before release.

## Implementation evidence

The workbench shows the complete manufacturer's reference setup and five inspectable categories. The original still opens first. Interactive rendering starts only after asking to inspect, picking a part, or an unavailable still. The gameplay view and workbench use one cached GLB request and independent object transforms. The dialog supports touch orbit, keyboard orbit and zoom, Escape, and restoration of opener focus.

The production bundle built successfully. Chromium checked the actual Blender GLB at 1280 × 720 and emulated landscape 844 × 390 and 568 × 320. The checks covered drag and keyboard rotation, focused part inspection, resetting the view, and one model request for both app views. Hero fallback, part details, and failed equip feedback were also checked at the same viewport sizes. The shipped Cycles hero was then verified to open without allocating a viewer context. The live viewer opened on inspection and when the hero was deliberately unavailable. A deliberately denied viewer context preserved the hero and part specifications. Physical iPhone and Android checks remain pending.

[Manufacturer specifications](https://www.teaktuning.com/collections/all/products/34mm-prolific-gen2-fingerboard-complete-out-of-the-woods)

[depends on](playable-foundation.md)

The first iteration is complete with a single starter setup. The browser uses one shared GLB load, with independently posed objects in the inspector and skating scene. The initial still uses Blender Cycles, and the live inspector renders on demand. The physical-phone work remains tracked in the mobile input task.
