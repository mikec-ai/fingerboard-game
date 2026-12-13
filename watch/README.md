# Hourvale

The village is a working miniature on the forty-tooth wheel of a pocket watch. A day lasts one hour at normal speed. Use 5× for a twelve-minute day and 30× for two minutes. Follow a person, ride the railway, step inside a home or open any resident’s watch. Each new community has residents who carry watches of their own.

Choose **Walk the watch** or open [the service bridge](https://mikec-ai.github.io/fingerboard-game/watch/#walk). Tap **Town square** to walk straight into town, or **Mainspring** to start a repair. Brass arrows show the route. Touch the scene, stick or Stop button to brake immediately. Tap Pip on the left of the bridge for the next repair. Tap a keeper on the street to see their trade and walk to their part of the watch. Spread two fingers over a detail to magnify it and release to return to the same view. For manual walking, hold the top arrow on the left stick to cross the bridge and drag anywhere outside the ring to look. Tap a visible path, house or the clocktower to walk there. The map has a pin for each destination and **All places** has a return to the bridge. On a keyboard use WASD or arrows to move, IJKL to look, M for the map, E for the current action and Escape to go back. In a room, × returns to your doorstep. Outdoors, × returns to the overview.

To open the tower, wind the crown one turn clockwise, bring the two waves into time for three beats and seat the ruby. The ring also accepts 12 taps or key presses. Find XIII on the map or enter through the tower in the square. Turn on sound to hear the bells. Tap a bell or aim and press Space. Walk around the moon to reach every bell. Watch the sky, then return to the tower. Each discovery is saved in this browser when local storage is available. The exterior position lasts until reload.

Open **Heart** for a fifteen-second visit to the ruby keeper. Pause or skip to the chamber with **Go to ruby**. Drag inside to take control, pinch to inspect the setting and tap the stone to seat it. Each completed stroke winds four clicks up to the reserve limit. Choose **See the town** to follow the light back to the square. The × returns to the view you left. The ordinary entrance stays in free exploration. A reduced-motion preference opens the hands-on view directly.

Choose **Wind** to turn the winding arbor. The arrows visit the wheel train, escapement, time dial and bell in sequence. Each part has a keeper to meet. Their profile can take you back to the mechanism. The watch log shows the reserve and the crews at work. The optional book and its railway changes live at `#story` and the closed archive at `#book`. A normal visit ignores saved story decisions.

Drag one finger to orbit. Pinch to zoom or move two fingers together to pan. A roof opens its room. Homes lists the same rooms, including the homes in an inner watch. A household name follows that person outside. Their profile offers both the house and the smaller watch. Close a room or stop following to return to the previous view. The crosshair explicitly resets the view.

## Run and review

Use Node 24. From the repository root run `npm ci`, then `npm run dev`. Open `/watch/` on the Vite server. For a production check run `npm test`, `npm run build` and `npm run preview -- --port 3015`. The host needs WebGL 2. The other entry points remain at `/` and `/factory/`.

| View | URL suffix after `/watch/` | Check |
| --- | --- | --- |
| On foot | `#walk` | Interrupt a guided walk, rotate the phone, look back across the bridge |
| Threshold | `?place=bakery#walk` | Reach the oven, exit and see the same door |
| Repairs | `?place=spring#walk`, `?place=balance#walk`, `?place=ruby#walk` | Use the ring, regulator and stone. Check the map and the tower seal |
| Tower | `?place=square#walk` | The clue opens the map before repairs and the Meridian after them |
| Approach | `#heart` | Pause, play, take control in the chamber, replay the sequence |
| Hands on | `#ruby` | Tap the jewel, check the reserve and follow the returning light |
| Contact | `?at=9.04#heart` | Freeze the tool at the ruby after release |
| Winding | `#spring` | Wind and watch the arbor, ratchet and ribbon move |
| Transmission | `#gears` | Check that teeth engage under the blued bridge |
| Display | `#dial` | Compare the hands with the time in the player |
| Strike | `#chime` or `?w=1#chime` | Compare the tower bell and the island strike train |
| Movement | `#balance` | The hairspring opens and closes as the pallet rocks |
| Orrery | `#stars` | Sun, moon and moving gears in the foreground |
| Street | `#follow-alma` | Check the load, grip and foot contact by the mill |
| Room | `#cottage-9` | Rosa’s hearth, table, teapot and household links |
| Inner home | `?w=1#home-1` | Sula’s room, follow action and return |
| Bakery | `#bakery` | Shadows, oven and ingredients on the table |
| Dusk | `?hour=19` | Window light, lanterns and cool metal |
| The Second Fare | `#story` | Both choices on the first page lead to the bakery |
| Alma | `?w=1` | Light sweeps out over the water |
| Pietro | `?w=2#core` | Enamel observatory with a brass telescope |
| Greta | `?w=3#village` | Glasshouses, flowers and lily pads |
| Sula in Alma’s watch | `?w=1.1` | Use Back twice to reach Hourvale |

### Parallel visual work

Use the [fixed camera gallery](SHOTS.md) for visual review. Give each contributor a separate output directory. A change to a shared finish needs at least one close-up and one wide view. A change to a keeper needs the street and room views. Capture the integration build once more after merging.

| Change | Edit under `src/watch/` | Reuse |
| --- | --- | --- |
| Workshop | `heart/keeper/`, `heart/bearing/`, `heart/vault/` | Each assembly receives its pose from the same release in `heart/score.ts` |
| Workbench and tools | `heart/bench.ts`, `heart/bench-tools.ts` | The shared watch shell sits above one [walnut surface](../art/watch/bench.md) |
| Metal, reflections and skyscape | `render/finishes.ts`, `render/patina.ts`, `render/studio.ts`, `render/daylight.ts` | One lighting model for all towns |
| Moving metal parts | `mechanism/` | `machining.ts` turns profiles, bevels plates, colors and joins geometry per moving pivot |
| Part placement and camera | `world/instrument.ts` | Shaft, label, zoom, touch target and tour across all watches |
| Job, tool and mechanism | `world/duties.ts` | A keeper's assignments feed their profile, hand pose, Watch log and service contribution |
| Face, clothes and hand pose | `people/face/`, `people/costumes/`, `people/work.ts` | One skeleton serves the close-up and street meshes. Match the ruby setter using the pigments in `heart/keeper/palette.ts` |
| Walk and spacing | `people/traffic.ts`, `people/rig.ts` | The camera and the renderer follow the same actor |
| Paving, flowers and street visibility | `render/ground.ts`, `render/herbarium.ts`, `render/visibility.ts` | Indexed batches trim unseen triangles without moving tap targets |

To move the register to a different bearing, change the existing wheel angle in the dial entry in `world/instrument.ts`. Recheck track and wheel clearance in `test/watch-bridge.test.ts`. A new mechanism also needs geometry, an update in `movement.ts` and a department in `world/duties.ts`. Keep the tap target and close-up attached to that same bearing. A new tool needs one entry in `people/work.ts` for geometry, grip and pose. Existing tools can be reassigned in the roster alone.

### Playtest before publishing

After `npm ci` and `npm run build`, run `npx playwright install chromium` once or supply `CHROMIUM_PATH` to use an existing Chrome. Then run `npm run test:watch`. It serves the built files on a private port. The Pages workflow runs the same check before uploading. Use `WATCH_URL=https://mikec-ai.github.io/fingerboard-game/watch/ npm run test:watch` for the public build.

1. `test/watch-gestures.test.ts` sends out-of-order lifts, extra fingers and lost input. A seeded test varies 300 camera poses and compares the picked point to the live midpoint at seven samples per gesture.
2. `scripts/watch-continuity.mjs` drives Chromium contacts and checks the matrices sent to WebGL at portrait and landscape sizes. It omits rasterization, accelerates settling and separately hit-tests controls on short screens. It checks all five direct hardware targets at the center and eight pixels either side, including the bell above a roof.
3. `scripts/watch-portals.mjs` renders the first frame of each world using software WebGL and checks pixel coverage and contrast. It taps through two generations, a nested home, the island bell, the journal and both endings. Request failures, page errors, missed controls, stale ending notices and missing state fail the run.
4. `scripts/watch-ramble.mjs` takes over a route with two fingers, enters a room, holds Stop through arrival, repairs all three mechanisms across two orientations, reloads and rings all thirteen bells from two positions. It uses accelerated frames and skips drawing. Use [the shot suite](SHOTS.md) to review the rendered scenes.
5. On a local run `scripts/watch-reach.mjs` also loads the procedural geometry through Vite. It checks tower and bridge picks, an unsteered walk into town and door sightlines, walks each directed pair of stops and crosses each furnished room and the observatory in both directions. Run it directly for a focused navigation check.
6. For a longer rendered motion check run `node scripts/watch-touch.mjs` against the port 3015 preview or a supplied `WATCH_URL`. Compare the views above and the ending shots by eye. Check Safari and Android hardware for sustained frame rate, heat, touch latency, audio and comfort.

When a tester finds a bug, record the route, viewport, time, actions, expected result and actual result in the Superbee review. Replay the sequence on the failing revision. Keep a small assertion at the first layer that can detect the failure, then recheck the browser journey.

## Boundaries

Files below live in `src/watch/`. Keep the pure modules usable in Node.

- **Movement and rendering.** `scene.ts` creates one renderer, lens pass, environment, loaded models, watch movement and train per page. Entering a watch mounts its town and removes the previous town and rooms. `render/release.ts` disposes outgoing graphics resources after detaching the reusable assembly. Keep shared textures separate from disposable materials. `render/` owns surface finishes, aging, static batching, reflected light, daylight, atmosphere and optics. One solar function drives rooms and outdoor lighting. There is a direct rendering fallback on devices without floating point color attachments.
- **World definitions.** `world/blueprint.ts` defines the inputs. `world/hourvale.ts` supplies the root plan and reusable room layouts. Keep paths in `map.ts` aligned with the physical streets. At boot the root plan selects the chassis shared by the entire tree. `world/movement.ts` computes the ten engaged gear transforms from pitch and tooth counts. Secondary buried wheels are decorative. The regulator and train use kinematics.
- **The Heart of the Watch.** The ordinary camera retains its pose while `heart/player.ts` directs the same lens. `heart/camera.ts` follows the gear shaft described by the movement plan. The separately loaded chamber shares the renderer and environment. `heart/score.ts` advances the stroke in seconds and emits one contact even if the frame skips over it. The release drives winding, sound, the pedestal, the keeper and the vault. The return uses a temporary dusk exposure. `heart/relay.ts` measures each lamp from the streetlight nearest the shaft and resets when the camera leaves. No clock jump is required. A frozen shot seeks the visuals only.
- **Power and time.** `mechanism/service.ts` winds from on-duty workers, reduces losses for the other four teams and applies manual winding even after a pause. It drives the spring shape and ratchet. `mechanism/beat.ts` gives the chimes and their sound one phase. Time drives the hands, escape wheel and train. The watch illustrates a working movement with analytic motion, an illustrative reserve and a slipping clutch. It does not solve elastic forces or collisions between teeth. The story adapter in `story/archive.ts` puts the original stock and events behind the book link.
- **Daily life.** `sim.ts` advances independent Village instances over immutable SocietyPlans. Minute boundaries settle arrivals deterministically. The display reads `sim.pedestrians`. An extra spacing pass anticipates a close crossing without changing deliveries. The camera picks and tracks these displayed positions. `people/` shares a skeleton palette, clothing, head models and a small set of animated work props. The same automaton design serves street and story actors in every world. Match the mask, trade livery, key and silhouette at both detail levels. Up to four nearby figures receive higher detail. On foot, projected height determines eligibility, including through the loupe. A queue limits the first encounter to one new portrait mesh per frame. Street route caches are scoped to each graph. `world/society.ts` defines Hourvale’s people, trades and stores. `realms/society.ts` supplies smaller shift economies.
- **Rooms.** Give a building an `interior` pointing to a lookout ID. Its RoomPlan lists dimensions and furniture tuples in local space. The tuple fields are kind, X, Z, optional heading in radians and optional height. Add new furniture in `rooms/furniture.ts`. Rooms load on the first visit. The two most recently used scenes are retained. Story props outlive a cache eviction. `world/homes.ts` holds the twelve household plans, reusable camera framing and three families of island variants. The bakery is a separate room with an additional camera for the ending.
- **Story.** Edit `world/second-fare.ts` for the words, shots, branches and discoveries. A page’s `reveal` adds a fact. `story/book.ts` replays choice indices and `story/reader.ts` saves them in local storage when available. Change the book ID when existing choices would change meaning. `world/second-fare-effects.ts` turns facts into props and railway service. A lookout’s `requires` field can unlock a destination. Exercise every branch in `test/watch-world.test.ts`.
- **Walking.** The root plan loads `ramble/explore.ts` on demand. Tap picking in `ramble/pick.ts` uses the same deck width as the rendered grating and checks visible geometry before the ground. `ramble/trail.ts` samples the remaining route from the destination so the arrows stay planted. `render/walk-budget.ts` limits the 3D buffer to 1.4× on dense screens after sustained slow frames, restoring the original density on exit. It also reduces the number of samples in the lens shader. Touch coordinates stay in CSS pixels. The explorer owns transitions between street, map, room, bench and ruby and keeps the exterior walker alive through visits. `ramble/input.ts` owns contact identity. `ramble/journey.ts` owns motion and saved discoveries under `hourvale/thirteen-1`. The floor and camera integrate at most 1/120 second per substep. `ramble/keepers.ts` places Pip at the signal post and uses the visible worker’s duty to offer a route. The addressable stops come from the world plan and the deck in `ramble/path.ts`. Change that deck once for both the bridge model and the floor. `ramble/floor.ts` rasterizes static geometry, floods the reachable component and tests sightlines over the occupied cells. People and moving machinery are outside the obstacle mask. Add a named pin in `ramble/map.ts` and retest small screens after changing the street layout.
- **Work and discovery.** `ramble/instruments/action.ts` owns the ratchet and beat tests. The instrument view feeds winding and timing into the same service, balance and sound used outdoors. The secret is a separate lazy scene under `ramble/meridian/`. Keep bell hit points attached to the clapper assemblies. The [Moon textures and credits](../src/watch/ramble/meridian/SOURCES.md) document the NASA data. `rooms/needlework.ts` selects trade motifs from the room contents.
- **Navigation.** `main.ts` owns the browser session. `lens.ts` composes authored views and tracks the selected subject. `camera/gestures.ts` owns contact lifetimes, `camera/orbit.ts` owns perspective and anchoring, and `camera/sight.ts` checks nearby people and roof heights. Only the visited watch advances. Returning in the same tab reconstructs the simulation from its saved minute and restores the outdoor camera bookmark. A fresh link recreates the layout and inhabitants. Story progress is local to the reading browser.

## Growing the tree

A watch address is a sequence of one-based resident positions. Keep resident order stable for existing URLs. `realms/path.ts` folds the address into a deterministic seed, theme, name and population. It stops at the first invalid resident. A deep link never builds the ancestor towns. A seed determines the island map, house variants, names, work shifts and shoreline. The same family can recur after an intervening generation. The finite seed and URL length bound the possible variations.

To add a new family, extend Theme and its naming rules, add the society almanac, supply sea colors and a lazy kit import in `realms/generate.ts`. Each current kit exports `landmark(seed)` and `dwelling(seed)` in local coordinates, with the front facing positive Z. Keep the central walking ring at radius 1.84 clear and the home approach at 0.94 clear. To change the geography, generate the street graph and mesh placements together from the same layout, then run the route and spacing checks. Review a whole watch, a home, a night scene and an extreme narrow viewport before exposing a family.

## Art sources

The original watch assets are checked in so CI needs no Blender installation. Rebuild from the repository root with the following commands.

```sh
blender -b --factory-startup -t 4 --python art/watch/case.py
blender -b --factory-startup -t 4 --python art/watch/gear.py
```

The remaining models are built with Three.js. Poly Haven provided the CC0 surface scans for [grass](https://polyhaven.com/a/leafy_grass), [paving](https://polyhaven.com/a/cobblestone_floor_04) and [plaster](https://polyhaven.com/a/grey_plaster_02). The Cormorant typeface is bundled with its [SIL Open Font License](../public/watch/OFL.txt).
