import { hourvaleSociety } from './world/society.ts';

export type Point = readonly [number, number];
export interface StreetGraph {
  readonly nodes: Readonly<Record<string, Point>>;
  readonly edges: readonly (readonly [string, string])[];
}

export type Arrival = (village: Village, person: Resident) => void;
export interface Errand {
  readonly minute: number;
  readonly place: string;
  readonly activity: string;
  readonly onArrival?: Arrival;
}

export interface ResidentPlan {
  readonly name: string;
  readonly job: string;
  readonly story: string;
  readonly home: string;
  readonly doorstep?: Point;
  readonly pace: number;
  readonly activity: string;
  /** Daily departures in chronological order. Leave enough time between stops to arrive. */
  readonly routine: readonly Errand[];
}

/** Shared immutable definitions. Callbacks change only their village instance. */
export interface SocietyPlan {
  readonly graph: StreetGraph;
  readonly places: Readonly<Record<string, string>>;
  readonly stops?: Readonly<Record<string, readonly Point[]>>;
  readonly entrances?: Readonly<Record<string, Point>>;
  readonly residents: readonly ResidentPlan[];
  readonly startMinute: number;
  readonly eventLimit?: number;
  readonly stock?: Readonly<Record<string, number>>;
  readonly onMinute?: (village: Village, minuteOfDay: number) => void;
}

const DAY = 1440;
const clock = (minute: number) => {
  const hour = Math.floor(minute / 60) % 24;
  return [hour, Math.floor(minute % 60)].map((n) => String(n).padStart(2, '0')).join(':');
};

// Each immutable graph owns its route cache. A different world can reuse
// street names without inheriting this world's shortest paths.
type Route = (start: string, end: string) => readonly string[];
const routeCaches = new WeakMap<StreetGraph, Route>();

function routesFor(graph: StreetGraph): Route {
  const cached = routeCaches.get(graph);
  if (cached) return cached;
  const { nodes, edges } = graph;
  function distance(a: string, b: string) {
    return Math.hypot(nodes[a][0] - nodes[b][0], nodes[a][1] - nodes[b][1]);
  }

  const streets = new Map<string, string[]>();
  for (const key of Object.keys(nodes)) streets.set(key, []);
  for (const [a, b] of edges) {
    streets.get(a)!.push(b);
    streets.get(b)!.push(a);
  }

  const routes = new Map<string, string[]>();
  function route(start: string, end: string) {
    const key = JSON.stringify([start, end]);
    const saved = routes.get(key);
    if (saved) return saved;
    const costs = new Map([[start, 0]]);
    const previous = new Map<string, string>();
    const open = new Set([start]);
    while (open.size) {
      let current = start;
      let lowest = Infinity;
      for (const entry of open) {
        if (costs.get(entry)! < lowest) {
          lowest = costs.get(entry)!;
          current = entry;
        }
      }
      if (current === end) break;
      open.delete(current);
      for (const next of streets.get(current)!) {
        const candidate = lowest + distance(current, next);
        if (candidate >= (costs.get(next) ?? Infinity)) continue;
        previous.set(next, current);
        costs.set(next, candidate);
        open.add(next);
      }
    }
    const path = [end];
    while (path[0] !== start) {
      const parent = previous.get(path[0]);
      if (!parent) throw new Error('Unreachable village stop: ' + end);
      path.unshift(parent);
    }
    routes.set(key, path);
    return path;
  }
  routeCaches.set(graph, route);
  return route;
}

export class Resident {
  readonly name: string;
  readonly job: string;
  readonly story: string;
  readonly home: string;
  private readonly plan: readonly Errand[];
  private readonly pace: number;
  private readonly doorstep: Point;
  private stop: Point;
  private cursor = 0;
  private path: Point[];
  private pathStart = 0;
  private current?: Errand;
  destination: string;
  activity: string;
  walking = false;
  delivered = 0;
  x: number;
  z: number;

  private readonly society: SocietyPlan;
  private readonly route: Route;

  constructor(profile: ResidentPlan, society: SocietyPlan) {
    this.society = society;
    this.route = routesFor(society.graph);
    this.name = profile.name;
    this.job = profile.job;
    this.home = profile.home;
    this.story = profile.story;
    this.activity = profile.activity;
    this.pace = profile.pace;
    this.plan = profile.routine;
    this.doorstep = profile.doorstep ?? society.graph.nodes[this.home];
    this.destination = this.home;
    this.stop = this.doorstep;
    this.path = [this.stop];
    [this.x, this.z] = this.stop;
  }

  get next() {
    const errand = this.plan[this.cursor];
    if (!errand) return '';
    return clock(errand.minute) + ' · ' + (this.society.places[errand.place] ?? 'home');
  }

  // A read-only sample lets a walker anticipate a pass without consuming
  // any of the journey or firing an arrival at the look-ahead time.
  sample(at: number) {
    let departure = this.pathStart;
    for (let i = 1; i < this.path.length; ++i) {
      const [x, z] = this.path[i - 1],
        [u, v] = this.path[i];
      const duration = Math.hypot(u - x, v - z) / this.pace;
      const fraction = duration ? Math.max(0, at - departure) / duration : 1;
      if (fraction < 1)
        return {
          x: x + (u - x) * fraction,
          z: z + (v - z) * fraction,
          vx: at < this.pathStart ? 0 : (u - x) / duration,
          vz: at < this.pathStart ? 0 : (v - z) / duration,
          arrived: false,
        };
      departure += duration;
    }
    return { x: this.stop[0], z: this.stop[1], vx: 0, vz: 0, arrived: true };
  }

  update(now: number, people: Resident[]): Arrival | undefined {
    const next = this.plan[this.cursor];
    if (!this.walking && now % DAY === next?.minute) {
      this.current = next;
      this.cursor = (this.cursor + 1) % this.plan.length;
      const { graph, stops, entrances, places } = this.society;
      const spots = stops?.[next.place] ?? [graph.nodes[next.place]];
      const target =
        next.place === this.home
          ? this.doorstep
          : spots.find((spot) => !people.some((person) => person !== this && person.stop === spot));
      if (!target) throw new Error('No standing room at ' + next.place);
      const via = this.route(this.destination, next.place).map((key) => entrances?.[key] ?? graph.nodes[key]);
      this.path = [this.stop, ...via, target];
      this.stop = target;
      this.pathStart = Math.floor(now);
      this.destination = next.place;
      this.walking = true;
      this.activity = next.place === this.home ? 'Walking home' : 'Walking to ' + places[next.place];
    }
    if (!this.walking) return;
    const position = this.sample(now);
    this.x = position.x;
    this.z = position.z;
    if (!position.arrived || !Number.isInteger(now)) return;
    this.walking = false;
    this.activity = this.current!.activity;
    return this.current!.onArrival;
  }
}

// Visible positions are a projection of the schedule. A sidestep must never
// delay an arrival, consume inventory twice or become part of the next route.
function pedestrian(person: Resident) {
  return {
    name: person.name,
    job: person.job,
    home: person.home,
    get activity() {
      return person.activity;
    },
    get destination() {
      return person.destination;
    },
    get walking() {
      return person.walking;
    },
    x: person.x,
    z: person.z,
  };
}
type Pedestrian = ReturnType<typeof pedestrian>;

// Walkers anticipate a pass along their shared perpendicular. Sample on the
// village clock, not the display clock. This makes the path stable through
// a junction and gives the same frame on a seek as on a continuous walk.
function separate(a: Pedestrian, b: Pedestrian, x: number, z: number) {
  const share = a.walking && b.walking ? 0.5 : a.walking ? 1 : 0;
  a.x += x * share;
  a.z += z * share;
  b.x -= x * (1 - share);
  b.z -= z * (1 - share);
}

const clearance = 0.145;
function placeWalkers(people: Resident[], visible: Pedestrian[], now: number) {
  const dt = 0.125,
    center = Math.floor(now / dt);
  for (let i = 0; i < people.length; ++i) {
    visible[i].x = people[i].x;
    visible[i].z = people[i].z;
  }
  for (let i = 0; i < people.length; ++i) {
    const a = people[i];
    if (a.activity === 'Sleeping') continue;
    for (let j = 0; j < i; ++j) {
      const b = people[j];
      if ((!a.walking && !b.walking) || b.activity === 'Sleeping') continue;
      if ((a.x - b.x) ** 2 + (a.z - b.z) ** 2 > 1) continue;
      let x = 0,
        z = 0,
        total = 0;
      for (let k = center - 3; k <= center + 4; k++) {
        const t = k * dt;
        const weight = (1 - ((now - t) / 0.5) ** 2) ** 2;
        total += weight;
        const u = a.sample(t),
          v = b.sample(t);
        const dx = u.x - v.x,
          dz = u.z - v.z;
        if (dx * dx + dz * dz > 0.45 ** 2) continue;
        const vx = u.vx - v.vx,
          vz = u.vz - v.vz;
        const speed = Math.hypot(vx, vz);
        if (speed < 0.0001) continue;
        const lateral = (dx * vz - dz * vx) / speed;
        const side = lateral < -0.015 ? -1 : 1;
        const approach = (dx * vx + dz * vz) / speed;
        const space = Math.max(0, 0.2 - side * lateral) * side;
        const push = (space * weight * Math.max(0, 1 - (approach / 0.45) ** 2) ** 2) / speed;
        x += vz * push;
        z -= vx * push;
      }
      separate(visible[i], visible[j], x / total, z / total);
    }
  }
  // Resolve any remaining overlap in a crowd, keeping stationary feet fixed.
  for (let pass = 0; pass < 4; pass++) {
    let touched = false;
    for (let i = 0; i < visible.length; ++i) {
      const a = visible[i];
      if (people[i].activity === 'Sleeping') continue;
      for (let j = 0; j < i; ++j) {
        const b = visible[j];
        const dx = a.x - b.x,
          dz = a.z - b.z;
        if (
          dx * dx + dz * dz >= clearance ** 2 ||
          people[j].activity === 'Sleeping' ||
          (!a.walking && !b.walking)
        )
          continue;
        const distance = Math.hypot(dx, dz);
        const x = distance ? dx * (clearance / distance - 1) : clearance;
        const z = distance ? dz * (clearance / distance - 1) : 0;
        separate(a, b, x, z);
        touched = true;
      }
    }
    if (!touched) break;
  }
}

export class Village {
  minutes = 0;
  people: Resident[];
  readonly pedestrians: Pedestrian[];
  events: string[] = [];
  readonly stock: Record<string, number>;
  private readonly plan: SocietyPlan;

  constructor(plan: SocietyPlan = hourvaleSociety) {
    this.plan = plan;
    this.people = plan.residents.map((profile) => new Resident(profile, plan));
    this.pedestrians = this.people.map(pedestrian);
    this.stock = { ...plan.stock };
    this.tick();
    if (plan.startMinute > 0) this.advance(plan.startMinute);
    else placeWalkers(this.people, this.pedestrians, this.minutes);
  }

  // Compatibility with the original HUD and inspection API.
  get bread() {
    return this.stock.bread ?? 0;
  }
  set bread(value: number) {
    this.stock.bread = value;
  }
  get grain() {
    return this.stock.grain ?? 0;
  }
  set grain(value: number) {
    this.stock.grain = value;
  }
  get flour() {
    return this.stock.flour ?? 0;
  }
  set flour(value: number) {
    this.stock.flour = value;
  }

  get day() {
    return Math.floor(this.minutes / DAY) + 1;
  }

  note(message: string) {
    this.events.unshift(clock(this.minutes) + ' · ' + message);
    this.events.length = Math.min(this.events.length, this.plan.eventLimit ?? 12);
  }

  private tick() {
    for (const person of this.people) {
      const onArrival = person.update(this.minutes, this.people);
      onArrival?.(this, person);
    }
    if (Number.isInteger(this.minutes)) this.plan.onMinute?.(this, this.minutes % DAY);
  }

  advance(minutes: number) {
    if (!Number.isFinite(minutes) || minutes <= 0) return;
    const sum = this.minutes + minutes;
    const end = Math.abs(sum - Math.round(sum)) < 1e-9 ? Math.round(sum) : sum;
    // Settle arrivals at minute boundaries so stock and event order are
    // independent of how often the caller samples interpolated positions.
    while (this.minutes < end) {
      this.minutes = Math.min(end, Math.floor(this.minutes) + 1);
      this.tick();
    }
    placeWalkers(this.people, this.pedestrians, this.minutes);
  }
}
