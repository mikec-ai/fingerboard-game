import { illuminate, sunPosition } from './render/daylight.ts';
import { clockwork } from './movement.ts';
import type { WorldPlan, RoomPlan } from './world/blueprint.ts';
import { release } from './render/release.ts';
import { age, weather as surface } from './render/patina.ts';
import { optics } from './render/optics.ts';
import * as T from 'three';
import { studio } from './render/studio.ts';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';

import { villagers } from './people.ts';

import { air } from './render/air.ts';
import type { Village } from './sim.ts';

export async function createWatch(canvas: HTMLCanvasElement, world: WorldPlan) {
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
  function resize() {
    camera.aspect = innerWidth / innerHeight;
    camera.updateProjectionMatrix();
    renderer.setPixelRatio(Math.min(devicePixelRatio, 2, Math.sqrt(2300000 / (innerWidth * innerHeight))));
    renderer.setSize(innerWidth, innerHeight, false);
    lens.resize();
  }
  resize();
  window.addEventListener('resize', resize);

  const shell = new T.Group();
  shell.add(casing, pedestal, mechanism.group, train.group);
  metal.clear();
  function mount(sim: Village, plan: WorldPlan) {
    const scene = new T.Scene();
    scene.environment = reflections;
    const village = plan.buildTown(grass, stone, plan.buildings);
    surface(village.group, plaster);
    const people = villagers(sim.people.length);
    people.group.position.y = village.group.position.y;
    scene.add(shell, village.group, people.group);
    const story = plan.buildStory?.();
    if (story) scene.add(story.outdoors);
    const weather = air(scene, village.lamps, village.smoke);
    const lighting = illuminate(scene, 'village');
    type Room = ReturnType<typeof import('./rooms/interior.ts').interior>;
    const rooms = new Map<RoomPlan, Room>();
    let active: Room | undefined;
    let revision = 0;
    async function room(plan?: RoomPlan) {
      const request = ++revision;
      if (!plan) {
        active = undefined;
        return;
      }
      if (!rooms.has(plan)) {
        const { interior } = await import('./rooms/interior.ts');
        if (request !== revision) return;
        const build = interior(plan, plaster);
        const prop = plan.feature && story?.rooms?.[plan.feature];
        if (prop) build.scene.add(prop);
        build.scene.environment = scene.environment;
        rooms.set(plan, build);
      }
      active = rooms.get(plan);
    }
    function update(seconds: number, dt: number) {
      story?.update(seconds, dt);
      const sun = sunPosition(sim.minutes);
      if (active) {
        active.update(seconds, sim.minutes, sun);
        return sun.daylight;
      }
      lighting(sun);
      village.update(sim.minutes, seconds, sun.daylight);
      mechanism.update(seconds);
      weather(seconds, sun.daylight);
      people.update(sim.people, seconds);
      train.update(seconds, !!story?.extraStop);
      return sun.daylight;
    }
    function dispose() {
      revision++;
      scene.remove(shell);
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
      train: train.engine,
      centers: train.centers,
      update,
      room,
      draw: () => lens.draw(active?.scene ?? scene),
      buildings: village.group,
    };
  }
  return { mount };
}
export type Stage = ReturnType<Awaited<ReturnType<typeof createWatch>>['mount']>;
