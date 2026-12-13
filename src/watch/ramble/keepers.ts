import * as T from 'three';
import { villagers } from '../people.ts';
import type { Person } from '../people/rig.ts';
import type { Stage } from '../scene.ts';
import type { Department } from '../world/duties.ts';
import { el } from '../ui.ts';
import { deck } from './path.ts';
import { jobs, type Stop } from './journey.ts';
import { fittings, bronze, gilt, iron, teal } from './viaduct/fittings.ts';
import './keepers.css';

const workshop: Record<Department, string> = {
  spring: 'spring',
  balance: 'balance',
  gears: 'ruby',
  chime: 'square',
  dial: 'dial',
};

// Pip holds a service wheel above the tracks at a fixed signal post. He
// stands clear of the walking surface, independent of the changing shifts.
function signalPost() {
  const [x, y, z] = deck.landing;
  const foot = new T.Vector3(x - 0.514, y + 0.106, z - 0.133);
  const frame = fittings();
  const base = foot.clone().setY(foot.y - 0.27);
  const bracket = base.clone().add(new T.Vector3(0.26, 0.084, 0.03));
  frame.rod(bronze, base, bracket, 0.045);
  frame.rod(iron, base, foot, 0.073, 16);
  frame.boss(gilt, foot, -0.27, 0.074, 0.033, 16);
  frame.boss(bronze, foot, -0.126, 0.116, 0.057, 20);
  frame.boss(gilt, foot, -0.079, 0.184, 0.012, 32);
  frame.boss(teal, foot, -0.068, 0.173, 0.053, 32);
  frame.boss(gilt, foot, -0.016, 0.177, 0.012, 32);
  frame.boss(iron, foot, -0.004, 0.154, 0.004, 32);
  for (let i = 0; i < 24; i++) {
    const a = (i * Math.PI) / 12;
    const stud = foot.clone().add(new T.Vector3(0.145 * Math.sin(a), 0, 0.145 * Math.cos(a)));
    frame.boss(gilt, stud, 0, i % 3 ? 0.003 : 0.008, 0.003);
  }
  for (const side of [-1, 1]) frame.lamp(foot.clone().add(new T.Vector3(0.088 * side, -0.041, 0.148)), 0.012);
  // The signal dial separates the moving winder from the mill behind it.
  // Cast it into the same brass batch as the post and the case feet.
  const heading = 0.46;
  const mount = (across: number, height: number, depth: number) =>
    new T.Vector3(across, height, depth).applyAxisAngle(T.Object3D.DEFAULT_UP, heading).add(foot);
  frame.rod(gilt, mount(0, 0, -0.13), mount(0, 0.38, -0.13), 0.024);
  const disc = (tint: number, radius: number, z: number, thickness: number) => {
    const c = mount(0, 0.397, z);
    frame.add(
      tint,
      new T.CylinderGeometry(radius, radius, thickness, 48).rotateX(Math.PI / 2).rotateY(heading),
      c.x,
      c.y,
      c.z,
    );
  };
  disc(bronze, 0.183, -0.14, 0.037);
  disc(gilt, 0.179, -0.118, 0.009);
  disc(iron, 0.17, -0.11, 0.01);
  disc(teal, 0.142, -0.103, 0.005);
  for (let i = 0; i < 60; i++) {
    const a = (i * Math.PI) / 30;
    const major = i % 5 === 0;
    const c = mount(0.156 * Math.sin(a), 0.397 + 0.156 * Math.cos(a), -0.103);
    frame.add(
      major ? gilt : bronze,
      new T.BoxGeometry(major ? 0.009 : 0.003, major ? 0.019 : 0.008, 0.005).rotateZ(-a).rotateY(heading),
      c.x,
      c.y,
      c.z,
    );
  }
  const group = frame.finish();
  group.name = 'The bridge winder';
  const keeper = villagers(1);
  const pip: Person = {
    x: 0,
    z: 0,
    walking: false,
    carrying: true,
    job: 'Winder',
    tool: 'wheel',
    section: 'spring',
    name: 'Pip',
    yaw: 0.44,
    costume: { palette: 3 },
  };
  keeper.group.position.copy(foot);
  keeper.group.scale.setScalar(1.28);
  group.add(keeper.group);
  function update(time: number, camera: T.Camera) {
    const dx = camera.position.x - foot.x,
      dz = camera.position.z - foot.z;
    const angle = Math.atan2(dx, dz);
    pip.yaw = dz > 0 && Math.hypot(dx, dz) < 1.8 ? T.MathUtils.clamp(angle, 0.12, 1.25) : 0.44;
    keeper.update([pip], time);
  }
  return { group, foot, update };
}

// Use the same obstruction distance as a path tap. A keeper behind
// a wall or the floor of the gallery cannot steal a destination.
export function keepers(
  stage: Stage,
  found: Set<string>,
  at: (id: string) => Stop,
  go: (stop: Stop) => void,
) {
  const post = signalPost();
  const note = el('walkKeeper'),
    path = el('keeperPath');
  let destination: Stop | undefined;
  function dismiss() {
    if (!destination) return;
    note.hidden = true;
    destination = undefined;
  }
  el('keeperClose').onclick = dismiss;
  path.onclick = () => {
    const stop = destination;
    dismiss();
    if (stop) go(stop);
  };
  const a = new T.Vector3(),
    b = new T.Vector3(),
    hit = new T.Vector3();
  function meet(ray: T.Ray, depth: number) {
    let id: number | undefined;
    function test(i: number, x: number, y: number, z: number, size: number) {
      a.set(x, y + 0.08 * size, z);
      b.set(x, y + 0.34 * size, z);
      const d = ray.distanceSqToSegment(a, b, hit);
      const t = hit.distanceTo(ray.origin);
      const radius = 0.087 * size;
      if (d > radius * radius || t < 0.08 || t > 5 || t - Math.sqrt(radius * radius - d) > depth) return;
      id = i;
      depth = t - Math.sqrt(radius * radius - d);
    }
    test(-1, post.foot.x, post.foot.y, post.foot.z, 1.28);
    stage.actors.forEach((p, i) => {
      if (!p.sleeping) test(i, p.x, stage.buildings.position.y, p.z, 1);
    });
    if (id === undefined) return false;
    const task = stage.crew.roster[id];
    const next = jobs.find((job) => !found.has(job));
    destination = at(task ? workshop[task.section] : (next ?? 'square'));
    const clue =
      next === 'spring'
        ? 'The town runs on one coiled ribbon. Help me wind it.'
        : next === 'balance'
          ? 'The spring is wound. Match the beat of the balance.'
          : next === 'ruby'
            ? 'The beat is steady. Seat the ruby to carry it across the watch.'
            : 'The tower has an extra hour inside. Try its doors in the square.';
    el('keeperName').textContent = task ? stage.actors[id].name : 'Pip';
    el('keeperTrade').textContent = task?.title ?? 'Bridge winder';
    el('keeperLine').textContent = task?.detail ?? clue;
    path.textContent = 'Walk to ' + destination.name;
    note.hidden = false;
    return true;
  }
  return {
    post,
    meet,
    dismiss,
    get open() {
      return !!destination;
    },
  };
}
