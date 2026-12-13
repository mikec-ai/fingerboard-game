import * as T from 'three';
import { alloy, plate } from './machining.ts';
import { metal } from '../render/finishes.ts';

const { sin, cos, PI } = Math,
  tau = 2 * PI;
const brass = 0xf6b554,
  flame = 0xffe6a1,
  silver = 0xd9d8cf,
  navy = 0x214575,
  ink = 0x17202b,
  bronze = 0xab6740;
const silverFinish = metal('silver', 0xffffff, true);
silverFinish.roughness = 0.213;
const face = 0.82;
const moduleSize = 0.05;

function meshPlate(shape: T.Shape, y: number, h: number, bevel: number) {
  // Bridge dimensions include the bevel on both faces.
  return plate(shape, y + bevel, h - 2 * bevel, bevel, 9);
}

function fixture() {
  const { add, ring, bar, finish } = alloy(silverFinish);
  function disk(color: number, x: number, y: number, z: number, r: number, h: number) {
    add(color, new T.CylinderGeometry(r * 0.96, r, h, 24), x, y + h / 2, z);
  }
  function screw(x: number, z: number, y: number, r: number, angle: number) {
    disk(ink, x, y, z, r * 1.11, 0.01);
    ring(flame, x, y + 0.008, z, r * 1.15, r * 0.11, 18);
    disk(navy, x, y + 0.01, z, r, 0.028);
    bar(ink, x, y + 0.039, z, 0.017, 0.003, r * 1.9, angle);
    bar(silver, x + 0.01 * cos(angle), y + 0.039, z - 0.01 * sin(angle), 0.003, 0.003, r * 1.81, angle);
  }
  return { add, disk, ring, bar, screw, finish };
}
type Stock = ReturnType<typeof fixture>;

function wheel(stock: Stock, n: number, y: number, color: number, spokes = 0) {
  const pitch = n * moduleSize * 0.5,
    step = tau / n;
  const root = pitch - 0.058;
  const shape = new T.Shape();
  const profile = [
    [-0.327, root],
    [-0.206, pitch + 0.006],
    [-0.1, pitch + 0.041],
    [0.1, pitch + 0.041],
    [0.206, pitch + 0.006],
    [0.327, root],
  ];
  for (let i = 0; i < n; i++)
    for (const [a, r] of profile) {
      const theta = (i + a) * step;
      const x = r * sin(theta),
        v = -r * cos(theta);
      if (!i && a === profile[0][0]) shape.moveTo(x, v);
      else shape.lineTo(x, v);
    }
  shape.closePath();
  if (spokes) {
    const rim = root - 0.083,
      hub = 0.133;
    for (let i = 0; i < spokes; ++i) {
      const a = (tau * i) / spokes,
        b = (tau * (i + 1)) / spokes;
      const cut = new T.Path();
      cut.absarc(0, 0, rim, a + 0.064, b - 0.064, false);
      cut.lineTo(hub * cos(b - 0.25), hub * sin(b - 0.25));
      cut.absarc(0, 0, hub, b - 0.25, a + 0.25, true);
      cut.closePath();
      shape.holes.push(cut);
    }
    stock.ring(flame, 0, y + 0.091, 0, root - 0.018, 0.008, n * 2);
    stock.ring(bronze, 0, y + 0.091, 0, root - 0.042, 0.006, n * 2);
    for (let i = 0; i < spokes; i++) {
      const a = (i * tau) / spokes,
        mid = (hub + rim) / 2;
      stock.bar(flame, mid * cos(a), y + 0.092, -mid * sin(a), rim - hub + 0.025, 0.004, 0.009, a);
    }
  }
  stock.add(color, meshPlate(shape, y, 0.09, 0.0035));
}

function mount() {
  const stock = fixture();
  stock.ring(bronze, 0, 0.175, 0, 1.742, 0.034, 72);
  stock.ring(flame, 0, 0.192, 0, 1.71, 0.011, 72);
  // A pierced floor between the large parent wheel and the small train.
  for (const s of [-1, 1]) {
    stock.bar(navy, 0, 0.188, s * 0.72, 2.79, 0.09, 0.26, 0);
    stock.bar(silver, 0, 0.235, s * 0.72, 2.7, 0.007, 0.19, 0);
    stock.bar(navy, s * 1.05, 0.186, 0, 0.3, 0.088, 1.76, 0);
    stock.disk(brass, s * 1.05, 0.19, 0, 0.227, 0.09);
    stock.disk(brass, s * 1.05, 0.206, s * 0.725, 0.13, 0.177);
    stock.disk(brass, 0, 0.166, s * 1.47, 0.236, 0.372);
    stock.ring(flame, 0, 0.412, s * 1.47, 0.233, 0.014);
    stock.disk(ink, 0, 0.513, s * 1.47, 0.248, 0.04);
    // Two arcs of blued steel support the ruby above the centre wheel.
    const plate = new T.Shape();
    const x = (v: number) => v * s;
    plate.moveTo(x(0.152), 0);
    plate.bezierCurveTo(x(0.1), x(0.45), x(0.54), x(0.93), x(0.176), x(1.57));
    plate.bezierCurveTo(x(0.1), x(1.756), x(-0.25), x(1.689), x(-0.21), x(1.41));
    plate.bezierCurveTo(x(0.24), x(0.87), x(-0.213), x(0.48), x(-0.16), 0);
    plate.closePath();
    stock.add(navy, meshPlate(plate, 0.542, 0.104, 0.013));
    const curve = new T.CubicBezierCurve3(
      new T.Vector3(0, 0.646, -s * 0.2),
      new T.Vector3(s * 0.024, 0.646, -s * 0.58),
      new T.Vector3(s * 0.414, 0.646, -s * 0.9),
      new T.Vector3(0, 0.646, -s * 1.375),
    );
    for (const offset of [-0.033, 0.033]) {
      stock.add(flame, new T.TubeGeometry(curve, 21, 0.0065, 4, false), offset * s);
    }
    stock.screw(0, s * 1.478, 0.656, 0.142, s * 0.68);
    for (let i = 0; i < 32; i++) {
      const a = (i - 15.5) * 0.046;
      const r = 1.681;
      stock.bar(
        i % 4 ? brass : flame,
        s * r * cos(a),
        0.191,
        r * sin(a),
        i % 4 ? 0.052 : 0.118,
        0.029,
        0.012,
        -a * s,
      );
    }
    // Fixed chapter scale surrounding the fast output arbor.
    const tx = s * 1.05,
      tz = s * 0.725;
    stock.disk(ink, tx, 0.36, tz, 0.346, 0.047);
    stock.ring(flame, tx, 0.401, tz, 0.344, 0.013);
    for (let i = 0; i < 36; i++) {
      const a = (i * tau) / 36;
      stock.bar(
        i % 3 ? silver : brass,
        tx + 0.309 * sin(a),
        0.408,
        tz + 0.309 * cos(a),
        0.011,
        0.008,
        i % 3 ? 0.019 : 0.047,
        a,
      );
    }
  }
  stock.disk(ink, 0, 0.533, 0, 0.255, 0.113);
  stock.disk(brass, 0, 0.644, 0, 0.23, 0.03);
  stock.ring(flame, 0, 0.678, 0, 0.209, 0.016);
  stock.disk(navy, 0, 0.67, 0, 0.144, 0.027);
  stock.ring(flame, 0, 0.692, 0, 0.137, 0.013);
  for (let i = 0; i < 4; i++)
    stock.screw(0.177 * cos((i * PI) / 2), 0.177 * sin((i * PI) / 2), 0.677, 0.025, i * 0.709);
  return stock.finish('Engraved open bridge');
}

function centre() {
  const stock = fixture();
  stock.disk(ink, 0, 0.136, 0, 0.193, 0.16);
  wheel(stock, 32, 0.29, brass, 6);
  stock.disk(bronze, 0, 0.38, 0, 0.122, 0.17);
  return stock.finish('Centre wheel · 32');
}
function spindle() {
  const stock = fixture();
  wheel(stock, 10, 0.29, silver);
  stock.disk(navy, 0, 0.38, 0, 0.106, 0.116);
  wheel(stock, 20, 0.489, brass, 5);
  stock.screw(0, 0, 0.581, 0.093, 0.43);
  return stock.finish('Compound wheel · 10 / 20');
}
function indicator() {
  const stock = fixture();
  stock.disk(bronze, 0, 0.407, 0, 0.088, 0.083);
  wheel(stock, 9, 0.489, silver);
  stock.disk(ink, 0, 0.578, 0, 0.137, 0.02);
  stock.bar(navy, 0, 0.615, 0.073, 0.047, 0.027, 0.438, 0);
  stock.bar(flame, 0, 0.632, 0.071, 0.015, 0.008, 0.444, 0);
  stock.screw(0, 0, 0.628, 0.059, 0);
  return stock.finish('Sweep · 9');
}

// The positive Z tooth on one wheel faces the middle of a gap on the
// next. Travel along the common pitch tangent is equal and opposite.
export function driven(angle: number, axis: number, from: number, to: number) {
  return axis + PI + PI / to + ((axis - angle) * from) / to;
}
export function bridge() {
  const group = new T.Group();
  group.rotation.y = face;
  group.name = 'The multiplying train';
  const ruby = new T.Mesh(
    new T.IcosahedronGeometry(0.121, 1),
    new T.MeshPhysicalMaterial({
      color: 0x970026,
      emissive: 0x49000c,
      roughness: 0.15,
      metalness: 0.38,
      clearcoat: 1,
    }),
  );
  ruby.position.y = 0.695;
  ruby.scale.y = 0.63;
  const input = centre();
  group.add(mount(), ruby, input);
  const master = spindle(),
    sweep = indicator();
  const sides = [1, -1].map((s) => {
    const shaft = s > 0 ? master : master.clone(),
      hand = s > 0 ? sweep : sweep.clone();
    shaft.position.x = s * 1.05;
    hand.position.set(s * 1.05, 0, s * 0.725);
    group.add(shaft, hand);
    return { shaft, hand, s };
  });
  function update(angle: number) {
    input.rotation.y = angle - face;
    for (const { shaft, hand, s } of sides) {
      shaft.rotation.y = driven(input.rotation.y, (s * PI) / 2, 32, 10);
      hand.rotation.y = driven(shaft.rotation.y, s > 0 ? 0 : PI, 20, 9);
    }
  }
  update(0);
  return { group, update };
}
