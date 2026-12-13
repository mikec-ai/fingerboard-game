import * as T from 'three';
import { moon } from './moon.ts';
import {
  type Foundry,
  type Cast,
  sin,
  cos,
  tau,
  PI,
  brass,
  gild,
  copper,
  lapis,
  pearl,
  ruby,
} from './workshop.ts';

const axis = 1.83;
function plinth(mill: Foundry) {
  const p = mill();
  p.turn(
    lapis,
    [
      [1.69, 0.005],
      [1.72, 0.03],
      [1.72, 0.095],
      [1.675, 0.12],
      [1.586, 0.125],
      [1.568, 0.162],
      [1.55, 0.267],
      [1.512, 0.286],
      [0.485, 0.29],
      [0.437, 0.33],
      [0.383, 0.43],
      [0.25, 0.5],
      [0.19, 0.664],
      [0.17, 0.846],
      [0.22, 0.92],
      [0.27, 0.975],
      [0.27, 1.02],
      [0, 1.02],
    ],
    84,
  );
  for (const [r, y, gauge] of [
    [1.709, 0.046, 0.022],
    [1.657, 0.124, 0.014],
    [1.56, 0.159, 0.022],
    [1.545, 0.269, 0.013],
    [1.497, 0.289, 0.013],
    [1.37, 0.29, 0.01],
    [1.064, 0.29, 0.006],
    [0.49, 0.287, 0.018],
    [0.396, 0.425, 0.018],
    [0.188, 0.68, 0.011],
    [0.18, 0.832, 0.016],
    [0.27, 0.99, 0.014],
  ])
    p.ring(gild, 0, y, 0, r, gauge, 64);
  p.band(brass, 0.116, 0.05, 1.017, 0.093, 24);
  for (let i = 0; i < 156; i++) {
    const a = (tau * i) / 156;
    p.bar(
      i % 3 ? brass : pearl,
      1.43 * sin(a),
      0.294,
      1.43 * cos(a),
      i % 12 ? 0.016 : 0.051,
      0.008,
      i % 3 ? 0.062 : 0.111,
      a,
    );
    if (i % 4 === 0) p.bar(brass, 1.561 * sin(a), 0.204, 1.561 * cos(a), 0.018, 0.07, 0.008, a);
    if (i % 3 === 0) {
      p.bar(copper, 1.23 * sin(a), 0.299, 1.23 * cos(a), 0.055, 0.055, 0.22, a);
      p.bar(gild, 1.228 * sin(a), 0.324, 1.228 * cos(a), 0.02, 0.016, 0.208, a);
    }
  }
  return p.finish('The enamel foot');
}

// The cut brass band turns in the plane of the instrument. Its upright
// carrier can slowly precess without changing the phase of the scale.
function latitude(p: Cast, r: number, gauge: number, y: number, n: number) {
  p.ring(gild, 0, y, 0, r, gauge, n);
  p.ring(copper, 0, y - 0.019, 0, r + 0.026, gauge * 0.64, n);
}
function meridianRing(mill: Foundry) {
  const p = mill();
  p.band(lapis, 1.254, 1.119, -0.035, 0.07, 100);
  for (const y of [-0.036, 0.036]) {
    latitude(p, 1.118, 0.014, y, 88);
    p.ring(gild, 0, y, 0, 1.247, 0.012, 88);
  }
  for (let i = 0; i < 104; i++) {
    const a = (tau * i) / 104;
    p.bar(brass, 1.282 * sin(a), 0, 1.282 * cos(a), 0.038, 0.054, 0.067, a);
    p.bar(
      i % 4 ? brass : pearl,
      1.183 * sin(a),
      0,
      1.183 * cos(a),
      i % 8 ? 0.009 : 0.027,
      0.079,
      i % 4 ? 0.037 : 0.093,
      a,
    );
    if (i % 8 === 0)
      p.add(
        gild,
        new T.OctahedronGeometry(0.047).scale(0.83, 1.41, 1).rotateY(a),
        1.183 * sin(a),
        0,
        1.183 * cos(a),
      );
  }
  return p.finish('The thirteen-point index');
}

function orbit(mill: Foundry, r: number, tone: number, radius: number) {
  const p = mill();
  p.ring(brass, 0, 0, 0, r, 0.016, 108);
  p.ring(gild, 0, 0.017, 0, r, 0.005, 108);
  p.add(tone, new T.SphereGeometry(radius, 24, 16), r, 0, 0);
  p.ring(gild, r, 0, 0, radius * 1.24, 0.009, 24);
  p.add(gild, new T.SphereGeometry(radius * 0.43, 16, 10), -r, 0, 0);
  p.add(gild, new T.CylinderGeometry(0.017, 0.017, radius * 2.51, 10), r, 0, 0);
  for (const sign of [-1, 1]) {
    p.add(pearl, new T.OctahedronGeometry(0.026), r, sign * radius * 1.26, 0);
  }
  return p.finish('An inclined satellite ring');
}
export function engine(scene: T.Scene, mill: Foundry, halo: T.Texture) {
  const globe = moon();
  const table = plinth(mill);
  const housing = new T.Group();
  housing.position.y = axis;
  const aura = new T.Sprite(
    new T.SpriteMaterial({
      color: 0x54cbff,
      map: halo,
      transparent: true,
      opacity: 0.72,
      depthWrite: false,
      blending: T.AdditiveBlending,
    }),
  );
  aura.scale.setScalar(4.55);
  housing.add(aura, globe.globe);
  const bearing = new T.Group();
  const arc = meridianRing(mill);
  arc.rotation.x = PI / 2;
  bearing.add(arc);
  const cage = mill();
  for (const s of [-1, 1]) {
    cage.add(brass, new T.TorusGeometry(1.386, 0.022, 7, 56, PI).rotateZ((s * PI) / 2));
    cage.add(lapis, new T.CylinderGeometry(0.077, 0.077, 0.22, 18).rotateZ(PI / 2), s * 1.315, 0, 0);
    cage.add(brass, new T.SphereGeometry(0.091, 16, 10), s * 1.423, 0, 0);
    cage.add(gild, new T.TorusGeometry(0.109, 0.011, 6, 22), s * 1.419, 0, 0);
  }
  cage.stars(gild, 0, 1.388, 0, 0.234);
  cage.add(ruby, new T.IcosahedronGeometry(0.079, 1), 0, 1.39, 0);
  bearing.add(cage.finish('The meridian cradle'));
  housing.add(bearing);
  const inner = orbit(mill, 0.936, ruby, 0.112),
    outer = orbit(mill, 1.701, 0x27a196, 0.146);
  housing.add(inner, outer);
  const wheel = mill();
  wheel.band(brass, 1.06, 0.915, 0.336, 0.067, 64);
  wheel.ring(gild, 0, 0.401, 0, 1.024, 0.009, 64);
  wheel.band(brass, 0.45, 0.32, 0.325, 0.076, 48);
  for (let i = 0; i < 52; i++) {
    const a = (tau * i) / 52;
    wheel.bar(gild, 1.083 * sin(a), 0.37, 1.083 * cos(a), 0.063, 0.062, 0.078, a);
    if (i % 4 === 0) wheel.bar(brass, 0.681 * sin(a), 0.364, 0.681 * cos(a), 0.065, 0.053, 0.534, a);
  }
  const drive = wheel.finish('The orbit drive');
  scene.add(table, housing, drive);
  return (t: number) => {
    globe.update(t);
    bearing.rotation.y = -0.29 * sin(0.125 * t);
    arc.rotation.y = -0.065 * t;
    inner.rotation.set(0.576, 0.31 * t + 0.48, 0.49, 'ZXY');
    outer.rotation.set(-0.35, -0.22 * t + 0.29, -0.35, 'ZXY');
    drive.rotation.y = 0.115 * t;
  };
}
