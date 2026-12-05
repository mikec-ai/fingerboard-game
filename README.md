# Offcut Bench

A mobile-first Three.js fingerboarding prototype on a miniature workbench.

```sh
npm ci
npm run dev
npm test
npm run build
```

In **Auto Line**, touch the deck to roll in. Drag across the nose to steer. Pull down and release the tail to pop, flick the nose across the deck to flip, and touch the board in the air to catch. The **Line** picker has three presets, custom start and finish marks, and a saved screen direction. **Free Skate** and **30s Run** use the Drive and Trick pads. On desktop, use W/A/D or the arrow keys, Space to pop or catch, Q/E to flip, and R to retry.

Open **Board** to inspect the starter build. The model and studio lighting are editable in `art/teak-34.blend`. The runtime model and studio image live in `public/boards/teak-34/`. The published width and component specifications come from the 34 mm Teak Tuning PROlific Gen2 Out of the Woods complete. The unlisted dimensions are estimates from the product references. [Teak Tuning reference](https://www.teaktuning.com/collections/all/products/34mm-prolific-gen2-fingerboard-complete-out-of-the-woods)

The simulation in `src/simulation.ts` is independent of the browser and advances at 120 Hz. It consumes normalized input and emits pose snapshots and contact events. The browser interpolates those snapshots for Three.js and uses the events to drive audio and score. `src/contracts.ts` records the shared coordinate and input conventions.

Use **Export run** to download the current or last attempt. It stays on the device until shared. Replay it with the matching build and tune.

```sh
npm run replay -- path/to/offcut-bench-run.json
```

The [Superbee board](https://github.com/mikec-ai/fingerboard-game/tree/board) tracks the design, implementation, and phone playtests.
