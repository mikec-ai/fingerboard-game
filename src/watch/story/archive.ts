import { reader } from './reader.ts';
import { el, logRow } from '../ui.ts';
import type { WorldPlan, Lookout } from '../world/blueprint.ts';
import type { Stage } from '../scene.ts';
import type { Village } from '../sim.ts';
import type { lens } from '../lens.ts';

// Only the archive owns saved choices, unlockable shots and the old trade log.
export function openBook(
  world: WorldPlan,
  scene: Stage,
  sim: Village,
  camera: ReturnType<typeof lens>,
  placeButton: (place: Lookout) => HTMLButtonElement,
  track: (index: number) => void,
  invalidate: () => void,
) {
  const book = world.book;
  if (!book) return;
  const views = new Map([...world.lookouts, ...world.shots].map((v) => [v.id, v]));
  const unlocked = world.shots.flatMap((shot) => {
    if (!shot.requires) return [];
    const button = placeButton(shot);
    button.id = shot.id;
    el('places').prepend(button);
    return [{ button, requirement: shot.requires }];
  });
  const notices = Object.entries(book.notices ?? {});
  const tale = reader(book, {
    apply(facts) {
      scene.apply?.(facts);
      for (const { button, requirement } of unlocked) button.hidden = !facts.has(requirement);
      // Replaying a different ending should leave unrelated entries in place.
      for (const [fact, notice] of notices) {
        const matches = (line: string) => line.endsWith(' · ' + notice);
        if (!facts.has(fact)) sim.events = sim.events.filter((line) => !matches(line));
        else if (!sim.events.some(matches)) sim.note(notice);
      }
      invalidate();
    },
    show: (id) => camera.lookAtPlace(views.get(id), true),
    leave: camera.close,
  });
  let latest: string | undefined;
  function log() {
    el('stores').textContent =
      sim.grain + ' rye sacks  ·  ' + sim.flour + ' flour sacks  ·  ' + sim.bread + ' loaves';
    if (latest === sim.events[0]) return;
    latest = sim.events[0];
    el('events').replaceChildren(
      ...sim.events.map((line) => {
        const [at, message] = line.split(' · ');
        const i = sim.people.findIndex((p) => message.startsWith(p.name + ' '));
        return logRow(at, message, i < 0 ? undefined : () => track(i));
      }),
    );
  }
  return Object.assign(tale, { log });
}
