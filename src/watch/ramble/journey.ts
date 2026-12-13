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
  add('square', 'Town square', { x: 0.23, z: -0.93 }, 0.26);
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
const angle = (a: number, b: number) => Math.atan2(Math.sin(b - a), Math.cos(b - a));
const bounded = (change: number, limit: number) => T.MathUtils.clamp(change, -limit, limit);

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
  private total = 0;
  private remaining = 0;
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
    return this.route.length > 0 || !!this.arrival;
  }
  get target() {
    return this.arrival?.name;
  }
  get metres() {
    return this.remaining;
  }
  get progress() {
    return this.total ? 1 - this.remaining / this.total : 1;
  }
  // Sample by walking distance so a bend made of several short grid
  // segments does not force the camera to point at each one in turn.
  ahead(metres: number): Location {
    let start = this.pos;
    for (const end of this.route) {
      const length = distance(start, end);
      if (length > metres) {
        const t = metres / length;
        return { x: start.x + (end.x - start.x) * t, z: start.z + (end.z - start.z) * t };
      }
      metres -= length;
      start = end;
    }
    return start;
  }
  go(p: Location, stop?: Stop) {
    this.cancel();
    let last = this.pos;
    for (const next of this.floor.route(this.pos, p)) {
      const length = distance(next, last);
      if (length < 1e-6) continue;
      this.route.push(next);
      this.total += length;
      last = next;
    }
    this.remaining = this.total;
    // Same-place taps and a second choice of an already-framed stop
    // have no heading of their own. Avoid even a one-frame Stop flash.
    if (this.total < 0.055) {
      this.route.length = 0;
      this.total = this.remaining = 0;
      if (
        !stop ||
        (Math.abs(angle(this.yaw, yawTo(this.pos, stop.aim))) < 0.012 &&
          Math.abs(this.pitch - stop.pitch) < 0.012)
      )
        return;
    }
    this.arrival = stop;
  }
  cancel() {
    this.route.length = 0;
    this.total = this.remaining = 0;
    this.arrival = undefined;
  }
  look(dx: number, dy: number) {
    this.cancel();
    this.yaw += dx;
    this.pitch = T.MathUtils.clamp(this.pitch + dy, -1.33, 1.31);
  }
  private guide(h: number, speed: number, reduced: boolean) {
    const p = this.pos;
    const goal = this.arrival;
    const walking = this.route.length > 0;
    const aim = walking ? this.ahead(0.88) : goal!.aim;
    const turn = distance(p, aim) > 0.0001 ? angle(this.yaw, yawTo(p, aim)) : 0;
    // One turn budget per rendered frame, including the frame of arrival.
    // Finish the turn before exposing the action at a named destination.
    const rate = reduced ? 1.16 : 1.92;
    const ease = 1 - Math.exp(-h * 6.5);
    this.yaw += bounded(turn * ease, rate * h);
    // A tap on nearby paving is a short step. Keep the chosen head tilt.
    const pitch = !goal ? this.pitch : walking ? (this.floor.level(p) > 0.01 ? -0.27 : -0.105) : goal.pitch;
    this.pitch += bounded((pitch - this.pitch) * ease, rate * h * 0.5);
    if (!walking) {
      if (Math.abs(turn) < 0.012 && Math.abs(pitch - this.pitch) < 0.012) this.cancel();
      return;
    }
    // Ease into the final stop. Face large reversals before striding.
    const aligned = T.MathUtils.clamp(Math.cos(turn) * 1.5, 0, 1);
    const approach = T.MathUtils.clamp(this.remaining / 0.72, 0.28, 1);
    let stride = h * speed * 1.18 * aligned * approach;
    while (stride > 0 && this.route.length) {
      const next = this.route[0],
        length = distance(p, next);
      const travel = Math.min(length, stride);
      this.remaining = Math.max(0, this.remaining - travel);
      if (length <= stride) {
        Object.assign(p, next);
        this.route.shift();
        stride -= length;
      } else {
        p.x += ((next.x - p.x) * stride) / length;
        p.z += ((next.z - p.z) * stride) / length;
        break;
      }
    }
  }
  advance(dt: number, forward: number, right: number, reduced = false, indoors = false) {
    const p = this.pos,
      h = Math.min(0.1, dt),
      speed = indoors ? 2.08 : 1.82;
    const start = { ...p };
    if (forward || right) {
      this.cancel();
      const s = Math.sin(this.yaw),
        c = Math.cos(this.yaw);
      this.floor.move(p, (s * forward + c * right) * speed * h, (-c * forward + s * right) * speed * h);
    } else if (this.moving) this.guide(h, speed, reduced);
    const blend = 1 - Math.exp(-h * 6);
    const stride = distance(p, start);
    this.gait += stride * (indoors ? 7.5 : 9);
    this.bob += (Math.min(1, stride / Math.max(h * speed, 0.001)) - this.bob) * blend;
    this.height += (this.floor.level(p) - this.height) * (1 - Math.exp(-h * 19));
  }
  camera(camera: T.PerspectiveCamera, eye: number, reduced = false) {
    const { x, z } = this.pos;
    const bob = reduced ? 0 : this.bob * 0.005 * Math.sin(this.gait);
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
