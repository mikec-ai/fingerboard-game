# The Impossible Factory

Run `npm run dev` and open `/factory/`. The root page is Offcut Bench.
The design notes and playtest log live in the Superbee bundle under
`impossible-factory/iterations/amber-001`.

- Edit layouts and motion in `src/factory/physics.ts`. Coordinates use X across
  the ramp and Z across the workbench, with Y up. Angles are radians from +X toward +Z.
  The shot checks the bell and table bounds only. The ramp is a separate input stage.
- `main.ts` handles the interaction phases and solution replay. A replay reconstructs
  the transfer from the layout and winning angle. It does not record touch samples.
- `scene.ts` owns camera projection and lighting. The individual prop files and
  synthesized sound cues can be edited independently.

## Repeatable checks

Run `npm test` for the trajectory sweep and charge invariants.
For optional browser checks install Playwright locally using
`npm install --no-save --package-lock=false playwright` and `npx playwright install chromium`.
Run `npm run build && npm run preview -- --port 3012` and in a second terminal run
`node scripts/factory-touch.mjs`. Set CHROMIUM_PATH for a system browser or FACTORY_URL
for a deployed build. The script uses touch events in two viewport orientations.
It checks reset, charge, placement, aim, firing and completion of all three layouts.
A human playtest should also check whether the stored motion is legible before opening help.

The worktop uses resized [Dark Wood](https://polyhaven.com/a/dark_wood) maps
from Poly Haven (CC0). DM Serif Display is bundled with its OFL license.
