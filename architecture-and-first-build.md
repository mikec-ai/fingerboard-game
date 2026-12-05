---
type: Project Plan
title: Architecture and first playable build
generated:
  by: openai/codex
  at: '2026-12-05T03:12:54.815Z'
superbee_updated_by: openai/codex
---
## First deliver one full loop

Build a tiny Three.js and TypeScript project with Vite, a board on a bench, landscape touch input, and a fast reset. The first walk-through is push, pop, catch, land or bail, then retry. Deliver that as soon as it is coherent. Add reliable kickflip and rail contact next and use the same route to test both control and physics changes. The 30-second challenge, art polish, and rail layout variants can build on the result.

The purpose of the first build is to test feel. The physics spike will compare contact behavior, cost on a phone, inspectability, and replay repeatability before selecting the solver. Keep early samples small enough to replace if the comparison points elsewhere.

## Boundaries to establish early

- **Simulation.** The authoritative board lives in a TypeScript module that can step in Node without WebGL, DOM input, or wall-clock time. Keep solver integration inside this module. Use a fixed tick, defined reset state, and explicit inputs for each tick. The output is a board snapshot and a small set of events, such as takeoff, catch, wheel impact, truck contact, and stable roll-away. Choose tick rate, scale, collision geometry and solver with the first spike. Document units, coordinate axes, and event timing beside the code.
- **Input.** Turn timestamped touch and keyboard activity into normalized push, steer, pop, flick and catch intent. Keep gesture recognition and assist tuning versioned or identifiable. Reset held input on interruption. Keep screen coordinates and raw pointer state on the input side of the boundary. Map timestamps to ticks in one place with a stated ordering rule for simultaneous inputs.
- **Presentation.** Three.js reads and interpolates adjacent snapshots. Camera, effects, audio and UI respond to those snapshots and events. Render cadence, audio availability and device quality settings should leave the authoritative outcomes of a recorded attempt consistent. If the browser suspends the game, pause and resume explicitly. Keep the visual GLB files and authored collision shapes independent, with shared dimensions and named pivots for alignment.
- **Game rules and replay.** Recognize tricks and score from achieved contact, motion and roll-away. Keep scoring and practice/challenge progression readable from the event stream. A compact replay stores the build, scene, tuning, reset state and tick-indexed input. Capture normalized input and the relevant browser timing when available to help diagnose gesture issues. Treat a replay from another build as a comparison with tolerances and event expectations.

Start with one application and a few source directories. Give each subsystem one owner at a time. Keep tuning values in small typed presets so A/B tests can change one variable without editing engine code. Add an interface when there is a real boundary or a use case that needs it. A direct call is enough for most communication inside the app.

## Four implementation lanes after a short foundation pass

The foundation owner creates the playable entry point, snapshot and intent boundary, reset semantics, and a tiny example scene with one repeatable fixture. The first seeded state, axes, and dimensions need to be public to contributors before concurrent changes target them.

| Lane | Independent work | Integration point |
| --- | --- | --- |
| Physics and tuning | Build repeatable pop, rotation, catch, impact, and rail experiments. | Own simulation internals and emit agreed snapshots and contact events. |
| Landscape controls and presentation | Try two gesture mappings and tune thumb zones, interruption handling, and camera framing against example snapshots. | Consume snapshots and feed normalized intents into the first live simulation. |
| Blender and spot design | Model the deck, wheels, trucks, tabletop, and first rail. Check scale, pivots and GLB cost with a stand-in. | Import production assets once the dimensions and pivots are fixed. |
| Playtest tooling and delivery | Build the headless input fixture runner, smoke checks and static build workflow. Set up capture/export against the fixture. | Validate real runs with the live simulation and deploy working builds to GitHub Pages. |

One integrator owns shared contracts and the playable entry point. Use small branches or worktrees, claim tasks on Superbee, and link each change to the task and build or fixture it affects. Land independent changes early. Coordinate contract edits so callers and runner fixtures are updated together. With two contributors, combine physics with integration, and controls with testing. Add separate art and tooling owners as capacity grows.

Control feel, collision outcomes, and camera readability converge during phone tests. Bounded tuning passes beat several agents changing those values independently. While one person compares the live builds, others can continue art, spot layout, fixture coverage, or deployment automation.

## Checks that protect iteration speed

- Every change typechecks and builds. A browser smoke check exercises landscape startup and retry.
- Physics fixtures cover a clean landing, an under-rotated flip, a wheel clipping the curb, and a 50–50 with actual truck contact as each case becomes available. Replay the same tick sequence under different render cadences. Compare event ordering and meaningful tolerances across browsers. Keep fixtures tied to expected behaviors so deliberate tuning stays possible.
- A small on-phone checklist covers thumb reach, low kickflip intent, rail exit readability, retry delay, and sustained frame pacing. Log the build and decision on Superbee. A phone comparison is required to call a change to feel an improvement.
- Publish the first stable test loop to the single GitHub Pages URL. Keep the visible build ID and optional trace export so feedback survives the next deployment.

[Gameplay design](gameplay-design.md)
[Playtest and publishing plan](playtest-and-publishing.md)
