import { belfry } from '../mechanism/belfry.ts';
import type { MovementPlan } from '../world/movement.ts';
import { shoreline } from './shore.ts';
import * as T from 'three';
import { batch } from '../render/batch.ts';
import { paint, metal } from '../render/finishes.ts';
import { seed } from '../land.ts';
import { forest } from '../trees.ts';
import { sea } from './sea.ts';
import type { islandMap, Realm } from './path.ts';

type Assets = {
  beacon?: () => { group: T.Group; update: (seconds: number, daylight: number) => void };
  landmark: (seed: number) => T.Group;
  dwelling: (seed: number) => T.Group;
};
const tau = 2 * Math.PI;
export function islands(
  spec: Realm,
  ring: ReturnType<typeof islandMap>['ring'],
  kit: Assets,
  movement: MovementPlan,
) {
  const root = new T.Group(),
    random = seed(spec.seed + 17);
  const lamps: T.Vector3[] = [];
  const tide = spec.theme === 'tide',
    stars = spec.theme === 'stars';
  const brass = metal('brass'),
    steel = metal('steel'),
    pine = paint(0x573721);
  const stone = paint(tide ? 0xbab295 : stars ? 0x847583 : 0x868849);
  const green = paint(stars ? 0x454164 : tide ? 0x80814d : 0x69873d);
  const lantern = paint(0xffecba, 0.42, 0, 0xfb9e32);
  lantern.name = 'light';
  const tile = new T.BoxGeometry(),
    drum = new T.CylinderGeometry(1, 1, 1, 36);
  function piece(
    group: T.Group,
    m: T.Material,
    x: number,
    y: number,
    z: number,
    w: number,
    h: number,
    d: number,
    shape: T.BufferGeometry = tile,
  ) {
    const mesh = new T.Mesh(shape, m);
    mesh.position.set(x, y, z);
    mesh.scale.set(w, h, d);
    group.add(mesh);
    return mesh;
  }
  const rock = new T.DodecahedronGeometry();
  const stones = [0x787477, 0xb3a598, 0x534d48, 0xa7a19a].map((c) => paint(c));
  function island(x: number, z: number, r: number) {
    piece(root, steel, x, -0.24, z, r, 0.43, r, drum);
    piece(root, brass, x, -0.071, z, r + 0.03, 0.055, r + 0.03, drum);
    piece(root, stone, x, -0.033, z, r, 0.068, r, drum);
    piece(root, green, x, -0.019, z, r - 0.34, 0.053, r - 0.34, drum);
    for (let i = 0; i < 49; i++) {
      const a = i * 2.4,
        radius = r + random() * 0.18;
      const w = 0.063 + random() * 0.135;
      const s = piece(
        root,
        stones[i % 4],
        x + radius * Math.sin(a),
        -0.102,
        z + radius * Math.cos(a),
        w,
        w * 0.75,
        w,
        rock,
      );
      s.rotation.set(0, a, random());
    }
  }
  island(0, 0, 2.14);
  root.add(kit.landmark(spec.seed));
  const shore = shoreline(root, spec.theme, seed(spec.seed + 955));
  const trees: number[][] = [];
  ring.forEach(({ angle, radius, at }, i) => {
    const [x, z] = at(radius);
    island(x, z, 1.42);
    shore(x, z, angle);
    const building = kit.dwelling((spec.seed + i * 1031) >>> 0);
    building.position.set(x, 0, z);
    building.rotation.y = angle + Math.PI;
    root.add(building);
    const walk = new T.Group();
    walk.rotation.y = angle;
    const start = 2.09,
      end = radius - 1.38,
      span = end - start;
    const count = Math.ceil(span / 0.12);
    for (let j = 0; j < count; j++) {
      piece(walk, pine, 0, -0.03, start + ((j + 0.5) * span) / count, 0.69, 0.071, span / count - 0.007);
    }
    for (const side of [-1, 1]) {
      const u = side * 0.325;
      piece(walk, steel, u, -0.062, (start + end) / 2, 0.06, 0.112, span);
      piece(walk, brass, u, 0.136, (start + end) / 2, 0.031, 0.027, span);
      for (let j = 0; j <= 5; j++) {
        const v = start + (span * j) / 5;
        piece(walk, steel, u, 0.072, v, 0.052, 0.214, 0.052);
        piece(walk, brass, u, 0.185, v, 0.07, 0.028, 0.07);
      }
    }
    piece(walk, steel, 0.42, 0.315, end, 0.049, 0.63, 0.049);
    const lanternSpot = new T.Vector3(0.42, 0.67, end);
    piece(walk, lantern, 0.42, 0.67, end, 0.126, 0.177, 0.126);
    piece(walk, brass, 0.42, 0.792, end, 0.11, 0.114, 0.11, new T.ConeGeometry(1, 1, 6));
    lamps.push(lanternSpot.applyAxisAngle(new T.Vector3(0, 1, 0), angle));
    root.add(walk);
    for (const side of [-1, 1]) {
      const a = angle + side * 1.08;
      trees.push([
        x + 1.106 * Math.sin(a),
        z + 1.106 * Math.cos(a),
        0.84 + random() * 1.1,
        Number(!stars && random() < 0.42),
      ]);
    }
  });
  const deck = 0.065;
  root.add(belfry(movement, deck, brass, steel));
  const { out, animate, smoke } = batch(root);
  forest(out, trees);
  out.position.y = deck;
  const beacon = kit.beacon?.();
  if (beacon) out.add(beacon.group);
  const water = sea(spec.theme, spec.seed);
  water.group.position.y = -deck;
  out.add(water.group);
  return {
    group: out,
    walkHeight: out.position.y + 0.009,
    lamps,
    smoke,
    update(minutes: number, seconds: number, daylight = 1) {
      animate(minutes, seconds);
      water.update(seconds, daylight);
      beacon?.update(seconds, daylight);
    },
  };
}
