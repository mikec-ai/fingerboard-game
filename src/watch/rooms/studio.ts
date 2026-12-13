// Personal effects share construction, metal finishes and tabletop scale
// with the full-size joinery. Positive Z faces the viewer.
import * as T from 'three';
import { paint, metal } from '../render/finishes.ts';
import {
  ball,
  block,
  round,
  lathe,
  ring,
  mesh,
  panel,
  diamond,
  brass,
  iron,
  oak,
  pine,
  bark,
  espresso,
  walnut,
  linen,
  flax,
  indigo,
  madder,
  blue,
  glaze,
  clay,
} from './joinery.ts';

const { PI, sin, cos } = Math;
const sides = [-1, 1];
type Surface = T.MeshStandardMaterial;
const brassLight = metal('gilt'),
  copper = metal('copper'),
  steel = metal('silver');
const green = paint(0x486245),
  sage = paint(0x78934c),
  ochre = paint(0xf0ba45),
  rose = paint(0xdc675c),
  cream = paint(0xf3d6a1),
  charcoal = paint(0x1d1822),
  violet = paint(0x7367b3);
const sideGrain = paint(0x99532c, 0.47),
  varnish = paint(0xbb6527, 0.36),
  redLeather = paint(0x7c3026, 0.52);

function circle(p: T.Group, m: Surface, x: number, y: number, z: number, r: number, t: number, n = 20) {
  ring(p, m, x, y, z, r, t, n).rotation.x = PI / 2;
}
function frame(parent: T.Group, x = 0, y = 0, z = 0, yaw = 0) {
  const g = new T.Group();
  parent.add(g);
  g.position.set(x, y, z);
  g.rotation.y = yaw;
  return g;
}
type Point = [number, number, number];
function wire(p: T.Group, m: Surface, r: number, path: Point[], steps = 10) {
  const curve = new T.CatmullRomCurve3(path.map((point) => new T.Vector3(...point)));
  return mesh(p, m, new T.TubeGeometry(curve, steps, r, 5), 0, 0, 0);
}
function books(parent: T.Group) {
  const colors = [redLeather, indigo, green];
  for (let i = 0; i < 3; i++) {
    const h = i * 0.081,
      w = 0.425 - i * 0.03,
      d = 0.303 - i * 0.022;
    const p = frame(parent, 0, h, -0.008, [0.02, -0.11, 0.18][i]);
    const cover = colors[i];
    block(p, flax, 0, 0.04, 0, w - 0.023, 0.056, d - 0.02, 0.004);
    for (const y of [0.006, 0.074]) block(p, cover, 0, y, 0, w, 0.012, d, 0.004);
    for (const y of [0.023, 0.032, 0.056]) block(p, linen, 0, y, 0, w - 0.02, 0.002, d - 0.018);
    const z = d * 0.5 - 0.014;
    round(p, cover, 0, 0.04, z, 0.04, w, 12).rotation.z = PI / 2;
    for (const s of sides)
      for (const t of [0.29, 0.39])
        round(p, brassLight, s * w * t, 0.04, z, 0.041, 0.006, 12).rotation.z = PI / 2;
    block(p, brass, 0, 0.041, z + 0.04, 0.102, 0.02, 0.003);
    if (i === 2) {
      for (const s of sides) {
        block(p, brass, 0, 0.081, s * 0.092, 0.303, 0.003, 0.005);
        block(p, brass, s * 0.15, 0.081, 0, 0.005, 0.003, 0.18);
      }
      diamond(p, brass, 0, 0.082, 0, 0.071, 0.063, 0.002).rotation.x = -PI / 2;
      diamond(p, cover, 0, 0.084, 0, 0.061, 0.053, 0.002).rotation.x = -PI / 2;
      circle(p, brassLight, 0, 0.085, 0, 0.029, 0.004);
    }
  }
}

function papers(parent: T.Group) {
  for (let j = 0; j < 3; j++) {
    const p = frame(parent, -0.057 + j * 0.026, 0.005 * j, -0.01 + j * 0.013, [0.17, -0.07, 0.04][j]);
    block(p, [flax, cream, linen][j], 0, 0.0025, 0, 0.409, 0.005, 0.317);
    for (let i = 0; i < 7; i++) {
      const w = 0.095 + 0.084 * (1 + sin(1.42 * i));
      block(p, iron, -0.16 + w * 0.5, 0.0056, i * 0.024 - 0.086, w, 0.0012, 0.004);
    }
    if (j === 2) {
      round(p, madder, 0.133, 0.012, 0.094, 0.043, 0.011, 16);
      circle(p, redLeather, 0.134, 0.018, 0.094, 0.031, 0.004);
      diamond(p, redLeather, 0.132, 0.019, 0.094, 0.015, 0.025, 0.004).rotation.x = -PI / 2;
      block(p, charcoal, -0.079, 0.006, -0.125, 0.163, 0.001, 0.009);
    }
  }
  const pot = frame(parent, 0.227, 0, -0.142);
  lathe(
    pot,
    blue,
    0,
    0,
    0,
    [
      [0.04, 0],
      [0.062, 0.018],
      [0.062, 0.083],
      [0.039, 0.095],
      [0.037, 0.112],
      [0.024, 0.112],
      [0.024, 0.078],
    ],
    14,
  );
  circle(pot, brass, 0, 0.106, 0, 0.033, 0.008);
  round(pot, charcoal, 0, 0.098, 0, 0.026, 0.003);
  const pen = frame(pot, 0, 0.098, 0, -0.51);
  pen.rotation.z = 0.38;
  round(pen, brass, 0, 0.099, 0, 0.006, 0.24, 6);
  for (const s of sides)
    for (let j = 0; j < 19; j++) {
      const w = 0.039 * sin((PI * (j + 1)) / 20);
      ball(
        pen,
        j % 5 === 1 ? flax : linen,
        s * w * 0.55,
        0.153 + j * 0.011,
        0,
        w * 0.75,
        0.008,
        0.006,
        6,
      ).rotation.z = 0.36 * s;
    }
}
function bell(p: T.Group) {
  lathe(
    p,
    brass,
    0,
    0,
    0,
    [
      [0.13, 0.004],
      [0.16, 0.004],
      [0.164, 0.018],
      [0.135, 0.043],
      [0.12, 0.07],
      [0.098, 0.149],
      [0.087, 0.201],
      [0.075, 0.228],
      [0.042, 0.246],
      [0.017, 0.254],
      [0, 0.25],
    ],
    28,
  );
  for (const [r, y] of [
    [0.156, 0.018],
    [0.124, 0.072],
    [0.09, 0.203],
    [0.086, 0.212],
  ])
    circle(p, brassLight, 0, y, 0, r, 0.005);
  for (let i = 0; i < 16; i++) {
    const a = (PI * i) / 8;
    const g = frame(p, 0.107 * sin(a), 0.115, 0.107 * cos(a), a);
    diamond(g, copper, 0, 0, 0, 0.013, 0.023, 0.009).rotation.x = -0.287;
  }
  lathe(
    p,
    walnut,
    0,
    0.235,
    0,
    [
      [0.02, 0],
      [0.029, 0.038],
      [0.018, 0.083],
      [0.031, 0.145],
      [0.034, 0.176],
      [0.018, 0.211],
      [0, 0.211],
    ],
    14,
  );
  for (const y of [0.264, 0.28, 0.409]) round(p, brass, 0, y, 0, 0.032, 0.014);
  ball(p, brassLight, 0, 0.452, 0, 0.021);
}
function tea(parent: T.Group) {
  // Fired cobalt glaze, gilded rims, and porcelain with a pool of tea.
  const p = frame(parent, -0.057, 0, -0.033, -0.1);
  lathe(
    p,
    blue,
    0,
    0,
    0,
    [
      [0.051, 0],
      [0.074, 0.009],
      [0.117, 0.058],
      [0.122, 0.101],
      [0.109, 0.16],
      [0.085, 0.178],
      [0.087, 0.199],
      [0.065, 0.199],
      [0.065, 0.16],
    ],
    24,
  );
  lathe(
    p,
    glaze,
    0,
    0.197,
    0,
    [
      [0.089, 0],
      [0.084, 0.014],
      [0.055, 0.034],
      [0, 0.039],
    ],
    24,
  );
  for (const [r, y] of [
    [0.089, 0.193],
    [0.091, 0.202],
    [0.121, 0.09],
  ])
    circle(p, brassLight, 0, y, 0, r, 0.004);
  ball(p, brass, 0, 0.245, 0, 0.021);
  wire(
    p,
    blue,
    0.014,
    [
      [-0.089, 0.169, 0],
      [-0.167, 0.196, 0],
      [-0.191, 0.133, 0],
      [-0.158, 0.082, 0],
      [-0.097, 0.062, 0],
    ],
    16,
  );
  wire(p, blue, 0.024, [
    [0.094, 0.068, 0],
    [0.153, 0.102, 0],
    [0.162, 0.168, 0],
    [0.204, 0.203, 0],
  ]);
  ball(p, blue, 0.117, 0.09, 0, 0.043, 0.059, 0.046).rotation.z = -0.75;
  const cup = frame(parent, 0.189, 0, 0.079, 0.27);
  lathe(
    cup,
    glaze,
    0,
    0,
    0,
    [
      [0, 0],
      [0.082, 0],
      [0.104, 0.021],
      [0.108, 0.029],
      [0.099, 0.031],
      [0.077, 0.018],
      [0, 0.013],
    ],
    18,
  );
  lathe(
    cup,
    glaze,
    0,
    0.013,
    0,
    [
      [0.028, 0],
      [0.044, 0.015],
      [0.064, 0.042],
      [0.068, 0.09],
      [0.061, 0.089],
      [0.058, 0.052],
      [0, 0.023],
    ],
    18,
  );
  circle(cup, brass, 0, 0.102, 0, 0.065, 0.003);
  circle(cup, brass, 0, 0.03, 0, 0.104, 0.003);
  ring(cup, glaze, 0.072, 0.066, 0, 0.024, 0.007, 12);
  round(cup, espresso, 0, 0.089, 0, 0.061, 0.001, 18);
}

function sewing(p: T.Group) {
  // A tambour embroidery hoop, two bobbins and a pair of dressmaking shears.
  const hoop = frame(p, -0.078, 0, 0.004);
  round(hoop, linen, 0, 0.012, 0, 0.142, 0.012, 30);
  circle(hoop, oak, 0, 0.016, 0, 0.146, 0.011, 28);
  circle(hoop, pine, 0, 0.022, 0, 0.139, 0.005, 28);
  for (let i = 0; i < 10; i++) {
    const a = (i * PI) / 5;
    ball(
      hoop,
      i % 2 ? blue : indigo,
      0.046 * sin(a),
      0.019,
      0.046 * cos(a),
      0.01,
      0.005,
      0.04,
      7,
    ).rotation.y = a;
  }
  for (const s of sides) {
    const z = s * 0.092;
    round(p, pine, 0.173, 0.081, z, 0.029, 0.162);
    for (const y of [0.013, 0.15]) round(p, oak, 0.173, y, z, 0.056, 0.023, 16);
    round(p, s > 0 ? madder : blue, 0.173, 0.081, z, 0.047, 0.114, 18);
    for (let i = 0; i < 8; i++)
      circle(p, s > 0 ? redLeather : indigo, 0.173, 0.035 + i * 0.013, z, 0.047, 0.002, 14);
    circle(hoop, brass, -0.07, 0.038, s * 0.029, 0.025, 0.005, 12);
    block(hoop, steel, 0.017, 0.038, -s * 0.007, 0.159, 0.008, 0.013).rotation.y = s * 0.23;
  }
  ball(hoop, brass, 0.003, 0.044, 0, 0.01);
}

function trunk(p: T.Group) {
  // Travel chest with a barrel-vault lid, leather straps and railway labels.
  block(p, bark, 0, 0.209, 0, 0.957, 0.413, 0.506, 0.012);
  for (let j = 0; j < 4; j++)
    block(p, j % 2 ? walnut : oak, 0, 0.069 + j * 0.092, 0, 0.974, 0.088, 0.531, 0.006);
  const lid = new T.Group();
  p.add(lid);
  lid.rotation.y = PI / 2;
  const shape = Array.from({ length: 21 }, (_, i) => [
    0.265 * cos((i * PI) / 20),
    0.173 * sin((i * PI) / 20),
  ]);
  panel(lid, oak, shape, 0, 0.404, 0, 0.954, 0.005);
  for (const y of [0.028, 0.377, 0.41]) block(p, redLeather, 0, y, 0, 0.99, 0.031, 0.556, 0.005);
  for (const s of sides) {
    const x = s * 0.312;
    block(p, redLeather, x, 0.204, 0, 0.062, 0.376, 0.554, 0.005);
    for (let j = 0; j < 20; j++) {
      const a = ((j + 0.5) * PI) / 20;
      const strap = block(p, redLeather, x, 0.404 + 0.178 * sin(a), 0.271 * cos(a), 0.062, 0.012, 0.044);
      strap.rotation.x = Math.atan2(0.178 * cos(a), 0.271 * sin(a));
    }
    for (const y of [0.054, 0.365]) {
      block(p, brass, s * 0.445, y, 0, 0.09, 0.069, 0.554, 0.005);
      for (const u of [0.026, -0.026]) ball(p, brassLight, s * 0.445 + u, y, 0.277, 0.007);
    }
    block(p, brass, x, 0.291, 0.278, 0.074, 0.078, 0.01, 0.004);
    block(p, redLeather, x, 0.291, 0.284, 0.049, 0.052, 0.004);
  }
  block(p, brass, 0, 0.372, 0.278, 0.131, 0.123, 0.013, 0.005);
  ball(p, espresso, 0, 0.368, 0.28, 0.014, 0.023, 0.004);
  for (const x of [-0.178, 0.142]) {
    const label = frame(p, x, 0.219, 0.269);
    label.rotation.z = x * 2;
    block(label, cream, 0, 0, 0, 0.134, 0.089, 0.004);
    diamond(label, indigo, 0, 0, 0.004, 0.05, 0.033, 0.003);
    diamond(label, cream, 0, 0, 0.006, 0.025, 0.018, 0.002);
  }
}
function violin(p: T.Group) {
  // The bouts are lofted from a half-outline and mirrored along the strings.
  const outline = [
    [-0.35, 0],
    [-0.342, 0.048],
    [-0.322, 0.091],
    [-0.29, 0.118],
    [-0.236, 0.132],
    [-0.203, 0.126],
    [-0.167, 0.102],
    [-0.143, 0.106],
    [-0.138, 0.082],
    [-0.112, 0.063],
    [-0.081, 0.063],
    [-0.06, 0.08],
    [-0.051, 0.099],
    [-0.032, 0.091],
    [0, 0.107],
    [0.037, 0.108],
    [0.071, 0.091],
    [0.088, 0.066],
    [0.099, 0.032],
    [0.1, 0],
  ];
  const points = [
    ...outline,
    ...outline
      .slice(1, -1)
      .reverse()
      .map(([x, z]) => [x, -z]),
  ];
  for (const [y, thickness, m] of [
    [0.005, 0.01, varnish],
    [0.033, 0.049, sideGrain],
    [0.058, 0.012, varnish],
  ] as const)
    panel(p, m, points, 0, y, 0, thickness, 0.002).rotation.x = -PI / 2;
  const border: Point[] = points.map(([x, z]) => [(x + 0.12) * 0.956 - 0.12, 0.064, z * 0.926]);
  wire(p, espresso, 0.0025, [...border, border[0]], 96);
  block(p, sideGrain, 0.209, 0.033, 0, 0.274, 0.036, 0.035, 0.006);
  block(p, charcoal, 0.099, 0.071, 0, 0.307, 0.014, 0.043, 0.003);
  panel(
    p,
    espresso,
    [
      [-0.344, -0.016],
      [-0.246, -0.043],
      [-0.246, 0.043],
      [-0.344, 0.016],
    ],
    0,
    0.079,
    0,
    0.013,
    0.003,
  ).rotation.x = -PI / 2;
  block(p, cream, -0.144, 0.082, 0, 0.014, 0.04, 0.089, 0.004);
  ball(p, sideGrain, 0.34, 0.055, 0, 0.037, 0.041, 0.03);
  ring(p, varnish, 0.341, 0.058, 0.024, 0.021, 0.006, 14);
  for (const s of sides) {
    const path: Point[] = [
      [-0.221, 0.066, s * 0.073],
      [-0.204, 0.066, s * 0.079],
      [-0.182, 0.066, s * 0.053],
      [-0.094, 0.066, s * 0.042],
      [-0.088, 0.066, s * 0.034],
    ];
    wire(p, espresso, 0.004, path, 16);
    for (const i of [0, path.length - 1]) ball(p, espresso, ...path[i], 0.007, 0.002, 0.007, 7);
    for (let j = 0; j < 2; j++) {
      const z = s * (0.005 + 0.009 * j);
      wire(
        p,
        linen,
        0.0015,
        [
          [-0.287, 0.089, z],
          [-0.144, 0.104, z],
          [0.25, 0.084, z],
        ],
        4,
      );
      const x = 0.258 + s * 0.007 + j * 0.038;
      round(p, espresso, x, 0.043, s * 0.032, 0.007, 0.046, 6).rotation.x = PI / 2;
      ball(p, charcoal, x, 0.043, s * 0.056, 0.011, 0.017, 0.013, 8);
    }
  }
  block(p, oak, 0, 0.018, 0.152, 0.753, 0.011, 0.01, 0.002);
  block(p, charcoal, 0.29, 0.012, 0.152, 0.079, 0.023, 0.016, 0.002);
  block(p, linen, -0.011, 0.005, 0.152, 0.679, 0.004, 0.006);
}

function mechanism(p: T.Group) {
  // Brass pocket chronometer with recessed steel barrel and open-spoke train.
  const body = frame(p, -0.102, 0, 0);
  round(body, brass, 0, 0.039, 0, 0.193, 0.076, 40);
  round(body, indigo, 0, 0.078, 0, 0.181, 0.014, 40);
  circle(body, brassLight, 0, 0.084, 0, 0.187, 0.009, 36);
  round(body, iron, 0, 0.087, 0, 0.144, 0.012, 36);
  for (let i = 0; i < 48; i++) {
    const a = (PI * i) / 24;
    block(body, linen, 0.165 * sin(a), 0.09, 0.165 * cos(a), 0.003, 0.006, i % 4 ? 0.009 : 0.019).rotation.y =
      a;
  }
  function gear(x: number, z: number, r: number, count: number, m: Surface) {
    const cog = frame(body, x, 0.1, z);
    circle(cog, m, 0, 0, 0, r * 0.8, r * 0.138, count * 2);
    for (let j = 0; j < count; j++) {
      const a = (2 * PI * j) / count;
      block(
        cog,
        m,
        r * 0.971 * sin(a),
        0,
        r * 0.971 * cos(a),
        (r * 1.84) / count,
        0.011,
        r * 0.21,
      ).rotation.y = a;
    }
    for (let j = 0; j < 3; j++) block(cog, m, 0, 0, 0, 0.008, 0.008, r * 1.48).rotation.y = (j * PI) / 3;
    round(cog, brassLight, 0, 0.004, 0, 0.016, 0.024);
    ball(cog, madder, 0, 0.016, 0, 0.009, 0.006, 0.009, 8);
  }
  gear(-0.044, -0.027, 0.083, 22, brass);
  gear(0.071, 0.012, 0.038, 12, copper);
  gear(-0.004, 0.088, 0.037, 11, steel);
  const lid = frame(body, 0.181, 0.022, 0);
  lid.rotation.z = 0.91;
  for (const [x, r, y, h, m] of [
    [0.184, 0.182, 0, 0.014, brass],
    [0.184, 0.164, 0.008, 0.008, copper],
  ] as const)
    round(lid, m, x, y, 0, r, h, 32);
  for (const r of [0.15, 0.125, 0.071]) circle(lid, brassLight, 0.184, 0.015, 0, r, 0.003, 28);
  for (let i = 0; i < 8; i++) {
    const a = (i * PI) / 4;
    const g = frame(lid, 0.184, 0.017, 0, a);
    diamond(g, brassLight, 0, 0, 0.067, 0.022, 0.061, 0.003).rotation.x = -PI / 2;
  }
  round(lid, brassLight, 0.184, 0.019, 0, 0.024, 0.008);
  ring(body, brass, 0, 0.042, -0.212, 0.031, 0.006, 14).rotation.x = PI / 2;
  round(body, brassLight, 0, 0.042, -0.192, 0.023, 0.03, 14).rotation.x = PI / 2;
  const loupe = frame(p, 0.193, 0, 0.161);
  lathe(
    loupe,
    bark,
    0,
    0,
    0,
    [
      [0.047, 0],
      [0.057, 0.009],
      [0.044, 0.079],
      [0.067, 0.118],
      [0.067, 0.134],
      [0.052, 0.134],
      [0.052, 0.115],
    ],
    18,
  );
  circle(loupe, brass, 0, 0.134, 0, 0.056, 0.008);
  ball(loupe, blue, 0, 0.134, 0, 0.05, 0.018, 0.05);
}

function wheat(p: T.Group) {
  for (let i = 0; i < 25; i++) {
    const a = i * 2.399,
      radius = Math.sqrt((i + 0.5) / 25);
    const stalk = frame(p, 0, 0, 0, a);
    const top = 0.748 + 0.13 * sin(i * 4.1) - 0.061 * radius,
      r = 0.16 * radius;
    wire(
      stalk,
      i % 3 ? flax : oak,
      0.008,
      [
        [0, 0.002, r],
        [0, 0.402, r * 0.4],
        [0, top, r],
      ],
      5,
    );
    for (let j = 0; j < 8; j++) {
      const side = j % 2 === 1 ? 1 : -1;
      ball(
        stalk,
        j % 4 === 1 ? flax : ochre,
        side * 0.011,
        top + 0.015 * j,
        r + 0.003 * j,
        0.014,
        0.029,
        0.012,
        6,
      ).rotation.z = -0.39 * side;
    }
    for (const s of sides)
      wire(
        stalk,
        flax,
        0.0025,
        [
          [s * 0.009, top + 0.058, r + 0.015],
          [s * 0.028, top + 0.158, r + 0.034],
        ],
        1,
      );
  }
  for (let j = 0; j < 5; j++)
    circle(p, j === 2 ? madder : redLeather, 0, 0.374 + 0.017 * j, 0, 0.073, 0.01, 18);
  for (const s of sides) {
    ring(p, madder, s * 0.039, 0.426, 0.067, 0.038, 0.008, 12);
    block(p, madder, s * 0.03, 0.329, 0.093, 0.023, 0.134, 0.013).rotation.z = s * 0.48;
  }
}

function bouquet(p: T.Group) {
  lathe(
    p,
    blue,
    0,
    0,
    0,
    [
      [0.054, 0],
      [0.076, 0.014],
      [0.095, 0.078],
      [0.088, 0.147],
      [0.052, 0.204],
      [0.049, 0.231],
      [0.059, 0.249],
      [0.042, 0.252],
      [0.035, 0.205],
    ],
    18,
  );
  circle(p, brass, 0, 0.25, 0, 0.052, 0.006);
  circle(p, cream, 0, 0.112, 0, 0.094, 0.006);
  for (let j = 0; j < 15; j++) {
    const a = j * 2.4,
      r = 0.146 * Math.sqrt(j / 15),
      h = 0.606 - 0.164 * (j / 15) + 0.041 * sin(j * 1.7);
    const stem = frame(p, 0, 0, 0, a);
    wire(
      stem,
      green,
      0.005,
      [
        [0, 0.204, 0],
        [0, 0.316, r * 0.36],
        [0, h, r],
      ],
      5,
    );
    ball(stem, j % 3 ? green : sage, 0.019, 0.359, r * 0.61, 0.022, 0.072, 0.011, 7).rotation.set(
      0.77,
      0.17,
      -0.69,
    );
    const flower = frame(stem, 0, h, r, a);
    flower.rotation.x = 0.377 + 0.58 * cos(j * 3.2);
    const m = [rose, ochre, cream, violet, madder][j % 5];
    for (let i = 0; i < 6; i++) {
      const petal = frame(flower, 0, 0, 0, (PI * i) / 3);
      ball(petal, m, 0, 0.004, 0.023, 0.013, 0.009, 0.023, 6).rotation.x = -0.36;
    }
    ball(flower, ochre, 0, 0.014, 0, 0.015, 0.015, 0.015, 6);
  }
}

function fern(p: T.Group) {
  lathe(
    p,
    clay,
    0,
    0,
    0,
    [
      [0.125, 0],
      [0.149, 0.022],
      [0.18, 0.224],
      [0.195, 0.232],
      [0.195, 0.269],
      [0.171, 0.269],
      [0.169, 0.237],
    ],
    22,
  );
  for (const y of [0.234, 0.268]) circle(p, flax, 0, y, 0, 0.192, 0.006);
  round(p, espresso, 0, 0.248, 0, 0.176, 0.018, 24);
  for (let j = 0; j < 15; j++) {
    const stem = frame(p, 0, 0.253, 0, j * 2.4);
    const h = 0.492 - (0.224 * j) / 15 + sin(j * 2.34) * 0.04;
    const tip = 0.076 + (0.211 * j) / 15;
    const point = (t: number): Point => [0, h * Math.sin(t * (1.44 + j / 15)), tip * t ** 1.33];
    wire(stem, green, 0.005, [0, 0.25, 0.5, 0.75, 1].map(point), 8);
    for (const s of sides)
      for (let i = 1; i <= 9; i++) {
        const t = i * 0.093,
          l = 0.055 * sin(t * PI) + 0.013;
        const [, y, z] = point(t);
        const leaf = ball(
          stem,
          j % 4 === 0 ? sage : green,
          l * 0.74 * s,
          y + 0.016,
          z + 0.01,
          l,
          0.009,
          0.018,
          6,
        );
        leaf.rotation.set(-0.64 + t * 1.8, -0.41 * s, 0.49 * s);
      }
  }
}

export const studio = { books, papers, bell, tea, sewing, trunk, violin, mechanism, wheat, bouquet, fern };
