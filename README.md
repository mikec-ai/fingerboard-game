# Offcut Bench

A mobile-first Three.js fingerboarding prototype on a miniature workbench.

```sh
npm ci
npm run dev
npm test
npm run build
```

In landscape, drag the left pad up to push and sideways to steer. Tap the right pad to ollie, flick diagonally to flip, and tap in the air to catch. On desktop, use W/A/D or the arrow keys, Space to pop or catch, Q/E to flip, and R to reset.

The simulation in `src/simulation.ts` is independent of the browser and advances at 120 Hz. It consumes normalized input and emits pose snapshots and contact events. The browser interpolates those snapshots for Three.js and uses the events to drive audio and score. `src/contracts.ts` records the shared coordinate and input conventions.

Use **Export run** to download the current or last attempt. It stays on the device until shared. Replay it with the matching build and tune.

```sh
npm run replay -- path/to/offcut-bench-run.json
```

The [Superbee board](https://github.com/mikec-ai/fingerboard-game/tree/board) tracks the design, implementation, and phone playtests.
