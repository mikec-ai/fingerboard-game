import { finish } from './finish.ts';
import * as T from 'three';

export type V = [number, number, number];
export const { sin, cos, PI } = Math,
  tau = PI * 2;
export const gold = 0xf9c36c,
  brass = 0xc48741,
  bronze = 0x874320,
  shadow = 0x3d2018,
  steel = 0x4e6268,
  blued = 0x193041,
  silver = 0xd9d1b9,
  enamel = 0x16272b;
export const teal = 0x104147,
  navy = 0x08282f,
  thread = 0xd7a466,
  tan = 0xad5727,
  leather = 0x6c321d,
  boot = 0x331b18,
  linen = 0xe3cfa2;
const hardware = new Set([gold, brass, bronze, shadow, steel, blued, silver, enamel]);

class Sheet {
  vertices: number[] = [];
  normals: number[] = [];
  colors: number[] = [];
  indices: number[] = [];
  add(shape: T.BufferGeometry, matrix: T.Matrix4, paint: number) {
    shape.applyMatrix4(matrix);
    const p = shape.getAttribute('position'),
      n = shape.getAttribute('normal');
    const offset = this.vertices.length / 3;
    const tint = new T.Color(paint);
    for (let i = 0; i < p.count; i++) {
      this.vertices.push(p.getX(i), p.getY(i), p.getZ(i));
      this.normals.push(n.getX(i), n.getY(i), n.getZ(i));
      this.colors.push(tint.r, tint.g, tint.b);
    }
    if (shape.index) for (const i of shape.index.array) this.indices.push(i + offset);
    else for (let i = 0; i < p.count; i++) this.indices.push(i + offset);
  }
  finish(parent: T.Group, m: T.Material) {
    if (!this.vertices.length) return;
    const g = new T.BufferGeometry();
    for (const [name, data] of [
      ['position', this.vertices],
      ['normal', this.normals],
      ['color', this.colors],
    ] as const)
      g.setAttribute(name, new T.Float32BufferAttribute(data, 3));
    g.setIndex(this.indices);
    // A common grain scale across the whole outfit. Vertical cuts use a
    // fixed bias rather than a projection that changes with the view.
    const uv = new Float32Array((2 * this.vertices.length) / 3);
    for (let j = 0; j < this.vertices.length; j += 3) {
      const x = this.vertices[j],
        y = this.vertices[j + 1],
        z = this.vertices[j + 2];
      uv[(2 * j) / 3] = (x + 0.82 * z) * 7;
      uv[(2 * j) / 3 + 1] = (y + 0.28 * z - 0.21 * x) * 7;
    }
    g.setAttribute('uv', new T.BufferAttribute(uv, 2));
    const result = new T.Mesh(g, m);
    result.castShadow = result.receiveShadow = true;
    parent.add(result);
  }
}
export function materials() {
  return {
    metal: finish(true),
    fabric: finish(false),
  };
}
export const vec = (v: V) => new T.Vector3(...v);
const up = new T.Vector3(0, 1, 0);
type Profile = [height: number, halfWidth: number, halfDepth: number, forward?: number];
// Every part that moves as one is fused into at most two indexed surfaces.
export class Parts {
  private metal = new Sheet();
  private fabric = new Sheet();
  private mat: { metal: T.Material; fabric: T.Material };
  constructor(mat: { metal: T.Material; fabric: T.Material }) {
    this.mat = mat;
  }
  build(name: string) {
    const g = new T.Group();
    g.name = name;
    this.metal.finish(g, this.mat.metal);
    this.fabric.finish(g, this.mat.fabric);
    return g;
  }
  add(c: number, g: T.BufferGeometry, translate: V = [0, 0, 0], rotate: V = [0, 0, 0]) {
    const m = new T.Matrix4().makeRotationFromEuler(new T.Euler(...rotate, 'YXZ')).setPosition(...translate);
    (hardware.has(c) ? this.metal : this.fabric).add(g, m, c);
  }
  oval(c: number, at: V, r: V, segments = 12, rot: V = [0, 0, 0]) {
    this.add(
      c,
      new T.SphereGeometry(1, segments, Math.max(5, Math.round(segments * 0.6))).scale(...r),
      at,
      rot,
    );
  }
  rod(c: number, a: V, b: V, r: number, end = r, n = 10) {
    const origin = vec(a),
      dir = vec(b).sub(origin),
      len = dir.length();
    const rot = new T.Quaternion().setFromUnitVectors(up, dir.normalize());
    const rod = new T.CylinderGeometry(end, r, len, n).applyQuaternion(rot);
    rod.translate(...origin.lerp(vec(b), 0.5).toArray());
    // A zero-radius cone has a row of coincident vertices at its point.
    // Snap those to the tool datum after rotating the mesh in Float32.
    if (!r) {
      for (let i = n + 1; i <= 2 * n + 1; i++) rod.attributes.position.setXYZ(i, ...a);
    }
    this.add(c, rod);
  }
  hoop(c: number, at: V, r: number, w: number, rot: V = [0, 0, 0], n = 24) {
    this.add(c, new T.TorusGeometry(r, w, 6, n), at, rot);
  }
  trace(c: number, points: V[], r: number, n = 10) {
    this.add(c, new T.TubeGeometry(new T.CatmullRomCurve3(points.map(vec)), n, r, 5, false));
  }
  // Ring lofts follow the tailor's pattern. A phase offset carries
  // shallow diagonal creases from one contour to the next.
  loft(c: number, rings: Profile[], n = 20, fold = 0.0, at: V = [0, 0, 0], angle: V = [0, 0, 0]) {
    const xyz: number[] = [],
      idx: number[] = [];
    for (let j = 0; j < rings.length; j++) {
      const [y, rx, rz, dz = 0] = rings[j];
      for (let i = 0; i < n; i++) {
        const t = (tau * i) / n,
          swell = 1 + fold * (sin(t * 8 + 0.3 * j) + 0.3 * sin(3 * t + j * 0.9));
        xyz.push(rx * sin(t) * swell, y, rz * cos(t) * swell + dz);
        if (j) {
          const a = (j - 1) * n + i,
            b = (j - 1) * n + ((i + 1) % n);
          idx.push(a, b, b + n, a, b + n, a + n);
        }
      }
    }
    const geo = new T.BufferGeometry();
    geo.setAttribute('position', new T.Float32BufferAttribute(xyz, 3));
    geo.setIndex(idx);
    geo.computeVertexNormals();
    this.add(c, geo, at, angle);
  }
}
