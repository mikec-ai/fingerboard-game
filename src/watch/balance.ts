import * as T from 'three';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

const tau = Math.PI * 2;
const gilt = 0xedbf70,
  gold = 0xcd8b38,
  bronze = 0x9c5920,
  steel = 0xced4d7;
const gunmetal = 0x414856,
  blue = 0x174693,
  recess = 0x141b26,
  wine = 0x650221;
type Surface = T.MeshStandardMaterial;

// Combine each rigid subassembly in its own local frame. Different alloys share
// a polishing pass, while their individual colors survive the merge.
class Parts {
  pieces = new Map<Surface, T.BufferGeometry[]>();
  add(
    material: Surface,
    color: number,
    geometry: T.BufferGeometry,
    x: number,
    y: number,
    z: number,
    angle = 0,
  ) {
    const g = geometry.index ? geometry.toNonIndexed() : geometry;
    g.deleteAttribute('uv');
    g.rotateY(-angle);
    g.translate(x, y, z);
    const tint = new T.Color(color);
    const colors = new Float32Array(g.attributes.position.count * 3);
    for (let i = 0; i < colors.length; i += 3) tint.toArray(colors, i);
    g.setAttribute('color', new T.BufferAttribute(colors, 3));
    const list = this.pieces.get(material) ?? [];
    list.push(g);
    this.pieces.set(material, list);
  }
  box(m: Surface, color: number, x: number, y: number, z: number, w: number, h: number, d: number, a = 0) {
    this.add(m, color, new T.BoxGeometry(w, h, d), x, y, z, a);
  }
  // Turn a section on the lathe. All coordinates are [radius, height] pairs.
  turn(m: Surface, color: number, profile: number[][], x = 0, z = 0, segments = 64) {
    const points = profile.map(([r, h]) => new T.Vector2(r, h));
    this.add(m, color, new T.LatheGeometry(points, segments), x, 0, z);
  }
  disc(m: Surface, color: number, x: number, y: number, z: number, r: number, h: number, n = 32) {
    this.add(m, color, new T.CylinderGeometry(r, r, h, n), x, y, z);
  }
  plate(m: Surface, color: number, shape: T.Shape, y: number, depth: number, bevel: number, a = 0) {
    const geo = new T.ExtrudeGeometry(shape, {
      depth,
      bevelEnabled: bevel > 0,
      bevelSize: bevel,
      bevelThickness: bevel,
      bevelSegments: 1,
      curveSegments: 7,
    });
    // Local shape coordinates are X and Z, and extrusion runs downwards.
    this.add(m, color, geo.rotateX(Math.PI / 2), 0, y, 0, a);
  }
  build(parent: T.Group, name: string) {
    const group = new T.Group();
    group.name = name;
    for (const [material, pieces] of this.pieces) {
      const mesh = new T.Mesh(mergeGeometries(pieces), material);
      mesh.castShadow = mesh.receiveShadow = true;
      group.add(mesh);
    }
    parent.add(group);
    return group;
  }
}

function polar(r: number, a: number): [number, number] {
  return [r * Math.cos(a), r * Math.sin(a)];
}

function wire(points: number[][], radius: number, segments: number) {
  return new T.TubeGeometry(
    new T.CatmullRomCurve3(points.map(([x, y, z]) => new T.Vector3(x, y, z))),
    segments,
    radius,
    5,
  );
}

function annulus(r1: number, r2: number, start: number, end: number) {
  const shape = new T.Shape();
  shape.absarc(0, 0, r2, start, end, false);
  shape.absarc(0, 0, r1, end, start, true);
  shape.closePath();
  return shape;
}

// The spring is a flat ribbon, not round wire. Keep its outer stud fixed while
// the inner collet follows the balance staff. Reuse both buffers across beats.
function spring(parent: T.Group) {
  const segments = 384;
  const geometry = new T.BufferGeometry();
  const positions = new T.BufferAttribute(new Float32Array((segments + 1) * 12), 3);
  positions.setUsage(T.DynamicDrawUsage);
  const indices: number[] = [];
  for (let j = 0; j < segments; j++) {
    for (let k = 0; k < 4; k++) {
      const a = j * 4 + k,
        b = j * 4 + ((k + 1) % 4);
      indices.push(a, b, b + 4, a, b + 4, a + 4);
    }
  }
  geometry.setIndex(indices);
  geometry.setAttribute('position', positions);
  geometry.boundingSphere = new T.Sphere(new T.Vector3(), 2.43);
  const mesh = new T.Mesh(
    geometry,
    new T.MeshStandardMaterial({
      color: 0x426fa6,
      metalness: 0.84,
      roughness: 0.25,
      side: T.DoubleSide,
    }),
  );
  mesh.castShadow = true;
  parent.add(mesh);
  return (angle: number) => {
    const length = tau * 8.25;
    for (let j = 0; j <= segments; j++) {
      const u = j / segments;
      const a = -2.428 - 0.314 + (u - 1) * (length + angle);
      const r = 0.322 + u * 1.986 - ((1.96 * angle) / length) * Math.sin(u * Math.PI);
      const c = Math.cos(a),
        s = Math.sin(a);
      const inner = r - 0.024,
        outer = r + 0.024;
      positions.setXYZ(4 * j, inner * c, -0.284, inner * s);
      positions.setXYZ(4 * j + 1, outer * c, -0.284, outer * s);
      positions.setXYZ(4 * j + 2, outer * c, -0.134, outer * s);
      positions.setXYZ(4 * j + 3, inner * c, -0.134, inner * s);
    }
    positions.needsUpdate = true;
    geometry.computeVertexNormals();
  };
}

export function balance(): { group: T.Group; update: (seconds: number) => void } {
  const group = new T.Group();
  group.name = 'Balance and lever escapement';
  const finish = (metalness: number, roughness: number) =>
    new T.MeshStandardMaterial({ vertexColors: true, metalness, roughness });
  const polish = finish(0.86, 0.22),
    satin = finish(0.65, 0.4),
    dark = finish(0.51, 0.53);
  const ruby = finish(0.18, 0.135);
  ruby.emissive.set(0x30000a);
  const base = new Parts(),
    rim = new Parts(),
    bridge = new Parts(),
    fork = new Parts(),
    escape = new Parts();

  function screw(part: Parts, x: number, y: number, z: number, r: number, a: number, color = blue) {
    part.disc(satin, recess, x, y - 0.013, z, r * 1.21, 0.022, 16);
    part.turn(
      polish,
      color,
      [
        [r, y - 0.01],
        [r * 0.93, y + 0.021],
        [0, y + 0.026],
      ],
      x,
      z,
      16,
    );
    part.box(dark, recess, x, y + 0.027, z, r * 1.77, 0.006, r * 0.305, a);
  }
  function jewel(part: Parts, x: number, y: number, z: number, r: number) {
    part.turn(
      polish,
      gilt,
      [
        [r * 1.46, y - 0.087],
        [r * 1.46, y],
        [r * 1.27, y + 0.043],
        [r * 1.03, y + 0.041],
        [r * 0.91, y + 0.018],
      ],
      x,
      z,
      32,
    );
    part.turn(
      ruby,
      0xa00627,
      [
        [r, y - 0.05],
        [r, y + 0.023],
        [r * 0.78, y + 0.065],
        [r * 0.46, y + 0.074],
        [r * 0.26, y + 0.032],
      ],
      x,
      z,
      24,
    );
    part.disc(ruby, wine, x, y + 0.027, z, r * 0.43, 0.014, 20);
    part.disc(polish, steel, x, y + 0.049, z, r * 0.214, 0.048, 16);
  }

  // Recessed movement plate, stepped inner lip and concentric engine turning.
  base.disc(dark, recess, 0, -3.223, 0, 3.422, 0.254, 96);
  base.turn(
    satin,
    gunmetal,
    [
      [3.44, -3.35],
      [3.44, -2.89],
      [3.38, -2.83],
      [3.23, -2.83],
      [3.18, -2.91],
      [3.18, -3.12],
    ],
    0,
    0,
    96,
  );
  base.turn(
    polish,
    gilt,
    [
      [3.388, -2.846],
      [3.367, -2.804],
      [3.324, -2.804],
      [3.29, -2.846],
    ],
    0,
    0,
    96,
  );
  for (const r of [1.99, 2.04, 2.09, 2.14, 2.88, 2.94, 3.0]) {
    base.turn(
      satin,
      gunmetal,
      [
        [r, -3.096],
        [r - 0.025, -3.078],
      ],
      0,
      0,
      64,
    );
  }
  base.disc(satin, bronze, 0, -2.866, 0, 0.642, 0.51);
  base.disc(polish, gold, 0, -2.592, 0, 0.593, 0.079);
  base.disc(polish, steel, 0, -1.287, 0, 0.116, 3.12);
  base.disc(polish, gold, 0, -1.278, 0, 0.422, 0.187);
  base.disc(satin, gunmetal, 0, -1.146, 0, 0.298, 0.164);
  for (let i = 0; i < 8; i++) {
    const a = ((i + 0.5) * tau) / 8;
    const [x, z] = polar(2.576, a);
    base.disc(satin, bronze, x, -2.898, z, 0.244, 0.395, 18);
    screw(base, x, -2.684, z, 0.14, a * 2);
  }

  // A lobed relief beneath the rim. The alternating cuts pick up the light
  // in short arcs instead of a mirror-bright planar reflection.
  for (let i = 0; i < 8; i++) {
    const a = (tau * i) / 8;
    base.plate(satin, 0x554837, annulus(2.229, 2.895, a - 0.387, a + 0.387), -3.012, 0.049, 0.018);
    for (let j = -4; j <= 4; j++) {
      const b = a + j * 0.075;
      const [x, z] = polar(2.55, b);
      base.box(satin, j === 0 ? gold : bronze, x, -2.988, z, 0.554, 0.017, 0.017, b + 0.25);
    }
  }
  base.turn(polish, bronze, [
    [2.99, -3.098],
    [2.99, -2.952],
    [2.963, -2.941],
    [2.941, -2.952],
    [2.941, -3.098],
  ]);
  base.turn(polish, bronze, [
    [2.18, -3.098],
    [2.18, -2.941],
    [2.156, -2.933],
    [2.136, -2.941],
    [2.136, -3.098],
  ]);

  // Split three-arm wheel, chamfered rim, and paired inertia weights.
  rim.turn(
    polish,
    gold,
    [
      [2.742, -0.895],
      [3.011, -0.895],
      [3.05, -0.845],
      [3.05, -0.639],
      [3.001, -0.588],
      [2.767, -0.588],
      [2.726, -0.629],
      [2.726, -0.871],
      [2.742, -0.895],
    ],
    0,
    0,
    96,
  );
  rim.turn(
    satin,
    bronze,
    [
      [3.057, -0.793],
      [3.057, -0.69],
    ],
    0,
    0,
    96,
  );
  rim.turn(
    polish,
    gilt,
    [
      [2.804, -0.583],
      [2.773, -0.583],
    ],
    0,
    0,
    96,
  );
  rim.disc(satin, gold, 0, -0.735, 0, 0.563, 0.281);
  rim.disc(polish, steel, 0, -0.461, 0, 0.362, 0.288);
  rim.disc(polish, bronze, 0, -0.225, 0, 0.321, 0.178);
  rim.disc(polish, gilt, 0, -0.097, 0, 0.293, 0.093);
  for (let i = 0; i < 3; i++) {
    const shape = new T.Shape();
    shape.moveTo(0.316, -0.387);
    shape.bezierCurveTo(0.958, -0.09, 2.38, -0.024, 2.75, -0.486);
    shape.lineTo(2.75, 0.486);
    shape.bezierCurveTo(2.38, 0.024, 0.958, 0.09, 0.316, 0.387);
    shape.closePath();
    const cut = new T.Path();
    cut.moveTo(0.656, -0.071);
    cut.lineTo(1.824, -0.031);
    cut.lineTo(1.824, 0.031);
    cut.lineTo(0.656, 0.071);
    cut.closePath();
    shape.holes.push(cut);
    rim.plate(polish, gilt, shape, -0.661, 0.164, 0.019, (i * tau) / 3);
  }
  for (let i = 0; i < 12; i++) {
    const a = ((i + 0.5) * tau) / 12;
    const [x, z] = polar(2.875, a);
    rim.disc(satin, i % 3 === 0 ? steel : gold, x, -0.597, z, 0.182, 0.124, 16);
    screw(rim, x, -0.519, z, 0.1, a + 0.79, i % 3 === 0 ? blue : bronze);
  }

  for (let i = 0; i < 72; i++) {
    if (i % 6 === 3) continue;
    const a = (i * tau) / 72;
    const [x, z] = polar(2.918, a);
    rim.box(
      satin,
      i % 6 === 0 ? gunmetal : bronze,
      x,
      -0.586,
      z,
      i % 6 === 0 ? 0.156 : 0.079,
      0.009,
      0.016,
      a,
    );
  }

  // The impulse pin passes between the two fork horns at the neutral position.
  rim.disc(ruby, 0xf72059, 0, -1.481, 0.359, 0.082, 0.327, 14);
  const leverZ = 0.845,
    gearZ = 2.101,
    teeth = 15;
  for (const [z, r] of [
    [leverZ, 0.169],
    [gearZ, 0.237],
  ]) {
    base.disc(satin, bronze, 0, -2.724, z, r * 1.38, 0.764);
    base.disc(polish, steel, 0, -2.034, z, r * 0.477, 0.742);
  }
  const gear = new T.Shape();
  for (let i = 0; i < teeth; i++) {
    const a = (tau * i) / teeth;
    const start = polar(0.879, a);
    if (!i) gear.moveTo(...start);
    else gear.lineTo(...start);
    gear.lineTo(...polar(1.116, a + 0.12));
    gear.lineTo(...polar(1.133, a + 0.224));
    gear.lineTo(...polar(0.876, a + 0.201));
  }
  gear.closePath();
  for (let i = 0; i < 5; i++) {
    const a = (i * tau) / 5;
    gear.holes.push(annulus(0.25, 0.788, a + 0.107, a + tau / 5 - 0.107));
  }
  escape.plate(polish, gold, gear, -1.85, 0.132, 0.014);
  escape.disc(polish, gilt, 0, -1.814, 0, 0.225, 0.079);
  jewel(escape, 0, -1.764, 0, 0.122);
  fork.disc(polish, blue, 0, -1.727, 0, 0.181, 0.294);
  fork.box(polish, steel, 0, -1.589, -0.159, 0.176, 0.086, 0.396);
  for (const s of [-1, 1]) {
    fork.box(polish, blue, 0.157 * s, -1.586, -0.402, 0.092, 0.099, 0.431, s * 0.335);
    fork.box(polish, blue, 0.292 * s, -1.769, 0.135, 0.681, 0.098, 0.133, s * 0.477);
    fork.box(ruby, 0xd81345, 0.589 * s, -1.861, 0.371, 0.188, 0.214, 0.136, -0.633 * s);
  }
  jewel(fork, 0, -1.532, 0, 0.083);
  base.build(group, 'Mainplate');
  const escapeWheel = escape.build(group, 'Escape wheel');
  escapeWheel.position.z = gearZ;
  const lever = fork.build(group, 'Pallet fork');
  lever.position.z = leverZ;
  const wheel = rim.build(group, 'Balance wheel');
  const wind = spring(group);

  // Skeletonised balance cock. The foot sits clear of the swinging rim.
  bridge.plate(satin, bronze, annulus(3.11, 3.386, -0.173, 0.173), 0.152, 2.991, 0.033);
  const cock = new T.Shape();
  cock.moveTo(-0.41, 0);
  cock.bezierCurveTo(-0.41, -0.53, 0.31, -0.466, 0.626, -0.344);
  cock.bezierCurveTo(1.396, -0.132, 2.257, -0.252, 2.774, -0.561);
  cock.lineTo(3.305, -0.561);
  cock.quadraticCurveTo(3.408, 0, 3.305, 0.561);
  cock.lineTo(2.774, 0.561);
  cock.bezierCurveTo(2.257, 0.252, 1.396, 0.132, 0.626, 0.344);
  cock.bezierCurveTo(0.31, 0.466, -0.41, 0.53, -0.41, 0);
  cock.closePath();
  const slot = new T.Path();
  slot.moveTo(0.61, 0);
  slot.bezierCurveTo(0.655, -0.238, 1.874, 0.027, 2.52, -0.212);
  slot.quadraticCurveTo(2.844, 0, 2.52, 0.212);
  slot.bezierCurveTo(1.874, -0.027, 0.655, 0.238, 0.61, 0);
  cock.holes.push(slot);
  bridge.plate(polish, gilt, cock, 0.312, 0.194, 0.045);
  bridge.plate(satin, gold, cock, 0.365, 0.012, 0);
  bridge.disc(polish, steel, 0, 0.392, 0, 0.411, 0.068);
  bridge.disc(satin, blue, 0, 0.434, 0, 0.354, 0.029);
  jewel(bridge, 0, 0.471, 0, 0.219);
  for (const s of [-1, 1]) {
    screw(bridge, 3.097, 0.397, s * 0.278, 0.157, s * 0.79);
    bridge.add(
      polish,
      gilt,
      wire(
        [
          [0.418, 0.368, s * 0.342],
          [0.991, 0.368, s * 0.236],
          [1.712, 0.368, s * 0.197],
          [2.335, 0.368, s * 0.308],
          [2.794, 0.368, s * 0.504],
        ],
        0.019,
        20,
      ),
      0,
      0,
      0,
    );
  }
  // Graduated regulator sector and polished swan neck.
  bridge.plate(polish, steel, annulus(1.824, 2.241, -0.471, 0.471), 0.064, 0.115, 0.019);
  bridge.plate(satin, gunmetal, annulus(1.862, 2.208, -0.451, 0.451), 0.087, 0.021, 0);
  for (let i = -10; i <= 10; i++) {
    const a = i * 0.041;
    const [x, z] = polar(2.102, a);
    bridge.box(polish, gilt, x, 0.093, z, i % 5 === 0 ? 0.211 : 0.105, 0.012, 0.022, a);
  }
  bridge.add(
    polish,
    steel,
    wire(
      [
        [0.267, 0.074, -0.015],
        [0.659, 0.063, -0.384],
        [1.158, 0.066, -0.727],
        [1.679, 0.075, -0.625],
        [1.886, 0.101, -0.469],
        [2.17, 0.113, -0.522],
      ],
      0.044,
      36,
    ),
    0,
    0,
    0,
  );
  bridge.disc(polish, gold, 2.29, -0.102, -0.744, 0.127, 0.407);
  bridge.box(polish, steel, 2.136, 0.014, -0.696, 0.391, 0.15, 0.162, -0.314);
  bridge.disc(satin, gunmetal, 2.069, 0.043, -0.674, 0.139, 0.12);
  screw(bridge, 2.069, 0.113, -0.674, 0.082, 1.2);
  // The three sprung fingers sit just over the ruby seat.
  for (let i = 0; i < 3; i++) {
    const a = (i * tau) / 3;
    bridge.plate(polish, gilt, annulus(0.32, 0.356, a + 0.18, a + 1.91), 0.483, 0.021, 0.009);
    const [x, z] = polar(0.294, a);
    bridge.box(polish, gilt, x, 0.489, z, 0.134, 0.041, 0.052, a);
  }
  // Dark, chased borders and paired scrolls around the cock foot.
  for (const s of [-1, 1]) {
    bridge.add(
      satin,
      bronze,
      wire(
        [
          [0.539, 0.365, s * 0.287],
          [1.036, 0.365, s * 0.191],
          [1.648, 0.365, s * 0.152],
          [2.315, 0.365, s * 0.238],
          [2.843, 0.365, s * 0.452],
        ],
        0.012,
        24,
      ),
      0,
      0,
      0,
    );
    bridge.add(
      satin,
      bronze,
      wire(
        [
          [2.998, 0.365, s * 0.036],
          [2.84, 0.365, s * 0.206],
          [2.745, 0.365, s * 0.176],
          [2.739, 0.365, s * 0.053],
          [2.819, 0.365, s * 0.089],
        ],
        0.016,
        16,
      ),
      0,
      0,
      0,
    );
  }
  bridge.build(group, 'Balance cock').rotation.y = 2.428;

  const update = (seconds: number) => {
    const halfBeats = seconds * 1.625;
    const nearest = Math.round(halfBeats);
    const t = T.MathUtils.smoothstep(halfBeats - nearest, -0.063, 0.063);
    const angle = 2.57 * Math.sin(Math.PI * halfBeats);
    wheel.rotation.y = angle;
    wind(angle);
    lever.rotation.y = (nearest % 2 ? 1 : -1) * (t * 2 - 1) * 0.173;
    escapeWheel.rotation.y = ((nearest - 1 + t) * Math.PI) / teeth;
  };
  update(0);
  return { group, update };
}
