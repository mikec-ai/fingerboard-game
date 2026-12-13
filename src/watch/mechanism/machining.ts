import * as T from 'three';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

export type Profile = readonly (readonly [number, number])[];
const points = (path: Profile) => path.map(([x, y]) => new T.Vector2(x, y));

// Turn a radius/height profile about +Y. A stamped outline uses the same
// axis for thickness, with its second coordinate pointing towards twelve.
export function lathe(profile: Profile, steps: number) {
  return new T.LatheGeometry(points(profile), steps);
}

export function plate(
  outline: T.Shape | Profile,
  y: number,
  depth: number,
  bevel: number,
  curveSegments = 12,
) {
  const shape = outline instanceof T.Shape ? outline : new T.Shape(points(outline));
  const blank = new T.ExtrudeGeometry(shape, {
    depth,
    bevelSize: bevel,
    bevelThickness: bevel,
    bevelSegments: 1,
    curveSegments,
  }).rotateX(-Math.PI / 2);
  return y ? blank.translate(0, y, 0) : blank;
}

export function join(parts: T.BufferGeometry[], material: T.Material, name = '') {
  const mesh = new T.Mesh(mergeGeometries(parts), material);
  mesh.name = name;
  mesh.castShadow = mesh.receiveShadow = true;
  return mesh;
}

export function tintGeometry(g: T.BufferGeometry, tint: number) {
  const color = new T.Color(tint);
  const data = new Float32Array(g.attributes.position.count * 3);
  for (let i = 0; i < data.length; i += 3) color.toArray(data, i);
  g.setAttribute('color', new T.BufferAttribute(data, 3));
}

// One moving arbor or hammer, one draw. Bake each tint in linear space.
// The watch finisher projects the brushed texture after all pieces are joined.
export function alloy(material: T.Material) {
  const parts: T.BufferGeometry[] = [];
  function add(tint: number, geometry: T.BufferGeometry, x = 0, y = 0, z = 0) {
    const g = geometry.index ? geometry.toNonIndexed() : geometry;
    g.deleteAttribute('uv');
    tintGeometry(g, tint);
    parts.push(g.translate(x, y, z));
  }
  function ring(tint: number, x: number, y: number, z: number, r: number, w: number, n = 36) {
    add(tint, new T.TorusGeometry(r, w, 5, n).rotateX(Math.PI / 2), x, y, z);
  }
  function bar(tint: number, x: number, y: number, z: number, w: number, h: number, d: number, angle = 0) {
    add(tint, new T.BoxGeometry(w, h, d).rotateY(angle), x, y, z);
  }
  return { add, ring, bar, finish: (name?: string) => join(parts, material, name) };
}
