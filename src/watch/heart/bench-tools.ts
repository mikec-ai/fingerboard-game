import * as T from 'three';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';
import { metal, paint } from '../render/finishes.ts';

type Shade = (
  x: number,
  z: number,
  rx: number,
  rz: number,
  opacity: number,
  turn?: number,
  hard?: number,
) => void;
const { PI, sin, cos } = Math;
const tau = 2 * PI;

// All dimensions below are local to the bench. A single batch per finish
// lets a dozen small cut parts share their brushed metal and their draw.
export function benchTools(shade: Shade) {
  const brass = metal('brass', 0xc49152),
    edge = metal('gilt', 0xf3cb87);
  const steel = metal('steel'),
    silver = metal('silver');
  const black = paint(0x17171c, 0.33, 0.39);
  const glass = paint(0x0c2536, 0.108, 0.38);
  glass.envMapIntensity = 3.2;
  const pieces = new Map<T.Material, T.BufferGeometry[]>();
  function fixture(x: number, z: number, yaw = 0, pitch = 0) {
    function put(m: T.Material, g: T.BufferGeometry, px = 0, py = 0, pz = 0) {
      const merged = pieces.get(m) ?? [];
      const geo = g.index ? g.toNonIndexed() : g;
      geo.translate(px, py, pz);
      if (pitch) geo.rotateX(pitch);
      merged.push(geo.rotateY(yaw).translate(x, 0, z));
      pieces.set(m, merged);
    }
    function turn(m: T.Material, profile: number[][], n = 48) {
      put(
        m,
        new T.LatheGeometry(
          profile.map(([r, h]) => new T.Vector2(r, h)),
          n,
        ),
      );
    }
    function ring(m: T.Material, r: number, h: number, gauge: number, n = 48) {
      put(m, new T.TorusGeometry(r, gauge, 6, n).rotateX(PI / 2), 0, h);
    }
    return { put, turn, ring };
  }

  function loupe(x: number, z: number) {
    const { turn, ring, put } = fixture(x, z);
    // A bell-shaped ebony eyecup with a recessed convex objective.
    turn(
      black,
      [
        [3.97, 0],
        [4.32, 0.02],
        [4.46, 0.12],
        [4.49, 0.38],
        [4.4, 0.56],
        [4.16, 0.66],
        [4.02, 0.87],
        [3.66, 2.42],
        [3.32, 4.03],
        [3.24, 4.75],
        [2.48, 4.75],
        [2.5, 3.9],
        [3.61, 0.45],
        [3.97, 0],
      ],
      64,
    );
    for (const [r, h, g] of [
      [4.44, 0.15, 0.055],
      [4.42, 0.48, 0.043],
      [4.13, 0.74, 0.038],
      [3.94, 1.38, 0.064],
      [3.88, 1.57, 0.029],
    ])
      ring(brass, r, h, g);
    turn(
      brass,
      [
        [3.31, 3.86],
        [3.51, 3.97],
        [3.54, 4.13],
        [3.54, 4.76],
        [3.48, 4.82],
        [3.23, 4.94],
        [3.14, 4.87],
        [3.31, 3.86],
      ],
      64,
    );
    ring(edge, 3.51, 4.06, 0.063);
    ring(edge, 3.46, 4.79, 0.06);
    for (let i = 0; i < 128; i++) {
      const a = (tau * i) / 128;
      put(brass, new T.BoxGeometry(0.048, 0.49, 0.055).rotateY(a), 3.54 * sin(a), 4.43, 3.54 * cos(a));
    }
    turn(
      black,
      [
        [3.23, 4.8],
        [3.26, 5.15],
        [3.08, 5.29],
        [2.8, 5.3],
        [2.66, 5.23],
        [2.49, 4.74],
        [2.48, 4.58],
        [3.23, 4.8],
      ],
      64,
    );
    ring(brass, 3.15, 5.24, 0.046);
    ring(edge, 2.72, 5.26, 0.038);
    ring(brass, 2.57, 4.86, 0.052);
    turn(
      glass,
      [
        [2.57, 4.69],
        [2.34, 4.77],
        [2.01, 4.86],
        [1.62, 4.969],
        [1.11, 5.05],
        [0.6, 5.088],
        [0, 5.1],
      ],
      64,
    );
    shade(x + 3.1, z + 1.46, 8.4, 6.3, 0.91, -0.39, 0.64);
    shade(x, z, 5.52, 5.52, 0.99, 0, 0.78);
  }

  function tweezers(x: number, z: number, a: number) {
    const { put } = fixture(x, z, a);
    for (const side of [-1, 1]) {
      const path = new T.Shape();
      path.moveTo(side * 0.11, -12);
      path.lineTo(side * 0.19, -12);
      path.bezierCurveTo(side * 0.24, -10.4, side * 0.85, -8.43, side * 0.96, -6);
      path.bezierCurveTo(side * 1.08, -3, side * 0.28, 4.6, side * 0.14, 6.9);
      path.lineTo(side * 0.14, 11.81);
      path.lineTo(side * 0.01, 11.92);
      path.lineTo(side * 0.01, 6.94);
      path.bezierCurveTo(side * 0.04, 5.26, side * 0.93, -3.72, side * 0.79, -6);
      path.bezierCurveTo(side * 0.62, -8.43, side * 0.12, -10.4, side * 0.11, -12);
      const blade = new T.ExtrudeGeometry(path, {
        depth: 1,
        bevelEnabled: true,
        bevelSegments: 1,
        bevelSize: 0.026,
        bevelThickness: 0.028,
        curveSegments: 9,
      });
      const p = blade.getAttribute('position');
      for (let i = 0; i < p.count; i++) {
        const taper = 0.09 + 0.99 * T.MathUtils.smoothstep(p.getY(i), -12, -4);
        p.setZ(i, 0.53 + (p.getZ(i) - 0.5) * taper);
      }
      blade.computeVertexNormals();
      put(brass, blade.rotateX(PI / 2), 0, 1.105);
      for (let i = 0; i < 17; i++) {
        const t = -3 + i * 0.235;
        put(edge, new T.BoxGeometry(0.073, 0.97, 0.065), side * (0.82 - t * 0.043), 0.571, t);
      }
    }
    for (const pz of [7.7, 10.9]) {
      put(silver, new T.CylinderGeometry(0.18, 0.18, 0.456, 18).rotateZ(PI / 2), 0, 0.56, pz);
      for (const side of [-1, 1]) put(steel, new T.SphereGeometry(0.093, 10, 6), side * 0.19, 0.56, pz);
    }
    shade(x + 0.54, z + 0.24, 2.34, 14, 0.71, a);
    shade(x, z, 1.14, 12.7, 0.63, a, 0.65);
  }

  function driver(x: number, z: number, a: number) {
    // Rest the two unequal collars on the bench, with the blade lifted.
    const pitch = -Math.atan((0.887 - 0.769) / (7.21 + 3.12));
    const center = 0.887 + 7.21 * Math.tan(pitch);
    const { put } = fixture(x, z, a, pitch);
    function barrel(m: T.Material, profile: number[][]) {
      put(
        m,
        new T.LatheGeometry(
          profile.map(([radius, length]) => new T.Vector2(radius, length)),
          32,
        ).rotateX(PI / 2),
        0,
        center,
      );
    }
    barrel(silver, [
      [0, -10],
      [0.16, -10],
      [0.24, -8.64],
      [0.24, -5],
      [0.4, -4.73],
      [0.45, -4.38],
      [0.47, -2.91],
    ]);
    barrel(steel, [
      [0.37, -3.37],
      [0.64, -3.2],
      [0.689, -3.01],
      [0.689, 6.2],
      [0.54, 6.47],
      [0.44, 6.52],
      [0.44, 7.13],
    ]);
    barrel(brass, [
      [0.42, 6.75],
      [0.81, 6.85],
      [0.83, 7.06],
      [0.83, 7.93],
      [0.75, 8.1],
      [0, 8.25],
    ]);
    put(steel, new T.BoxGeometry(0.32, 0.099, 1.23), 0, center, -10.55);
    for (const pz of [-3.5, -3.12, 0.57, 0.93, 5.95, 7.21, 7.72]) {
      const r = pz < -3.2 ? 0.49 : pz > 7 ? 0.838 : 0.72;
      put(edge, new T.TorusGeometry(r, 0.049, 5, 22), 0, center, pz);
    }
    for (let i = 0; i < 28; i++) {
      const q = (tau * i) / 28;
      put(
        silver,
        new T.CylinderGeometry(0.037, 0.037, 3.39, 5).rotateX(PI / 2),
        0.694 * cos(q),
        center + 0.694 * sin(q),
        -1.33,
      );
    }
    shade(x + 0.6, z + 0.34, 1.99, 10.89, 0.94, a);
    shade(x, z, 0.95, 9.81, 0.75, a, 0.68);
  }

  function wheel(x: number, z: number, r: number, n: number) {
    const { put, turn, ring } = fixture(x, z);
    const band = r * 0.88;
    turn(
      brass,
      [
        [band, 0.02],
        [r, 0.02],
        [r, 0.25],
        [r - 0.035, 0.29],
        [band, 0.28],
        [band, 0.02],
      ],
      n * 2,
    );
    ring(edge, band + 0.032, 0.274, 0.024, n);
    for (let i = 0; i < n; i++) {
      const a = (i * tau) / n;
      put(
        brass,
        new T.BoxGeometry((r * 2.86) / n, 0.248, 0.21).rotateY(a),
        (r + 0.08) * sin(a),
        0.136,
        (r + 0.08) * cos(a),
      );
    }
    for (let i = 0; i < 5; i++) {
      const a = (i * tau) / 5;
      put(
        brass,
        new T.BoxGeometry(0.126, 0.165, band).rotateY(a),
        (band / 2) * sin(a),
        0.132,
        (band / 2) * cos(a),
      );
    }
    put(brass, new T.CylinderGeometry(0.34, 0.34, 0.32, 24), 0, 0.16);
    put(steel, new T.CylinderGeometry(0.141, 0.141, 0.59, 16), 0, 0.295);
    ring(edge, 0.245, 0.33, 0.039, 22);
    shade(x + 0.24, z + 0.16, r + 1.05, r + 0.86, 0.74);
  }
  function screw(x: number, z: number, yaw: number) {
    const { put, turn } = fixture(x, z, yaw);
    turn(
      steel,
      [
        [0, 0.01],
        [0.4, 0.01],
        [0.47, 0.09],
        [0.47, 0.31],
        [0.404, 0.37],
        [0, 0.37],
      ],
      18,
    );
    put(black, new T.BoxGeometry(0.87, 0.046, 0.096), 0, 0.37);
    put(silver, new T.BoxGeometry(0.79, 0.021, 0.023), 0, 0.377, 0.062);
    shade(x + 0.18, z + 0.067, 0.99, 0.75, 0.89);
  }

  loupe(-24.8, -9.2);
  tweezers(25.2, -1.84, -0.32);
  driver(-17.6, 17.94, 0.57);
  wheel(-21.65, 6.5, 1.62, 32);
  wheel(-18.9, 11.2, 1.06, 22);
  wheel(17.92, 13.96, 1.74, 32);
  wheel(16.3, -17.48, 2.48, 42);
  for (const [x, z, a] of [
    [-23.86, 2.56, 0.1],
    [-23.14, 4.18, 2.17],
    [-20.91, 8.98, 1.81],
    [20.6, 10.1, 1.46],
    [18.62, 10.55, 1.88],
    [21.6, 13.84, 0.62],
    [12.35, -18.53, 0.39],
  ])
    screw(x, z, a);
  const group = new T.Group();
  for (const [material, shapes] of pieces) group.add(new T.Mesh(mergeGeometries(shapes), material));
  return group;
}
