import type { Stage } from '../scene.ts';
import type { WorldPlan, Lookout } from '../world/blueprint.ts';
import type { Village } from '../sim.ts';
import { instrument } from '../world/instrument.ts';
import type { Department } from '../world/duties.ts';

import { el, logRow } from '../ui.ts';
export function guide(
  world: WorldPlan,
  scene: Stage,
  sim: Village,
  track: (i: number) => void,
  visit: (place: Lookout) => void,
) {
  const { crew } = scene;
  let current: Department | undefined;
  let keeper = -1;
  const post = (part: Department) => world.lookouts.find((p) => p.id === part)!;
  const places = world.lookouts.filter((p) => instrument(p.id));
  el('keeper').onclick = () => {
    if (keeper >= 0) track(keeper);
  };
  function update() {
    if (!current) return;
    const who = crew.keeper(current);
    if (keeper !== who) {
      keeper = who;
      el('keeper').textContent = 'Meet ' + sim.people[who].name + '  ›';
    }
    if (current === 'spring') {
      const clicks = Math.round(crew.power.reserve);
      const label = (crew.power.winding > 0.015 ? 'Winding' : 'Wind') + ' · ' + clicks + '%';
      if (el('wind').textContent !== label) el('wind').textContent = label;
    }
  }
  function focus(place?: Lookout) {
    keeper = -1;
    current = instrument(place?.id) ? place.id : undefined;
    el('operation').hidden = !current;
    document.body.toggleAttribute('data-detail', !!current);
    if (!place || !current) return;
    el('purpose').textContent = place.description;
    el('wind').hidden = place.id !== 'spring';
    update();
  }
  function follow(i: number) {
    const item = crew.roster[i],
      p = sim.people[i];
    el('job').textContent = item?.title ?? 'Steam railway';
    el('story').textContent = item?.detail ?? 'Three carriages make a full turn along the rim of the watch.';
    const target = item && post(item.section);
    el('activity').onclick = target ? () => visit(target) : null;
    el('activity').textContent = target ? 'View ' + target.label + '  ›' : 'Circling ' + world.name;
    el('activity').toggleAttribute('disabled', !p);
  }
  function status(i: number) {
    const p = sim.people[i];
    el('upcoming').textContent = !p
      ? scene.extraStop
        ? 'Calling at ' + scene.extraStop
        : 'One lap every 65 seconds at 1×'
      : crew.working(i)
        ? crew.roster[i].task
        : p.walking
          ? 'Between posts'
          : p.home === p.destination
            ? 'At home'
            : 'Off shift';
  }
  function log() {
    const reserve = Math.round(crew.power.reserve);
    el('stores').textContent =
      reserve +
      '% power reserve · ' +
      sim.people.filter((_, i) => crew.working(i)).length +
      ' at their posts';
    const nodes = places.map((part) => {
      const names = crew.roster.flatMap((task, i) =>
        task.section === part.id && crew.working(i) ? [sim.people[i].name] : [],
      );
      return logRow(part.label, names.join(', ') || 'Off shift', () => visit(part));
    });
    el('events').replaceChildren(...nodes);
  }
  focus();
  return { focus, update, follow, status, log };
}
