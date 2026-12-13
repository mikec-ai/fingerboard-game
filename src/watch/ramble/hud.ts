import { el } from '../ui.ts';
import { distance } from './floor.ts';
import { jobs, ready, type Stop, type Walker } from './journey.ts';

function label(target: HTMLElement, s: string) {
  if (target.textContent !== s) target.textContent = s;
}

function offer(stop: Stop, found: Set<string>) {
  if (stop.door) return 'Step inside';
  switch (stop.id) {
    case 'square':
    case 'dial':
      return ready(found) ? 'Enter XIII' : 'How to open XIII';
    case 'ruby':
      return 'Visit the keeper';
    case 'balance':
      return 'Tune balance';
    case 'spring':
      return 'Wind spring';
    default:
      return '';
  }
}

// The action shown on screen and the object activated on release share one
// proximity check. Nothing can be activated through the map or a room wall.
export function hud(stops: Stop[], found: Set<string>) {
  const panel = el('ramble'),
    action = el('walkAction'),
    hint = el('walkHint'),
    heading = el('walkTitle'),
    details = el('walkCount');
  return (walker: Walker, room: Stop | undefined, notice: string, bells: number) => {
    const count = jobs.filter((id) => found.has(id)).length;
    let closest: Stop | undefined,
      dist = Infinity;
    if (!room)
      for (const stop of stops) {
        const d = distance(stop, walker.pos);
        if (d < dist) {
          closest = stop;
          dist = d;
        }
      }
    const place = room ?? (dist < 1.48 ? closest : undefined);
    const nearby = closest && dist < (closest.door ? 1.06 : 1.27) ? closest : undefined;
    const text = nearby ? offer(nearby, found) : '';
    const active = text ? nearby : undefined;
    const region = walker.floor.level(walker.pos) > 0.03 ? 'Service bridge' : 'Hourvale';
    label(heading, room?.name ?? walker.target ?? place?.name ?? region);
    let summary = 'Hourvale · ' + count + '/3 restored';
    if (room) summary = room.id === 'dial' ? 'Meridian · ' + bells + '/13 bells' : 'Hourvale · Inside';
    label(details, summary);
    const next = walker.moving ? 'Stop' : room ? 'Step outside' : text;
    label(action, next);
    action.hidden = !next;
    if (!notice) {
      if (walker.moving) notice = 'Move or look to take over';
      else if (place?.id === 'junction' && !count)
        notice = 'Find the mainspring on the bridge or cross into town.';
      else if (!room && ready(found) && !found.has('dial')) notice = 'XIII is open at the dial';
      else if (active && jobs.some((job) => job === active.id) && found.has(active.id)) notice = 'Restored';
    }
    label(hint, notice);
    const id = place?.id ?? 'path';
    if (panel.dataset.place !== id) panel.dataset.place = id;
    panel.toggleAttribute('data-moving', walker.moving);
    return active;
  };
}
