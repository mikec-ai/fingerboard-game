import * as T from 'three';
import { deck, spans } from './path.ts';
import type { RoomPlan } from '../world/blueprint.ts';

export type Location = { x: number; z: number };
export const distance = (a: Location, b: Location) => Math.hypot(a.x - b.x, a.z - b.z);
const clamp = T.MathUtils.clamp;
type Steer = (p: Location, dx: number, dz: number) => Location;

// The same raster supports joystick collision, tap destinations and the
// map. Build it from stationary scenery once, never from transient people.
export class Floor {
  private readonly steer?: Steer;
  private width: number;
  private height: Float32Array;
  private step: number;
  private origin: number;
  private open: number[] = [];
  constructor(
    radius: number,
    step: number,
    ground: (x: number, z: number) => number,
    root: T.Object3D | undefined,
    start: Location,
    eye: number,
    clearance: number,
    steer?: Steer,
  ) {
    this.steer = steer;
    this.origin = Math.ceil(radius / step) + 2;
    this.width = this.origin * 2 + 1;
    this.step = step;
    this.height = new Float32Array(this.width ** 2);
    for (let i = 0; i < this.height.length; i++) {
      const { x, z } = this.point(i);
      this.height[i] = ground(x, z);
    }
    if (root) this.obstacles(root, eye, clearance);
    // Ignore courtyards and pockets enclosed on all sides. Tapping a roof
    // always selects a position on the reachable side of its walls.
    const seed = this.nearest(start);
    if (seed < 0) throw Error('No walkable floor');
    const seen = new Uint8Array(this.height.length);
    seen[seed] = 1;
    this.open.push(seed);
    for (let k = 0; k < this.open.length; k++) {
      const n = this.open[k];
      for (const j of [n - 1, n + 1, n - this.width, n + this.width]) {
        if (!seen[j] && this.height[j] >= 0) {
          seen[j] = 1;
          this.open.push(j);
        }
      }
    }
    this.height.forEach((_, i) => {
      if (!seen[i]) this.height[i] = -1;
    });
  }
  private point(i: number) {
    return {
      x: ((i % this.width) - this.origin) * this.step,
      z: (Math.floor(i / this.width) - this.origin) * this.step,
    };
  }
  private index(x: number, z: number) {
    const a = Math.round(x / this.step) + this.origin,
      b = Math.round(z / this.step) + this.origin;
    return a < 0 || b < 0 || a >= this.width || b >= this.width ? -1 : a + b * this.width;
  }
  private nearest(p: Location) {
    const i = this.index(p.x, p.z);
    if (this.height[i] >= 0) return i;
    let best = -1,
      cost = Infinity;
    const scan = (j: number) => {
      const q = this.point(j);
      const d = (q.x - p.x) ** 2 + (q.z - p.z) ** 2;
      if (d < cost) {
        best = j;
        cost = d;
      }
    };
    if (this.open.length) this.open.forEach(scan);
    else
      this.height.forEach((h, j) => {
        if (h >= 0) scan(j);
      });
    return best;
  }
  snap(p: Location) {
    return this.point(this.nearest(p));
  }
  level(p: Location) {
    return this.height[this.index(p.x, p.z)] ?? -1;
  }
  // Sweep every triangle in narrow horizontal sections. Sampling just
  // vertices misses long walls and sampling at one height misses tables.
  private obstacles(root: T.Object3D, eye: number, margin: number) {
    const mask = new Uint8Array(this.height.length);
    const a = new T.Vector3(),
      b = a.clone(),
      c = a.clone(),
      v = a.clone();
    const step = this.step;
    const mark = (x: number, y: number, z: number) => {
      if (y < eye * 0.31 || y > eye + 0.08) return;
      const i = this.index(x, z);
      if (this.height[i] === 0) mask[i] = 1;
    };
    root.updateWorldMatrix(true, true);
    root.traverse((m) => {
      if (!(m instanceof T.Mesh) || m instanceof T.InstancedMesh || m.material.transparent || !m.visible)
        return;
      const g = m.geometry as T.BufferGeometry,
        idx = g.index,
        pos = g.getAttribute('position');
      const read = (i: number, d: T.Vector3) =>
        d.fromBufferAttribute(pos, idx ? idx.getX(i) : i).applyMatrix4(m.matrixWorld);
      const n = idx?.count ?? pos.count;
      for (let i = 0; i < n; i += 3) {
        read(i, a);
        read(i + 1, b);
        read(i + 2, c);
        if (Math.max(a.y, b.y, c.y) < eye * 0.31 || Math.min(a.y, b.y, c.y) > eye + 0.08) continue;
        const count = Math.ceil(Math.max(a.distanceTo(b), b.distanceTo(c), a.distanceTo(c)) / (step * 0.77));
        if (count <= 1) {
          mark(a.x, a.y, a.z);
          mark(b.x, b.y, b.z);
          mark(c.x, c.y, c.z);
          continue;
        }
        for (let r = 0; r <= count; r++) {
          v.lerpVectors(a, b, r / count);
          const y = v.y + ((c.y - a.y) * (count - r)) / count;
          if (Math.max(y, v.y) < eye * 0.31 || Math.min(y, v.y) > eye + 0.08) continue;
          for (let u = 0; u <= count - r; u++) {
            mark(
              v.x + ((c.x - a.x) * u) / count,
              v.y + ((c.y - a.y) * u) / count,
              v.z + ((c.z - a.z) * u) / count,
            );
          }
        }
      }
    });
    const reach = Math.ceil(margin / step);
    mask.forEach((solid, i) => {
      if (!solid) return;
      for (let z = -reach; z <= reach; z++)
        for (let x = -reach; x <= reach; x++) {
          if (Math.hypot(x, z) * step > margin) continue;
          const k = i + x + z * this.width;
          if (this.height[k] === 0) this.height[k] = -1;
        }
    });
  }
  // Limit each stride to part of one cell. At a wall retain the component
  // along it, so even a shallow angle can keep sliding instead of jamming.
  move(p: Location, dx: number, dz: number) {
    const n = Math.ceil(Math.hypot(dx, dz) / (this.step * 0.42));
    for (let k = 0; k < n; k++) {
      const step = this.steer && this.level(p) > 0 ? this.steer(p, dx / n, dz / n) : { x: dx / n, z: dz / n };
      const x = p.x + step.x,
        z = p.z + step.z;
      if (this.visible(p, { x, z })) {
        p.x = x;
        p.z = z;
        continue;
      }
      const slideX = this.height[this.index(x, p.z)] >= 0 && step.x !== 0;
      const slideZ = this.height[this.index(p.x, z)] >= 0 && step.z !== 0;
      if (slideX && (!slideZ || Math.abs(step.x) >= Math.abs(step.z))) p.x = x;
      else if (slideZ) p.z = z;
      else break;
    }
  }
  private visible(a: Location, b: Location) {
    // Visit every crossed cell. Spaced samples can miss a clipped corner
    // and let a subsequent frame land a few millimetres inside a wall.
    const x = a.x / this.step,
      z = a.z / this.step;
    const dx = b.x / this.step - x,
      dz = b.z / this.step - z;
    const sx = Math.sign(dx),
      sz = Math.sign(dz);
    const tx = dx ? 1 / Math.abs(dx) : Infinity,
      tz = dz ? 1 / Math.abs(dz) : Infinity;
    let nextX = dx ? (Math.round(x) + sx * 0.5 - x) / dx : Infinity;
    let nextZ = dz ? (Math.round(z) + sz * 0.5 - z) / dz : Infinity;
    let cell = this.index(a.x, a.z);
    const last = this.index(b.x, b.z);
    const row = sz * this.width;
    while (cell !== last) {
      if (Math.abs(nextX - nextZ) < 1e-8) {
        if (this.height[cell + sx] < 0 || this.height[cell + row] < 0) return false;
        cell += sx + row;
        nextX += tx;
        nextZ += tz;
      } else if (nextX < nextZ) {
        cell += sx;
        nextX += tx;
      } else {
        cell += row;
        nextZ += tz;
      }
      if (!(this.height[cell] >= 0)) return false;
    }
    return true;
  }
  // Reverse flood, then remove intermediate points with line of sight.
  route(start: Location, target: Location) {
    const dest = this.nearest(target),
      head = this.nearest(start);
    const finish = this.point(dest);
    if (this.visible(start, finish)) return [finish];
    const q = new Int32Array(this.open.length),
      parent = new Int32Array(this.height.length);
    q[0] = dest;
    parent[dest] = dest;
    let end = 1;
    for (let k = 0; k < end && !parent[head]; k++) {
      const n = q[k];
      for (const j of [n - 1, n + 1, n - this.width, n + this.width]) {
        if (!parent[j] && this.height[j] >= 0) {
          parent[j] = n;
          q[end++] = j;
        }
      }
    }
    const raw: Location[] = [];
    for (let i = head; i !== dest; i = parent[i]) raw.push(this.point(i));
    raw.push(finish);
    const result: Location[] = [];
    let prev = start;
    for (let k = 0; k < raw.length;) {
      // A farther point can be visible even if the flood followed a wall
      // around an earlier corner. Prefer the longest safe sightline.
      let j = raw.length - 1;
      while (j > k && !this.visible(prev, raw[j])) j--;
      prev = raw[j];
      result.push(prev);
      k = j + 1;
    }
    return result;
  }
}

// Heights and steering both project onto the same span. Cache only the
// fixed geometry so the lattice and the two-thumb controls stay in sync.
const runs = spans.map(([a, b]) => {
  const [x, y, z] = deck[a],
    [u, v, w] = deck[b];
  const dx = u - x,
    dz = w - z;
  return { x, y, z, dx, dy: v - y, dz, squared: dx * dx + dz * dz };
});
function project(x: number, z: number) {
  let best = Infinity,
    height = 0,
    targetX = 0,
    targetZ = 0,
    edge = false;
  for (const run of runs) {
    const t = clamp(((x - run.x) * run.dx + (z - run.z) * run.dz) / run.squared, 0, 1);
    const u = run.x + run.dx * t,
      v = run.y + run.dy * t,
      w = run.z + run.dz * t;
    const d = (x - u) ** 2 + (z - w) ** 2;
    if (d < 0.57 ** 2 && v > 0.061) edge = true;
    if (d < best) {
      best = d;
      height = v;
      targetX = u;
      targetZ = w;
    }
  }
  return { x: targetX, z: targetZ, height, best, edge };
}

// Aim half a deck-width ahead. At a bend this follows the continuation,
// and at the junction the stick can pick either branch. Leave enough
// lateral control to approach a rail, and never pull against a reversal.
function bridgeStride(p: Location, dx: number, dz: number) {
  const length = Math.hypot(dx, dz);
  const ahead = 0.42 / length;
  const target = project(p.x + dx * ahead, p.z + dz * ahead);
  const tx = target.x - p.x,
    tz = target.z - p.z;
  const norm = Math.hypot(tx, tz);
  if (norm < 0.01 || tx * dx + tz * dz <= 0) return { x: dx, z: dz };
  const weight = 0.86;
  return {
    x: tx * ((weight * length) / norm) + dx * (1 - weight),
    z: tz * ((weight * length) / norm) + dz * (1 - weight),
  };
}

export function outdoors(root?: T.Group) {
  const ground = (x: number, z: number) => {
    const { height, best, edge } = project(x, z);
    if (best < 0.264 ** 2) return height;
    if (edge) return -1;
    return Math.hypot(x, z) < 7.55 || (Math.abs(x) < 1.2 && z > 6 && z < 8.13) ? 0 : -1;
  };
  return new Floor(
    11.5,
    0.06,
    ground,
    root,
    { x: deck.junction[0], z: deck.junction[2] },
    0.69,
    0.127,
    bridgeStride,
  );
}
export function indoor(root: T.Scene, room: RoomPlan) {
  const { width, depth } = room;
  const start = { x: -width / 2 + 0.69, z: depth / 2 - 1.347 };
  const floor = new Floor(
    Math.max(width, depth) / 2,
    0.06,
    (x, z) => (Math.abs(x) < width / 2 - 0.33 && Math.abs(z) < depth / 2 - 0.33 ? 0 : -1),
    root,
    start,
    1.48,
    0.2,
  );
  return { floor, start: floor.snap(start) };
}
export function observatory() {
  return new Floor(
    4.7,
    0.06,
    (x, z) => (Math.abs(Math.hypot(x, z) - 3.325) < 1.075 ? 0 : -1),
    undefined,
    { x: 0, z: 4.1 },
    1.35,
    0,
  );
}
