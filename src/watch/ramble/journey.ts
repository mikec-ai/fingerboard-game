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

type Waypoint = Location & { limit: number };

// v² = u² + 2as. Keep one unit of acceleration in reserve for a turn
// that starts between two simulation steps.
const acceleration = 7;
const brakingSpeed = (from: Location, to: Waypoint) =>
  Math.sqrt(to.limit ** 2 + 2 * (acceleration - 1) * distance(from, to));

// Position belongs to the visitor. A walk requested on the chart is a
// sequence of real steps through this same space. Either thumb can take over.
export class Walker {
  floor: Floor;
  pos: Location;
  pitch: number;
  yaw: number;
  private height: number;
  private route: Waypoint[] = [];
  private speed = 0;
  private yawRate = 0;
  private pitchRate = 0;
  private arrival?: Stop;
  private total = 0;
  private remaining = 0;
  private gait = 0;
  private bob = 0;
  constructor(floor: Floor, at: Location, aim: Location, pitch = 0) {
    this.floor = floor;
    this.pos = floor.snap(at);
    this.height = floor.elevation(this.pos);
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
      this.route.push({ ...next, limit: 0 });
      this.total += length;
      last = next;
    }
    // Brake before a sharp bend. Each waypoint stores the fastest safe
    // speed through that point, accounting for tighter turns that follow.
    for (let i = this.route.length - 2; i >= 0; i--) {
      const a = this.route[i - 1] ?? this.pos,
        b = this.route[i],
        c = this.route[i + 1];
      const turn = Math.max(0.001, Math.abs(angle(yawTo(a, b), yawTo(b, c))));
      const radius = (distance(b, c) + distance(a, b)) / (2 * turn);
      // Limit centripetal acceleration on curves and the instantaneous
      // change in velocity at a corner too tight to round.
      b.limit = Math.min(Math.sqrt(acceleration * radius), brakingSpeed(b, c), 0.4 / turn);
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
    this.yawRate = this.pitchRate = this.speed = 0;
  }
  look(dx: number, dy: number) {
    if (this.moving) this.cancel();
    this.yaw += dx;
    this.pitch = T.MathUtils.clamp(this.pitch + dy, -1.33, 1.31);
  }
  private guide(h: number, speed: number, reduced: boolean) {
    const p = this.pos;
    const goal = this.arrival;
    const walking = this.route.length > 0;
    const aim = walking ? this.ahead(0.88) : goal!.aim;
    let turn = distance(p, aim) > 0.0001 ? angle(this.yaw, yawTo(p, aim)) : 0;
    let aligned = T.MathUtils.clamp(Math.cos(turn) * 1.5, 0, 1);
    // Turn towards the point of interest as we slow down at its feet.
    let pitch = !goal ? this.pitch : walking ? (this.floor.level(p) > 0.01 ? -0.27 : -0.105) : goal.pitch;
    if (walking && goal && this.remaining < 0.74) {
      const blend = 1 - T.MathUtils.smoothstep(this.remaining, 0, 0.74);
      const correction = angle(this.yaw + turn, yawTo(goal, goal.aim));
      turn = angle(0, turn + correction * blend);
      // Allow the final step to be sideways or backwards while turning.
      aligned = Math.max(aligned, blend);
      pitch += (goal.pitch - pitch) * blend;
    }
    // Limit angular acceleration as well as speed, including on arrival
    // and when the next segment of a walk doubles back.
    const rate = reduced ? 1.16 : 1.92;
    const steer = (error: number, velocity: number, scale: number) => {
      const target = bounded(error * 5.2, rate * scale);
      return velocity + bounded(target - velocity, h * 11 * scale);
    };
    this.yawRate = steer(turn, this.yawRate, 1);
    this.pitchRate = steer(pitch - this.pitch, this.pitchRate, 0.5);
    this.yaw += this.yawRate * h;
    this.pitch += this.pitchRate * h;
    if (!walking) {
      if (
        Math.abs(turn) < 0.012 &&
        Math.abs(pitch - this.pitch) < 0.012 &&
        Math.abs(this.yawRate) < 0.07 &&
        Math.abs(this.pitchRate) < 0.07
      )
        this.cancel();
      return;
    }
    const desired = Math.min(speed * 1.18 * aligned, brakingSpeed(p, this.route[0]));
    this.speed += bounded(desired - this.speed, acceleration * h);
    let stride = h * this.speed;
    while (stride > 0 && this.route.length) {
      const next = this.route[0],
        length = distance(p, next);
      const travel = Math.min(length, stride);
      this.remaining = Math.max(0, this.remaining - travel);
      if (length <= stride) {
        p.x = next.x;
        p.z = next.z;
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
    const elapsed = T.MathUtils.clamp(dt, 0, 0.1);
    if (!elapsed) return;
    const steps = Math.ceil(elapsed * 120);
    const h = elapsed / steps;
    const speed = indoors ? 2.08 : 1.82;
    const p = this.pos;
    if ((forward || right) && this.moving) this.cancel();
    const bobEase = 1 - Math.exp(-h * 6),
      heightEase = 1 - Math.exp(-h * 15);
    // Keep the same braking distance, slope response and turn-in on a
    // missed frame as on a 120 Hz screen. A released thumb stops now.
    for (let i = 0; i < steps; i++) {
      const x = p.x,
        z = p.z;
      if (forward || right) {
        const s = Math.sin(this.yaw),
          c = Math.cos(this.yaw);
        this.speed = Math.min(speed, Math.max(this.speed, speed * 0.55) + h * 11);
        const stride = this.speed * h;
        this.floor.move(p, (s * forward + c * right) * stride, (-c * forward + s * right) * stride);
      } else if (this.moving) this.guide(h, speed, reduced);
      else this.speed = 0;
      const stride = Math.hypot(p.x - x, p.z - z);
      this.gait += stride * (indoors ? 7.5 : 9);
      this.bob += (Math.min(1, stride / (h * speed)) - this.bob) * bobEase;
      this.height += (this.floor.elevation(p) - this.height) * heightEase;
    }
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
