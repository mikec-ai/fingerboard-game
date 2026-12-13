import * as T from 'three';
import { mainspring } from './barrel/spring.ts';
import {
  parts,
  tau,
  brass,
  gold,
  bone,
  blue,
  steel,
  edge,
  shadow,
  ink,
  bronze,
  rose,
} from './barrel/lathe.ts';

// Above the first engaged wheel. Its rim and barrel rotate together. The
// independent winding pinion, click and ratchet turn only when someone winds.
const teeth = 20,
  ratio = 2;
function drum() {
  const p = parts();
  p.plug(ink, 2.19, -0.19, 0.085, 0, 0, 84);
  // The barrel is open at the face so the eye can follow a single ribbon.
  p.ring(bronze, [
    [2.19, -0.19],
    [2.246, -0.13],
    [2.246, 0.413],
  ]);
  p.ring(brass, [
    [2.246, 0.413],
    [2.25, 0.499],
    [2.224, 0.547],
    [1.937, 0.547],
    [1.889, 0.512],
    [1.889, 0.083],
  ]);
  p.ring(gold, [
    [2.259, 0.489],
    [2.227, 0.554],
    [2.195, 0.559],
    [2.183, 0.548],
  ]);
  p.ring(bone, [
    [1.956, 0.548],
    [1.93, 0.553],
    [1.887, 0.517],
  ]);
  p.band(blue, 2.188, 1.956, 0.55);
  p.band(rose, 2.153, 2.142, 0.554);
  p.band(brass, 1.995, 1.984, 0.554);
  p.ring(rose, [
    [2.256, 0.059],
    [2.253, 0.106],
    [2.24, 0.141],
  ]);
  p.ring(gold, [
    [2.23, -0.107],
    [2.252, -0.071],
    [2.252, -0.048],
  ]);
  for (let i = 0; i < 144; ++i) {
    const a = (i * tau) / 144;
    if (i % 24 === 0 || i % 24 === 1 || i % 24 === 23) continue;
    const long = i % 6 === 0;
    p.stroke(
      long ? bone : gold,
      2.069 * Math.sin(a),
      2.069 * Math.cos(a),
      0.557,
      long ? 0.036 : 0.013,
      long ? 0.129 : 0.065,
      0.009,
      a + 0.26,
    );
  }
  for (let i = 0; i < 6; ++i) {
    const a = (i * tau) / 6;
    p.rivet(Math.sin(a) * 2.07, Math.cos(a) * 2.07, 0.124, 0.552, a + 0.63 * i);
  }
  // Fix the outer bridle under a polished stud at six o'clock.
  p.plug(rose, 0.106, 0.093, 0.53, 0, 1.855);
  p.rivet(0, 1.855, 0.071, 0.533, 0.92);
  return p.finish('Open barrel and retaining stud');
}

function saw(count: number, r: number, core: number) {
  const points: [number, number][] = [];
  for (let i = 0; i < count; i++) {
    for (const [fraction, radius] of [
      [0, core],
      [0.14, core],
      [0.65, r - 0.012],
      [0.78, r],
      [0.97, r],
    ]) {
      const a = ((i + fraction) * tau) / count;
      points.push([Math.sin(a) * radius, Math.cos(a) * radius]);
    }
  }
  return points;
}
function arbor() {
  const p = parts();
  p.plug(rose, 0.44, 0.079, 0.661);
  p.plate(steel, saw(teeth, 0.726, 0.598), 0.587, 0.111, 0.015);
  p.band(ink, 0.568, 0.31, 0.715, 52);
  p.band(edge, 0.58, 0.56, 0.716, 52);
  for (let i = 0; i < 20; ++i) {
    const a = (i * tau) / 20;
    p.stroke(steel, 0.45 * Math.sin(a), 0.45 * Math.cos(a), 0.718, 0.044, 0.216, 0.008, a + 0.49);
  }
  p.plug(brass, 0.363, 0.707, 0.75);
  p.ring(
    gold,
    [
      [0.37, 0.731],
      [0.36, 0.758],
      [0.294, 0.766],
      [0.28, 0.742],
    ],
    36,
  );
  p.plug(ink, 0.283, 0.744, 0.754);
  for (let i = 0; i < 3; ++i) {
    const a = (i * tau) / 3;
    p.rivet(0.236 * Math.sin(a), 0.236 * Math.cos(a), 0.052, 0.756, a - 0.17);
  }
  p.ring(
    rose,
    [
      [0.185, 0.751],
      [0.177, 0.785],
      [0.15, 0.798],
      [0.125, 0.801],
      [0.1, 0.786],
    ],
    32,
  );
  p.band(edge, 0.14, 0.119, 0.804, 32);
  return p.finish('Sunburst ratchet');
}
function supports() {
  const p = parts();
  // This arched bridge anchors the click over the rotating barrel.
  p.plate(
    brass,
    [
      [-2.16, -0.29],
      [-2.01, -0.434],
      [-1.84, -0.44],
      [-1.23, -0.178],
      [-1.14, -0.04],
      [-1.18, 0.058],
      [-1.39, 0.103],
      [-1.96, 0.037],
      [-2.14, -0.047],
    ],
    0.608,
    0.15,
    0.028,
  );
  p.plate(
    rose,
    [
      [-2.08, -0.27],
      [-1.91, -0.372],
      [-1.47, -0.191],
      [-1.6, -0.014],
      [-1.985, -0.061],
    ],
    0.762,
    0.015,
  );
  p.rivet(-1.912, -0.215, 0.123, 0.792, 0.5);
  p.rivet(-1.323, -0.055, 0.092, 0.795, -0.6);
  p.plug(blue, 0.15, 0.55, 0.653, -1.32, -0.05);
  // Bearing saddle on the input side.
  p.plate(
    brass,
    [
      [1.25, -0.59],
      [1.74, -0.59],
      [1.92, -0.41],
      [1.89, 0.03],
      [1.38, 0.07],
      [1.25, -0.05],
    ],
    0.602,
    0.065,
    0.02,
  );
  for (const x of [1.36, 1.73]) {
    // Two capped plain bearings clamp the rolling stem to the saddle.
    p.add(gold, new T.TorusGeometry(0.116, 0.024, 6, 18).rotateY(Math.PI / 2), x, 0.792, -0.265);
    p.stroke(bronze, x, -0.265, 0.719, 0.045, 0.28, 0.065);
    p.rivet(x, -0.485, 0.061, 0.689, 0.71);
    p.rivet(x, -0.061, 0.061, 0.689, -1.1);
  }
  return p.finish('Winding bridges');
}
function clutch() {
  const p = parts();
  p.plate(
    blue,
    [
      [-0.127, 0],
      [-0.067, -0.161],
      [0.035, -0.183],
      [0.331, -0.076],
      [0.523, -0.04],
      [0.675, 0.032],
      [0.604, 0.125],
      [0.312, 0.046],
      [0.032, 0.116],
      [-0.09, 0.084],
    ],
    0.681,
    0.048,
  );
  p.plate(
    steel,
    [
      [0.17, -0.084],
      [0.518, -0.011],
      [0.39, -0.008],
      [0.203, -0.035],
    ],
    0.734,
    0.003,
    0.004,
  );
  return p.finish('Spring-loaded click');
}
function pinion() {
  const p = parts();
  p.plate(brass, saw(10, 0.37, 0.282), 0.584, 0.1);
  p.band(gold, 0.265, 0.214, 0.699, 32);
  p.plug(ink, 0.202, 0.683, 0.703);
  p.rivet(0, 0, 0.146, 0.708, 0.44);
  return p.finish('Crown wheel');
}
function shaft() {
  const p = parts();
  function step(x: number, w: number, r: number, f: number, n = 24) {
    p.add(f, new T.CylinderGeometry(r, r, w, n).rotateZ(-Math.PI / 2), x, 0, 0);
  }
  step(1.71, 0.88, 0.084, edge);
  step(1.304, 0.069, 0.11, steel, 12);
  for (const x of [1.415, 1.704, 1.852]) step(x, 0.084, 0.121, blue);
  for (const x of [1.354, 1.466, 1.645, 1.777, 1.908]) step(x, 0.034, 0.129, gold);
  step(2.048, 0.244, 0.157, bronze);
  for (let j = 0; j < 20; j++) {
    const a = (j * tau) / 20;
    p.add(
      j % 2 ? gold : brass,
      new T.BoxGeometry(0.21, 0.038, 0.034).rotateX(a),
      2.05,
      0.153 * Math.cos(a),
      0.153 * Math.sin(a),
    );
  }
  step(2.174, 0.05, 0.139, gold);
  step(2.208, 0.021, 0.107, blue);
  return p.finish('Fluted stem');
}

export function barrel(secondsPerTurn = 48) {
  const group = new T.Group();
  group.name = 'Mainspring barrel';
  const holder = drum(),
    spring = mainspring(),
    ratchet = arbor(),
    click = clutch(),
    dial = pinion(),
    stem = shaft();
  click.position.set(-1.323, 0, -0.055);
  const contact = Math.PI / 2 + 0.258;
  dial.position.set(1.056 * Math.sin(contact), 0, 1.056 * Math.cos(contact));
  stem.position.set(0, 0.792, -0.265);
  const jewel = new T.Mesh(
    new T.SphereGeometry(0.113, 20, 10).scale(1, 0.65, 1),
    new T.MeshPhysicalMaterial({ color: 0x980123, emissive: 0x52000c, clearcoat: 1, roughness: 0.133 }),
  );
  jewel.position.y = 0.796;
  group.add(holder, spring.strip, ratchet, click, dial, stem, supports(), jewel);
  function update(seconds: number, wind: number, reserve?: number) {
    const driven = seconds / secondsPerTurn;
    const wound = (wind * ratio) / teeth;
    holder.rotation.y = spring.strip.rotation.y = -tau * driven;
    // A slipping inner bridle under the ratchet limits coil travel during
    // long time lapses. The anchor at the outside of the drum never drifts.
    const compression =
      reserve === undefined ? Math.tanh((wound - driven) / 0.58) : T.MathUtils.clamp(reserve / 50 - 1, -1, 1);
    spring.flex(0.58 * compression);
    ratchet.rotation.y = -tau * wound;
    // Set the initial crown phase halfway between the tips of the ratchet.
    dial.rotation.y = 3 * contact - tau / 10 + tau * wound * 2;
    stem.rotation.x = -tau * wound * 4;
    const tooth = wound * teeth;
    const rise = tooth - Math.floor(tooth);
    click.rotation.y = -0.14 * (rise < 0.81 ? rise / 0.81 : (1 - rise) / 0.19);
  }
  update(0, 0);
  return { group, update };
}
