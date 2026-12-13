import { shaft } from './world/instrument.ts';
import { bench } from './heart/bench.ts';
import { score, ease } from './heart/score.ts';
import { service, type Power } from './mechanism/service.ts';
import { visibility } from './render/visibility.ts';
import { traffic } from './people/traffic.ts';
import { illuminate, sunPosition } from './render/daylight.ts';
import { clockwork } from './movement.ts';
import type { WorldPlan, RoomPlan } from './world/blueprint.ts';
import { release } from './render/release.ts';
import { age, weather as surface } from './render/patina.ts';
import { walkBudget } from './render/walk-budget.ts';
import { optics } from './render/optics.ts';
import * as T from 'three';
import { studio } from './render/studio.ts';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';

import { villagers } from './people.ts';

import { air } from './render/air.ts';
import type { Village } from './sim.ts';

export async function createWatch(canvas: HTMLCanvasElement, world: WorldPlan) {
  const desk = bench();
  const housing = new GLTFLoader().loadAsync(world.models.housing);
  const gear = new GLTFLoader().loadAsync(world.models.driver);
  const renderer = new T.WebGLRenderer({
    canvas,
    alpha: true,
    antialias: true,
    powerPreference: 'high-performance',
  });
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = T.PCFShadowMap;
  renderer.toneMapping = T.ACESFilmicToneMapping;
  renderer.toneMappingExposure = 0.86;

  const camera = new T.PerspectiveCamera(32, 1, 0.1, 190);
  const reflections = studio(renderer);
  const loader = new T.ImageLoader();
  const [grass, stone, plaster] = await Promise.all(
    ['leafy_grass', 'cobblestone_floor_04', 'grey_plaster_02'].map((name) =>
      loader.loadAsync('./' + name + '.webp'),
    ),
  );

  const train = world.buildRail();

  const pedestal = (await gear).scene;
  const casing = (await housing).scene;
  const mechanism = clockwork(pedestal, world.movement);
  const metal = new T.Group();
  metal.add(pedestal, casing);
  age(metal);
  const lens = optics(renderer, camera);
  const budget = walkBudget();
  function resize() {
    camera.aspect = innerWidth / innerHeight;
    camera.updateProjectionMatrix();
    renderer.setPixelRatio(budget.ratio(innerWidth, innerHeight, devicePixelRatio));
    renderer.setSize(innerWidth, innerHeight, false);
    lens.resize();
  }
  resize();
  window.addEventListener('resize', resize);

  const shell = new T.Group();
  const table = await desk;
  shell.add(table, casing, pedestal, mechanism.group, train.group);
  metal.clear();
  let heart: Promise<ReturnType<typeof import('./heart/chamber.ts').chamber>> | undefined;
  function openHeart() {
    return (heart ??= import('./heart/chamber.ts').then(({ chamber }) => chamber(reflections)));
  }
  function mount(sim: Village, plan: WorldPlan, power: Power, nested: boolean) {
    const crew = service(sim.people, nested, power);
    const scene = new T.Scene();
    scene.environment = reflections;
    const village = plan.buildTown(grass, stone, plan.buildings);
    surface(village.group, plaster);
    const pedestrians = traffic(sim.pedestrians, crew.roster);
    const people = villagers(pedestrians.actors.length);
    people.group.position.y = village.walkHeight ?? village.group.position.y;
    scene.add(shell, village.group, people.group);
    const story = plan.buildStory?.();
    if (story) scene.add(story.outdoors);
    const axle = nested ? undefined : shaft(plan.movement, 'gears');
    const weather = air(scene, village.lamps, village.smoke, axle && new T.Vector3(axle.x, 0.85, axle.z));
    const lighting = illuminate(scene, 'village');
    const cull = visibility(scene, table.position.y);
    type Room = ReturnType<typeof import('./rooms/interior.ts').interior>;
    const rooms = new Map<RoomPlan, Room>();
    let active: Room | undefined;
    let revision = 0;
    async function room(plan?: RoomPlan, onFoot = false) {
      const request = ++revision;
      if (!plan) {
        active = undefined;
        return;
      }
      if (!rooms.has(plan)) {
        const { interior } = await import('./rooms/interior.ts');
        if (request !== revision) return;
        // A room holds textures, shadow maps and baked furniture. Bound
        // the cache regardless of the number of doorways in this watch.
        if (rooms.size >= 2) {
          const oldest = rooms.keys().next().value!;
          // Story figures live with the world even if their room is evicted.
          if (oldest.feature) story?.rooms?.[oldest.feature]?.removeFromParent();
          release(rooms.get(oldest)!.scene);
          rooms.delete(oldest);
        }
        const build = interior(plan, plaster);
        const prop = plan.feature && story?.rooms?.[plan.feature];
        if (prop) build.scene.add(prop);
        build.scene.environment = scene.environment;
        rooms.set(plan, build);
      }
      active = rooms.get(plan)!;
      active.enclose(onFoot);
      rooms.delete(plan);
      rooms.set(plan, active);
    }
    let poseTime: number | undefined;
    function update(seconds: number, dt: number, sequence?: number, chamber = false, error = 0) {
      const elapsed = poseTime === undefined ? 0 : seconds - poseTime;
      crew.advance(elapsed);
      pedestrians.advance(elapsed);
      poseTime = seconds;
      story?.update(seconds, dt);
      const sun = sunPosition(sim.minutes);
      // Keep the simulation and its reserve live. The workshop has
      // its own lighting and needs no exterior mesh updates.
      if (chamber) return sun.daylight;
      if (active && sequence === undefined) {
        active.update(seconds, sim.minutes, sun);
        return sun.daylight;
      }
      const echo = sequence !== undefined && sequence >= score.town ? sequence - score.town : undefined;
      if (echo !== undefined) {
        sun.daylight = 0.065 + 0.12 * ease(echo, 0.25, 2);
        sun.altitude = 0.04;
        sun.warm = 1;
      }
      lighting(sun, sequence);
      village.update(sim.minutes, seconds, sun.daylight);
      mechanism.update(seconds, sim.minutes, power.wind, power.reserve, error);
      weather(seconds, sun.daylight, echo);
      train.update(seconds, !!story?.extraStop);
      return sun.daylight;
    }
    function dispose() {
      revision++;
      scene.remove(shell);
      for (const prop of Object.values(story?.rooms ?? {})) scene.add(prop);
      release(scene);
      for (const room of rooms.values()) release(room.scene);
      rooms.clear();
    }
    return {
      dispose,
      apply: story?.apply,
      get extraStop() {
        return story?.extraStop;
      },
      camera,
      crew,
      actors: pedestrians.actors,
      facing: (index: number) => people.facing(index),
      train: train.engine,
      centers: train.centers,
      update,
      room,
      openHeart,
      exterior: scene,
      walkFrame(dt?: number) {
        if (!budget.sample(dt)) return;
        lens.economy(budget.limited);
        if (budget.ratio(innerWidth, innerHeight, devicePixelRatio) !== renderer.getPixelRatio()) resize();
      },
      draw(interior?: T.Scene, exterior = false, wide = false) {
        if (interior) return lens.draw(interior, !wide);
        if (!active || exterior) {
          people.update(pedestrians.actors, poseTime ?? 0, camera);
          cull(camera);
        }
        lens.draw(exterior ? scene : (active?.scene ?? scene));
      },
      get roomRoot() {
        return active?.scene;
      },
      buildings: village.group,
    };
  }
  return { mount };
}
export type Stage = ReturnType<Awaited<ReturnType<typeof createWatch>>['mount']>;
