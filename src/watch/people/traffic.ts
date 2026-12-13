import { onShift, type Duty } from '../world/duties.ts';
import type { Village } from '../sim.ts';

// Adults are about 0.4 scene units tall. With the watch's 0.69–0.81
// units per minute schedules this gives 0.69–0.81 body lengths per second.
export const minutesPerSecond = 0.4;
export const briskPace = 0.375;
type Pedestrian = Village['pedestrians'][number];

function player(source: Pedestrian, duty?: Duty) {
  return {
    ...source,
    tool: duty?.tool,
    section: duty?.section,
    get carrying() {
      return onShift(source);
    },
    get activity() {
      return source.activity;
    },
    get destination() {
      return source.destination;
    },
    yaw: undefined as number | undefined,
    velocity: 0,
    previousX: source.x,
    previousZ: source.z,
    sleeping: source.activity === 'Sleeping',
    elapsed: 0,
    at: source.destination,
  };
}

// Local footwork is separate from the settlement clock. At a work stop a
// worker steps up to a colleague, looks over the work, and steps back. Only
// one of a neighbouring pair approaches. Keep doorsteps and narrow bridges
// clear. The destination, arrival callback and inventory never move with it.
function partner(crowd: readonly Pedestrian[], index: number) {
  const p = crowd[index];
  let best = 1.62 ** 2,
    nearest = -1;
  for (let i = 0; i < crowd.length; i++) {
    const other = crowd[i];
    if (i === index || other.walking || other.destination !== p.destination || other.activity === 'Sleeping')
      continue;
    const d = (other.x - p.x) ** 2 + (other.z - p.z) ** 2;
    if (d < best) {
      best = d;
      nearest = i;
    }
  }
  return nearest;
}
const ease = (value: number) => (value <= 0 ? 0 : value >= 1 ? 1 : value * value * (3 - 2 * value));

export function traffic(crowd: readonly Pedestrian[], roster?: readonly Duty[]) {
  const actors = crowd.map((person, i) => player(person, roster?.[i]));
  function advance(dt: number) {
    if (dt <= 0) return;
    for (let i = 0; i < actors.length; i++) {
      const actor = actors[i],
        source = crowd[i];
      const sleeping = source.activity === 'Sleeping';
      let x = source.x,
        z = source.z;
      if (sleeping || actor.sleeping) {
        actor.x = x;
        actor.z = z;
        actor.velocity = 0;
        actor.sleeping = sleeping;
      }
      actor.previousX = actor.x;
      actor.previousZ = actor.z;
      if (source.walking || actor.at !== source.destination) {
        actor.at = source.destination;
        actor.elapsed = 0;
      } else if (!sleeping) actor.elapsed += dt;

      if (actor.elapsed > 0 && source.home !== source.destination) {
        const j = partner(crowd, i);
        if (j !== -1) {
          const dx = crowd[j].x - x,
            dz = crowd[j].z - z;
          const distance = Math.hypot(dx, dz);
          const cycle = 14 + ((i * 7) % 9);
          const t = (actor.elapsed + i * 5.43) % cycle;
          const greeting = ease((t - 1) / 1.9) * ease((9 - t) / 1.9) * ease(actor.elapsed / 2);
          if (greeting > 0.15) actor.yaw = Math.atan2(dx, dz);
          const gap = partner(crowd, j) === i && j < i ? 0 : Math.max(0, distance - 0.32);
          const closer = (greeting * Math.min(0.33, gap)) / Math.max(0.02, distance);
          x += dx * closer;
          z += dz * closer;
        }
      }

      const dx = x - actor.x,
        dz = z - actor.z;
      const distance = Math.hypot(dx, dz);
      // Cap the visible length of a step even if several route nodes,
      // separation impulses or a tight corner coincide in a single frame.
      const top = source.walking ? briskPace : 0.295;
      const goal = Math.min(top, distance / dt);
      actor.velocity = Math.min(goal, actor.velocity + dt * 1.25);
      const step = Math.min(distance, actor.velocity * dt);
      if (step > 1e-8) {
        actor.x += (dx * step) / distance;
        actor.z += (dz * step) / distance;
      }
    }
    // A short chat can put someone in the way of a passing worker.
    // Resolve the pair against both walkers' travel budgets. The clock
    // can cross several increments per frame in explicit time lapse.
    const maximum = briskPace * dt;
    for (let pass = 0; pass < 6; pass++) {
      let adjusted = false;
      for (let i = 0; i < actors.length; ++i) {
        const a = actors[i];
        if (a.sleeping) continue;
        for (let j = 0; j < i; j++) {
          const b = actors[j];
          if (b.sleeping) continue;
          const dx = a.x - b.x,
            dz = a.z - b.z;
          const d2 = dx * dx + dz * dz;
          if (d2 >= 0.148 ** 2) continue;
          const d = Math.sqrt(d2);
          const push = 0.5 * (0.148 - d);
          const x = d ? (dx * push) / d : push,
            z = d ? (dz * push) / d : 0;
          a.x += x;
          a.z += z;
          b.x -= x;
          b.z -= z;
          adjusted = true;
        }
      }
      if (!adjusted) break;
      for (const p of actors) {
        const dx = p.x - p.previousX,
          dz = p.z - p.previousZ;
        const length = Math.hypot(dx, dz);
        if (length > maximum) {
          p.x = p.previousX + (dx * maximum) / length;
          p.z = p.previousZ + (dz * maximum) / length;
        }
      }
    }
    for (const p of actors) {
      const dx = p.x - p.previousX,
        dz = p.z - p.previousZ;
      p.walking = dx * dx + dz * dz > (0.036 * dt) ** 2;
      if (p.walking) p.yaw = Math.atan2(dx, dz);
    }
  }
  return { actors, advance };
}
