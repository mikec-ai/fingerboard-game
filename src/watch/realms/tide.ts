import * as T from 'three';
import { paint, metal } from '../render/finishes.ts';

const tau = 2 * Math.PI;
const brass = metal('brass'),
  gilt = metal('gilt'),
  copper = metal('copper'),
  iron = metal('steel');
const cream = paint(0xe8ddc3),
  chalk = paint(0xefe8d8),
  stone = paint(0xb4aa95),
  mortar = paint(0x928675);
const brick = paint(0x953b2c),
  oxide = paint(0x386a66, 0.55, 0.1),
  seam = paint(0x568b7a, 0.56, 0.1);
const navy = paint(0x172f40),
  oak = paint(0x835335),
  wood = paint(0x543e30);
const light = paint(0xffe0a5, 0.33, 0.05, 0xffb959);
light.name = 'light';
light.emissiveIntensity = 1.4;
const ashlar = [cream, chalk, paint(0xe1d6bf), paint(0xded5c6), paint(0xe6dfce)];
type M = T.MeshStandardMaterial;

function random(seed: number) {
  let state = (Math.imul(seed | 0, 0x915d79c3) ^ 0xae7b4211) >>> 0;
  return () => {
    state = (Math.imul(state, 1664525) + 1013904223) >>> 0;
    return state / 4294967296;
  };
}

function pivot(g: T.Group, x: number, y: number, z: number, a = 0) {
  const frame = new T.Group();
  frame.position.set(x, y, z);
  frame.rotation.y = a;
  g.add(frame);
  return frame;
}

function place(g: T.Group, m: M, geo: T.BufferGeometry, x: number, y: number, z: number) {
  const part = new T.Mesh(geo, m);
  part.castShadow = part.receiveShadow = m !== light;
  part.position.set(x, y, z);
  g.add(part);
  return part;
}

const box = (g: T.Group, m: M, x: number, y: number, z: number, w: number, h: number, d: number) =>
  place(g, m, new T.BoxGeometry(w, h, d), x, y, z);

function drum(g: T.Group, m: M, y: number, r: number, top: number, h: number, n = 32) {
  return place(g, m, new T.CylinderGeometry(top, r, h, n, 1, false, Math.PI / n), 0, y, 0);
}
function rim(g: T.Group, m: M, y: number, r: number, thickness: number, n = 40) {
  const ring = place(g, m, new T.TorusGeometry(r, thickness, 5, n), 0, y, 0);
  ring.rotation.x = Math.PI / 2;
}

function bar(g: T.Group, m: M, start: number[], end: number[], w: number) {
  const a = new T.Vector3(...start),
    b = new T.Vector3(...end);
  const center = a.clone().lerp(b, 0.5);
  box(g, m, center.x, center.y, center.z, w, a.distanceTo(b), w).quaternion.setFromUnitVectors(
    new T.Vector3(0, 1, 0),
    b.sub(a).normalize(),
  );
}

function radial(g: T.Group, n: number, draw: (side: T.Group, i: number) => void) {
  for (let i = 0; i < n; i++) draw(pivot(g, 0, 0, 0, (i * tau) / n), i);
}

function arch(g: T.Group, m: M, w: number, h: number, z: number, d: number) {
  const outline = new T.Shape();
  outline.moveTo(-w / 2, 0);
  outline.lineTo(w / 2, 0);
  outline.absarc(0, h - w / 2, w / 2, 0, Math.PI, false);
  outline.closePath();
  place(g, m, new T.ExtrudeGeometry(outline, { bevelEnabled: false, depth: d, curveSegments: 6 }), 0, 0, z);
}

function lantern(g: T.Group, x: number, y: number, z: number) {
  const fixture = pivot(g, x, y, z);
  box(fixture, iron, 0, 0.137, -0.062, 0.033, 0.046, 0.174);
  drum(fixture, brass, 0.121, 0.114, 0.032, 0.088, 6);
  drum(fixture, light, 0, 0.069, 0.094, 0.176, 6);
  drum(fixture, brass, -0.108, 0.042, 0.089, 0.057, 6);
  for (let i = 0; i < 6; i++) {
    const a = ((i + 0.5) * tau) / 6;
    bar(
      fixture,
      iron,
      [Math.sin(a) * 0.069, -0.088, Math.cos(a) * 0.069],
      [Math.sin(a) * 0.094, 0.088, Math.cos(a) * 0.094],
      0.011,
    );
  }
}

function porthole(g: T.Group, x: number, y: number, z: number, r: number) {
  const frame = pivot(g, x, y, z);
  const pane = drum(frame, light, 0, r, r, 0.042, 20);
  pane.rotation.x = Math.PI / 2;
  place(frame, brass, new T.TorusGeometry(r, 0.164 * r, 5, 20), 0, 0, 0.023);
  box(frame, navy, 0, 0, 0.034, 0.137 * r, 2 * r, 0.024);
  box(frame, navy, 0, 0, 0.034, 2 * r, 0.137 * r, 0.024);
}

function masonry(g: T.Group, rand: () => number, red: M) {
  const radius = (y: number) => 1.133 - (y - 0.412) * 0.104;
  const low = 0.412,
    high = 4.517;
  drum(g, mortar, (high + low) / 2, radius(low) - 0.007, radius(high) - 0.007, high - low, 64);
  const walls = new Map<M, number[]>();
  function course(
    m: M,
    leading: number,
    trailing: number,
    bottom: number,
    top: number,
    dy: number,
    offset: number,
  ) {
    const vertex = (a: number, h: number) => {
      const y = T.MathUtils.clamp(h, low, high);
      const r = radius(y) + offset;
      return [Math.sin(a) * r, y, Math.cos(a) * r];
    };
    const a = vertex(leading, bottom),
      b = vertex(trailing, bottom + dy);
    const c = vertex(trailing, top + dy),
      d = vertex(leading, top);
    const data = walls.get(m) ?? [];
    data.push(...a, ...b, ...c, ...a, ...c, ...d);
    walls.set(m, data);
  }
  // Each stone is two curved facets. Stagger the joints every other course.
  for (let j = 0; j < 22; j++) {
    const h = (high - low) / 22;
    const y = low + j * h;
    for (let i = 0; i < 19; i++) {
      const a = ((i + (j % 2) * 0.5) * tau) / 19;
      const m = ashlar[Math.floor(rand() * ashlar.length)];
      const offset = 0.003 + rand() * 0.003;
      course(m, a + 0.003, a + Math.PI / 19, y + 0.003, y + h - 0.003, 0, offset);
      course(m, a + Math.PI / 19, a + tau / 19 - 0.003, y + 0.003, y + h - 0.003, 0, offset);
    }
  }
  // Paint a continuous helical daymark with fine vermilion pinstripes.
  const pitch = 1.956,
    phase = rand() * tau;
  for (let i = 0; i < 264; i++) {
    const a = phase + (i * tau) / 92;
    const y = -0.657 + (i * pitch) / 92;
    for (const [from, to] of [
      [0, 0.031],
      [0.094, 0.802],
      [0.865, 0.896],
    ]) {
      if (y + to + pitch / 92 < low || y + from > high) continue;
      course(red, a, a + tau / 92, y + from, y + to, pitch / 92, 0.009);
    }
  }
  for (const [material, data] of walls) {
    const geometry = new T.BufferGeometry();
    geometry.setAttribute('position', new T.Float32BufferAttribute(data, 3));
    geometry.computeVertexNormals();
    place(g, material, geometry, 0, 0, 0);
  }
}

function lighthouseDoor(g: T.Group) {
  const portal = pivot(g, 0, 0.405, 1.135);
  portal.rotation.x = -0.103;
  arch(portal, stone, 0.923, 1.211, -0.101, 0.154);
  arch(portal, chalk, 0.833, 1.163, 0.053, 0.041);
  arch(portal, navy, 0.69, 1.091, 0.094, 0.027);
  arch(portal, light, 0.582, 1.04, 0.121, 0.01);
  box(portal, navy, 0, 0.382, 0.146, 0.604, 0.782, 0.049);
  for (let i = -2; i <= 2; i++) {
    const a = (i * tau) / 12;
    bar(portal, navy, [0, 0.763, 0.134], [Math.sin(a) * 0.286, 0.763 + Math.cos(a) * 0.286, 0.134], 0.021);
  }
  for (const s of [-1, 1]) {
    for (const y of [0.231, 0.575]) box(portal, oxide, s * 0.134, y, 0.176, 0.225, 0.286, 0.028);
    box(portal, brass, s * 0.053, 0.384, 0.198, 0.036, 0.121, 0.043);
    for (const y of [0.193, 0.593]) {
      box(portal, iron, s * 0.22, y, 0.201, 0.143, 0.042, 0.018);
      box(portal, gilt, s * 0.194, y, 0.217, 0.021, 0.021, 0.011);
    }
    lantern(portal, s * 0.556, 0.726, -0.023);
  }
  for (let i = -4; i <= 4; i++) {
    const a = (i * tau) / 18;
    box(
      portal,
      i % 2 ? cream : chalk,
      0.403 * Math.sin(a),
      0.743 + 0.403 * Math.cos(a),
      0.113,
      0.117,
      i ? 0.107 : 0.173,
      0.065,
    ).rotation.z = -a;
  }
  for (let j = 0; j < 4; j++) {
    box(g, j % 2 ? stone : mortar, 0, 0.0505 + j * 0.101, 1.264 - j * 0.054, 0.979 - j * 0.024, 0.101, 0.224);
  }
}

function gallery(g: T.Group) {
  drum(g, stone, 4.562, 0.716, 0.824, 0.139);
  drum(g, cream, 4.69, 0.824, 1.061, 0.149);
  drum(g, navy, 4.794, 1.178, 1.178, 0.092, 48);
  drum(g, brass, 4.849, 1.189, 1.189, 0.038, 48);
  drum(g, iron, 4.888, 1.137, 1.137, 0.051, 48);
  for (const y of [4.988, 5.121, 5.306])
    rim(g, y > 5.2 ? gilt : brass, y, 1.111, y > 5.2 ? 0.029 : 0.014, 48);
  radial(g, 24, (side, i) => {
    box(side, brass, 0, 5.109, 1.111, 0.026, 0.425, 0.026);
    const endX = Math.sin(tau / 24) * 1.111,
      endZ = Math.cos(tau / 24) * 1.111;
    for (const h of [5.121, 5.306]) {
      bar(side, brass, [0, h, 1.111], [endX / 2, 5.212, (1.111 + endZ) / 2], 0.017);
      bar(side, brass, [endX, h, endZ], [endX / 2, 5.212, (1.111 + endZ) / 2], 0.017);
    }
    if (i % 2 === 0) {
      box(side, iron, 0, 5.098, 1.106, 0.055, 0.429, 0.054);
      box(side, gilt, 0, 5.299, 1.106, 0.078, 0.06, 0.078);
      bar(side, iron, [0, 4.333, 0.718], [0, 4.762, 1.109], 0.061);
      box(side, cream, 0, 4.644, 0.784, 0.137, 0.209, 0.147);
    }
  });
  // A turned Fresnel lens inside an open brass and iron lantern room.
  drum(g, navy, 5.121, 0.683, 0.637, 0.462, 12);
  drum(g, brass, 5.347, 0.704, 0.702, 0.049, 12);
  drum(g, iron, 5.385, 0.668, 0.668, 0.051, 12);
  drum(g, brass, 5.468, 0.348, 0.291, 0.152);
  drum(g, light, 5.849, 0.309, 0.309, 0.706);
  for (let j = 0; j < 11; j++) {
    const r = 0.326 + Math.sin((Math.PI * j) / 10) * 0.078;
    drum(g, light, 5.54 + j * 0.061, r - 0.036, r, 0.047, 24);
  }
  for (const y of [5.528, 5.841, 6.144]) rim(g, gilt, y, 0.411, 0.018, 28);
  radial(g, 12, (side, i) => {
    box(side, navy, 0, 5.819, 0.656, 0.056, 0.833, 0.052);
    box(side, brass, 0, 5.821, 0.685, 0.022, 0.843, 0.019);
    if (i % 2 === 0) bar(side, brass, [0, 5.391, 0.65], [0.324, 6.243, 0.569], 0.022);
    box(side, oxide, 0, 5.126, 0.641, 0.241, 0.288, 0.025);
  });
  rim(g, brass, 5.84, 0.664, 0.018);
  drum(g, navy, 6.246, 0.708, 0.74, 0.081, 24);
  drum(g, gilt, 6.303, 0.784, 0.784, 0.048, 24);
}

function cap(g: T.Group, rand: () => number) {
  const flashes = [oxide, paint(0x3f716f, 0.58, 0.095), paint(0x2c5959, 0.48, 0.095), seam];
  const rings = [
    [6.318, 0.827],
    [6.388, 0.681],
    [6.548, 0.553],
    [6.683, 0.398],
    [6.783, 0.204],
    [6.887, 0.117],
  ];
  for (let j = 1; j < rings.length; j++) {
    const [y, r] = rings[j - 1],
      [h, t] = rings[j];
    drum(g, oxide, (y + h) / 2, r, t, h - y, 16);
    for (let i = 0; i < 16; i++) {
      const a = ((i + 0.5) * tau) / 16;
      // Shaped copper sheets lapped over the next course along the drip edge.
      const pos = (f: number, radius: number, level: number) => {
        const l = a + tau / 16;
        return [
          radius * (Math.sin(a) * (1 - f) + Math.sin(l) * f),
          level,
          radius * (Math.cos(a) * (1 - f) + Math.cos(l) * f),
        ];
      };
      const bl = pos(0, r + 0.013, y + 0.004),
        br = pos(1, r + 0.013, y + 0.004);
      const tl = pos(0, t + 0.003, h + 0.004),
        tr = pos(1, t + 0.003, h + 0.004);
      const tile = new T.BufferGeometry();
      tile.setAttribute(
        'position',
        new T.Float32BufferAttribute([...bl, ...br, ...tr, ...bl, ...tr, ...tl], 3),
      );
      tile.computeVertexNormals();
      place(g, flashes[Math.floor(rand() * flashes.length)], tile, 0, 0, 0);
      bar(
        g,
        rand() < 0.04 ? copper : seam,
        [Math.sin(a) * r, y, Math.cos(a) * r],
        [Math.sin(a) * t, h, Math.cos(a) * t],
        0.026,
      );
    }
  }
  drum(g, brass, 6.898, 0.148, 0.147, 0.057);
  drum(g, navy, 6.979, 0.097, 0.097, 0.119);
  drum(g, oxide, 7.061, 0.146, 0.035, 0.081);
  drum(g, gilt, 7.227, 0.02, 0.012, 0.318, 8);
  const vane = pivot(g, 0, 7.246, 0, rand() * 1.12 - 0.56);
  box(vane, brass, 0, 0, 0, 0.628, 0.022, 0.018);
  box(vane, gilt, -0.267, 0, 0, 0.119, 0.119, 0.025).rotation.z = Math.PI / 4;
  for (const s of [-1, 1]) box(vane, gilt, 0.239, s * 0.033, 0, 0.147, 0.042, 0.024).rotation.z = s * 0.472;
  place(g, gilt, new T.SphereGeometry(0.042, 10, 6), 0, 7.391, 0);
}

export function landmark(seed: number): T.Group {
  const g = new T.Group(),
    rand = random(seed);
  g.name = 'The Tide beacon';
  drum(g, mortar, 0.061, 1.391, 1.37, 0.122, 40);
  drum(g, stone, 0.193, 1.325, 1.242, 0.143, 40);
  drum(g, cream, 0.301, 1.21, 1.21, 0.082, 40);
  drum(g, stone, 0.375, 1.19, 1.164, 0.091, 40);
  masonry(g, rand, paint(rand() < 0.5 ? 0xa3352c : 0xb54635));
  lighthouseDoor(g);
  for (let j = 0; j < 4; j++) {
    const y = 1.927 + j * 0.672;
    const windowBand = pivot(g, 0, 0, 0, j * 0.436);
    radial(windowBand, 4, (side) => {
      const frame = pivot(side, 0, y, 1.143 - (y - 0.412) * 0.104);
      frame.rotation.x = -0.103;
      porthole(frame, 0, 0, 0, 0.145);
      for (let k = 0; k < 8; k++) {
        const a = (k * tau) / 8;
        box(frame, gilt, 0.145 * Math.sin(a), 0.145 * Math.cos(a), 0.048, 0.018, 0.018, 0.011).rotation.z =
          -a;
      }
      box(frame, stone, 0, -0.177, 0.029, 0.343, 0.051, 0.154);
    });
  }
  gallery(g);
  cap(g, rand);
  return g;
}

// Salt-washed clapboard and slate, with painted shutters and a small net loft.
const walls = [
  [paint(0xb7c7bd), paint(0xabc0bb), navy],
  [paint(0xe8d2a8), paint(0xe1c79e), oxide],
  [paint(0xb5c1c9), paint(0xb2b8ba), brick],
  [cream, ashlar[2], navy],
  [paint(0x709795), paint(0x6a8c8b), wood],
];
const slates = [
  [paint(0x374d5d), paint(0x50616e), paint(0x425360)],
  [paint(0x355c57), paint(0x486b63), paint(0x39645e)],
  [paint(0x874733), paint(0x985e43), paint(0x9a4e33)],
];

function cottageWindow(g: T.Group, x: number, y: number, z: number, trim: M) {
  const win = pivot(g, x, y, z);
  box(win, trim, 0, 0, 0, 0.243, 0.371, 0.071);
  box(win, light, 0, 0, 0.038, 0.196, 0.318, 0.021);
  box(win, cream, 0, 0, 0.055, 0.018, 0.339, 0.019);
  box(win, cream, 0, 0, 0.055, 0.209, 0.018, 0.019);
  box(win, cream, 0, -0.197, 0.019, 0.316, 0.038, 0.124);
  box(win, chalk, 0, 0.196, 0.019, 0.286, 0.041, 0.098);
  for (const s of [-1, 1]) {
    box(win, trim, s * 0.169, 0, 0.016, 0.069, 0.342, 0.039);
    for (let j = -2; j <= 2; j++) box(win, wood, s * 0.169, 0.057 * j, 0.036, 0.06, 0.009, 0.006);
    for (const h of [-0.096, 0.096]) box(win, iron, s * 0.169, h, 0.038, 0.078, 0.018, 0.011);
  }
}

function gable(g: T.Group, eave: number, peak: number, trim: M, roof: M[], rand: () => number) {
  const triangle = new T.Shape();
  triangle.moveTo(-0.538, 0);
  triangle.lineTo(0, peak - eave);
  triangle.lineTo(0.538, 0);
  triangle.closePath();
  place(g, trim, new T.ExtrudeGeometry(triangle, { depth: 0.984, bevelEnabled: false }), 0, eave, -0.492);
  const rise = peak - eave;
  for (const s of [-1, 1]) {
    const side = pivot(g, 0, peak, 0);
    side.rotation.z = -s * Math.atan2(rise, 0.538);
    const slope = Math.hypot(0.538, rise) + 0.06;
    box(side, wood, (s * slope) / 2, 0, 0, slope, 0.066, 1.097);
    for (let j = 0; j < 8; j++) {
      const count = 6 + (j % 2);
      const w = 1.093 / count;
      for (let k = 0; k < count; k++) {
        const shingle = roof[Math.floor(rand() * roof.length)];
        const tile = box(
          side,
          shingle,
          (s * (j + 0.5) * slope) / 8,
          0.049,
          -0.546 + w * (k + 0.5),
          slope / 8 + 0.004,
          0.026,
          w - 0.005,
        );
        tile.rotation.z = s * 0.098;
      }
    }
    for (const end of [-1, 1]) {
      box(side, cream, (s * slope) / 2, 0.007, end * 0.55, slope + 0.012, 0.103, 0.042);
      box(side, trim, (s * slope) / 2, -0.029, end * 0.572, slope + 0.012, 0.031, 0.014);
    }
    box(g, trim, s * 0.503, eave - 0.022, 0, 0.094, 0.097, 1.079);
  }
  box(g, roof[1], 0, peak + 0.041, 0, 0.133, 0.093, 1.14);
  const chimney = pivot(g, rand() < 0.5 ? -0.316 : 0.316, peak, -0.224);
  box(chimney, stone, 0, -0.289, 0, 0.2, 0.776, 0.219);
  for (let i = 0; i < 7; i++) {
    box(chimney, i % 2 ? brick : wood, 0, 0.09 - i * 0.076, 0, 0.209, 0.068, 0.228);
  }
  box(chimney, mortar, 0, 0.137, 0, 0.258, 0.064, 0.275);
  drum(chimney, brick, 0.224, 0.083, 0.084, 0.132, 10);
  drum(chimney, wood, 0.287, 0.098, 0.1, 0.047, 10);
}

function lifeRing(g: T.Group) {
  place(g, chalk, new T.TorusGeometry(0.134, 0.039, 6, 20), 0, 0, 0);
  for (let i = 0; i < 4; i++) {
    const band = place(g, brick, new T.TorusGeometry(0.134, 0.041, 6, 4, 0.46), 0, 0, 0);
    band.rotation.z = (i * Math.PI) / 2 + 0.531;
  }
  box(g, oak, 0, 0.187, -0.028, 0.071, 0.119, 0.071);
}

export function dwelling(seed: number): T.Group {
  const g = new T.Group(),
    rand = random(seed);
  g.name = 'Harbour cottage';
  const [wall, board, trim] = walls[Math.floor(rand() * walls.length)];
  const roof = slates[Math.floor(rand() * slates.length)];
  const eave = 1.217 + rand() * 0.341;
  const peak = eave + 0.776 + rand() * 0.237;
  const hand = rand() < 0.5 ? -1 : 1;
  box(g, mortar, 0, 0.066, 0, 1.126, 0.132, 1.044);
  box(g, stone, 0, 0.154, 0, 1.116, 0.088, 1.027);
  box(g, wall, 0, (eave + 0.191) / 2, 0, 1.039, eave - 0.191, 0.965);
  for (let j = 0; j < 12; j++) {
    const pitch = (eave - 0.19) / 12;
    const m = rand() < 0.4 ? wall : board;
    box(g, m, 0, 0.19 + (j + 0.5) * pitch, 0, 1.064, pitch - 0.006, 0.992);
  }
  for (const s of [-1, 1]) {
    for (const t of [-1, 1])
      box(g, chalk, s * 0.517, (eave + 0.178) / 2, t * 0.477, 0.064, eave - 0.178, 0.069);
    const side = pivot(g, 0, 0, 0, (s * Math.PI) / 2);
    cottageWindow(side, -0.191, 0.834, 0.535, trim);
    if (s === hand) lifeRing(pivot(side, 0.231, 0.702, 0.589));
    else cottageWindow(side, 0.231, 0.834, 0.535, trim);
  }
  gable(g, eave, peak, trim, roof, rand);
  porthole(g, 0, eave + 0.323, 0.504, 0.151);
  box(g, cream, 0, eave + 0.129, 0.516, 0.391, 0.039, 0.091);
  box(g, trim, 0, eave - 0.015, 0.513, 1.072, 0.062, 0.073);
  cottageWindow(g, 0.227 * hand, 0.713, 0.496, trim);
  const back = pivot(g, 0, 0, 0, Math.PI);
  cottageWindow(back, 0, 0.751, 0.493, trim);
  // Sea pinks growing in a low wooden window trough.
  const planter = pivot(g, 0.227 * hand, 0.457, 0.565);
  box(planter, wood, 0, 0, 0, 0.355, 0.094, 0.116);
  box(planter, oak, 0, 0.03, 0.059, 0.381, 0.033, 0.022);
  const buds = [brick, cream, paint(0xb36157)];
  const flower = buds[Math.floor(rand() * buds.length)];
  for (let j = 0; j < 8; j++) {
    const x = (j - 3.5) * 0.041,
      h = 0.071 + rand() * 0.078;
    box(planter, oxide, x, h / 2 + 0.026, 0, 0.031, h, 0.065).rotation.z = rand() - 0.5;
    place(planter, flower, new T.IcosahedronGeometry(0.027), x, h + 0.017, 0.023);
  }
  const porch = pivot(g, -0.227 * hand, 0.182, 0.498);
  box(porch, trim, 0, 0.383, 0.017, 0.391, 0.766, 0.084);
  for (let i = -2; i <= 2; i++) box(porch, oak, i * 0.063, 0.348, 0.067, 0.059, 0.678, 0.024);
  for (const y of [0.103, 0.525]) box(porch, wood, 0, y, 0.091, 0.319, 0.049, 0.027);
  box(porch, brass, 0.116 * hand, 0.341, 0.108, 0.039, 0.078, 0.031);
  box(porch, chalk, 0, 0.783, 0.029, 0.488, 0.071, 0.142);
  const porchLamp = pivot(porch, 0, 0.909, 0.106);
  porchLamp.scale.setScalar(0.712);
  lantern(porchLamp, 0, 0, 0);
  for (const s of [-1, 1]) {
    box(porch, chalk, s * 0.213, 0.381, 0.035, 0.031, 0.75, 0.091);
    box(porch, stone, s * 0.211, 0.054, 0.048, 0.062, 0.114, 0.113);
  }
  box(g, mortar, -0.19 * hand, 0.047, 0.566, 0.446, 0.094, 0.266);
  box(g, stone, -0.19 * hand, 0.137, 0.554, 0.426, 0.085, 0.159);
  return g;
}

// A soft cone catches the sea mist as the Fresnel lens passes. A single
// additive surface gives the beam its falloff without a dynamic shadow map.
export function beacon() {
  const geometry = new T.CylinderGeometry(0.22, 1.17, 10, 28, 1, true);
  geometry.translate(0, -5, 0).rotateX(-Math.PI / 2);
  const brightness = { value: 0 };
  const mist = new T.ShaderMaterial({
    uniforms: { brightness },
    transparent: true,
    depthWrite: false,
    blending: T.AdditiveBlending,
    vertexShader: `varying vec3 n,eye;varying float depth;
  void main(){
    vec4 pos=modelViewMatrix*vec4(position,1.);
    n=normalMatrix*normal;eye=-pos.xyz;depth=uv.y;
    gl_Position=projectionMatrix*pos;
  }`,
    fragmentShader: `varying vec3 n,eye;varying float depth;uniform float brightness;
  void main(){
    float edge=clamp(dot(normalize(n),normalize(eye)),0.,1.);
    gl_FragColor=vec4(1.,.83,.52,edge*pow(depth,1.65)*brightness);
  }`,
  });
  const lamp = new T.Group();
  const beam = new T.Mesh(geometry, mist);
  lamp.add(beam);
  lamp.position.y = 5.849;
  beam.rotation.x = 0.13;
  return {
    group: lamp,
    update(seconds: number, daylight: number) {
      lamp.rotation.y = seconds * 0.57 + 0.85;
      brightness.value = 0.055 + 0.39 * (1 - daylight);
    },
  };
}
