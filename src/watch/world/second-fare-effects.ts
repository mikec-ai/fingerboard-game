import * as T from 'three';
import { halt } from '../rooms/halt.ts';
import { batch } from '../render/batch.ts';
import { villagers } from '../people.ts';
import { metal } from '../render/finishes.ts';

// Bind narrative facts to physical props. This layer is deliberately separate
// from both the choice interpreter and the text of the story.
export function secondFareEffects() {
  const platform = batch(halt()).out;
  platform.rotation.y = Math.PI;
  platform.position.set(0, 0, -7.67);
  const traveler = villagers(1);
  platform.add(traveler.group);
  traveler.group.position.set(-0.38, 0.058, 0.185);
  const home = new T.Group();
  const profile = [
    [0, 0.36],
    [0.08, 0.35],
    [0.13, 0.29],
    [0.16, 0.1],
    [0.22, 0.021],
    [0.218, 0],
    [0.18, 0],
    [0.13, 0.077],
    [0.085, 0.26],
  ];
  const bell = new T.Group();
  bell.add(
    new T.Mesh(
      new T.LatheGeometry(
        profile.map(([x, y]) => new T.Vector2(x, y)),
        32,
      ),
      metal('gilt'),
    ),
  );
  const clapper = new T.Mesh(new T.SphereGeometry(0.052, 16, 12), metal('brass'));
  bell.add(clapper);
  const pole = new T.Mesh(new T.CylinderGeometry(0.024, 0.024, 0.52), metal('brass'));
  pole.position.y = 0.55;
  bell.add(pole);
  bell.position.set(0.02, 2.02, -2.18);
  home.add(bell);
  const sisters = villagers(2);
  sisters.group.scale.setScalar(3.5);
  home.add(sisters.group);
  const nell = { name: 'Nell', yaw: 0.36, job: 'Baker', walking: false, x: 0, z: 0 };
  const pair = [
    { ...nell, yaw: 1.02, x: -0.54, z: 0.19 },
    { ...nell, name: 'Rosa', yaw: -0.52, job: 'Bell keeper', x: -0.38, z: 0.2 },
  ];
  let rise = 0,
    service = false;
  function apply(facts: ReadonlySet<string>) {
    home.visible = facts.has('home');
    service = facts.has('service');
    platform.visible = facts.has('platform') && !home.visible;
    if (!platform.visible) rise = 0;
  }
  function update(t: number, dt: number) {
    if (platform.visible) {
      rise = Math.min(1, rise + dt * 0.9);
      platform.scale.y = T.MathUtils.smoothstep(rise, 0, 1);
      traveler.update([nell], t);
    }
    if (home.visible) {
      sisters.update(pair, t);
      bell.rotation.z = Math.sin(t * 8) * 0.22;
    }
  }
  return {
    outdoors: platform,
    rooms: { reunion: home },
    apply,
    update,
    get extraStop() {
      return service ? 'the In-Between' : undefined;
    },
  };
}
