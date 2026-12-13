import { bellBeat } from './beat.ts';
import * as T from 'three';
import { alloy, lathe, type Profile } from './machining.ts';
import { metal } from '../render/finishes.ts';

const { PI, sin, cos } = Math;
const bronze = 0xe59c50,
  gilt = 0xffdc84,
  brass = 0xd68d41,
  shadow = 0x643c27;
const steel = 0x334459,
  iron = 0x242930,
  copper = 0xbe6530,
  hemp = 0xe3b479;

function casting() {
  const { add, ring, finish } = alloy(metal('brass', 0xfff6df, true));
  const shaft = (tint: number, r: number, length: number, x: number, y: number, z: number) => {
    add(tint, new T.CylinderGeometry(r, r, length, 10), x, y, z);
  };
  const stud = (tint: number, r: number, d: number, x: number, y: number, z: number) => {
    add(tint, new T.CylinderGeometry(r, r, d, 14).rotateX(PI / 2), x, y, z);
  };
  const band = (tint: number, r: number, gauge: number, y: number) => {
    ring(tint, 0, y, 0, r, gauge);
  };
  function build(parent: T.Group, x = 0, y = 0, z = 0) {
    const group = new T.Group();
    group.add(finish());
    group.position.set(x, y, z);
    parent.add(group);
    return group;
  }
  return { add, shaft, stud, band, build };
}

function greatBell(parent: T.Group) {
  const { add, band, stud, build } = casting();
  // Return up the bore to give the sound bow a heavy, visible inner edge.
  const lip: Profile = [
    [0.004, -0.116],
    [0.103, -0.121],
    [0.125, -0.135],
    [0.132, -0.205],
    [0.14, -0.26],
    [0.17, -0.338],
    [0.205, -0.39],
    [0.226, -0.414],
    [0.262, -0.407],
    [0.269, -0.395],
    [0.263, -0.383],
    [0.24, -0.364],
    [0.214, -0.333],
    [0.192, -0.293],
    [0.174, -0.246],
    [0.164, -0.192],
    [0.158, -0.133],
    [0.153, -0.11],
    [0.136, -0.092],
    [0.107, -0.083],
    [0.045, -0.079],
    [0.036, -0.054],
    [0, -0.054],
  ];

  add(bronze, lathe(lip, 40));
  band(gilt, 0.262, 0.007, -0.399);
  band(gilt, 0.237, 0.008, -0.355);
  band(shadow, 0.222, 0.004, -0.342);
  band(gilt, 0.196, 0.006, -0.299);
  band(gilt, 0.164, 0.005, -0.168);
  band(shadow, 0.161, 0.003, -0.16);
  band(gilt, 0.155, 0.006, -0.122);
  for (let i = 0; i < 16; i++) {
    const angle = (i * 2 * PI) / 16;
    const r = 0.176;
    add(
      gilt,
      new T.OctahedronGeometry(0.014).scale(1.36, 2.65, 0.61).rotateX(-0.18).rotateY(angle),
      r * sin(angle),
      -0.235,
      r * cos(angle),
    );
    add(
      i % 2 ? shadow : steel,
      new T.OctahedronGeometry(0.009).scale(1.36, 2.65, 0.85).rotateX(-0.18).rotateY(angle),
      (r + 0.006) * sin(angle),
      -0.235,
      (r + 0.006) * cos(angle),
    );
  }
  for (const sign of [-1, 1]) {
    add(gilt, new T.TorusGeometry(0.039, 0.009, 5, 12), sign * 0.042, -0.062, 0);
    stud(gilt, 0.012, 0.025, sign * 0.112, 0, 0.038);
  }
  add(steel, new T.BoxGeometry(0.334, 0.059, 0.067));
  stud(gilt, 0.041, 0.028, 0, 0, 0.042);
  stud(iron, 0.022, 0.035, 0, 0, 0.05);
  return build(parent, 0, 4.344, 0.094);
}

function strikers(parent: T.Group, bell: T.Group) {
  const hammer = casting();
  hammer.shaft(steel, 0.013, 0.363, 0, -0.1815, 0);
  for (const y of [-0.073, -0.201, -0.229]) hammer.shaft(gilt, 0.019, 0.011, 0, y, 0);
  hammer.add(brass, new T.CylinderGeometry(0.043, 0.035, 0.086, 14).rotateZ(PI / 2), 0, -0.363, 0);
  hammer.add(steel, new T.SphereGeometry(0.035, 12, 8).scale(0.57, 1, 1), -0.044, -0.363, 0);
  hammer.stud(copper, 0.045, 0.063, 0, 0, 0);
  hammer.stud(gilt, 0.031, 0.012, 0, 0, 0.037);
  hammer.stud(iron, 0.013, 0.017, 0, 0, 0.044);
  const clapper = casting();
  clapper.shaft(steel, 0.014, 0.32, 0, -0.16, 0);
  clapper.add(copper, new T.SphereGeometry(0.051, 14, 10), 0, -0.33, 0);
  clapper.shaft(gilt, 0.016, 0.036, 0, -0.38, 0);
  clapper.band(gilt, 0.051, 0.004, -0.33);
  return { hammer: hammer.build(parent, 0.434, 4.306, 0.095), clapper: clapper.build(bell, 0, -0.112, 0) };
}

function pull(parent: T.Group) {
  const frame = casting();
  frame.add(iron, new T.BoxGeometry(1.06, 0.042, 0.071), 0, 4.39, -0.004);
  frame.stud(steel, 0.036, 0.302, 0, 4.344, -0.055);
  frame.stud(steel, 0.029, 0.248, 0.434, 4.306, 0.032);
  for (const sign of [-1, 1]) {
    frame.add(brass, new T.BoxGeometry(0.032, 0.114, 0.048), sign * 0.428, 4.36, -0.072);
  }
  frame.stud(steel, 0.016, 0.187, -0.365, 4.29, -0.007);
  frame.add(copper, new T.BoxGeometry(0.042, 0.122, 0.043), -0.365, 4.344, -0.008);
  frame.shaft(hemp, 0.008, 0.57, -0.446, 4.012, 0.061);
  frame.shaft(hemp, 0.008, 0.57, -0.285, 4.012, 0.061);
  frame.build(parent);
  const wheel = casting();
  wheel.add(gilt, new T.TorusGeometry(0.083, 0.011, 6, 24));
  wheel.add(steel, new T.TorusGeometry(0.073, 0.009, 5, 24));
  for (let i = 0; i < 3; i++) wheel.add(brass, new T.BoxGeometry(0.155, 0.014, 0.012).rotateZ((i * PI) / 3));
  wheel.stud(brass, 0.023, 0.055, 0, 0, 0);
  wheel.stud(steel, 0.014, 0.012, 0, 0, 0.029);
  const bob = casting();
  bob.shaft(copper, 0.023, 0.129, 0, 0, 0);
  for (const y of [-0.061, -0.041, 0.041, 0.061]) bob.shaft(gilt, 0.026, 0.008, 0, y, 0);
  return { wheel: wheel.build(parent, -0.365, 4.29, 0.061), bob: bob.build(parent, -0.446, 4.02, 0.061) };
}

// One test strike a minute. Quarter hours mark three notes. Evaluate the
// rebound analytically so a pause, a time jump and an ordinary frame agree.
export function chimePose(minutes: number) {
  const { phase: t } = bellBeat(minutes);
  const lift = T.MathUtils.smoothstep(t, 0.53, 0.91);
  const blow = T.MathUtils.smoothstep(t, 0.915, 1);
  const recover = 1 - T.MathUtils.smoothstep(t, 0, 0.126);
  const pull = lift - blow;
  const decay = (1 - t) ** 2;
  return {
    bell: -0.234 * sin(t * PI * 4) * decay,
    clapper: 0.49 * sin(t * PI * 5) * decay,
    hammer: -0.09 + 0.16 * pull - 0.198 * (blow + recover),
    pull,
  };
}

export class Chime extends T.Group {
  private readonly bell = greatBell(this);
  private readonly strike = strikers(this, this.bell);
  private readonly cord = pull(this);
  update(minutes: number) {
    const phase = chimePose(minutes);
    this.bell.rotation.z = phase.bell;
    this.strike.clapper.rotation.z = phase.clapper;
    this.strike.hammer.rotation.z = phase.hammer;
    this.cord.wheel.rotation.z = 1.75 * phase.pull;
    this.cord.bob.position.y = 4.05 - 0.145 * phase.pull;
  }
}
