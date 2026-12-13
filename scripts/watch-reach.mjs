import { chromium } from 'playwright';
import { createServer } from 'vite';

// Load the game's real procedural models without launching its animation loop.
const server = await createServer({
  server: { host: '127.0.0.1', port: 0, hmr: false, watch: null },
  logLevel: 'error',
});
let browser;
try {
  await server.listen();
  const origin = 'http://127.0.0.1:' + server.httpServer.address().port;
  browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH });
  const page = await browser.newPage();
  page.on('console', (m) => {
    if (m.type() === 'log') console.log(m.text());
  });
  const body = await server.transformIndexHtml(
    '/reach.html',
    '<!doctype html><script type="module">import * as T from "three"; window.T=T;</script>',
  );
  await page.route('**/reach.html', (route) => route.fulfill({ contentType: 'text/html', body }));
  await page.goto(origin + '/reach.html');
  await page.evaluate(async () => {
    const [
      { hourvale },
      { outdoors, indoor, distance, observatory },
      { destinations, Walker },
      { nodes },
      { deck },
      { interior },
      { release },
      { doorOffset },
      { viaduct },
      { pick },
    ] = await Promise.all([
      import('/src/watch/world/hourvale.ts'),
      import('/src/watch/ramble/floor.ts'),
      import('/src/watch/ramble/journey.ts'),
      import('/src/watch/map.ts'),
      import('/src/watch/ramble/path.ts'),
      import('/src/watch/rooms/interior.ts'),
      import('/src/watch/render/release.ts'),
      import('/src/watch/houses.ts'),
      import('/src/watch/ramble/viaduct.ts'),
      import('/src/watch/ramble/pick.ts'),
    ]);
    const [grass, paving, plaster] = await Promise.all(
      ['leafy_grass', 'cobblestone_floor_04', 'grey_plaster_02'].map(async (name) => {
        const image = new Image();
        image.src = '/watch/' + name + '.webp';
        await image.decode();
        return image;
      }),
    );
    const town = hourvale.buildTown(grass, paving, hourvale.buildings);
    const street = outdoors(town.group),
      stops = destinations(hourvale, street);
    const extras = viaduct();
    extras.updateMatrixWorld();
    // Regression taps on a 844 x 390 landscape phone. Check the very
    // first view before any player movement changes the line of sight.
    const start = stops.find((s) => s.id === 'junction');
    const guest = new Walker(street, start, start.aim, start.pitch);
    const camera = new T.PerspectiveCamera(60, 844 / 390);
    guest.camera(camera, 0.69);
    const target = (x, y) => {
      const ray = new T.Raycaster();
      ray.setFromCamera(new T.Vector2(x / 422 - 1, 1 - y / 195), camera);
      return pick(ray, street, town.group, { stops, buildings: hourvale.buildings, bridge: extras });
    };
    const clock = target(420, 100),
      tower = target(420, 125),
      planks = target(422, 213);
    console.log('Bridge sights', clock?.stop?.id, tower?.stop?.id, planks?.point.z);
    if (clock?.stop?.id !== 'square' || tower?.stop?.id !== 'square')
      throw Error('Tower tap missed the square');
    if (!planks || street.level(planks.point) < 0.5 || distance(planks.point, guest.pos) > 3.5)
      throw Error('Tap passed through the bridge');
    for (let i = 0; i < 80 && guest.pos.z > 2; i++) guest.advance(0.1, 1, 0);
    if (guest.pos.z > 2) throw Error('Forward from the bridge could not reach town');
    console.log('Straight crossing into town passed');
    const failures = [];
    let routes = 0,
      steps = 0;
    const check = (ok, detail) => {
      if (!ok) {
        if (failures.length < 5) console.log(detail);
        failures.push(detail);
      }
    };
    const coords = (p) => '(' + p.x.toFixed(3) + ', ' + p.z.toFixed(3) + ')';
    // Replay the same guided walk used by chart taps at 60 frames/s.
    function walk(floor, from, to, label, indoors = false) {
      routes++;
      const visitor = new Walker(floor, from, from.aim ?? to);
      visitor.go(to, to.aim ? to : undefined);
      let frames = 0;
      while (visitor.moving && frames++ < 3600) {
        visitor.advance(1 / 60, 0, 0, true, indoors);
        steps++;
        const y = floor.level(visitor.pos);
        if (!(y >= 0 && Number.isFinite(y))) {
          check(false, label + ' left floor at ' + coords(visitor.pos) + ' frame ' + frames);
          return;
        }
      }
      check(
        !visitor.moving && distance(visitor.pos, to) < 0.001,
        label + ' ended at ' + coords(visitor.pos) + ' instead of ' + coords(to),
      );
    }
    const rooms = stops.filter((stop) => stop.door?.room);
    check(
      rooms.length === 13 && rooms.length === hourvale.buildings.length,
      'Expected 13 accessible homes including bakery',
    );
    for (const id of ['junction', 'spring', 'balance', 'ruby', 'dial'])
      check(
        stops.some((s) => s.id === id),
        'Missing ' + id,
      );
    // Compare the intended look direction with the modeled facade. Cast
    // from the actual walking height to catch obstructions at the entrance.
    for (const stop of stops) {
      for (const other of stops)
        if (other !== stop) check(distance(other, stop) > 0.5, stop.id + ' overlaps ' + other.id);

      const [x, z] = nodes[stop.id] ?? [deck[stop.id][0], deck[stop.id][2]];
      if (stop.door) {
        const {
          style,
          scale,
          pose: [bx, bz, yaw],
        } = hourvale.buildings.find((b) => b.id === stop.id);
        const sin = Math.sin(yaw),
          cos = Math.cos(yaw),
          across = doorOffset(style);
        const door = new T.Vector3(
          bx + scale * (across * cos + 0.6 * sin),
          0.35 * scale,
          bz + scale * (0.6 * cos - across * sin),
        );
        const eye = new T.Vector3(stop.x, 0.69, stop.z);
        const direction = door.clone().sub(eye).normalize();
        const visible = new T.Raycaster(eye, direction).intersectObjects([town.group, extras])[0];
        const front = -direction.x * sin - direction.z * cos;
        check(
          distance(stop.aim, door) < 0.04 && front > 0.72,
          stop.id + ' faces away from the door ' + coords(stop),
        );
        check(
          visible && visible.point.distanceTo(door) < 0.12,
          stop.id + ' obstructed sightline at ' + coords(stop),
        );
      } else
        check(distance({ x, z }, stop) < 0.15, stop.id + ' snapped too far from its node ' + coords(stop));
      check(
        Math.abs(street.level(stop) - (deck[stop.id]?.[1] ?? 0)) < 0.06,
        stop.id + ' is off its intended level',
      );
      for (const other of stops) if (other !== stop) walk(street, stop, other, stop.id + ' -> ' + other.id);
    }
    console.log(
      routes +
        ' outdoor routes between ' +
        stops.length +
        ' stops, including ' +
        rooms.length +
        ' door sightlines',
    );
    for (const stop of rooms) {
      const room = stop.door.room,
        inside = interior(room, plaster);
      try {
        inside.enclose(true);
        const { floor, start } = indoor(inside.scene, room);
        const raw = { x: -room.width / 2 + 0.69, z: room.depth / 2 - 1.347 };
        const far = floor.snap({ x: room.width / 2 - 0.69, z: 0 });
        check(
          distance(start, raw) < 0.08 && floor.level(start) === 0,
          stop.id + ' blocked room threshold ' + coords(start),
        );
        check(far.x > 0, stop.id + ' cannot reach the other half of the room');
        walk(floor, start, far, stop.id + ' inside', true);
        walk(floor, far, start, stop.id + ' exit', true);
      } finally {
        release(inside.scene);
      }
    }
    const sky = observatory(),
      entry = sky.snap({ x: 0, z: 4.1 }),
      opposite = sky.snap({ x: 0, z: -4.1 });
    walk(sky, entry, opposite, 'Across the planetarium', true);
    walk(sky, opposite, entry, 'Planetarium exit', true);
    console.log(
      rooms.length +
        ' furnished rooms and the planetarium. ' +
        steps +
        ' simulated frames over ' +
        routes +
        ' walks',
    );
    if (failures.length) throw Error(failures.length + ' reachability failures, first was ' + failures[0]);
  });
} finally {
  await browser?.close();
  await server.close();
}
