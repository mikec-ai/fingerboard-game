# Review Hourvale side by side

Use the same Chromium version for both builds. The script records a fixed view at 1× pixel density, sends real draw calls to software WebGL and freezes the first complete game frame. Each shot starts in an isolated browser context. The story finale uses a saved reading in that context.

## Street-level review

Run `node scripts/watch-shots.mjs capture /tmp/hv-walk walk stroll horizon street threshold crown` after building. Check the bridge forks and clocktower silhouette in both orientations, the brass seal at the square, the bakery door under the striped awning and the sightline to the winding station. The capture shows the initial frame of each approach. Follow up by playing from the bridge without a place override to review the turns and the route itself.

## Compare two builds

From the repository root, use Node 24 and `npm ci`. Install the browser with `npx playwright install chromium` or set `CHROMIUM_PATH` to an existing Chrome or Chromium executable.

```sh
# Baseline from a running server
WATCH_URL=http://127.0.0.1:3162/watch/ node scripts/watch-shots.mjs capture /tmp/hv-before

# Revision from the current local build
npm run build
node scripts/watch-shots.mjs capture /tmp/hv-after

# Self-contained report
node scripts/watch-shots.mjs compare /tmp/hv-before /tmp/hv-after /tmp/hourvale.html
```

Without `WATCH_URL` the script serves the existing `dist` on a private Vite preview port for the duration of the capture. For a published game, supply the full address ending in `/watch/`. Keep both the baseline and candidate unchanged while taking their shots.

Open the resulting HTML in a browser. Drag each divider or focus it with Tab and use the arrow keys. The report embeds the PNGs, build names and workload table. The comparison pairs matching shots by name and checks the viewport, time, route, resident, room and story state. A shot present on only one side is skipped with a warning.

## Review a single change

Pass one or more shot names after the output directory. Each name writes a PNG and a JSON file, replacing only that pair on a rerun. Use fresh directories for different builds. For concurrent work use `studio` with a separate directory per reviewer. It builds the current checkout into a temporary directory, renders over a private loopback port and cleans up on exit. It ignores `WATCH_URL` and leaves the main build in `dist` alone. Use separate Git worktrees for completely independent source revisions. The studio command uses Vite for speed. Run the full build for the TypeScript check before publishing.

```sh
node scripts/watch-shots.mjs studio /tmp/mill alma marta
node scripts/watch-shots.mjs studio /tmp/movement gears spring dial balance chime
```

| Shot      | Viewport   | Inspect                                              |
| --------- | ---------- | ---------------------------------------------------- |
| `watch`   | 1280 × 850 | Dial, machinery, miniature village and title         |
| `alma`    | 390 × 844  | Winding wheel, grip, face and shoes against paving |
| `marta`   | 390 × 844  | Steel temperer and her surroundings        |
| `cottage` | 1100 × 765 | Window light, furniture and objects on the table     |
| `reunion` | 390 × 844  | The sisters, the oven and the two story choices      |
| `balance` | 844 × 390  | Reflections and legibility on exposed metal          |
| `phone`   | 390 × 844 | Home controls and the complete watch on a phone     |
| `spring`  | 390 × 844 | Blue ribbon, winding pinion and ratchet             |
| `gears`   | 1120 × 746 | Train, bridge and the rail clearance               |
| `dial`    | 844 × 390 | Hands, numerals and clear space for controls        |
| `chime`   | 1030 × 710 | Tower, clapper and hammer                          |
| `dusk`    | 1280 × 850 | Light at 19:00                                       |
| `sula`    | 844 × 390  | A room in Alma’s watch and its household controls    |

The first five shots run by default. Add future camera or story presets in the script’s `shots` object.

The counts include instanced geometry, shadows and post-processing submitted during the game frame. They exclude the earlier environment setup. Check drawing buffer dimensions in each JSON file before comparing costs across devices. Use `npm run test:watch` for gestures and navigation, then test animation, response time and thermal behavior on hardware.

## Compare the workshop

Use identical times and aspect ratios. The release is at 9.01 seconds. The images show the first frame at the requested time, with no accumulated winding from skipped time.

```sh
node scripts/watch-shots.mjs studio /tmp/approach heart arrival closeup bearing relay town
node scripts/watch-shots.mjs studio /tmp/keeper ruby small jewel strike
node scripts/watch-cycles.mjs /tmp/Hourvale-Cycles.png --width 1600 --samples 18
```

The last command also needs Blender with Cycles. It takes the live meshes into an offline studio. Use the `ruby` camera for framing, then compare the stylus with `bearing` and `strike`. Cycles uses its own glass, lights, shading and ray-traced contact shadows. The interactive version uses a faceted shader, a tinted environment, occlusion under the boots and a real shadow map. The offline PNG stays outside the game.

Check the grip and elbow, the silhouette of the tool against the dark gear, boot contact and the full rim of the setting. Check the tablet and narrow phone as well as desktop. In the browser test, the new trigger should stay under the finger across repeated taps. The town action appears only after the stroke settles. Compare manual and automatic routes at muted volume. Verify thermal load, sustained frame rate and touch timing on physical phones.
