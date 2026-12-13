import './style.css';
import { reader } from './story/reader.ts';
import type { WorldPlan } from './world/blueprint.ts';
import { resolvePath } from './realms/path.ts';
import { hourvale } from './world/hourvale.ts';
import { createWatch } from './scene.ts';
import { Village } from './sim.ts';
import type { Pose } from './camera/orbit.ts';
import { lens } from './lens.ts';
import { soundscape } from './sound.ts';

const el = (id: string) => document.getElementById(id)!;
const click = (id: string, fn: () => void) => {
  el(id).onclick = fn;
};
const canvas = el('world') as HTMLCanvasElement;
const dialog = document.querySelector('dialog')!;
const body = document.body;

type Engine = Awaited<ReturnType<typeof createWatch>>;
const audio = soundscape();
let speed = 1,
  paused = false;
const visits = new Map<string, { minutes: number; pose: Pose }>();

function mount(
  watch: Engine,
  world: WorldPlan,
  path: string,
  parent: string,
  owner: string,
  enter: (path: string) => void,
) {
  const session = new AbortController();
  const sim = new Village(world.society);
  const startHour = Number(new URLSearchParams(location.search).get('hour') ?? NaN);
  const saved = visits.get(path);
  if (saved) sim.advance(saved.minutes - sim.minutes);
  else if (startHour >= 0 && startHour < 24)
    sim.advance((startHour * 60 - (sim.minutes % 1440) + 1440) % 1440);
  const scene = watch.mount(sim, world);
  const address = path ? path.split('.') : [];
  let selected: number | null = null;
  document.title = world.name + ' · A clockwork civilization';
  document.querySelector('h1')!.textContent = world.name;
  el('subtitle').textContent = path ? owner + '’s watch · ' + address.length : 'A clockwork civilization';
  dialog.querySelector('small')!.textContent = world.name;
  el('roomsHelp').hidden = !world.lookouts.some((lookout) => lookout.room);
  el('world').setAttribute('aria-label', world.name + ' · Drag to orbit. Pinch or scroll to zoom.');
  body.dataset.world = world.name;
  body.toggleAttribute('data-nested', !!path);
  el('tour').hidden = el('person').hidden = el('focus').hidden = el('dispatch').hidden = true;
  el('registry').replaceChildren();
  el('doors').replaceChildren();
  el('household').hidden = true;
  el('household').replaceChildren();
  el('places').replaceChildren();
  el('events').replaceChildren();
  delete el('events').dataset.last;
  el('begin').onclick = null;
  if (path) {
    el('begin').textContent = '‹  Back to ' + parent;
    el('begin').setAttribute('aria-label', 'Back to ' + parent);
    click('begin', () => enter(address.slice(0, -1).join('.')));
  } else el('begin').setAttribute('aria-label', 'Read The Second Fare');
  click('descend', () => {
    if (selected !== null && selected >= 0) enter([...address, selected + 1].join('.'));
  });
  const homes = world.lookouts.filter((p) => p.room);
  const sights = world.lookouts.filter((p) => !p.room);
  el('homes').hidden = !homes.length;
  const roomOf = (id: string) => world.buildings.find((b) => b.id === id)?.interior;
  let locationIndex = -1,
    stamp = -1,
    ready = false;
  let loading = Promise.resolve();
  const camera: ReturnType<typeof lens> = lens(
    canvas,
    scene,
    sim,
    world,
    (id) => {
      selected = id;
      stamp = -1;
      el('person').hidden = id === null;
      el('dispatch').hidden = id !== null || locationIndex >= 0;
      if (id === null) return;
      const p = sim.people[id];
      const home = p && homes.find((view) => view.id === roomOf(p.home));
      el('visit').hidden = !home;
      el('visit').textContent = p ? 'Visit ' + p.name + '’s home' : '';
      el('visit').onclick = home ? () => camera.lookAtPlace(home) : null;
      el('descend').hidden = !p;
      el('descend').textContent = p ? 'Open ' + p.name + '’s watch' : '';
      el('name').textContent = p?.name ?? 'The Express';
      el('job').textContent = p?.job ?? 'Steam railway';
      el('story').textContent = p?.story ?? 'Three carriages make a full turn along the rim of the watch.';
    },
    (place) => {
      locationIndex = place ? world.lookouts.indexOf(place) : -1;
      el('tour').hidden = !place;
      el('return').textContent = place ? place.label + '  ×' : '';
      el('dispatch').hidden = !!place;
      const household = el('household');
      household.replaceChildren();
      household.hidden = !place?.room;
      if (place?.room) {
        const owners = sim.people.flatMap((person, i) => (roomOf(person.home) === place.id ? [i] : []));
        if (owners.length) {
          const label = document.createElement('small');
          label.textContent = 'Follow';
          household.append(label);
          for (const id of owners) {
            const member = document.createElement('button');
            member.textContent = sim.people[id].name;
            member.onclick = () => track(id);
            household.append(member);
          }
        } else household.hidden = true;
      }
      delete body.dataset.inside;
      loading = scene.room(place?.room).then(() => {
        if (place?.room && !session.signal.aborted && world.lookouts[locationIndex] === place)
          body.dataset.inside = place.id;
      });
      void loading.catch((error) => {
        if (!session.signal.aborted && place === world.lookouts[locationIndex]) failed(error);
      });
    },
    session.signal,
  );
  function track(id: number) {
    dialog.close();
    camera.follow(id);
  }
  const registry = el('registry');
  function entry(label: string, extra: string, index: number) {
    const button = document.createElement('button');
    for (const text of [label, extra]) {
      const span = document.createElement('span');
      span.textContent = text;
      button.append(span);
    }
    button.onclick = () => track(index);
    return button;
  }
  registry.append(entry('The Express', 'Railway', -1));
  sim.people.forEach((p, i) => registry.append(entry(p.name, p.job, i)));
  function tour(step: number) {
    const current = world.lookouts[locationIndex];
    const views = current?.room ? homes : sights;
    const i = views.indexOf(current);
    camera.lookAtPlace(views[(i + step + views.length) % views.length]);
  }
  for (const view of world.lookouts) {
    const item = entry(view.label, view.description, 0);
    item.dataset.lookout = view.id;
    item.onclick = () => {
      dialog.close();
      camera.lookAtPlace(view);
    };
    el(view.room ? 'doors' : 'places').append(item);
  }
  el('places').append(entry('The Express', 'Ride the railway', -1));
  click('tourBack', () => tour(-1));
  click('tourNext', () => tour(1));
  click('return', camera.close);
  click('dispatch', () => openPage('log', 'Village journal'));
  const views = new Map([...world.lookouts, ...world.shots].map((view) => [view.id, view]));
  const unlocked = world.shots
    .filter((shot) => shot.requires)
    .map((shot) => {
      const button = entry(shot.label, shot.description, 0);
      button.id = shot.id;
      button.hidden = true;
      button.onclick = () => {
        dialog.close();
        camera.lookAtPlace(shot);
      };
      el('places').prepend(button);
      return { button, requirement: shot.requires! };
    });
  const tale = world.book
    ? reader(world.book, {
        apply: (facts) => {
          scene.apply?.(facts);
          for (const { button, requirement } of unlocked) button.hidden = !facts.has(requirement);
          // A replay replaces the previous ending in the world and in the
          // journal. Preserve unrelated events, including their timestamps.
          const stale = Object.entries(world.book?.notices ?? {})
            .filter(([fact]) => !facts.has(fact))
            .map(([, notice]) => notice);
          sim.events = sim.events.filter((line) => !stale.some((text) => line.endsWith(' · ' + text)));
          for (const fact of facts) {
            const notice = world.book?.notices?.[fact];
            if (notice && !sim.events.some((line) => line.endsWith(' · ' + notice))) sim.note(notice);
          }
          stamp = -1;
        },
        show: (id) => camera.lookAtPlace(views.get(id), true),
        leave: camera.close,
      })
    : undefined;
  if (saved) camera.restore(saved.pose);
  else if (location.hash === '#story') tale?.render();
  else {
    const link = location.hash.slice(1);
    const initial = world.lookouts.find((p) => p.id === link);
    if (initial) camera.lookAtPlace(initial, true);
    const person = sim.people.findIndex((p) => 'follow-' + p.name.toLowerCase() === link);
    if (person >= 0) camera.follow(person, true);
  }

  const time = document.querySelector('time')!;
  function refresh() {
    if (stamp === Math.floor(sim.minutes)) return;
    stamp = Math.floor(sim.minutes);
    const hours = Math.floor((stamp % 1440) / 60),
      minutes = stamp % 60;
    time.textContent = [hours, minutes].map((v) => String(v).padStart(2, '0')).join(':');
    body.toggleAttribute('data-night', hours < 6 || hours >= 18);
    el('dispatch').hidden = selected !== null || locationIndex >= 0;
    el('dispatch').textContent = sim.events[0] ?? '';
    el('day').textContent = 'Day ' + sim.day;
    if (selected !== null) {
      const p = sim.people[selected];
      el('activity').textContent = p?.activity ?? 'Circling ' + world.name;
      el('upcoming').textContent = p
        ? 'Next · ' + p.next
        : scene.extraStop
          ? 'Calling at ' + scene.extraStop
          : 'One lap every 65 seconds at 1×';
    }
    if (dialog.open && !el('log').hidden) {
      el('stores').textContent = path
        ? Object.entries(sim.stock)
            .map(([name, n]) => n + ' ' + name)
            .join(' · ')
        : sim.grain + ' rye sacks  ·  ' + sim.flour + ' flour sacks  ·  ' + sim.bread + ' loaves';
      const events = el('events');
      if (events.dataset.last !== sim.events[0]) {
        events.dataset.last = sim.events[0];
        events.replaceChildren(
          ...sim.events.map((line) => {
            const [at, message] = line.split(' · ');
            const button = document.createElement('button');
            const label = document.createElement('b');
            label.textContent = at;
            button.append(label, message);
            const i = sim.people.findIndex((p) => message.startsWith(p.name + ' '));
            if (i >= 0) button.onclick = () => track(i);
            else button.disabled = true;
            return button;
          }),
        );
      }
    }
  }
  function openPage(page: string, title: string) {
    el('pageTitle').textContent = title;
    for (const id of ['registry', 'log', 'guide', 'places', 'doors']) el(id).hidden = id !== page;
    dialog.showModal();
    dialog.scrollTop = 0;
    stamp = -1;
    refresh();
  }
  click('homes', () => openPage('doors', 'Step inside'));
  click('explore', () => openPage('places', 'Explore the watch'));
  click('residents', () => openPage('registry', 'Villagers'));
  click('journal', () => openPage('log', 'Village journal'));
  click('help', () => openPage('guide', 'Explore the gear'));
  click('ride', () => track(-1));
  click('close', () => dialog.close());
  dialog.onclick = (e) => {
    if (e.target === dialog) {
      const r = dialog.getBoundingClientRect();
      if (e.clientX < r.left || e.clientX > r.right || e.clientY < r.top || e.clientY > r.bottom)
        dialog.close();
    }
  };
  function cycle(step: number) {
    const count = sim.people.length + 1;
    track((((selected ?? -1) + 1 + step + count) % count) - 1);
  }
  click('prev', () => cycle(-1));
  click('next', () => cycle(1));
  click('in', () => camera.zoom(0.68));
  click('out', () => camera.zoom(1.45));
  click('reset', camera.reset);
  click('stop', camera.close);
  click('sound', () => el('sound').setAttribute('aria-pressed', String(audio.toggle())));
  el('fullscreen').hidden = !document.fullscreenEnabled;
  click('fullscreen', async () => {
    try {
      if (document.fullscreenElement) await document.exitFullscreen();
      else await document.documentElement.requestFullscreen();
    } catch {
      el('fullscreen').hidden = true;
    }
  });
  function pause(value: boolean) {
    paused = value;
    body.toggleAttribute('data-paused', paused);
    el('pause').setAttribute('aria-label', paused ? 'Resume' : 'Pause');
  }
  click('pause', () => pause(!paused));
  const rates = document.querySelectorAll<HTMLButtonElement>('[data-speed]');
  rates.forEach(
    (btn) =>
      (btn.onclick = () => {
        speed = Number(btn.dataset.speed);
        pause(false);
        rates.forEach((b) => b.setAttribute('aria-pressed', String(b === btn)));
      }),
  );
  window.addEventListener(
    'keydown',
    (e) => {
      if (tale?.active) {
        if (e.key === 'Escape') tale.close();
        return;
      }
      if (dialog.open || e.altKey || e.ctrlKey || e.metaKey) return;
      if (e.key === ' ') {
        e.preventDefault();
        if (!e.repeat) pause(!paused);
      } else camera.key(e.key);
    },
    { signal: session.signal },
  );
  let last = 0,
    animationTime = (sim.minutes - world.society.startMinute) / 2;
  function frame(now: number) {
    if (session.signal.aborted) return;
    const dt = last ? Math.min(0.25, (now - last) / 1000) : 0;
    last = now;
    if (!paused && !document.hidden) {
      const rate = tale?.active ? 0.6 : speed;
      sim.advance(dt * rate * 2);
      animationTime += dt * rate;
    }
    audio.update(sim.minutes, paused);
    const light = scene.update(animationTime, dt);
    el('haze').style.opacity = String(0.2 + 0.75 * light);
    camera.update(dt);
    scene.draw();
    refresh();
    if (!ready) {
      ready = true;
      body.dataset.ready = 'true';
    }
    requestAnimationFrame(frame);
  }
  loading.then(() => requestAnimationFrame(frame)).catch(failed);
  return () => {
    visits.set(path, { minutes: sim.minutes, pose: camera.bookmark() });
    session.abort();
    if (tale?.active) tale.close();
    el('bookmark').onclick = null;
    el('choices').replaceChildren();
    dialog.close();
    scene.dispose();
    delete body.dataset.inside;
    el('visit').onclick = null;
  };
}

// A published tab can outlive a deployment. Its lazy chunks may disappear.
// Give the player a way to reload the requested address without a reload loop.
let outdated = false;
window.addEventListener('vite:preloadError', () => {
  outdated = true;
});
function failed(error: unknown) {
  console.error(error);
  const status = el('loading');
  status.textContent = outdated
    ? 'This part of the watch couldn’t load. A new edition may be available.'
    : 'The watch couldn’t start. Check your connection and WebGL 2 support.';
  const retry = document.createElement('button');
  retry.textContent = 'Reload the watch';
  retry.onclick = () => location.reload();
  status.append(retry);
  body.setAttribute('data-load-failed', '');
}
async function start() {
  const watch = await createWatch(canvas, hourvale);
  let stop: (() => void) | undefined;
  let version = 0;
  function enter(path: string) {
    // Only pop a known parent. A shared deep link may have an external referrer.
    const current = new URLSearchParams(location.search).get('w') ?? '';
    if (history.state?.watchParent === path) {
      history.back();
      return;
    }
    const next = location.pathname + (path ? '?w=' + path : '');
    if (path.length > current.length) history.pushState({ watchParent: current }, '', next);
    else history.replaceState({}, '', next);
    navigate().catch(failed);
  }
  async function navigate() {
    const ticket = ++version;
    const raw = new URLSearchParams(location.search).get('w') ?? '';
    const roots = hourvale.society.residents;
    const { realm, parent, indices } = resolvePath(raw, roots.length);
    const path = indices.map((i) => i + 1).join('.');
    delete body.dataset.ready;
    let world = hourvale,
      owner = '';
    if (realm) {
      const { generate, residentsFor } = await import('./realms/generate.ts');
      const index = indices.at(-1)!;
      owner = parent ? residentsFor(parent.theme, parent.seed, parent.count)[index] : roots[index].name;
      world = await generate(hourvale, realm);
    }
    if (ticket !== version) return;
    stop?.();
    stop = mount(watch, world, path, parent?.name ?? hourvale.name, owner, enter);
  }
  window.onpopstate = () => navigate().catch(failed);
  await navigate();
}
start().catch(failed);
