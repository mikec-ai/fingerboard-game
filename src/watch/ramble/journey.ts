import * as T from 'three';
import { doorOffset } from '../houses.ts';
import { nodes } from '../map.ts';
import { deck } from './path.ts';
import { distance, type Location, type Floor } from './floor.ts';
import { balanceMount, shaft } from '../world/instrument.ts';
import type { WorldPlan, Lookout } from '../world/blueprint.ts';

export type Job = 'spring' | 'balance' | 'ruby';
export type Stop = Location & { id: string; name: string; aim: Location; pitch: number; door?: Lookout };
export const jobs: Job[] = ['spring', 'balance', 'ruby'];
export const ready = (found: Set<string>) => jobs.every((id) => found.has(id));
export const bellIds = Array.from({ length: 13 }, (_, i) => 'bell-' + i);
export const key = 'hourvale/thirteen-1';
export function progress(stops: Stop[]) {
  try {
    const ids: unknown = JSON.parse(localStorage.getItem(key) ?? '[]');
    if (Array.isArray(ids)) {
      const found = new Set(stops.filter((stop) => ids.includes(stop.id)).map((stop) => stop.id));
      if (ready(found) && found.has('dial')) {
        for (const id of bellIds) if (ids.includes(id)) found.add(id);
      }
      return found;
    }
  } catch {
    /* Continue in memory when storage is blocked. */
  }
  return new Set<string>();
}
export function save(found: Set<string>) {
  try {
    localStorage.setItem(key, JSON.stringify([...found]));
  } catch {
    /* private browsing */
  }
}

export function destinations(world: WorldPlan, floor: Floor) {
  const stops: Stop[] = [];
  function add(id: string, name: string, aim: Location, pitch = 0, door?: Lookout, approach?: Location) {
    const [x, z] = deck[id] ? [deck[id][0], deck[id][2]] : nodes[id];
    stops.push({ id, name, ...floor.snap(approach ?? { x, z }), aim, pitch, door });
  }
  add('spring', 'Mainspring', shaft(world.movement, 'spring'), -0.47);
  add('balance', 'Balance', balanceMount(world.movement), -0.65);
  add('ruby', 'Ruby keeper', shaft(world.movement, 'gears'), -0.53);
  add('dial', 'Thirteenth hour', shaft(world.movement, 'dial'), -0.57);
  add('junction', 'Service bridge', { x: 0, z: 0 }, -0.135);
  add('station', 'Station', { x: -3, z: 9 }, -0.08);
  add('square', 'Market square', { x: 0.23, z: -0.93 }, 0.26);
  add('garden', 'The orrery', { x: 4.66, z: 1.33 }, 0.48);
  add('mill', 'Mill hill', { x: -4.64, z: -2.66 }, 0.37);
  for (const {
    id,
    interior,
    pose: [x, z, angle],
    scale,
    style,
  } of world.buildings) {
    const door = world.lookouts.find((v) => v.id === interior);
    if (!door?.room) continue;
    // Use the actual door, including the side of the facade where it hangs.
    const face = (across: number, out: number) => ({
      x: x + scale * (across * Math.cos(angle) + out * Math.sin(angle)),
      z: z + scale * (out * Math.cos(angle) - across * Math.sin(angle)),
    });
    const offset = doorOffset(style);
    const aim = face(offset, 0.6),
      approach = face(offset * 0.7, style === 0 ? 1.69 : 1.51);
    add(id, id === 'bakery' ? 'Bakery' : door.label, aim, -0.18, door, approach);
  }
  return stops;
}

const yawTo = (p: Location, aim: Location) => Math.atan2(aim.x - p.x, p.z - aim.z);
const mix = (a: number, b: number, t: number) => a + Math.atan2(Math.sin(b - a), Math.cos(b - a)) * t;

// Position belongs to the visitor. A walk requested on the chart is a
// sequence of real steps through this same space. Either thumb can take over.
export class Walker {
  floor: Floor;
  pos: Location;
  pitch: number;
  yaw: number;
  private height: number;
  private route: Location[] = [];
  private arrival?: Stop;
  private settle = 0;
  private gait = 0;
  private bob = 0;
  constructor(floor: Floor, at: Location, aim: Location, pitch = 0) {
    this.floor = floor;
    this.pos = floor.snap(at);
    this.height = floor.level(this.pos);
    this.yaw = yawTo(this.pos, aim);
    this.pitch = pitch;
  }
  get moving() {
    return this.route.length > 0;
  }
  get target() {
    return this.moving ? (this.arrival?.name ?? 'Walking') : undefined;
  }
  go(p: Location, stop?: Stop) {
    this.settle = 0;
    this.route = this.floor.route(this.pos, p);
    this.arrival = stop;
  }
  cancel() {
    this.route = [];
    this.settle = 0;
    this.arrival = undefined;
  }
  look(dx: number, dy: number) {
    this.cancel();
    this.yaw += dx;
    this.pitch = T.MathUtils.clamp(this.pitch + dy, -1.33, 1.31);
  }
  advance(dt: number, forward: number, right: number, reduced = false, indoors = false) {
    const p = this.pos,
      h = Math.min(0.12, dt),
      speed = indoors ? 2.08 : 1.82;
    const start = { ...p };
    const blend = 1 - Math.exp(-h * (reduced ? 3.2 : 5.25));
    if (forward || right) {
      this.cancel();
      const s = Math.sin(this.yaw),
        c = Math.cos(this.yaw);
      this.floor.move(p, (s * forward + c * right) * speed * h, (-c * forward + s * right) * speed * h);
    } else if (this.moving) {
      const q = this.route[0];
      const heading = yawTo(p, q);
      // Slow at a sharp turn so the view arrives before the next stride.
      const turn = Math.cos(heading - this.yaw);
      this.yaw = mix(this.yaw, heading, blend);
      const pitch = this.floor.level(p) > 0.01 ? -0.27 : -0.105;
      this.pitch += (pitch - this.pitch) * blend;
      let stride = h * speed * 1.4 * T.MathUtils.clamp(0.5 + turn, 0.17, 1);
      while (stride > 0 && this.route.length) {
        const goal = this.route[0],
          length = distance(p, goal);
        if (length <= stride) {
          Object.assign(p, goal);
          this.route.shift();
          stride -= length;
        } else {
          p.x += ((goal.x - p.x) * stride) / length;
          p.z += ((goal.z - p.z) * stride) / length;
          break;
        }
      }
      if (!this.moving && this.arrival) this.settle = reduced ? 1.65 : 1.25;
    }
    if (this.settle > 0 && this.arrival) {
      this.yaw = mix(this.yaw, yawTo(p, this.arrival.aim), blend);
      this.pitch += (this.arrival.pitch - this.pitch) * blend;
      this.settle -= h;
    }
    const stride = distance(p, start);
    this.gait += stride * (indoors ? 7.5 : 9);
    this.bob += (Math.min(1, stride / Math.max(h * speed, 0.001)) - this.bob) * blend;
    this.height += (this.floor.level(p) - this.height) * (1 - Math.exp(-h * 19));
  }
  camera(camera: T.PerspectiveCamera, eye: number, reduced = false) {
    const { x, z } = this.pos;
    const bob = reduced ? 0 : this.bob * 0.011 * Math.sin(this.gait);
    if (camera.view?.enabled) camera.clearViewOffset();
    camera.position.set(x, eye + this.height + bob, z);
    camera.rotation.set(this.pitch, -this.yaw, 0, 'YXZ');
    camera.fov = T.MathUtils.clamp(76 / Math.sqrt(camera.aspect), 60, 86);
    camera.near = 0.024;
    camera.far = 115;
    camera.focus = 3.75;
    camera.updateProjectionMatrix();
    camera.updateMatrixWorld();
  }
}
