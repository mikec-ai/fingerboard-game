import * as T from 'three';

export type FurnitureKind =
  'oven' | 'table' | 'bed' | 'shelf' | 'chair' | 'barrel' | 'rug' | 'bench' | 'bread' | 'clock';

import { paint as finish, metal } from '../render/finishes.ts';
type Material = T.MeshStandardMaterial;
const { PI, sin, cos } = Math;
const sides = [-1, 1];
const oak = finish(0x8c4c28),
  pine = finish(0xb36c36),
  walnut = finish(0x5b301e);
const endGrain = finish(0xd19055),
  bark = finish(0x45291e),
  espresso = finish(0x2b1815);
const brass = finish(0xe7ad51, 0.26, 0.77),
  iron = finish(0x473f38, 0.43, 0.66);
const linen = finish(0xf5e2bd),
  flax = finish(0xd4b082),
  madder = finish(0xa13526);
const indigo = finish(0x1d3f48),
  blue = finish(0x185564, 0.21),
  glaze = finish(0xe2cb9d, 0.24);
const clay = finish(0xb56036, 0.44),
  soot = finish(0x271511);
const bricks = [0x984129, 0xbc6238, 0x9f5034, 0x843e28, 0xba5531, 0xb97247].map((c) => finish(c));
const brick = (i: number) => bricks[i % bricks.length];
const ember = finish(0xed3a0b, 0.81, 0, 0xf52c04);
const orange = finish(0xff8828, 0.65, 0, 0xff5307);
const flame = finish(0xffdc6f, 0.68, 0, 0xffa010);
flame.emissiveIntensity = 3;
orange.emissiveIntensity = 1.8;

function mesh(parent: T.Group, mat: Material, geometry: T.BufferGeometry, x: number, y: number, z: number) {
  const m = new T.Mesh(geometry, mat);
  m.position.set(x, y, z);
  m.receiveShadow = m.castShadow = mat.emissive.getHex() === 0;
  parent.add(m);
  return m;
}

// A single bevel around the perimeter and end faces picks up raking light.
function panel(
  p: T.Group,
  m: Material,
  points: number[][],
  x: number,
  y: number,
  z: number,
  d: number,
  b = 0,
) {
  const outline = new T.Shape(points.map(([a, c]) => new T.Vector2(a, c)));
  const geo = new T.ExtrudeGeometry(outline, {
    depth: d - 2 * b,
    bevelEnabled: b > 0,
    bevelThickness: b,
    bevelSize: b,
    bevelSegments: 1,
  });
  geo.translate(0, 0, b - d / 2);
  return mesh(p, m, geo, x, y, z);
}
function block(
  p: T.Group,
  m: Material,
  x: number,
  y: number,
  z: number,
  w: number,
  h: number,
  d: number,
  b = 0,
) {
  if (!b) return mesh(p, m, new T.BoxGeometry(w, h, d), x, y, z);
  const a = w / 2 - b,
    c = h / 2 - b;
  return panel(
    p,
    m,
    [
      [-a, -c],
      [a, -c],
      [a, c],
      [-a, c],
    ],
    x,
    y,
    z,
    d,
    b,
  );
}
function ball(p: T.Group, m: Material, x: number, y: number, z: number, w: number, h = w, d = w, n = 10) {
  const shape = mesh(p, m, new T.SphereGeometry(1, n, 6), x, y, z);
  shape.scale.set(w, h, d);
  return shape;
}
function round(p: T.Group, m: Material, x: number, y: number, z: number, r: number, h: number, n = 12) {
  return mesh(p, m, new T.CylinderGeometry(r, r, h, n), x, y, z);
}
function lathe(p: T.Group, m: Material, x: number, y: number, z: number, profile: number[][], n = 10) {
  return mesh(
    p,
    m,
    new T.LatheGeometry(
      profile.map(([r, h]) => new T.Vector2(r, h)),
      n,
    ),
    x,
    y,
    z,
  );
}
function ring(p: T.Group, m: Material, x: number, y: number, z: number, r: number, t: number, n = 20) {
  return mesh(p, m, new T.TorusGeometry(r, t, 5, n), x, y, z);
}
function diamond(p: T.Group, m: Material, x: number, y: number, z: number, w: number, h: number, d = 0.007) {
  return panel(
    p,
    m,
    [
      [0, -h],
      [w, 0],
      [0, h],
      [-w, 0],
    ],
    x,
    y,
    z,
    d,
  );
}

function oven(p: T.Group) {
  const mortar = finish(0x71422d),
    stone = finish(0x997359),
    lime = finish(0xe8c9a0);
  // Split-log store beneath the hearth, with exposed end grain and bark.
  block(p, espresso, 0, 0.4, -0.31, 1.89, 0.8, 0.48);
  block(p, stone, 0, 0.07, -0.015, 1.985, 0.14, 1.09, 0.018);
  for (const s of sides) {
    const x = s * 0.795;
    block(p, mortar, x, 0.48, -0.016, 0.34, 0.69, 1.02);
    for (let j = 0; j < 5; j++)
      block(p, brick(j + (s + 1)), x, 0.208 + 0.134 * j, 0, 0.361, 0.13, 1.04, 0.009);
  }
  for (let j = 0; j < 3; j++) {
    for (let i = 0; i < 6 - j; i++) {
      const x = (i - 2.5 + 0.5 * j) * 0.195,
        y = 0.234 + j * 0.171,
        end = 0.449 - 0.041 * sin(i * 19 + j * 8);
      const r = 0.093 + 0.011 * sin(i * 3 + j);
      round(p, bark, x, y, end - 0.27, r, 0.54, 9).rotation.x = PI / 2;
      round(p, endGrain, x, y, end + 0.001, r * 0.84, 0.004, 9).rotation.x = PI / 2;
      block(p, oak, x, y, end + 0.004, r * 0.94, 0.009, 0.004).rotation.z = i * 4 + j;
    }
  }
  block(p, stone, 0, 0.844, 0, 2, 0.115, 1.15, 0.017);
  block(p, iron, 0, 0.913, 0.366, 1.17, 0.03, 0.39, 0.006);
  // Open-front vault. The intrados continues back into the firebox.
  const spring = 1.16,
    r = 0.483;
  const arc = (radius: number, a: number) => [radius * cos(a), spring + radius * sin(a)];
  const edge = [
    [0.97, 0.89],
    [0.97, 1.91],
    [-0.97, 1.91],
    [-0.97, 0.89],
    [-r, 0.89],
  ];
  for (let j = 0; j <= 24; j++) edge.push(arc(r, PI - (j * PI) / 24));
  edge.push([r, 0.89]);
  panel(p, lime, edge, 0, 0, -0.05, 1.014);
  block(p, soot, 0, 1.305, -0.245, 1, 0.8, 0.15);
  for (let j = 0; j < 6; j++) {
    for (let i = 0; i < 6; i++) {
      const x = (i - 2.5) * 0.19 + (j % 2) * 0.095;
      block(p, i % 2 === 0 ? bark : espresso, x, 1.008 + j * 0.112, -0.155, 0.184, 0.105, 0.055, 0.006);
    }
  }
  block(p, bark, 0, 0.926, 0.115, 0.97, 0.029, 0.55);
  // Individual hand-cut voussoirs, including a projecting limestone key.
  for (let i = 0; i < 15; i++) {
    const a = (i * PI) / 15 + 0.005,
      b = ((i + 1) * PI) / 15 - 0.005;
    const outer = i === 7 ? 0.715 : 0.665;
    panel(
      p,
      i === 7 ? stone : brick(i * 5),
      [arc(r, a), arc(outer, a), arc(outer, b), arc(r, b)],
      0,
      0,
      0.481,
      i === 7 ? 0.145 : 0.105,
      0.004,
    );
  }
  for (const s of sides) {
    for (let j = 0; j < 2; j++)
      block(p, brick(j + (s + 1)), s * 0.575, 0.968 + 0.127 * j, 0.485, 0.183, 0.124, 0.119, 0.007);
    for (let j = 0; j < 7; j++)
      block(p, brick(3 * j + s + 1), s * 0.893, 0.976 + 0.137 * j, 0.455, 0.15, 0.132, 0.085, 0.006);
  }
  block(p, oak, 0, 1.936, -0.004, 2, 0.098, 1.104, 0.012);
  block(p, walnut, 0, 1.881, 0.472, 1.96, 0.031, 0.087, 0.005);
  block(p, lime, 0, 2.138, -0.094, 1.848, 0.306, 0.898, 0.017);
  for (let i = 0; i < 10; i++)
    block(p, brick(i * 5), (i - 4.5) * 0.188, 2.276, 0.342, 0.182, 0.124, 0.089, 0.006);
  block(p, stone, 0, 2.32, -0.086, 1.938, 0.06, 0.977, 0.009);
  for (const s of sides) {
    ring(p, iron, s * 0.746, 1.32, 0.511, 0.067, 0.012, 14);
    ball(p, brass, s * 0.746, 1.389, 0.504, 0.026, 0.025, 0.043, 8);
  }

  // Three depth planes of glowing coals and tapered tongues of flame.
  block(p, ember, 0, 0.977, 0.079, 0.816, 0.059, 0.341, 0.012);
  // Slender tips lean away from the low coals and curl back into the draft.
  function plume(m: Material, x: number, z: number, h: number, w: number, phase: number) {
    const geo = new T.LatheGeometry(
      [
        [0, 0],
        [0.72, 0.02],
        [1, 0.17],
        [0.88, 0.29],
        [0.49, 0.48],
        [0.36, 0.65],
        [0.19, 0.8],
        [0, 1],
      ].map(([r, t]) => new T.Vector2(r * w, t * h)),
      7,
    );
    const pos = geo.attributes.position;
    for (let i = 0; i < pos.count; i++) {
      const t = pos.getY(i) / h;
      const u = pos.getX(i) + w * t * (0.58 * sin(6 * t + phase) - 0.61 * x);
      const v = pos.getZ(i) * 0.77 + 0.026 * sin(phase + 6 * t);
      pos.setXYZ(i, u, pos.getY(i), v);
    }
    geo.computeVertexNormals();
    mesh(p, m, geo, x, 0.975, z);
  }
  for (let i = 0; i < 9; i++) {
    const x = (i - 4) * 0.092,
      h = 0.106 + 0.34 * (1 - Math.abs(x) * 1.6) + 0.115 * sin(i * 17);
    const z = 0.11 + 0.08 * sin(i * 2);
    plume(orange, x, z, h, 0.067 + 0.017 * sin(i * 1.8), i * 2.9);
    plume(flame, x, z + 0.041, h * 0.63, 0.047, i * 2.9);
  }
  for (let j = 0; j < 3; j++) {
    const log = round(p, soot, 0.013 * j, 0.989 + j * 0.035, 0.296 - j * 0.074, 0.047, 0.729, 9);
    log.rotation.set(0.02, j * 0.216 - 0.23, PI / 2);
  }
  for (let i = 0; i < 23; i++) {
    const coal = mesh(
      p,
      i % 4 === 0 ? orange : i % 3 === 0 ? ember : bark,
      new T.IcosahedronGeometry(0.035),
      -0.4 + 0.036 * i,
      0.952 + 0.023 * sin(i),
      0.335 + 0.042 * cos(i * 1.4),
    );
    coal.rotation.z = i;
  }
}

function worktop(p: T.Group, bench = false) {
  const w = bench ? 1.48 : 1.9,
    d = bench ? 0.44 : 0.9,
    h = bench ? 0.47 : 0.82;
  const count = bench ? 2 : 4;
  for (let i = 0; i < count; i++)
    block(
      p,
      [pine, oak, pine, pine][i],
      0,
      h - 0.035,
      ((i + 0.5 - count / 2) * d) / count,
      w,
      0.07,
      d / count - 0.003,
      0.008,
    );
  for (const s of sides) {
    const x = s * (w / 2 - 0.212);
    block(p, walnut, x, h - 0.119, 0, 0.123, 0.117, d - 0.073, 0.009);
    block(p, oak, x, 0.095, 0, 0.128, 0.11, d - 0.065, 0.014);
    for (const j of sides) {
      const z = j * (d / 2 - 0.116);
      lathe(
        p,
        oak,
        x,
        0,
        z,
        [
          [0.066, 0],
          [0.072, 0.024],
          [0.055, 0.079],
          [0.059, 0.137],
          [0.043, h * 0.47],
          [0.056, h * 0.58],
          [0.059, h * 0.66],
          [0.052, h * 0.7],
          [0.063, h - 0.097],
        ],
        9,
      );
      round(p, brass, x, h * 0.67, z, 0.061, 0.014);
    }
    block(p, walnut, s * (w / 2 - 0.118), 0.195, 0, 0.032, 0.142, 0.055, 0.005).rotation.z = s * 0.22;
    block(p, oak, 0, h - 0.115, s * (d / 2 - 0.108), w - 0.43, 0.091, 0.055, 0.005);
    for (const j of sides)
      round(p, brass, x, h - 0.115, j * (d / 2 - 0.078), 0.014, 0.012, 8).rotation.x = PI / 2;
  }
  block(p, walnut, 0, 0.175, 0, w - 0.127, 0.109, 0.088, 0.009);
  for (const s of sides) block(p, oak, s * (w / 2 - 0.212), 0.177, 0, 0.104, 0.12, d - 0.16, 0.009);
}

function chair(p: T.Group) {
  block(p, oak, 0, 0.438, 0.01, 0.48, 0.056, 0.48, 0.009);
  for (const s of sides) {
    for (const t of sides) {
      const x = s * 0.175,
        z = t * 0.163;
      const leg = lathe(
        p,
        walnut,
        x,
        0,
        z,
        [
          [0.023, 0],
          [0.032, 0.023],
          [0.022, 0.113],
          [0.028, 0.181],
          [0.023, 0.278],
          [0.035, 0.343],
          [0.034, 0.42],
        ],
        8,
      );
      leg.rotation.z = s * 0.049;
      leg.position.y = 0.0012;
    }
    block(p, oak, s * 0.166, 0.167, 0, 0.029, 0.034, 0.344, 0.004);
    block(p, walnut, s * 0.187, 0.737, -0.19, 0.05, 0.613, 0.057, 0.006);
    ball(p, pine, s * 0.187, 1.051, -0.19, 0.039);
  }
  block(p, walnut, 0, 0.15, 0.163, 0.347, 0.034, 0.03, 0.004);
  for (let i = -2; i <= 2; i++) round(p, oak, i * 0.06, 0.669, -0.19, 0.012, 0.42, 8);
  panel(
    p,
    pine,
    [
      [-0.18, -0.073],
      [0.18, -0.073],
      [0.18, 0.06],
      [0.107, 0.071],
      [0, 0.113],
      [-0.107, 0.071],
      [-0.18, 0.06],
    ],
    0,
    0.935,
    -0.19,
    0.054,
    0.005,
  );
  diamond(p, walnut, 0, 0.935, -0.16, 0.087, 0.056);
  diamond(p, brass, 0, 0.935, -0.155, 0.044, 0.028);
}

function shelf(p: T.Group) {
  block(p, walnut, 0, 1, -0.176, 1.245, 1.93, 0.044, 0.008);
  for (let i = -4; i <= 4; i++) block(p, i % 2 ? oak : walnut, i * 0.128, 1, -0.148, 0.125, 1.85, 0.012);
  for (const s of sides) block(p, oak, s * 0.604, 0.982, 0, 0.068, 1.964, 0.378, 0.008);
  for (const y of [0.05, 0.546, 0.91, 1.254, 1.6, 1.96])
    block(p, y === 1.96 ? pine : oak, 0, y, 0, 1.3, 0.061, 0.4, 0.007);
  for (const s of sides) {
    block(p, pine, s * 0.285, 0.292, 0.14, 0.551, 0.413, 0.056, 0.008);
    block(p, oak, s * 0.285, 0.292, 0.174, 0.453, 0.318, 0.021, 0.007);
    ball(p, brass, s * 0.095, 0.294, 0.191, 0.021, 0.021, 0.017, 8);
  }
  function jug(x: number, y: number, m: Material) {
    lathe(
      p,
      m,
      x,
      y,
      0,
      [
        [0.064, 0],
        [0.078, 0.017],
        [0.095, 0.092],
        [0.085, 0.141],
        [0.05, 0.17],
        [0.046, 0.221],
        [0.055, 0.235],
        [0.043, 0.237],
        [0.039, 0.215],
        [0.036, 0.166],
      ],
      10,
    );
    round(p, espresso, x, y + 0.184, 0, 0.038, 0.003, 10);
    round(p, m === blue ? glaze : blue, x, y + 0.075, 0, 0.093, 0.015, 11);
    ring(p, m, x + 0.081, y + 0.143, 0, 0.058, 0.012, 9);
  }
  jug(-0.419, 1.631, blue);
  jug(-0.116, 1.631, glaze);
  jug(0.205, 1.631, clay);
  for (let i = 0; i < 4; i++) {
    const x = (i - 1.5) * 0.257,
      h = i % 2 ? 0.198 : 0.245;
    round(p, i % 2 ? glaze : blue, x, 1.285 + h / 2, 0.014, 0.108, h);
    round(p, brass, x, 1.29 + h, 0.014, 0.115, 0.02);
    round(p, walnut, x, 1.307 + h, 0.014, 0.026, 0.021, 8);
    block(p, linen, x, 1.285 + h / 2, 0.121, 0.115, 0.07, 0.006);
    diamond(p, madder, x, 1.285 + h / 2, 0.126, 0.028, 0.022, 0.004);
  }
  for (let i = 0; i < 2; i++) jug(i * 0.31 - 0.4, 0.941, i ? blue : clay);
  for (let i = 0; i < 6; i++) {
    const x = 0.329;
    lathe(
      p,
      i % 2 ? glaze : blue,
      x,
      0.953 + i * 0.034,
      0.012,
      [
        [0.078, 0],
        [0.105, 0.013],
        [0.138, 0.032],
        [0.142, 0.043],
        [0.13, 0.044],
        [0.094, 0.02],
        [0, 0.019],
      ],
      9,
    );
  }
  for (let i = 0; i < 3; i++) {
    const x = (i - 1) * 0.362;
    block(p, pine, x, 0.704, 0, 0.337, 0.25, 0.314, 0.008);
    block(p, oak, x, 0.702, 0.161, 0.281, 0.198, 0.017, 0.004);
    block(p, iron, x, 0.701, 0.177, 0.115, 0.05, 0.017, 0.003);
    block(p, brass, x, 0.709, 0.192, 0.081, 0.023, 0.014);
  }
}

function bed(p: T.Group) {
  for (const s of sides) {
    block(p, oak, s * 0.636, 0.302, 0, 0.067, 0.16, 1.89, 0.009);
    const h = s === 1 ? 0.66 : 1.04;
    for (const j of sides) {
      block(p, walnut, j * 0.638, h / 2, s * 0.94, 0.097, h, 0.095, 0.009);
      round(p, brass, j * 0.638, h, s * 0.94, 0.051, 0.028);
      ball(p, pine, j * 0.638, h + 0.064, s * 0.94, 0.054, 0.067, 0.054);
    }
    block(p, oak, 0, h / 2 + 0.104, s * 0.943, 1.228, h - 0.209, 0.074, 0.012);
    block(p, pine, 0, h - 0.065, s * 0.943, 1.281, 0.068, 0.089, 0.009);
    for (let j = -2; j <= 2; j++) {
      block(p, walnut, j * 0.228, h - 0.221, s * 0.943 + 0.041, 0.215, 0.214, 0.012);
      block(p, oak, j * 0.228, h - 0.221, s * 0.943 + 0.051, 0.189, 0.187, 0.016, 0.005);
      diamond(p, pine, j * 0.228, h - 0.221, s * 0.943 + 0.061, 0.07, 0.068);
      diamond(p, brass, j * 0.228, h - 0.221, s * 0.943 + 0.065, 0.032, 0.026);
    }
  }
  block(p, linen, 0, 0.458, 0, 1.259, 0.204, 1.84, 0.058);
  block(p, indigo, 0, 0.544, 0.176, 1.31, 0.135, 1.476, 0.046);
  block(p, madder, 0, 0.623, 0.486, 1.32, 0.043, 0.572, 0.016);
  for (const s of sides) {
    const pillow = ball(p, linen, s * 0.306, 0.632, -0.639, 0.31, 0.118, 0.264, 16);
    pillow.rotation.set(0.12, s * 0.08, 0.046 * s);
    for (const z of [0.264, 0.301, 0.67, 0.708]) block(p, flax, s * 0.654, 0.557, z, 0.017, 0.131, 0.014);
    block(p, madder, s * 0.655, 0.527, 0.485, 0.018, 0.184, 0.569);
    for (const offset of [0.192, 0.229]) block(p, flax, 0, 0.646, 0.486 + s * offset, 1.319, 0.006, 0.015);
  }
  for (let j = -3; j <= 3; j++) {
    diamond(p, flax, j * 0.175, 0.647, 0.486, 0.071, 0.109).rotation.x = -PI / 2;
    diamond(p, indigo, j * 0.175, 0.651, 0.486, 0.037, 0.063).rotation.x = -PI / 2;
  }
}

function barrel(p: T.Group) {
  const radius = (y: number) => 0.252 + 0.053 * sin((PI * y) / 0.8);
  const profile = Array.from({ length: 7 }, (_, i) => [radius((i * 0.8) / 6) - 0.008, (i * 0.8) / 6]);
  lathe(p, bark, 0, 0, 0, profile, 18);
  for (let i = 0; i < 18; i++) {
    const shape = new T.LatheGeometry(
      profile.map(([r, y]) => new T.Vector2(r + 0.008, y)),
      2,
      (i * PI) / 9,
      PI / 9 - 0.009,
    );
    mesh(p, [oak, pine, oak, walnut, oak][i % 5], shape, 0, 0, 0);
  }
  for (const y of [0.084, 0.235, 0.571, 0.723]) {
    const r = radius(y);
    lathe(
      p,
      iron,
      0,
      y,
      0,
      [
        [r - 0.012, -0.025],
        [radius(y - 0.022) + 0.007, -0.022],
        [radius(y + 0.022) + 0.007, 0.022],
        [r - 0.012, 0.025],
      ],
      22,
    );
    for (let i = 0; i < 6; i++) {
      const dot = mesh(
        p,
        brass,
        new T.IcosahedronGeometry(0.009),
        sin((i * PI) / 3) * (r + 0.008),
        y,
        cos((i * PI) / 3) * (r + 0.008),
      );
      dot.rotation.y = i;
    }
  }
  round(p, pine, 0, 0.764, 0, 0.251, 0.031, 24);
  for (const x of [-0.16, -0.08, 0, 0.08, 0.16])
    block(p, bark, x, 0.78, 0, 0.004, 0.002, 2 * Math.sqrt(0.248 ** 2 - x * x));
  round(p, endGrain, 0.11, 0.79, 0, 0.025, 0.022);
  ring(p, oak, 0, 0.786, 0, 0.246, 0.013, 26).rotation.x = PI / 2;
}

function rug(p: T.Group) {
  const tapestry = new T.Group();
  tapestry.rotation.x = -PI / 2;
  p.add(tapestry);
  block(tapestry, madder, 0, 0, 0.009, 1.89, 1.5, 0.018, 0.005);
  for (const s of sides) {
    for (let j = 0; j < 49; j++) {
      const strand = block(tapestry, flax, s * 0.969, j * 0.0304 - 0.73, 0.006, 0.057, 0.019, 0.009);
      strand.rotation.z = 0.098 * sin(j * 22);
    }
    for (const [d, w] of [
      [0.045, 0.016],
      [0.127, 0.083],
      [0.21, 0.016],
    ]) {
      const m = w > 0.05 ? indigo : flax;
      block(tapestry, m, s * (0.944 - d), 0, 0.019, w, 1.5 - d * 2 + w, 0.002);
      block(tapestry, m, 0, s * (0.75 - d), 0.019, 1.888 - d * 2 - w, w, 0.002);
    }
    for (let j = -6; j <= 6; j++) diamond(tapestry, flax, j * 0.123, s * 0.623, 0.021, 0.039, 0.031, 0.002);
    for (let j = -4; j <= 4; j++) diamond(tapestry, flax, s * 0.817, j * 0.133, 0.021, 0.031, 0.04, 0.002);
    for (const x of [-0.586, -0.262, 0.262, 0.586]) {
      const y = s * 0.355;
      diamond(tapestry, indigo, x, y, 0.019, 0.084, 0.115, 0.002);
      diamond(tapestry, flax, x, y, 0.021, 0.044, 0.074, 0.002);
    }
  }
  for (const x of [-0.491, 0, 0.491]) {
    const scale = x === 0 ? 1 : 0.651;
    for (const [i, m] of [flax, indigo, madder, flax].entries())
      diamond(
        tapestry,
        m,
        x,
        0,
        0.023 + i * 0.002,
        (0.319 - i * 0.077) * scale,
        (0.48 - i * 0.111) * scale,
        0.002,
      );
  }
}

function bread(p: T.Group) {
  // Sink three diagonal scores into the crust. The exposed crumb expands
  // along each cut and changes from golden brown to pale wheat.
  const crust = new T.SphereGeometry(1, 42, 26);
  const pos = crust.attributes.position;
  const colors: number[] = [];
  for (let i = 0; i < pos.count; i++) {
    const a = pos.getX(i),
      b = pos.getY(i),
      c = pos.getZ(i);
    const score = Math.min(...[-0.43, 0, 0.43].map((k) => Math.abs(a + k - 0.26 * c)));
    const split = Math.max(0, 1 - score / 0.142) * T.MathUtils.smoothstep(b, 0.39, 0.89);
    const y = Math.max(0, 0.046 + b * 0.068 - split * 0.014);
    pos.setXYZ(i, a * 0.14, y, c * 0.084);
    const wheat = new T.Color(0xb45613).lerp(new T.Color(0xe99236), 0.37 + 0.27 * sin(i * 0.83));
    wheat.lerp(new T.Color(0xffdea0), Math.min(1, 1.83 * split));
    colors.push(wheat.r, wheat.g, wheat.b);
  }
  crust.setAttribute('color', new T.Float32BufferAttribute(colors, 3));
  crust.computeVertexNormals();
  mesh(p, loaf.clone(), crust, 0, 0, 0);
}
const loaf = new T.MeshStandardMaterial({ vertexColors: true, roughness: 0.86 });

function clock(p: T.Group) {
  // Plinth, narrow waist, pendulum and a round arched hood.
  block(p, walnut, 0, 0.215, 0, 0.504, 0.382, 0.291, 0.014);
  block(p, bark, 0, 0.057, 0, 0.579, 0.114, 0.341, 0.013);
  block(p, oak, 0, 0.232, 0.153, 0.386, 0.184, 0.019, 0.007);
  diamond(p, walnut, 0, 0.232, 0.164, 0.144, 0.076);
  diamond(p, brass, 0, 0.232, 0.17, 0.054, 0.037);
  for (const y of [0.421, 1.312, 1.375]) block(p, oak, 0, y, 0, 0.55, 0.06, 0.327, 0.009);
  block(p, espresso, 0, 0.868, -0.086, 0.431, 0.868, 0.109, 0.008);
  for (const s of sides) {
    block(p, walnut, 0.196 * s, 0.87, 0, 0.064, 0.864, 0.281, 0.007);
    block(p, pine, 0.196 * s, 0.87, 0.141, 0.023, 0.842, 0.009);
    round(p, brass, s * 0.089, 1.114, 0, 0.005, 0.39, 6);
    lathe(
      p,
      brass,
      s * 0.089,
      0.825,
      0,
      [
        [0, 0],
        [0.029, 0.018],
        [0.029, 0.19],
        [0.017, 0.211],
        [0, 0.22],
      ],
      10,
    );
  }
  round(p, brass, 0, 0.996, 0.078, 0.012, 0.65, 8);
  ball(p, brass, 0, 0.675, 0.08, 0.132, 0.132, 0.046, 18);
  ring(p, brass, 0, 0.675, 0.111, 0.103, 0.009);
  block(p, walnut, 0, 1.578, 0, 0.524, 0.403, 0.301, 0.009);
  function face(m: Material, z: number, r: number, d: number) {
    round(p, m, 0, 1.638, z, r, d, 36).rotation.x = PI / 2;
  }
  face(oak, -0.002, 0.292, 0.303);
  face(brass, 0.143, 0.239, 0.021);
  face(linen, 0.156, 0.209, 0.013);
  ring(p, brass, 0, 1.638, 0.16, 0.225, 0.016, 32);
  ring(p, oak, 0, 1.638, 0.163, 0.151, 0.003, 26);
  for (let j = 0; j < 12; j++) {
    const a = (j * PI) / 6;
    block(p, espresso, 0.178 * sin(a), 1.638 + 0.178 * cos(a), 0.166, 0.012, 0.032, 0.005).rotation.z = -a;
  }
  for (const [name, l] of [
    ['hour', 0.107],
    ['minute', 0.152],
  ] as const) {
    const needle = panel(
      p,
      espresso,
      [
        [-0.006, -0.033],
        [0.006, -0.033],
        [0.012, l * 0.55],
        [0, l],
        [-0.012, l * 0.55],
      ],
      0,
      1.638,
      0.172,
      0.009,
    );
    needle.name = name;
  }
  ball(p, brass, 0, 1.638, 0.181, 0.019, 0.019, 0.009, 8);
  for (const s of sides) {
    const x = s * 0.249;
    lathe(
      p,
      pine,
      x,
      1.405,
      0.126,
      [
        [0.031, 0],
        [0.035, 0.027],
        [0.021, 0.049],
        [0.023, 0.303],
        [0.032, 0.334],
        [0.031, 0.364],
      ],
      9,
    );
  }
  lathe(
    p,
    brass,
    0,
    1.916,
    0,
    [
      [0.032, 0],
      [0.023, 0.031],
      [0.04, 0.054],
      [0, 0.084],
    ],
    12,
  );
}

/** Dimensions are metres. The floor is Y=0 and the front faces +Z. */
export function furniture(kind: FurnitureKind): T.Group {
  const group = new T.Group();
  group.name = kind;
  const build: Record<FurnitureKind, (p: T.Group) => void> = {
    oven,
    table: worktop,
    bed,
    shelf,
    chair,
    barrel,
    rug,
    bench: (p) => worktop(p, true),
    bread,
    clock,
  };
  build[kind](group);
  return group;
}
