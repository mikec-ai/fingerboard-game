# Offcut Bench

A mobile-first Three.js fingerboarding prototype on a miniature workbench.

```sh
npm ci
npm run dev
npm test
npm run build
```

In landscape, tap either end of the board to pop. Pull and release the tail for a stronger pop. To scoop, pull back along the tail, then sweep sideways before releasing. Flick the nose to add roll and touch the board in the air to catch. Change practice speed from ¼× to 1× and choose regular, goofy, or switch. On desktop, Space pops or catches, Q/E adds a flick, and R resets.

The model and studio lighting are editable in `art/teak-34.blend`. The runtime model and studio image live in `public/boards/teak-34/`. The published width and component specifications come from the 34 mm Teak Tuning PROlific Gen2 Out of the Woods complete. The unlisted dimensions are estimates from the product references. [Teak Tuning reference](https://www.teaktuning.com/collections/all/products/34mm-prolific-gen2-fingerboard-complete-out-of-the-woods)

## Where to make changes

- **Board behavior** lives in `src/simulation.ts`. It advances at 120 Hz, consumes normalized input, and emits snapshots and contact events. Shared coordinates and input units live in `src/contracts.ts`.
- **Run rules** live in `src/skate-session.ts`. This owns starting and finishing a run, line assistance, scoring, retry behavior, and replay capture. It runs in Node so changes can be exercised before opening the game.
- **Touch and screen** live in `src/direct-input.ts`, `src/skate-camera.ts`, and `src/main.ts`. The camera projects pointer positions onto the deck mesh. Three.js interpolates snapshots for display.
- **Trick recognition** lives in `src/trick-recognition.ts`. It names landings from measured movement, the actual pop end, and stance.
- **Tabletop presentation** lives in `src/scene.ts` and `src/bench-finish.ts`. The bench finish uses resized, cropped CC0 material maps. [Poly Haven plywood material](https://polyhaven.com/a/plywood)

Use **Export run** to download the current or last attempt. It stays on the device until shared. Replay it with the matching build and tune.

```sh
npm run replay -- path/to/offcut-bench-run.json
npm run replay -- test/fixtures/scoop-touch-quarter.json
npm run --silent physics:bench
```

The physics bench reports deck strike, airtime, apex, peak pitch, roll and yaw, estimated first-wheel contact, and recognized outcome from synthetic inputs. Replay reports strike, takeoff, apex, catch, and landing measurements. The flatground pop model uses the starter board's side profile to resolve kick contact. The impulse and restitution are provisional. Replay can reproduce the previous tune's saved traces as well.

The [Superbee board](https://github.com/mikec-ai/fingerboard-game/tree/board) tracks the design, implementation, and phone playtests.
