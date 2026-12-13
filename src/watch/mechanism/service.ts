import { duty, onShift, type Department } from '../world/duties.ts';
import type { Resident } from '../sim.ts';

export type Power = { wind: number; winding: number; reserve: number };
export function mainspring(): Power {
  return { wind: 0, winding: 0, reserve: 72 };
}

// The five crews supply winding effort or reduce losses. Energy is measured
// in ratchet clicks. There is no failure timer. A slipping clutch protects
// the full spring and the low reserve stays available through the night.
export function service(people: readonly Resident[], nested: boolean, power: Power) {
  const roster = people.map((p, i) => duty(p.name, i, nested));
  const active: Record<Department, number> = { spring: 0, gears: 0, balance: 0, dial: 0, chime: 0 };
  const size = { ...active };
  for (const post of roster) size[post.section]++;
  function working(i: number) {
    const p = people[i];
    return !p.walking && onShift(p);
  }
  function keeper(section: Department) {
    const current = roster.findIndex((d, i) => d.section === section && working(i));
    return current < 0 ? roster.findIndex((d) => d.section === section) : current;
  }
  function advance(seconds: number) {
    if (seconds <= 0) return;
    active.spring = active.gears = active.balance = active.dial = active.chime = 0;
    roster.forEach((d, i) => {
      if (working(i)) active[d.section] += 1 / size[d.section];
    });
    const assist = Math.min(power.winding, seconds * 5);
    power.winding -= assist;
    // The winding crew picks up the pace at low reserve. Apply the
    // same extra turns to the visible ratchet and the energy ledger.
    const effort = active.spring * 0.36 * (1 + 2 * (1 - power.reserve / 100));
    const service = active.gears + active.balance + active.dial + active.chime;
    const friction = 0.25 - 0.032 * service;
    power.wind += assist + effort * seconds;
    power.reserve = Math.max(0, Math.min(100, power.reserve + assist + (effort - friction) * seconds * 0.1));
  }
  function wind() {
    power.winding = Math.min(12, power.winding + 4);
  }
  return { roster, working, keeper, advance, wind, power };
}
