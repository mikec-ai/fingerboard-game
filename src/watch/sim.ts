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
  private leg = 0;
  private departure = 0;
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
      this.leg = 0;
      this.departure = Math.floor(now);
      this.destination = next.place;
      this.walking = true;
      this.activity = next.place === this.home ? 'Walking home' : 'Walking to ' + places[next.place];
    }
    if (!this.walking) return;
    while (this.leg + 1 < this.path.length) {
      const a = this.path[this.leg];
      const b = this.path[this.leg + 1];
      const duration = Math.hypot(b[0] - a[0], b[1] - a[1]) / this.pace;
      const fraction = duration ? (now - this.departure) / duration : 1;
      if (fraction < 1) {
        this.x = a[0] + (b[0] - a[0]) * fraction;
        this.z = a[1] + (b[1] - a[1]) * fraction;
        return;
      }
      this.departure += duration;
      this.leg++;
    }
    [this.x, this.z] = this.stop;
    if (!Number.isInteger(now)) return;
    this.walking = false;
    this.activity = this.current!.activity;
    return this.current!.onArrival;
  }
}

export class Village {
  minutes = 0;
  people: Resident[];
  events: string[] = [];
  readonly stock: Record<string, number>;
  private readonly plan: SocietyPlan;

  constructor(plan: SocietyPlan = hourvaleSociety) {
    this.plan = plan;
    this.people = plan.residents.map((profile) => new Resident(profile, plan));
    this.stock = { ...plan.stock };
    this.tick();
    this.advance(plan.startMinute);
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
  }
}
