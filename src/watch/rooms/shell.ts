import { landscape } from './landscape.ts';
import { viewThroughGlass } from './window.ts';
import * as T from 'three';

import { paint as material, metal } from '../render/finishes.ts';
const walnut = material(0x543522),
  oak = material(0x865535),
  honey = material(0xa36b40);
const chestnut = material(0x6e4028),
  dark = material(0x331f1a),
  plaster = material(0xecd7b6);
const gold = metal('gilt', 0xd8a458),
  brass = metal('brass', 0x95632d);
const plinth = material(0x172127, 0.4, 0.37),
  iron = material(0x302b2a, 0.43, 0.49);
const cream = material(0xecd8a6),
  fabric = material(0x416861);
cream.side = fabric.side = T.DoubleSide;
const boards = [0x9f6a43, 0xa9744d, 0xb07c56, 0xb7835a, 0xa26e4b, 0x996343].map((c) => material(c, 0.61));
const glass = new T.MeshStandardMaterial({
  color: 0xffdf9f,
  emissive: 0xffce78,
  emissiveIntensity: 1.73,
  roughness: 0.31,
});
glass.name = 'Sunlit panes';
plaster.name = 'Plaster';
fabric.name = 'Curtain';

type Finish = T.MeshStandardMaterial;

function frame(parent: T.Group, x: number, y: number, z: number, angle = 0) {
  const result = new T.Group();
  result.position.set(x, y, z);
  result.rotation.y = angle;
  parent.add(result);
  return result;
}

function put(g: T.Group, m: Finish, geo: T.BufferGeometry, x: number, y: number, z: number) {
  const mesh = new T.Mesh(geo, m);
  mesh.position.set(x, y, z);
  mesh.castShadow = mesh.receiveShadow = m !== glass;
  g.add(mesh);
  return mesh;
}

function box(g: T.Group, m: Finish, x: number, y: number, z: number, w: number, h: number, d: number) {
  return put(g, m, new T.BoxGeometry(w, h, d), x, y, z);
}

function button(g: T.Group, m: Finish, x: number, y: number, z: number, radius: number) {
  return put(g, m, new T.SphereGeometry(radius, 10, 6), x, y, z);
}

// Mirrored gathered linen panels. Each vertical slice narrows into a tie
// and flares below it. The woven border follows the same folds as the fabric.
function curtain(g: T.Group, side: number, half: number) {
  const panel = frame(g, 0, 0, 0);
  const point = (u: number, v: number) => {
    const gather = Math.exp(-(((v - 0.644) / 0.174) ** 2));
    const wave = Math.cos((u * 4 + v * 0.13) * 2 * Math.PI);
    const width = 0.38 + 0.178 * (1 - v) - 0.327 * gather;
    const x = side * (half + 0.188 - u * width - 0.057 * v + 0.056 * gather);
    const y = 2.498 - 1.646 * v + 0.028 * v ** 5 * wave - 0.043 * Math.sin(Math.PI * u) * v;
    const z = 0.318 + wave * (0.064 - 0.044 * gather) + 0.053 * Math.sin(v * Math.PI * 2);
    return [x, y, z] as const;
  };
  const cloth = (
    m: Finish,
    u0: number,
    u1: number,
    v0: number,
    v1: number,
    offset: number,
    cols: number,
    rows: number,
  ) => {
    const sheet = new T.PlaneGeometry(1, 1, cols, rows);
    const attr = sheet.getAttribute('position');
    for (let i = 0; i < attr.count; i++) {
      const u = u0 + (u1 - u0) * (0.5 + attr.getX(i));
      const v = v0 + (v1 - v0) * (0.5 - attr.getY(i));
      const [x, y, z] = point(u, v);
      attr.setXYZ(i, x, y, z + offset);
    }
    sheet.computeVertexNormals();
    put(panel, m, sheet, 0, 0, 0);
  };
  cloth(fabric, 0, 1, 0, 1, 0, 36, 24);
  cloth(cream, 0.925, 0.961, 0, 1, 0.014, 2, 24);
  cloth(cream, 0, 1, 0.935, 0.959, 0.015, 36, 2);
  cloth(cream, 0, 1, 0.972, 0.98, 0.014, 36, 1);
  cloth(cream, 0, 1, 0.622, 0.668, 0.018, 36, 2);
  for (let i = 0; i < 5; i++) {
    const [x] = point(i / 4, 0);
    put(panel, gold, new T.TorusGeometry(0.048, 0.009, 4, 10), x, 2.514, 0.339).rotation.y = Math.PI / 2;
  }
  const [x, y, z] = point(0.8, 0.656);
  put(panel, gold, new T.CylinderGeometry(0.008, 0.008, 0.139, 6), x, y - 0.059, z + 0.083);
  button(panel, brass, x, y - 0.136, z + 0.083, 0.027);
  put(panel, cream, new T.CylinderGeometry(0.02, 0.042, 0.096, 10), x, y - 0.196, z + 0.083);
}

function casement(g: T.Group, half: number) {
  const low = 0.91,
    high = 2.369,
    h = high - low,
    middle = (low + high) / 2;
  const paneGlass = glass.clone();
  paneGlass.map = paneGlass.emissiveMap = viewThroughGlass();
  const pane = box(g, paneGlass, 0, middle, -0.058, half * 2, h, 0.016);
  pane.name = 'Golden daylight';
  for (const s of [-1, 1]) {
    const x = (s * half) / 2;
    box(g, oak, s * half, middle, 0.032, 0.13, h + 0.143, 0.25);
    box(g, honey, s * (half + 0.073), middle, 0.151, 0.026, h + 0.136, 0.047);
    box(g, chestnut, x, middle, 0.036, 0.036, h, 0.066);
    box(g, walnut, s * 0.029, middle, 0.067, 0.046, h, 0.108);
    for (const i of [1, 2]) box(g, oak, x, low + (i * h) / 3, 0.034, half, 0.043, 0.072);
    for (const y of [low + 0.19, high - 0.19]) {
      box(g, iron, s * (half - 0.075), y, 0.11, 0.061, 0.102, 0.026);
      box(g, brass, s * (half - 0.056), y, 0.129, 0.025, 0.119, 0.023);
    }
    box(g, brass, s * 0.035, 1.538, 0.137, 0.041, 0.139, 0.018);
    box(g, gold, s * 0.042, 1.556, 0.16, 0.025, 0.106, 0.022).rotation.z = s * 0.22;
    button(g, brass, s * (half + 0.31), 2.526, 0.339, 0.061);
    curtain(g, s, half);
  }
  for (const y of [low, high]) box(g, oak, 0, y, 0.037, 2 * half + 0.222, 0.12, 0.25);
  box(g, walnut, 0, 0.836, 0.125, 2 * half + 0.34, 0.066, 0.347);
  box(g, honey, 0, 0.891, 0.153, 2 * half + 0.412, 0.071, 0.427);
  box(g, brass, 0, 2.526, 0.339, 2 * half + 0.621, 0.035, 0.035);
}

function door(g: T.Group) {
  box(g, dark, 0, 1.035, 0, 1.134, 2.07, 0.169);
  box(g, chestnut, 0, 1.011, 0.086, 1.02, 2.019, 0.038);
  for (let i = 0; i < 8; i++) {
    const x = (i - 3.5) * 0.126;
    box(g, i % 3 === 1 ? oak : chestnut, x, 1.015, 0.114, 0.122, 2.006, 0.025);
  }
  for (const s of [-1, 1]) {
    box(g, walnut, s * 0.579, 1.076, 0.083, 0.14, 2.152, 0.211);
    box(g, honey, s * 0.641, 1.075, 0.184, 0.034, 2.146, 0.026);
    for (const [y, h] of [
      [0.474, 0.627],
      [1.401, 0.966],
    ]) {
      box(g, dark, s * 0.231, y, 0.131, 0.393, h, 0.021);
      box(g, honey, s * 0.231, y, 0.149, 0.351, h - 0.043, 0.024);
      box(g, oak, s * 0.231, y, 0.162, 0.307, h - 0.09, 0.021);
    }
  }
  for (const y of [0.103, 0.843, 1.939]) box(g, walnut, 0, y, 0.146, 1.02, 0.101, 0.051);
  for (const y of [0.235, 1.779]) {
    box(g, iron, -0.369, y, 0.189, 0.344, 0.055, 0.024);
    box(g, iron, -0.536, y, 0.19, 0.043, 0.193, 0.057);
    box(g, iron, -0.199, y, 0.19, 0.076, 0.076, 0.026).rotation.z = Math.PI / 4;
    for (const x of [-0.45, -0.217]) button(g, brass, x, y, 0.211, 0.016);
  }
  box(g, walnut, 0, 2.117, 0.092, 1.359, 0.163, 0.23);
  box(g, honey, 0, 2.217, 0.104, 1.438, 0.054, 0.264);
  box(g, brass, 0.373, 0.908, 0.193, 0.093, 0.222, 0.041);
  button(g, gold, 0.373, 0.956, 0.252, 0.053);
  box(g, iron, 0.373, 0.858, 0.216, 0.017, 0.046, 0.013);
  box(g, honey, 0, 0.023, 0.128, 1.262, 0.046, 0.391);
}

function paneling(g: T.Group, start: number, end: number) {
  const length = end - start;
  const x = (start + end) / 2;
  box(g, walnut, x, 0.388, 0.092, length, 0.776, 0.079);
  const count = Math.max(1, Math.round(length / 0.633));
  const w = length / count;
  for (let i = 0; i < count; i++) {
    const cx = start + w * (i + 0.5);
    box(g, honey, cx, 0.403, 0.137, w - 0.059, 0.515, 0.026);
    box(g, chestnut, cx, 0.403, 0.149, w - 0.089, 0.485, 0.022);
    box(g, oak, cx, 0.403, 0.163, w - 0.131, 0.439, 0.021);
  }
  box(g, dark, x, 0.046, 0.144, length, 0.092, 0.143);
  box(g, chestnut, x, 0.103, 0.137, length, 0.052, 0.103);
  box(g, oak, x, 0.734, 0.149, length, 0.074, 0.092);
  box(g, honey, x, 0.788, 0.163, length, 0.04, 0.115);
}

function beam(g: T.Group, x: number) {
  box(g, walnut, x, 1.4, 0.091, 0.203, 2.8, 0.286);
  box(g, chestnut, x, 1.405, 0.231, 0.164, 2.773, 0.021);
  for (const y of [0.117, 0.794, 2.558]) box(g, oak, x, y, 0.143, 0.243, 0.104, 0.253);
  for (const y of [0.293, 2.413]) button(g, iron, x, y, 0.24, 0.024);
}

function header(g: T.Group, width: number) {
  box(g, walnut, 0, 2.694, 0.041, width, 0.218, 0.261);
  box(g, honey, 0, 2.596, 0.163, width, 0.033, 0.052);
  box(g, chestnut, 0, 2.766, 0.153, width, 0.069, 0.089);
  for (const sign of [-1, 1]) {
    const x = sign * (width / 2 - 0.116);
    beam(g, x);
    box(g, walnut, x - sign * 0.281, 2.322, 0.127, 0.129, 0.761, 0.153).rotation.z = (sign * Math.PI) / 4;
  }
}

function displayBase(g: T.Group, width: number, depth: number) {
  for (const [m, y, h, over] of [
    [plinth, -0.349, 0.118, 0.391],
    [gold, -0.277, 0.032, 0.382],
    [plinth, -0.2, 0.128, 0.282],
    [brass, -0.126, 0.027, 0.344],
    [dark, -0.069, 0.09, 0.317],
  ] as const)
    box(g, m, 0, y, 0, width + over, h, depth + over);
  for (const s of [-1, 1]) {
    box(g, walnut, 0, -0.044, s * (depth / 2 + 0.057), width + 0.244, 0.086, 0.121);
    box(g, walnut, s * (width / 2 + 0.057), -0.044, 0, 0.121, 0.086, depth);
    box(g, gold, 0, -0.029, s * (depth / 2 + 0.031), width, 0.056, 0.012);
    box(g, gold, s * (width / 2 + 0.031), -0.029, 0, 0.012, 0.056, depth);
  }

  const rows = Math.ceil(depth / 0.219);
  const pitch = depth / rows;
  for (let i = 0; i < rows; i++) {
    const z = -depth / 2 + (i + 0.5) * pitch;
    let x = -width / 2,
      j = 0;
    while (x < width / 2 - 0.001) {
      const plank = Math.min(width / 2 - x, j === 0 ? 0.56 + ((i * 0.731) % 1.58) : 2.418);
      const w = width / 2 - x - plank < 0.334 ? width / 2 - x : plank;
      const finish = boards[(i * 5 + j * 4 + Math.floor(i / 3)) % boards.length];
      box(g, finish, x + w / 2, -0.032, z, w - 0.008, 0.064, pitch - 0.008);
      // Short darker streaks and the head of a flush nail mark each board end.
      const length = w * (0.19 + ((i * 0.431 + j * 0.671) % 0.461));
      box(g, oak, x + w * 0.504, 0.0002, z + pitch * 0.252, length, 0.0004, 0.004);
      box(g, walnut, x + 0.038, 0.0004, z, 0.016, 0.001, 0.016).rotation.y = 0.785;
      x += w;
      j++;
    }
  }
}

/** Open front and right for the cutaway camera. Rear and left walls use the
 * same joinery in local +Z, with the side wall rotated inward. */
export function shell(width: number, depth: number): T.Group {
  const room = new T.Group();
  room.name = 'Alpine cottage';
  displayBase(room, width, depth);
  const rear = frame(room, 0, 0, -depth / 2);
  const left = frame(room, -width / 2, 0, 0, Math.PI / 2);
  const half = Math.min(0.975, width * 0.212);
  const section = width / 2 - half;
  for (const s of [-1, 1]) {
    const x = s * (half + section / 2);
    box(rear, plaster, x, 1.4, 0, section, 2.8, 0.164);
  }
  box(rear, plaster, 0, 0.455, 0, half * 2, 0.91, 0.164);
  box(rear, plaster, 0, 2.5845, 0, half * 2, 0.431, 0.164);
  header(rear, width);
  paneling(rear, -width / 2, width / 2);
  casement(rear, half);

  const center = -depth / 2 + Math.min(1.347, depth * 0.334);
  for (const [a, b] of [
    [-depth / 2, center - 0.555],
    [center + 0.555, depth / 2],
  ]) {
    box(left, plaster, (a + b) / 2, 1.4, 0, b - a, 2.8, 0.164);
    paneling(left, a, b);
  }
  box(left, plaster, center, 2.423, 0, 1.11, 0.754, 0.164);
  header(left, depth);
  door(frame(left, center, 0, 0));
  wallLamp(frame(left, center, 2.23, 0.174));
  landscape(frame(left, center + 1.585, 1.786, 0.094), Math.round(width * 127 + depth * 271));
  return room;
}

// Oil lamp with a milk-glass shade above the interior door lintel.
function wallLamp(g: T.Group) {
  const porcelain = material(0xfbc26c, 0.55, 0, 0xffa23f);
  porcelain.name = 'light';
  box(g, brass, 0, 0.154, 0.053, 0.052, 0.213, 0.146);
  box(g, iron, 0, 0.158, 0.13, 0.052, 0.052, 0.182);
  const profile = [
    [0.035, 0.02],
    [0.048, 0.042],
    [0.061, 0.076],
    [0.053, 0.128],
    [0.034, 0.173],
    [0.033, 0.2],
  ];
  put(
    g,
    porcelain,
    new T.LatheGeometry(
      profile.map(([x, y]) => new T.Vector2(x, y)),
      14,
    ),
    0,
    0,
    0.196,
  );
  for (const [h, r] of [
    [0.019, 0.068],
    [0.197, 0.045],
    [0.214, 0.031],
  ]) {
    put(g, gold, new T.CylinderGeometry(r, r, 0.018, 14), 0, h, 0.196);
  }
  for (const s of [-1, 1]) box(g, brass, s * 0.054, 0.102, 0.196, 0.011, 0.174, 0.011).rotation.z = s * 0.116;
  button(g, brass, 0, 0.226, 0.196, 0.023);
}

// The diorama leaves these walls open for the overhead view. When the
// visitor walks through the doorway, finish the other half of the shell.
export function enclosure(width: number, depth: number) {
  const root = new T.Group();
  function wall(w: T.Group, span: number, seed: number) {
    box(w, plaster, 0, 1.4, 0, span, 2.8, 0.164);
    header(w, span);
    paneling(w, -span / 2, span / 2);
    landscape(frame(w, 0, 1.76, 0.1), seed);
    for (const side of [-1, 1]) wallLamp(frame(w, side * span * 0.325, 1.97, 0.17));
  }
  wall(frame(root, 0, 0, depth / 2, Math.PI), width, Math.round(width * 128));
  wall(frame(root, width / 2, 0, 0, -Math.PI / 2), depth, Math.round(depth * 205));
  box(root, chestnut, 0, 2.85, 0, width, 0.11, depth);
  for (let i = -2; i <= 2; i++) box(root, oak, 0, 2.76, i * depth * 0.18, width, 0.16, 0.13);
  return root;
}
