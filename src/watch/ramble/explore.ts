import * as T from 'three';
import { el, click } from '../ui.ts';
import type { Stage } from '../scene.ts';
import type { WorldPlan } from '../world/blueprint.ts';
import type { soundscape } from '../sound.ts';
import { age } from '../render/patina.ts';
import { release } from '../render/release.ts';
import { setCamera } from '../heart/camera.ts';
import { pick } from './pick.ts';
import { keepers } from './keepers.ts';
import { trail } from './trail.ts';
import { hud } from './hud.ts';
import { controls } from './input.ts';
import { instruments } from './instruments.ts';
import { atelier } from './atelier.ts';
import { viaduct } from './viaduct.ts';
import { seal } from './seal.ts';
import { chart } from './map.ts';
import { outdoors, indoor, observatory } from './floor.ts';
import {
  destinations,
  type Stop,
  Walker,
  bellIds,
  progress,
  save,
  jobs,
  ready,
  type Job,
} from './journey.ts';

type Mode = 'roam' | 'room' | 'map' | 'bench' | 'ruby' | 'loading' | 'closed';
type Sky = ReturnType<typeof import('./meridian.ts').meridian>;
type Audio = ReturnType<typeof soundscape>;
const names: Record<Job, string> = { spring: 'Spring', ruby: 'Ruby', balance: 'Balance' };

export function explore(
  stage: Stage,
  plan: WorldPlan,
  audio: Audio,
  sound: () => void,
  openRuby: () => Promise<void>,
  signal: AbortSignal,
  failed: (e: unknown) => void,
) {
  const panel = el('ramble'),
    pad = el('walkPad'),
    map = el('walkChart'),
    action = el('walkAction'),
    host = el('benchWork');
  const { camera, exterior } = stage;
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  const house = atelier(),
    bridge = viaduct(),
    medallion = seal();
  const extras = new T.Group();
  age(bridge);
  const way = trail();
  extras.add(house, bridge, medallion.group, way.mesh);
  exterior.add(extras);
  const street = outdoors(stage.buildings);
  const stops = destinations(plan, street),
    found = progress(stops);
  const display = hud(stops, found);
  const at = (id: string) => stops.find((s) => s.id === id)!;
  const guides = keepers(stage, found, at, go);
  extras.add(guides.post.group);
  let mode: Mode = 'closed',
    room: Stop | undefined,
    sky: Sky | undefined;
  let outside: Walker, walker: Walker;
  let active: Stop | undefined, bench: 'spring' | 'balance' | undefined;
  let notice = '',
    life = 0;
  const rung = new Set(bellIds.flatMap((id, i) => (found.has(id) ? [i] : [])));
  let skyTime = 0;
  const moon = new T.Sphere(new T.Vector3(0, 1.83, 0), 1.38);
  let ticket = 0;

  function setMode(next: Mode) {
    padInput.clear();
    guides.dismiss();
    mode = next;
    panel.hidden = next === 'closed';
    extras.visible = !panel.hidden && next !== 'bench' && next !== 'ruby';
    document.body.toggleAttribute('data-walk', !panel.hidden);
    panel.dataset.mode = next;
    el('walkLoading').hidden = next !== 'loading';
    pad.hidden = next !== 'roam' && next !== 'room';
    el('walkHUD').hidden = pad.hidden;
    host.hidden = next !== 'bench';
    map.hidden = next !== 'map';
    el('walkMap').hidden = next === 'room';
    el('walkExit').setAttribute('aria-label', next === 'room' ? 'Return to the path' : 'Return to overview');
    if (!pad.hidden) pad.focus({ preventScroll: true });
  }
  function message(text: string, seconds = 5) {
    notice = text;
    life = seconds;
  }
  function mark(id: string) {
    if (found.has(id)) return;
    found.add(id);
    save(found);
    if (jobs.some((k) => k === id)) {
      const done = ready(found);
      message(done ? 'The dial has opened. Look for XIII on the map.' : names[id as Job] + ' restored', 7);
      if (done) audio.chime(7);
    }
  }
  function solve(id: Job) {
    if (id !== 'ruby') audio.strike();
    mark(id);
  }
  const tools = instruments(
    host,
    () => {
      stage.crew.wind();
      audio.wind();
    },
    solve,
    () => {
      bench = undefined;
      setMode('roam');
    },
    found,
  );
  function close() {
    ++ticket;
    setMode('closed');
    stage.walkFrame();
    camera.fov = 32;
    camera.updateProjectionMatrix();
    el('goWalk').focus({ preventScroll: true });
    if (location.hash === '#walk') {
      const url = new URL(location.href);
      url.hash = '';
      url.searchParams.delete('place');
      history.replaceState(history.state, '', url);
    }
  }
  function back() {
    if (guides.open) return guides.dismiss();
    if (mode === 'map') {
      setMode('roam');
      return;
    }
    if (mode === 'room') {
      void stage.room();
      room = undefined;
      walker = outside;
      setMode('roam');
      message(
        rung.size === 13 ? 'Look for your stars on the tower doors.' : 'Back on the path',
        rung.size === 13 ? 5 : 1.35,
      );
    } else if (mode === 'roam') close();
  }
  function go(stop: Stop) {
    padInput.clear();
    walker.go(stop, stop);
    life = 0;
    pad.focus({ preventScroll: true });
  }
  for (const id of ['walkTown', 'walkJob']) {
    const button = el(id);
    let held: string | undefined;
    button.addEventListener('pointerdown', () => (held = button.dataset.go), { signal });
    button.onclick = (e) => {
      const key = button.dataset.go;
      if (mode === 'roam' && key && (!e.detail || held === key)) go(at(key));
    };
  }
  const pinChart = chart(stops, go, back);
  function showChart() {
    walker.cancel();
    setMode('map');
    pinChart(found, walker, rung.size);

    el('chartChecks').replaceChildren(
      ...jobs.map((id) => {
        const item = document.createElement('span');
        item.toggleAttribute('data-done', found.has(id));
        item.textContent = (found.has(id) ? '✓ ' : '') + names[id];
        return item;
      }),
    );
    el('chartBack').focus({ preventScroll: true });
  }
  async function enter(stop: Stop) {
    if (mode !== 'roam') return;
    walker.cancel();
    // The tower doors and the rim of the dial share one observatory.
    if (stop.id === 'square') stop = at('dial');
    const { id, door } = stop;
    const current = ++ticket;
    if (id === 'spring' || id === 'balance') {
      bench = id;
      setMode('bench');
      tools.open(id);
    } else if (id === 'ruby') {
      setMode('loading');
      camera.fov = 32;
      await openRuby();
      if (!signal.aborted) setMode('ruby');
    } else if (id === 'dial' && !ready(found)) showChart();
    else if (door?.room || id === 'dial') {
      setMode('loading');
      if (id === 'dial') {
        const { meridian } = await import('./meridian.ts');
        if (signal.aborted || current !== ticket) return;
        if (!sky) {
          sky = meridian(exterior.environment!);
          for (const bell of rung) sky.strike(bell);
          if (rung.size) skyTime = 7;
        }
        walker = new Walker(observatory(), { x: 0, z: 4.1 }, { x: 0, z: 0 }, 0.065);
        if (rung.size === 13) message('Look up. Your constellation is still here.', 6);
        else
          message(
            'Look around the moon. Tap the bells.' +
              (el('walkSound').getAttribute('aria-pressed') === 'true' ? '' : ' Enable sound to hear them.'),
            9,
          );
      } else {
        await stage.room(door!.room, true);
        if (signal.aborted || current !== ticket) return;
        const { floor, start } = indoor(stage.roomRoot!, door!.room!);
        walker = new Walker(floor, start, { x: 0.14, z: -0.52 }, -0.17);
        message('Walk inside. Use × to return to the same doorway.', 4);
      }
      mark(id);
      room = stop;
      setMode('room');
    }
  }
  function ring(index: number) {
    if (!sky) return;
    sky.strike(index);
    audio.chime(index);
    rung.add(index);
    mark(bellIds[index]);
    message(
      rung.size === 13
        ? 'The thirteenth hour is ringing. Look up.'
        : 'Bell ' + (index + 1) + ' · ' + rung.size + ' of 13',
      rung.size === 13 ? 8 : 2,
    );
  }
  function tap(x: number, y: number) {
    if (guides.open) return guides.dismiss();
    if (walker.moving) {
      walker.cancel();
      life = 0;
      return;
    }
    const ray = new T.Raycaster();
    ray.setFromCamera(new T.Vector2((x / innerWidth) * 2 - 1, 1 - (2 * y) / innerHeight), camera);
    if (room?.id === 'dial' && sky) {
      const blocked = ray.ray.intersectSphere(moon, new T.Vector3());
      let best = -1,
        depth = blocked ? blocked.distanceTo(camera.position) : Infinity;
      sky.bells.forEach((p, i) => {
        if (ray.ray.distanceToPoint(p) < 0.62 && camera.position.distanceTo(p) < depth) {
          best = i;
          depth = camera.position.distanceTo(p);
        }
      });
      if (best !== -1) {
        ring(best);
        return;
      }
      if (blocked) {
        message('Walk around the moon to reach the bells.', 3);
        return;
      }
    }
    // The observatory has a clear circular aisle around its central case.
    if (room?.id === 'dial') {
      const hit = ray.ray.intersectPlane(new T.Plane(new T.Vector3(0, 1, 0), 0), new T.Vector3());
      if (hit && walker.floor.level(hit) >= 0) {
        walker.go(hit);
        life = 0;
      } else message('Tap the walkway or a bell.', 2);
      return;
    }
    const target = room
      ? pick(ray, walker.floor, stage.roomRoot!)
      : pick(ray, walker.floor, stage.buildings, {
          stops,
          buildings: plan.buildings,
          bridge,
          meet: guides.meet,
        });
    if (guides.open) return;
    if (!target) {
      message(room ? 'Tap the floor to walk.' : 'Tap a path or use the map.', 2);
      return;
    }
    if (target.stop && target.stop === active) {
      if (target.door) void enter(active).catch(failed);
      else message(active.door ? 'Choose Step inside to enter.' : 'Use the gold button to interact.', 2);
    } else {
      walker.go(target.point, target.stop);
      life = 0;
    }
  }
  const padInput = controls(
    pad,
    signal,
    (dx, dy) => {
      guides.dismiss();
      walker.look(dx, dy);
      life = 0;
    },
    tap,
    (onStick) => {
      const moving = walker.moving;
      if (moving || onStick) {
        walker.cancel();
        life = 0;
      }
      return moving;
    },
  );
  // A quick second tap at the same exit should never close the entire
  // walk or step straight back through the doorway.
  let leftRoom = -Infinity;
  function exitRoom() {
    if (room) leftRoom = performance.now();
    back();
  }
  el('walkExit').onclick = (e) => {
    if (!e.detail || performance.now() - leftRoom > 330) exitRoom();
  };
  click('walkSound', sound);
  click('walkMap', showChart);
  click('chartBack', back);
  // A finger can come down on Stop while the last step runs. A late
  // release must never activate the action that has just replaced it.
  const intent = () => (walker.moving ? 'stop' : room ? 'exit' : active?.id);
  let pressed: string | undefined;
  action.addEventListener(
    'pointerdown',
    () => {
      pressed = intent();
      if (pressed === 'stop') {
        walker.cancel();
        life = 0;
      }
    },
    { signal },
  );
  action.onclick = (e) => {
    if (e.detail && pressed !== intent()) return;
    if (walker.moving) {
      walker.cancel();
      return;
    }
    if (guides.open || (e.detail && performance.now() - leftRoom <= 330)) return;
    if (room) exitRoom();
    else if (active) void enter(active).catch(failed);
  };

  function key(e: KeyboardEvent) {
    if (mode === 'bench' || mode === 'loading' || mode === 'ruby' || e.altKey || e.ctrlKey || e.metaKey)
      return;
    const key = e.key.toLowerCase();
    if (key === 'escape') back();
    else if (key === 'm' && mode === 'map') back();
    else if (mode === 'map') return;
    else if (key === 'm' && mode === 'roam') showChart();
    else if (key === 'e' && !action.hidden) action.click();
    else if (key === 'j') walker.look(-0.108, 0);
    else if (key === 'l') walker.look(0.108, 0);
    else if (key === 'i') walker.look(0, 0.09);
    else if (key === 'k') walker.look(0, -0.09);
    else if (key === ' ' && room?.id === 'dial' && !(e.target instanceof HTMLButtonElement)) {
      e.preventDefault();
      tap(innerWidth / 2, innerHeight * 0.44);
    }
  }
  function open(place?: string) {
    const start = stops.find((s) => s.id === place) ?? at('junction');
    if (!outside || place) outside = new Walker(street, start, start.aim, start.pitch);
    walker = outside;
    walker.cancel();
    setMode('roam');
    message('Tap a keeper or path · Drag to look', 8);
  }
  function render(dt: number, seconds: number, minutes: number) {
    if (mode === 'ruby') setMode('roam');
    if (mode === 'closed') return;
    stage.walkFrame(dt);
    house.update(seconds, minutes);
    medallion.update(seconds, found.has('spring'), found.has('balance'), found.has('ruby'), rung.size === 13);
    if (bench) {
      tools.update(dt);
      const v = plan.lookouts.find((v) => v.id === bench)!;
      camera.fov = 38;
      setCamera(
        camera,
        {
          center: new T.Vector3(...v.target),
          yaw: v.yaw,
          tilt: v.elevation,
          distance: v.distance / Math.min(1, camera.aspect * 1.28),
        },
        false,
      );
      return;
    }
    if (mode === 'roam' || mode === 'room') {
      const { forward, right } = padInput.axes(dt);
      if (forward || right) {
        life = 0;
        guides.dismiss();
      } else life -= dt;
      walker.advance(dt, forward, right, reduced.matches, !!room);
      active = display(walker, room, life > 0 ? notice : '', rung.size, !!(forward || right));
      way.update(walker, mode === 'roam');
    }
    const secret = room?.id === 'dial';
    walker.camera(camera, secret ? 1.35 : room ? 1.48 : 0.69, reduced.matches);
    padInput.magnify(camera, dt, reduced.matches);
    if (!room) guides.post.update(seconds, camera);
    if (secret && sky) {
      skyTime += dt;
      sky.update(skyTime);
      return sky.scene;
    }
  }
  signal.addEventListener('abort', () => {
    ticket++;
    stage.walkFrame();
    camera.fov = 32;
    delete document.body.dataset.walk;
    panel.hidden = true;
    tools.dispose();
    if (sky) release(sky.scene);
  });
  return {
    open,
    render,
    key,
    solve,
    get error() {
      return bench === 'balance' ? tools.balanceError : 0;
    },
    get active() {
      return mode !== 'closed';
    },
    get atRuby() {
      return mode === 'ruby';
    },
  };
}
