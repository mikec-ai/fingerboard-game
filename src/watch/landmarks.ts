import { Chime } from './mechanism/chime.ts';
import {
  BoxGeometry,
  CylinderGeometry,
  ExtrudeGeometry,
  Group,
  Mesh,
  MeshStandardMaterial,
  Shape,
  SphereGeometry,
  TorusGeometry,
  Vector3,
  BufferGeometry,
  Float32BufferAttribute,
  DoubleSide,
  PlaneGeometry,
  Color,
} from 'three';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

import { metal } from './render/finishes.ts';
const pi = Math.PI;
const finish = (color: number, metalness = 0, roughness = 0.77) =>
  new MeshStandardMaterial({ color, metalness, roughness });
const ivory = finish(0xeee2ce),
  sandstone = finish(0xb4a48a),
  limestone = finish(0xd7c6ab);
const ashlars = [0xd2c2aa, 0xc1b6a4, 0xdacaaf, 0xcabca5].map((c) => finish(c));
const shadow = finish(0x716256),
  timber = finish(0x392b26),
  oak = finish(0x75503a);
const copper = finish(0x396760, 0.34, 0.49),
  verdigris = finish(0x658b7b, 0.18, 0.51);
const slate = finish(0x253d3c, 0.25, 0.55);
const brass = metal('brass', 0x9e6930),
  gold = metal('gilt', 0xe2b86e);
const ink = finish(0x191e23),
  enamel = finish(0xefe1bf, 0.06, 0.39);
const terra = finish(0x873f2c),
  clay = finish(0xae6244),
  linen = finish(0xeee3c6);
linen.side = DoubleSide;
const amber = finish(0xffcf8a);
amber.name = 'light';
amber.emissive.set(0xff9822);
amber.emissiveIntensity = 0.31;

type Paint = MeshStandardMaterial;

function pivot(parent: Group, x: number, y: number, z: number, name = '') {
  const group = new Group();
  group.position.set(x, y, z);
  group.name = name;
  parent.add(group);
  return group;
}

function place(parent: Group, paint: Paint, geometry: BufferGeometry, x: number, y: number, z: number) {
  const mesh = new Mesh(geometry, paint);
  mesh.position.set(x, y, z);
  mesh.castShadow = mesh.receiveShadow = true;
  parent.add(mesh);
  return mesh;
}

const block = (g: Group, p: Paint, x: number, y: number, z: number, w: number, h: number, d: number) =>
  place(g, p, new BoxGeometry(w, h, d), x, y, z);

function drum(g: Group, p: Paint, y: number, r: number, top: number, h: number, n = 12) {
  return place(g, p, new CylinderGeometry(top, r, h, n, 1, false, pi / n), 0, y, 0);
}

function disc(g: Group, p: Paint, z: number, r: number, depth: number, n = 40) {
  const mesh = drum(g, p, 0, r, r, depth, n);
  mesh.rotation.x = pi / 2;
  mesh.position.z = z;
  return mesh;
}

function ball(g: Group, p: Paint, y: number, r: number) {
  return place(g, p, new SphereGeometry(r, 12, 8), 0, y, 0);
}

function rod(g: Group, p: Paint, a: Vector3, b: Vector3, width: number) {
  const center = a.clone().lerp(b, 0.5);
  const beam = block(g, p, center.x, center.y, center.z, width, a.distanceTo(b), width);
  beam.quaternion.setFromUnitVectors(new Vector3(0, 1, 0), b.clone().sub(a).normalize());
}

function radial(g: Group, count: number, draw: (side: Group, i: number) => void) {
  for (let i = 0; i < count; i++) {
    const side = pivot(g, 0, 0, 0);
    side.rotation.y = (2 * pi * i) / count;
    draw(side, i);
  }
}

function arch(g: Group, p: Paint, z: number, w: number, h: number, depth: number) {
  const r = w / 2;
  const shape = new Shape();
  shape.moveTo(-r, 0);
  shape.lineTo(r, 0);
  shape.lineTo(r, h - r);
  shape.absarc(0, h - r, r, 0, pi, false);
  shape.closePath();
  place(g, p, new ExtrudeGeometry(shape, { bevelEnabled: false, depth, curveSegments: 5 }), 0, 0, z);
}

function lancet(g: Group, x: number, y: number, z: number) {
  const opening = pivot(g, x, y, z);
  arch(opening, limestone, -0.01, 0.4, 0.96, 0.05);
  arch(opening, timber, 0.04, 0.29, 0.89, 0.016);
  arch(opening, amber, 0.056, 0.21, 0.83, 0.008);
  block(opening, timber, 0, 0.41, 0.07, 0.025, 0.82, 0.02);
  block(opening, timber, 0, 0.53, 0.07, 0.25, 0.04, 0.02);
  block(opening, ivory, 0, 0, 0.045, 0.44, 0.08, 0.15);
}

// A traditional clockmaker's IIII keeps the dial balanced against VIII.
const hours = ['XII', 'I', 'II', 'III', 'IIII', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI'];
function dial(face: Group) {
  disc(face, brass, 0.024, 0.73, 0.105);
  disc(face, ink, 0.08, 0.693, 0.04);
  disc(face, enamel, 0.1, 0.625, 0.018);
  place(face, gold, new TorusGeometry(0.685, 0.041, 6, 40), 0, 0, 0.092);
  place(face, brass, new TorusGeometry(0.423, 0.009, 3, 36), 0, 0, 0.109);
  // Engraved chapter ring, with longer gilded marks at each Roman numeral.
  for (let i = 1; i < 60; i++) {
    if (i % 5 === 0) continue;
    const a = (i * pi) / 30;
    place(
      face,
      shadow,
      new PlaneGeometry(0.009, 0.03),
      0.6 * Math.sin(a),
      0.6 * Math.cos(a),
      0.112,
    ).rotation.z = -a;
  }
  place(face, gold, new TorusGeometry(0.364, 0.008, 4, 40), 0, 0, 0.111);
  hours.forEach((text, i) => {
    const mark = pivot(face, 0, 0, 0.113);
    mark.rotation.z = (-i * pi) / 6;
    block(mark, gold, 0, 0.629, 0, 0.037, 0.052, 0.015).rotation.z = pi / 4;
    const width = (c: string) => (c === 'I' ? 0.046 : 0.098);
    let x = -[...text].reduce((sum, c) => sum + width(c), 0) / 2;
    for (const c of text) {
      const mid = x + width(c) / 2;
      if (c === 'I') block(mark, ink, mid, 0.522, 0, 0.025, 0.13, 0.012);
      else
        for (const s of [-1, 1]) {
          const pos = mid + (c === 'V' ? s * 0.019 : 0);
          block(mark, ink, pos, 0.522, 0, 0.022, 0.139, 0.012).rotation.z = -s * (c === 'V' ? 0.27 : 0.47);
        }
      x += width(c);
    }
  });

  for (const name of ['hour', 'minute']) {
    const short = name === 'hour';
    const hand = pivot(face, 0, 0, short ? 0.146 : 0.18, name);
    const length = short ? 0.346 : 0.525;
    const h = short ? 0.039 : 0.026;
    const needle = new Shape();
    needle.moveTo(0, -0.163);
    for (const [x, y] of [
      [-h, -0.113],
      [-0.017, -0.068],
      [-h, 0.05],
      [-h * 0.55, length - 0.119],
      [-h * 1.55, length - 0.078],
      [0, length],
      [h * 1.55, length - 0.078],
      [h * 0.55, length - 0.119],
      [h, 0.05],
      [0.017, -0.068],
      [h, -0.113],
    ])
      needle.lineTo(x, y);
    needle.closePath();
    place(hand, ink, new ExtrudeGeometry(needle, { bevelEnabled: false, depth: 0.016 }), 0, 0, -0.008);
  }
  disc(face, gold, 0.206, 0.066, 0.04, 12);
}

// Form the roof one sheet at a time. The raised leading edges cast tiny shadows
// across alternating courses. Folded standing seams follow the copper hips.
const patina = new MeshStandardMaterial({ vertexColors: true, metalness: 0.32, roughness: 0.46 });
const shingle = new MeshStandardMaterial({ vertexColors: true, roughness: 0.84 });

function cap(g: Group, courses: [number, number][], sides: number, isMetal = true) {
  const positions: number[] = [],
    colors: number[] = [];
  const dark = new Color(isMetal ? 0x2a544f : 0x6e3526);
  const bright = new Color(isMetal ? 0x618d7e : 0xc67047);
  const radiusAt = (a: number, size: number, y: number) =>
    new Vector3(Math.sin(a) * size, y, Math.cos(a) * size);
  const hip = pi / sides;
  for (let i = 1; i < courses.length; i++) {
    const [y, radius] = courses[i - 1],
      [top, r] = courses[i];
    drum(g, isMetal ? slate : terra, (top + y) / 2, radius, r, top - y, sides);
    const columns = Math.ceil((2 * radius * Math.sin(hip)) / (isMetal ? 0.164 : 0.094));
    const rows = Math.ceil(Math.hypot(radius - r, top - y) / (isMetal ? 0.168 : 0.109));
    for (let j = 0; j < sides; j++) {
      const angle = 2 * j * hip;
      const corner = (u: number, v: number, overhang: number) => {
        const size = radius + v * (r - radius) + 0.004 + overhang;
        const h = y + (top - y) * v + 0.004;
        return radiusAt(angle - hip, size, h).lerp(radiusAt(angle + hip, size, h), u);
      };
      for (let row = 0; row < rows; row++) {
        const offset = (row + i) % 2 ? 0.5 : 0;
        for (let col = 0; col < columns + offset; col++) {
          const left = Math.max(0, (col - offset) / columns);
          const right = Math.min(1, (col + 1 - offset) / columns);
          const noise = Math.sin(432 * i + 87 * j + 42 * col + 33 * row);
          const tint = dark.clone().lerp(bright, 0.46 + 0.25 * noise + 0.16 * Math.sin(col + 3 * j));
          const lip = (isMetal ? 0.007 : 0.019) * (1 + noise * 0.24);
          const a = corner(left, row / rows, lip),
            b = corner(right, row / rows, lip);
          const c = corner(right, (row + 1) / rows, 0),
            d = corner(left, (row + 1) / rows, 0);
          for (const v of [a, b, d, b, c, d]) {
            positions.push(v.x, v.y, v.z);
            const light = v === a || v === b ? 1.04 : 0.84;
            colors.push(tint.r * light, tint.g * light, tint.b * light);
          }
          if (isMetal && col > 0) rod(g, copper, a, d, 0.012);
        }
      }
      const a = corner(0, 0, 0.01),
        b = corner(0, 1, 0.005);
      rod(g, isMetal ? verdigris : clay, a, b, isMetal ? 0.026 : 0.023);
    }
  }
  const surface = new BufferGeometry();
  surface.setAttribute('position', new Float32BufferAttribute(positions, 3));
  surface.setAttribute('color', new Float32BufferAttribute(colors, 3));
  surface.computeVertexNormals();
  place(g, isMetal ? patina : shingle, surface, 0, 0, 0);
}

// Staggered ashlar courses project a little beyond the darker bedding mortar.
function masonry(side: Group, face: number, z: number, begin: number, end: number, rows: number) {
  const h = (end - begin) / rows;
  for (let row = 0; row < rows; row++) {
    const count = 4 + (row % 2);
    const w = (2 * z) / count;
    for (let col = 0; col < count; col++) {
      const x = -z + (col + 0.5) * w;
      const y = begin + (row + 0.5) * h;
      if (begin > 1 && Math.hypot(x, y - 2.737) < 0.48) continue;
      const seed = Math.abs(Math.sin(88 * row + 77 * face + 11 * col));
      const stone = ashlars[Math.floor(seed * ashlars.length) % ashlars.length];
      block(side, stone, x, y, z, w - 0.006, h - 0.007, 0.044 + 0.016 * seed);
    }
  }
}

function entrance(side: Group) {
  const portal = pivot(side, 0, 0.354, 0.769);
  arch(portal, limestone, 0, 0.958, 1.292, 0.061);
  arch(portal, shadow, 0.061, 0.796, 1.225, 0.043);
  arch(portal, amber, 0.104, 0.694, 1.157, 0.015);
  block(portal, timber, 0, 0.416, 0.121, 0.711, 0.832, 0.05);
  for (const x of [-0.168, 0.168]) {
    for (const y of [0.216, 0.607]) {
      block(portal, oak, x, y, 0.15, 0.287, 0.347, 0.032);
      block(portal, timber, x, y, 0.166, 0.239, 0.291, 0.017);
      block(portal, oak, x, y, 0.178, 0.188, 0.243, 0.017);
    }
    block(portal, brass, x * 0.291, 0.424, 0.188, 0.041, 0.112, 0.035);
  }
  for (let i = 1; i < 8; i++) {
    const beam = pivot(portal, 0, 0.817, 0.128);
    beam.rotation.z = pi / 2 - (i * pi) / 8;
    block(beam, timber, 0, 0.179, 0, 0.019, 0.357, 0.021);
  }
  for (let i = -4; i <= 4; i++) {
    const voussoir = pivot(portal, 0, 0.816, 0.084);
    voussoir.rotation.z = (i * pi) / 9;
    block(voussoir, i % 2 ? ivory : limestone, 0, 0.444, 0, 0.14, i ? 0.101 : 0.162, 0.086);
  }
  for (let i = 0; i < 3; i++) {
    block(portal, limestone, 0, -0.057 - 0.119 * i, 0.172 + 0.111 * i, 0.979 + i * 0.083, 0.117, 0.24);
  }
}

export function clockTower(): Group {
  const tower = new Group();
  tower.name = 'Campanile';
  const course = (p: Paint, y: number, w: number, h: number) => block(tower, p, 0, y, 0, w, h, w);
  course(shadow, 0.94, 1.48, 1.84);
  course(shadow, 0.075, 1.86, 0.15);
  course(sandstone, 0.184, 1.81, 0.105);
  course(limestone, 0.264, 1.742, 0.081);
  course(ivory, 0.327, 1.845, 0.059);
  course(shadow, 1.8, 1.74, 0.1);
  course(limestone, 1.862, 1.794, 0.061);
  course(ivory, 1.919, 1.89, 0.056);
  course(slate, 1.957, 1.924, 0.028);
  course(shadow, 2.74, 1.62, 1.57);
  course(limestone, 3.506, 1.784, 0.095);
  course(shadow, 3.567, 1.817, 0.04);
  course(ivory, 3.61, 1.88, 0.061);
  course(slate, 3.665, 1.904, 0.048);
  course(sandstone, 3.708, 1.777, 0.038);

  radial(tower, 4, (side, index) => {
    masonry(side, index, 0.74, 0.355, 1.756, 9);
    masonry(side, index, 0.81, 1.966, 3.462, 10);
    if (index === 0) entrance(side);
    else for (const x of [-0.24, 0.24]) lancet(side, x, 0.57, 0.768);
    for (let i = -5; i <= 5; i++) {
      block(side, limestone, i * 0.154, 1.773, 0.812, 0.077, 0.113, 0.124);
      block(side, ivory, i * 0.154, 3.445, 0.867, 0.068, 0.089, 0.082);
    }
    for (const s of [-1, 1]) {
      for (const y of [2.14, 3.32]) {
        block(side, ivory, s * 0.6, y, 0.83, 0.16, 0.16, 0.06).rotation.z = pi / 4;
        block(side, brass, s * 0.6, y, 0.876, 0.079, 0.079, 0.04).rotation.z = pi / 4;
      }
    }
    for (let i = 0; i < 6; i++) {
      const w = i % 2 ? 0.238 : 0.205;
      block(side, i % 2 ? ivory : limestone, 0.707, 0.49 + i * 0.228, 0.707, w, 0.217, w);
    }
    block(side, ivory, 0.795, 2.73, 0.795, 0.162, 1.55, 0.162);
    dial(pivot(side, 0, 2.737, 0.839));

    // Open bell chamber with flared columns and rounded arch mouldings.
    const pillar = pivot(side, 0.622, 0, 0.622);
    drum(pillar, ivory, 4.093, 0.12, 0.09, 0.74, 8);
    for (const y of [3.8, 4.373]) block(pillar, limestone, 0, y, 0, 0.29, 0.127, 0.29);
    for (const y of [3.901, 4.25]) drum(pillar, limestone, y, 0.134, 0.13, 0.055, 12);
    for (const y of [3.766, 3.863]) block(side, slate, 0, y, 0.758, 1.36, 0.029, 0.047);
    block(side, brass, 0, 3.883, 0.758, 1.371, 0.019, 0.043);
    for (let i = -4; i <= 4; i++) {
      block(side, slate, i * 0.122, 3.811, 0.754, 0.021, 0.107, 0.022);
      block(side, brass, i * 0.122, 3.814, 0.764, 0.044, 0.044, 0.024).rotation.z = pi / 4;
    }
    const archway = place(side, ivory, new TorusGeometry(0.567, 0.106, 6, 14, pi), 0, 4.035, 0.622);
    archway.scale.y = 0.74;
    const archivolt = place(side, gold, new TorusGeometry(0.565, 0.012, 6, 24, pi), 0, 4.035, 0.729);
    archivolt.scale.y = 0.74;
    for (const sign of [-1, 1]) {
      for (let i = 1; i <= 3; i++) {
        const a = (i * pi) / 8;
        const seam = block(
          side,
          limestone,
          sign * 0.56 * Math.sin(a),
          4.035 + 0.419 * Math.cos(a),
          0.63,
          0.022,
          0.179,
          0.209,
        );
        seam.rotation.z = -sign * a;
      }
      block(side, gold, sign * 0.618, 4.238, 0.624, 0.224, 0.014, 0.221);
    }
    block(side, sandstone, 0, 4.4, 0.637, 0.168, 0.22, 0.22);
    const crest = pivot(side, 0, 4.352, 0.744);
    disc(crest, brass, 0.008, 0.053, 0.017, 20);
    disc(crest, slate, 0.018, 0.041, 0.009, 20);
    for (let i = 0; i < 4; i++) {
      const ray = block(crest, gold, 0, 0, 0.023, 0.009, i % 2 ? 0.047 : 0.074, 0.006);
      ray.rotation.z = (i * pi) / 4;
    }
    disc(crest, gold, 0.027, 0.012, 0.008, 12);
  });
  tower.add(new Chime());
  course(gold, 4.557, 1.869, 0.028);
  course(shadow, 4.477, 1.631, 0.105);
  course(slate, 4.55, 1.845, 0.093);
  cap(
    tower,
    [
      [4.59, 1.324],
      [4.658, 1.053],
      [4.764, 0.786],
      [4.846, 0.716],
    ],
    4,
  );
  drum(tower, slate, 4.842, 0.653, 0.653, 0.067, 8);
  drum(tower, brass, 4.876, 0.652, 0.641, 0.021, 8);
  cap(
    tower,
    [
      [4.881, 0.64],
      [4.94, 0.578],
      [5.034, 0.546],
      [5.163, 0.451],
      [5.302, 0.307],
      [5.423, 0.207],
      [5.559, 0.143],
      [5.794, 0.079],
    ],
    8,
  );
  drum(tower, brass, 5.568, 0.184, 0.157, 0.05, 8);
  drum(tower, gold, 5.619, 0.149, 0.132, 0.023, 8);
  ball(tower, gold, 5.854, 0.098);
  drum(tower, brass, 6.066, 0.035, 0, 0.381);
  ball(tower, gold, 6.082, 0.039);
  return tower;
}

function sweep(hub: Group, angle: number) {
  const blade = pivot(hub, 0, 0, 0);
  blade.rotation.z = angle;
  block(blade, timber, 0, 1.047, 0, 0.073, 2.094, 0.074);
  block(blade, oak, 0, 1.23, 0.04, 0.046, 1.696, 0.013);
  const edge = (r: number) => 0.233 + 0.129 * r;
  for (const x of [1, -0.21]) {
    rod(blade, oak, new Vector3(-edge(0.492) * x, 0.492, 0), new Vector3(-edge(2.071) * x, 2.071, 0), 0.022);
  }
  for (let i = 0; i <= 8; i++) {
    const r = 0.512 + i * 0.191,
      span = edge(r);
    block(blade, oak, (0.113 - span) / 2, r, 0.014, span + 0.16, 0.024, 0.032);
    block(blade, brass, 0, r, 0.048, 0.027, 0.023, 0.014);
  }
  // Bias-cut canvas held at each spar, curved across the sail and between battens.
  const canvas = new PlaneGeometry(1, 1, 6, 28);
  const vertices = canvas.getAttribute('position');
  for (let i = 0; i < vertices.count; i++) {
    const u = 0.5 - vertices.getX(i),
      v = 0.5 + vertices.getY(i);
    const y = 0.703 + 7 * 0.191 * v;
    const billow = Math.sin(pi * u);
    const z = 0.037 + billow * (0.056 + 0.015 * Math.cos(v * 14 * pi));
    vertices.setXYZ(i, -0.043 - (edge(y) - 0.067) * u, y + 0.015 * billow, z);
  }
  canvas.computeVertexNormals();
  place(blade, linen, canvas, 0, 0, 0);
  for (const i of [0, 1, 4, 7]) {
    const r = 0.703 + 0.191 * i;
    const start = new Vector3(-0.043, r, 0.037);
    const mid = new Vector3(-edge(r) / 2, r + 0.015, 0.109);
    const end = new Vector3(-edge(r) + 0.023, r, 0.037);
    rod(blade, limestone, start, mid, 0.011);
    rod(blade, limestone, mid, end, 0.011);
  }
}

// The hub is detached from the static batch. Merge all its spars and canvas
// in hub space, so the entire rig turns in a few draws.
function batchSails(hub: Group) {
  hub.updateWorldMatrix(true, true);
  const inverse = hub.matrixWorld.clone().invert();
  const parts = new Map<Paint, BufferGeometry[]>();
  hub.traverse((child) => {
    if (!(child instanceof Mesh)) return;
    const geometry = child.geometry.index ? child.geometry.toNonIndexed() : child.geometry;
    geometry.applyMatrix4(child.matrixWorld).applyMatrix4(inverse);
    const group = parts.get(child.material) ?? [];
    group.push(geometry);
    parts.set(child.material, group);
  });
  hub.clear();
  for (const [material, components] of parts) place(hub, material, mergeGeometries(components), 0, 0, 0);
}

export function windmill(): Group {
  const mill = new Group();
  mill.name = 'Windmill';
  drum(mill, shadow, 0.083, 1.023, 1.022, 0.166);
  drum(mill, limestone, 0.194, 0.994, 0.951, 0.144);
  drum(mill, ivory, 1.48, 0.93, 0.596, 2.52);
  drum(mill, sandstone, 0.35, 0.932, 0.906, 0.197);
  drum(mill, timber, 1.232, 0.848, 0.83, 0.096);
  drum(mill, oak, 1.291, 0.817, 0.818, 0.035);
  drum(mill, timber, 2.3, 0.692, 0.691, 0.092);
  // A timber maintenance gallery clears the back of the turning sails.
  drum(mill, timber, 1.206, 1.038, 1.038, 0.071, 16);
  drum(mill, oak, 1.255, 1.046, 1.046, 0.028, 16);
  radial(mill, 16, (deck) => {
    const halfSpan = 1.001 * Math.tan(pi / 16);
    rod(deck, timber, new Vector3(0, 0.918, 0.82), new Vector3(0, 1.206, 1.011), 0.047);
    for (const x of [0, halfSpan]) block(deck, timber, x, 1.392, 1.001, 0.028, 0.296, 0.027);
    for (const y of [1.347, 1.52]) block(deck, oak, 0, y, 1.001, 2 * halfSpan + 0.011, 0.028, 0.029);
  });
  radial(mill, 12, (side, i) => {
    if (i % 6 === 0) {
      const door = pivot(side, 0, 0.228, 0.895);
      door.rotation.x = -0.128;
      arch(door, timber, -0.019, 0.508, 0.88, 0.063);
      arch(door, oak, 0.043, 0.39, 0.813, 0.013);
      for (const y of [0.17, 0.55]) block(door, timber, 0, y, 0.066, 0.386, 0.051, 0.029);
      block(door, brass, 0.113, 0.38, 0.079, 0.053, 0.061, 0.034);
      for (const x of [-0.112, -0.039, 0.039, 0.112]) {
        block(door, timber, x, 0.349, 0.057, 0.009, 0.708, 0.007);
      }
    } else if (i % 3 === 0) {
      const low = pivot(side, 0, 0.36, 0.88);
      low.rotation.x = -0.128;
      low.scale.setScalar(0.735);
      lancet(low, 0, 0, 0);
    }
    if (i % 3 === 0) {
      const light = pivot(side, 0, 1.437, 0.746);
      light.rotation.x = -0.128;
      light.scale.setScalar(0.683);
      lancet(light, 0, 0, 0);
      for (const s of [-1, 1]) block(light, copper, s * 0.253, 0.363, 0.018, 0.129, 0.653, 0.069);
    }
    side.rotation.y += pi / 12;
    rod(side, timber, new Vector3(0, 1.241, 0.81), new Vector3(0, 2.714, 0.609), 0.058);
    if (i % 3 === 1) {
      rod(side, oak, new Vector3(-0.204, 1.28, 0.779), new Vector3(0.171, 2.31, 0.645), 0.054);
    }
  });
  drum(mill, timber, 2.68, 0.725, 0.823, 0.12);
  cap(
    mill,
    [
      [2.731, 0.884],
      [2.876, 0.706],
      [3.112, 0.534],
      [3.312, 0.298],
      [3.426, 0.084],
    ],
    12,
    false,
  );
  ball(mill, gold, 3.452, 0.086);
  drum(mill, brass, 3.526, 0.032, 0, 0.22, 8);
  const bearing = pivot(mill, 0, 2.5, 0);
  disc(bearing, timber, 0.812, 0.14, 0.604, 12);
  disc(bearing, brass, 0.652, 0.199, 0.103, 12);
  const hub = pivot(bearing, 0, 0, 1.116, 'sails');
  for (let i = 0; i < 4; i++) sweep(hub, (i * pi) / 2 + pi / 6);
  disc(hub, timber, 0.03, 0.173, 0.189, 12);
  disc(hub, gold, 0.129, 0.13, 0.051, 12);
  disc(hub, brass, 0.173, 0.061, 0.061, 6);
  batchSails(hub);
  return mill;
}
