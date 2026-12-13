import { mainspring, type Power } from './mechanism/service.ts';
import { guide } from './mechanism/guide.ts';
import { minutesPerSecond } from './people/traffic.ts';
import './style.css';
import './ramble/ramble.css';
import { player } from './heart/player.ts';
import { openBook } from './story/archive.ts';
import { el, click, entry } from './ui.ts';
import type { WorldPlan, Lookout } from './world/blueprint.ts';
import { resolvePath } from './realms/path.ts';
import { hourvale } from './world/hourvale.ts';
import { createWatch } from './scene.ts';
import { Village } from './sim.ts';
import type { Pose } from './camera/orbit.ts';
import { lens } from './lens.ts';
import { soundscape } from './sound.ts';

const canvas = el('world') as HTMLCanvasElement;
const dialog = document.querySelector('dialog')!;
const body = document.body;

type Engine = Awaited<ReturnType<typeof createWatch>>;
const audio = soundscape();
let speed = 1,
  paused = false;
const visits = new Map<string, { minutes: number; pose: Pose; power: Power }>();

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
  const archive = !path && (location.hash === '#book' || location.hash === '#story');
  // Old reading state lives behind an explicit link. An ordinary visit
  // to the movement should never inherit a story prop or station.
  const power = saved?.power ?? mainspring();
  const scene = watch.mount(sim, archive ? world : { ...world, buildStory: undefined }, power, !!path);
  body.toggleAttribute('data-archive', archive);
  el('begin').hidden = !(archive || path);
  el('trace').hidden = archive || !!path;
  const address = path ? path.split('.') : [];
  let selected: number | null = null;
  document.title = world.name + ' · A clockwork civilization';
  document.querySelector('h1')!.textContent = world.name;
  el('subtitle').textContent = path ? owner + '’s watch · ' + address.length : 'A living pocket watch';
  dialog.querySelector('small')!.textContent = world.name;
  el('roomsHelp').hidden = !world.lookouts.some((lookout) => lookout.room);
  el('world').setAttribute('aria-label', world.name + ' · Drag to orbit. Pinch or scroll to zoom.');
  body.dataset.world = world.name;
  body.toggleAttribute('data-nested', !!path);
  el('tour').hidden = el('person').hidden = el('focus').hidden = true;
  el('registry').replaceChildren();
  el('doors').replaceChildren();
  el('household').hidden = true;
  el('household').replaceChildren();
  el('places').replaceChildren();
  el('events').replaceChildren();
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
  function visit(place: Lookout) {
    dialog.close();
    camera.lookAtPlace(place);
  }
  const explorer = guide(world, scene, sim, track, visit);
  const camera: ReturnType<typeof lens> = lens(
    canvas,
    scene,
    world,
    (id) => {
      selected = id;
      stamp = -1;
      el('person').hidden = id === null;
      if (id === null) return;
      const p = sim.people[id];
      const home = p && homes.find((view) => view.id === roomOf(p.home));
      el('visit').hidden = !home;
      el('visit').textContent = p ? 'Visit ' + p.name + '’s home' : '';
      el('visit').onclick = home ? () => camera.lookAtPlace(home) : null;
      el('descend').hidden = !p;
      el('descend').textContent = p ? 'Open ' + p.name + '’s watch' : '';
      el('name').textContent = p?.name ?? 'The Express';
      explorer.follow(id);
    },
    (place) => {
      explorer.focus(place);
      locationIndex = place ? world.lookouts.indexOf(place) : -1;
      el('tour').hidden = !place;
      el('return').textContent = place ? place.label + '  ×' : '';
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
  registry.append(entry('The Express', 'Railway', () => track(-1)));
  sim.people.forEach((p, i) => registry.append(entry(p.name, scene.crew.roster[i].title, () => track(i))));
  function tour(step: number) {
    const current = world.lookouts[locationIndex];
    const views = current?.room ? homes : sights;
    const i = views.indexOf(current);
    camera.lookAtPlace(views[(i + step + views.length) % views.length]);
  }
  function placeButton(view: Lookout) {
    const item = entry(view.label, view.description, () => visit(view));
    item.dataset.lookout = view.id;
    return item;
  }
  for (const view of world.lookouts) el(view.room ? 'doors' : 'places').append(placeButton(view));
  el('places').append(entry('The Express', 'Ride the railway', () => track(-1)));
  click('tourBack', () => tour(-1));
  click('tourNext', () => tour(1));
  click('return', camera.close);
  const tale = archive
    ? openBook(world, scene, sim, camera, placeButton, track, () => {
        stamp = -1;
      })
    : undefined;
  function toggleSound() {
    const enabled = String(audio.toggle());
    for (const id of ['hearHeart', 'sound', 'walkSound']) el(id).setAttribute('aria-pressed', enabled);
  }
  let walk: ReturnType<typeof import('./ramble/explore.ts').explore> | undefined;
  const feature =
    !path && !archive
      ? player(
          scene,
          world.movement,
          () => {
            scene.crew.wind();
            audio.strike();
            if (walk?.atRuby) walk.solve('ruby');
          },
          toggleSound,
          session.signal,
        )
      : undefined;
  el('goWalk').hidden = el('enterHeart').hidden = !feature;
  async function startWalk(place?: string) {
    if (!feature || walk?.active || el('goWalk').hasAttribute('aria-busy')) return;
    el('goWalk').setAttribute('aria-busy', 'true');
    try {
      const { explore } = await import('./ramble/explore.ts');
      if (session.signal.aborted || feature.active || dialog.open || selected !== null || locationIndex >= 0)
        return;
      walk ??= explore(scene, world, audio, toggleSound, () => feature.open(true), session.signal, failed);
      walk.open(place);
    } finally {
      el('goWalk').removeAttribute('aria-busy');
    }
  }
  click('goWalk', () => void startWalk().catch(failed));
  click('enterHeart', () => {
    dialog.close();
    void feature?.open().catch(failed);
  });
  if (feature) el('places').prepend(feature.control);
  if (saved) camera.restore(saved.pose);
  if (feature && location.hash === '#walk')
    loading = startWalk(new URLSearchParams(location.search).get('place') ?? undefined);
  else if (feature && ['#heart', '#ruby'].includes(location.hash)) {
    const at = new URLSearchParams(location.search).get('at');
    loading = feature.open(location.hash === '#ruby', at !== null && Number.isFinite(+at) ? +at : undefined);
  } else if (location.hash === '#story') tale?.render();
  else if (!saved) {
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
    el('day').textContent = 'Day ' + sim.day;
    if (selected !== null) explorer.status(selected);
    if (dialog.open && !el('log').hidden) (tale ?? explorer).log();
  }
  function openPage(page: string, title: string) {
    el('pageTitle').textContent = title;
    for (const id of ['registry', 'log', 'guide', 'places', 'doors']) el(id).hidden = id !== page;
    dialog.showModal();
    dialog.scrollTop = 0;
    stamp = -1;
    refresh();
  }
  function wind() {
    scene.crew.wind();
    audio.wind();
    if (paused) pause(false);
    explorer.update();
  }
  click('trace', () => {
    camera.lookAtPlace(world.lookouts.find((p) => p.id === 'spring'));
    wind();
  });
  click('wind', wind);
  click('homes', () => openPage('doors', 'Step inside'));
  click('explore', () => openPage('places', 'Explore the watch'));
  click('residents', () => openPage('registry', 'Keepers'));
  click('journal', () => openPage('log', 'Watch log'));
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
  click('sound', toggleSound);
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
      if (feature?.active) {
        if (e.altKey || e.ctrlKey || e.metaKey) return;
        if (e.key === ' ' && e.target instanceof HTMLButtonElement) return;
        if (e.key === ' ') e.preventDefault();
        if (!e.repeat || e.key.startsWith('Arrow')) feature.key(e.key);
        return;
      }
      if (walk?.active) {
        walk.key(e);
        return;
      }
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
    animationTime = (sim.minutes - world.society.startMinute) / minutesPerSecond;
  function frame(now: number) {
    if (session.signal.aborted) return;
    const dt = last ? Math.min(0.25, (now - last) / 1000) : 0;
    last = now;
    const stopped = feature?.active ? feature.frozen : walk?.active ? false : paused;
    if (!stopped && !document.hidden) {
      const rate = feature?.active || walk?.active ? 1 : tale?.active ? 0.6 : speed;
      // Don't repay a loading stall with a sprint. The camera uses real
      // frame time and the village clock only consumes the visible step.
      const elapsed = Math.min(dt, 1 / 12) * rate;
      sim.advance(elapsed * minutesPerSecond);
      animationTime += elapsed;
    }
    audio.update(sim.minutes, stopped, world.lookouts[locationIndex]?.id === 'chime', walk?.error);
    const show = feature?.render(document.hidden ? 0 : dt);
    const sky =
      !show && walk?.active ? walk.render(document.hidden ? 0 : dt, animationTime, sim.minutes) : undefined;
    const light = scene.update(animationTime, dt, show?.time, !!(show?.interior || sky), walk?.error);
    el('haze').style.opacity = String(0.2 + 0.75 * light);
    if (!show && !walk?.active) camera.update(dt);
    explorer.update();
    scene.draw(show?.interior ?? sky, !!show, !!sky);
    refresh();
    if (!ready) {
      ready = true;
      body.dataset.ready = 'true';
    }
    requestAnimationFrame(frame);
  }
  loading.then(() => requestAnimationFrame(frame)).catch(failed);
  return () => {
    visits.set(path, { minutes: sim.minutes, pose: camera.bookmark(), power });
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
