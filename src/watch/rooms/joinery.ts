import * as T from 'three';
import { paint as finish } from '../render/finishes.ts';
type Material = T.MeshStandardMaterial;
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
// Many dozens of grains, petals and rivets share a handful of unit meshes.
// batch() takes a copy before baking each instance's transform into the room.
const spheres = new Map<number, T.SphereGeometry>();
function ball(p: T.Group, m: Material, x: number, y: number, z: number, w: number, h = w, d = w, n = 10) {
  let sphere = spheres.get(n);
  if (!sphere) {
    sphere = new T.SphereGeometry(1, n, n <= 7 ? 3 : 6);
    spheres.set(n, sphere);
  }
  const shape = mesh(p, m, sphere, x, y, z);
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

export {
  mesh,
  panel,
  block,
  ball,
  round,
  lathe,
  ring,
  diamond,
  oak,
  pine,
  walnut,
  endGrain,
  bark,
  espresso,
  brass,
  iron,
  linen,
  flax,
  madder,
  indigo,
  blue,
  glaze,
  clay,
  soot,
};
