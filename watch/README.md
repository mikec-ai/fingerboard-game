# Hourvale

The village is a working miniature on the forty-tooth wheel of a pocket watch. A day lasts twelve minutes at normal speed. Follow a person, ride the railway, step inside a home or open any resident’s watch. Each new community has residents who carry watches of their own.

## Run and review

Use Node 24. From the repository root run `npm ci`, then `npm run dev`. Open `/watch/` on the Vite server. For a production check run `npm test`, `npm run build` and `npm run preview -- --port 3015`. The host needs WebGL 2. The other entry points remain at `/` and `/factory/`.

| View | URL suffix after `/watch/` | Check |
| --- | --- | --- |
| Movement | `#balance` | The hairspring opens and closes as the pallet rocks |
| Orrery | `#stars` | Sun, moon and moving gears in the foreground |
| Bakery | `#bakery` | Shadows, oven and ingredients on the table |
| Dusk | `?hour=19` | Window light, lanterns and cool metal |
| The Second Fare | `#story` | Both choices on the first page lead to the bakery |
| Alma | `?w=1` | Light sweeps out over the water |
| Pietro | `?w=2#core` | Enamel observatory with a brass telescope |
| Greta | `?w=3#village` | Glasshouses, flowers and lily pads |
| Sula in Alma’s watch | `?w=1.1` | Use Back twice to reach Hourvale |

For the optional browser checks, install Playwright locally using `npm install --no-save --package-lock=false playwright` and `npx playwright install chromium`. Run `node scripts/watch-touch.mjs` and `node scripts/watch-portals.mjs` against the preview. Set `WATCH_URL` to test another deployment, including its trailing slash. `CHROMIUM_PATH` selects an existing browser. The touch suite uses moving frames. The portal suite draws each new world once to isolate history, tap targets, story choices and asset loading. Both use Chromium with software WebGL. Check Safari on hardware for heat, audio, sharpness and gesture response.

## Boundaries

Files below live in `src/watch/`. Keep the pure modules usable in Node.

- **Movement and rendering.** `scene.ts` creates one renderer, lens pass, environment, loaded models, watch movement and train per page. Entering a watch mounts its town and removes the previous town and rooms. `render/release.ts` disposes outgoing graphics resources after detaching the reusable assembly. Keep shared textures separate from disposable materials. `render/` owns surface finishes, aging, static batching, reflected light, daylight, atmosphere and optics. One solar function drives rooms and outdoor lighting. There is a direct rendering fallback on devices without floating point color attachments.
- **World definitions.** `world/blueprint.ts` defines the inputs. `world/hourvale.ts` supplies the root plan and reusable room layouts. Keep paths in `map.ts` aligned with the physical streets. At boot the root plan selects the chassis shared by the entire tree. `world/movement.ts` computes the ten engaged gear transforms from pitch and tooth counts. Secondary buried wheels are decorative. The regulator and train use kinematics.
- **Daily life.** `sim.ts` advances independent Village instances over immutable SocietyPlans. Minute boundaries settle arrivals deterministically. The display interpolates positions. Street route caches are scoped to each graph. `world/society.ts` defines Hourvale’s people, trades and stores. `realms/society.ts` supplies smaller shift economies.
- **Rooms.** Give a building an `interior` pointing to a lookout ID. Its RoomPlan lists dimensions and furniture tuples in local space. The tuple fields are kind, X, Z, optional heading in radians and optional height. Add new furniture in `rooms/furniture.ts`. Rooms load on the first visit and share a cached scene per distinct plan. Current cottages share a layout. The bakery has a separate one.
- **Story.** Edit `world/second-fare.ts` for the words, shots, branches and discoveries. A page’s `reveal` adds a fact. `story/book.ts` replays choice indices and `story/reader.ts` saves them in local storage when available. Change the book ID when existing choices would change meaning. `world/second-fare-effects.ts` turns facts into props and railway service. A lookout’s `requires` field can unlock a destination. Exercise every branch in `test/watch-world.test.ts`.
- **Navigation.** `main.ts` owns the browser session. `lens.ts` owns the camera, tracking, picking and touch gestures. Only the visited watch advances. Returning in the same tab reconstructs the simulation from its saved minute. A fresh link recreates the layout and inhabitants. Story progress is local to the reading browser.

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
