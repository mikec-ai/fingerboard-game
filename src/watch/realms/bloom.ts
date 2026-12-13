import * as T from 'three';
import { metal, paint } from '../render/finishes.ts';

const { PI, sin, cos } = Math;
const tau = PI * 2;
const V = T.Vector3;
type Finish = T.MeshStandardMaterial;
type Profile = [number, number][];
const gold = metal('gilt'),
  brass = metal('brass');
const frame = paint(0x153e37, 0.39, 0.46),
  verdigris = paint(0x338574, 0.36, 0.42);
const limestone = paint(0xe8c899),
  sandstone = paint(0xb38560);
const door = paint(0x633521),
  inset = paint(0x321d18);
const mint = paint(0x6ac396, 0.24, 0.41),
  gem = paint(0x107b69, 0.16, 0.56);
const amber = paint(0xffce76, 0.32, 0.16, 0xff9231);
amber.name = 'light';
const foliage = [0x255e35, 0x317b43, 0x569436, 0x99be50, 0x82ac33].map((c) => paint(c, 0.65));
const flowers = [0xed6549, 0xffca36, 0xff94a6, 0xffe5ab].map((c) => paint(c, 0.62));
// These are opaque stained panes with the shadow of the frame painted into
// the glass. They can be drawn in any order, including from inside a canopy.
const glass = paint(0xffffff, 0.18, 0.45);
glass.vertexColors = true;
const palette = [0x1a896e, 0x20817f, 0x378353, 0x167366, 0x217687, 0x498b66];

function generator(seed: number) {
  let x = (seed ^ 0x9747b28c) >>> 0;
  return () => {
    x = (x + 0x6d2b79f5) >>> 0;
    let n = Math.imul(x ^ (x >>> 15), 1 | x);
    n ^= n + Math.imul(n ^ (n >>> 7), 61 | n);
    return ((n ^ (n >>> 14)) >>> 0) / 4294967296;
  };
}

function mesh(p: T.Group, m: Finish, g: T.BufferGeometry, x = 0, y = 0, z = 0) {
  const o = new T.Mesh(g, m);
  o.position.set(x, y, z);
  o.castShadow = o.receiveShadow = true;
  p.add(o);
  return o;
}
function block(p: T.Group, m: Finish, x: number, y: number, z: number, w: number, h: number, d: number) {
  return mesh(p, m, new T.BoxGeometry(w, h, d), x, y, z);
}
function turn(p: T.Group, m: Finish, profile: Profile, n = 24) {
  return mesh(
    p,
    m,
    new T.LatheGeometry(
      profile.map(([r, y]) => new T.Vector2(r, y)),
      n,
    ),
  );
}
function band(p: T.Group, m: Finish, y: number, r: number, h: number, n = 24) {
  return mesh(p, m, new T.CylinderGeometry(r, r, h, n), 0, y, 0);
}
function bead(p: T.Group, m: Finish, x: number, y: number, z: number, w: number, h = w, d = w, n = 8) {
  const o = mesh(p, m, new T.SphereGeometry(1, n, 5), x, y, z);
  o.scale.set(w, h, d);
  return o;
}
function line(p: T.Group, m: Finish, path: T.Vector3[], r: number, n = path.length - 1, sides = 4) {
  const curve = new T.CatmullRomCurve3(path);
  return mesh(p, m, new T.TubeGeometry(curve, n, r, sides, false));
}
function bay(p: T.Group, a: number, r: number, y = 0) {
  const child = new T.Group();
  child.position.set(r * sin(a), y, r * cos(a));
  child.rotation.y = a;
  p.add(child);
  return child;
}

// Fluted glazing. A scallop between each pair of ribs gives the outer skin
// a convex highlight, like the individual panes of a cast-iron palm house.
function canopy(p: T.Group, profile: Profile, n: number, hue: number, small = false) {
  const glassColor = new T.Color(hue);
  const positions: number[] = [],
    colors: number[] = [],
    indices: number[] = [];
  const steps = small ? 3 : 5,
    count = n * steps;
  for (let j = 0; j < profile.length; j++) {
    const [radius, y] = profile[j];
    for (let i = 0; i < count; i++) {
      const a = (tau * (i / steps - 0.5)) / n;
      const bell = sin((PI * (i % steps)) / steps);
      const r = radius * (1 + bell * (small ? 0.036 : 0.026));
      positions.push(r * sin(a), y, r * cos(a));
      const tint = glassColor
        .clone()
        .multiplyScalar(
          (0.47 + 0.54 * bell) *
            (0.88 + 0.16 * sin(Math.floor(i / steps) * 9)) *
            (j === 0 ? 0.38 : 1 + 0.29 * sin(j * 2)),
        );
      colors.push(tint.r, tint.g, tint.b);
      if (j > 0) {
        const a = j * count + i,
          b = j * count + ((i + 1) % count);
        indices.push(a - count, b - count, b, a - count, b, a);
      }
    }
  }
  const panes = new T.BufferGeometry();
  panes.setAttribute('position', new T.Float32BufferAttribute(positions, 3));
  panes.setAttribute('color', new T.Float32BufferAttribute(colors, 3));
  panes.setIndex(indices);
  panes.computeVertexNormals();
  mesh(p, glass, panes);
  for (let i = 0; i < n; i++) {
    const a = (tau * (i - 0.5)) / n;
    line(
      p,
      i % 2 ? brass : gold,
      profile.map(([r, y]) => new V(r * sin(a), y, r * cos(a))),
      small ? 0.014 : 0.023,
    );
  }
  for (let i = 2; i < profile.length - 1; i += small ? 4 : 3) {
    const [r, y] = profile[i];
    const h = small ? 0.009 : 0.015;
    const R = r * (small ? 1.038 : 1.028);
    turn(
      p,
      brass,
      [
        [R - 0.04, y - h],
        [R, y - h],
        [R, y + h],
        [R - 0.04, y + h],
      ],
      small ? 16 : 36,
    );
  }
}

function arch(p: T.Group, mat: Finish, x: number, y: number, z: number, w: number, h: number) {
  const r = w * 0.5;
  const path = new T.Shape();
  path.moveTo(-r, 0);
  path.lineTo(r, 0);
  path.lineTo(r, h - r);
  path.absarc(0, h - r, r, 0, PI, false);
  path.closePath();
  return mesh(p, mat, new T.ShapeGeometry(path, 5), x, y, z);
}

function portal(p: T.Group, w: number, h: number, large: boolean) {
  arch(p, brass, 0, 0, 0.046, w, h);
  arch(p, inset, 0, 0, 0.05, w * 0.89, h - 0.029);
  arch(p, door, 0, 0.018, 0.055, w * 0.8, h - 0.085);
  const top = h - w * 0.5 - 0.071;
  arch(p, amber, 0, top, 0.061, w * 0.68, w * 0.36);
  for (const s of [-1, 1]) {
    const x = s * w * 0.185;
    block(p, inset, x, top * 0.5, 0.06, w * 0.307, top * 0.846, 0.016);
    block(p, door, x, top * 0.5, 0.071, w * 0.233, top * 0.773, 0.012);
    block(p, brass, x, top * 0.729, 0.08, w * 0.248, 0.018, 0.01);
    bead(p, gold, x * 0.32, top * 0.435, 0.093, 0.016, 0.028, 0.021, 6);
    block(p, brass, s * w * 0.113, top + w * 0.134, 0.078, 0.018, w * 0.331, 0.012).rotation.z = -s * 0.69;
  }
  block(p, brass, 0, top, 0.068, w * 0.78, 0.024, 0.024);
  block(p, brass, 0, top * 0.5, 0.072, 0.017, top, 0.018);
  block(p, limestone, 0, -0.035, 0.063, w + 0.104, 0.07, 0.156);
  if (!large) {
    bead(p, brass, 0, h + 0.023, 0.036, 0.047, 0.068, 0.052);
    bead(p, amber, 0, h + 0.009, 0.08, 0.041, 0.054, 0.052);
  }
  if (large) {
    for (const s of [-1, 1]) {
      const x = s * w * 0.56;
      block(p, frame, x, 0.64, 0.057, 0.031, 1.01, 0.046);
      bead(p, amber, x, 0.84, 0.117, 0.064, 0.115, 0.064);
      bead(p, brass, x, 0.954, 0.117, 0.065, 0.027, 0.064);
      bead(p, brass, x, 0.725, 0.117, 0.065, 0.027, 0.064);
    }
    block(p, sandstone, 0, -0.106, 0.074, w + 0.168, 0.073, 0.229);
  }
}

// Repeated bays are tangent to the polygonal wall. Each leaded lancet has
// a pair of whiplash curves springing from the central mullion.
function gallery(p: T.Group, y: number, h: number, r: number, n: number, large: boolean, entry: boolean) {
  const face = r * cos(PI / n);
  const span = 2 * r * sin(PI / n);
  band(p, frame, y + h * 0.5, r, h, n).rotation.y = -PI / n;
  for (let i = 0; i < n; i++) {
    const b = bay(p, (tau * i) / n, face, y);
    const x = -span * 0.5;
    block(b, verdigris, x, h * 0.5, 0.004, 0.068, h, 0.063);
    block(b, brass, x, h * 0.5, 0.037, 0.021, h, 0.014);
    if (i === 0 && entry) {
      portal(b, span * 0.851, h * 0.936, large);
      continue;
    }
    const w = span * 0.829;
    const height = h * 0.915;
    const sill = h * 0.04;
    arch(b, brass, 0, sill, 0.008, w, height);
    arch(b, i % 3 === 1 ? mint : gem, 0, sill + 0.015, 0.011, w - 0.039, height - 0.044);
    arch(b, amber, 0, sill + 0.033, 0.015, w * 0.57, height * 0.71);
    block(b, frame, 0, h * 0.42, 0.025, 0.023, h * 0.773, 0.026);
    block(b, brass, 0, h * 0.382, 0.028, w * 0.864, 0.018, 0.02);
    if (!large) {
      for (const s of [-1, 1]) {
        line(
          b,
          brass,
          [
            new V(0, h * 0.387, 0.031),
            new V(w * 0.306 * s, h * 0.526, 0.031),
            new V(w * 0.342 * s, h * 0.683, 0.031),
            new V(0, h * 0.871, 0.031),
          ],
          0.009,
          6,
        );
      }
    }
    if (large) {
      for (const sign of [-1, 1]) {
        const X = w * 0.43 * sign;
        const crown = [
          new V(0, h * 0.381, 0.031),
          new V(X * 0.68, h * 0.548, 0.031),
          new V(X, h * 0.762, 0.031),
          new V(0, h * 0.913, 0.031),
        ];
        line(b, gold, crown, 0.013, 7);
        line(
          b,
          frame,
          [
            new V(0, h * 0.67, 0.033),
            new V(X * 0.74, h * 0.437, 0.033),
            new V(X * 0.81, h * 0.252, 0.033),
            new V(0, h * 0.067, 0.033),
          ],
          0.017,
          5,
        );
      }
      bead(b, brass, 0, h * 0.739, 0.031, w * 0.111, h * 0.063, 0.023, 6);
    }
  }
}

// Four folded faces per leaf, closed on the underside. Each blade bends
// around a raised midrib and ends in a distinct long tip.
function leaf(p: T.Group, m: Finish, origin: T.Vector3, tip: T.Vector3, width: number, lift: number) {
  const mid = origin.clone().lerp(tip, 0.46);
  mid.y += lift;
  const u = tip
    .clone()
    .sub(origin)
    .cross(new V(0, 1, 0))
    .normalize()
    .multiplyScalar(width);
  const side = mid.clone().add(u),
    other = mid.clone().sub(u);
  const ridge = mid.clone();
  ridge.y += width * 0.59;
  const g = new T.BufferGeometry().setFromPoints([origin, side, tip, other, ridge]);
  g.setIndex([0, 1, 4, 1, 2, 4, 2, 3, 4, 3, 0, 4, 0, 3, 2, 0, 2, 1]);
  mesh(p, m, g.toNonIndexed()).geometry.computeVertexNormals();
}

// Lobed rosettes with a folded corolla and an exposed yellow heart.
function rose(p: T.Group, pos: T.Vector3, m: Finish, angle: number) {
  const vertices = [new V(0, 0, -0.022)];
  const faces: number[] = [];
  for (let i = 0; i < 15; i++) {
    const a = (tau * i) / 15,
      r = i % 3 === 1 ? 0.036 : 0.057;
    vertices.push(new V(cos(a) * r, sin(a) * r, i % 3 === 1 ? 0.002 : 0.017));
    faces.push(0, 1 + i, ((i + 1) % 15) + 1);
  }
  const g = new T.BufferGeometry().setFromPoints(vertices);
  g.setIndex(faces);
  g.computeVertexNormals();
  mesh(p, m, g, pos.x, pos.y, pos.z).rotation.set(-0.64, 0.32 * sin(angle), angle);
  mesh(p, flowers[1], new T.OctahedronGeometry(0.022), pos.x, pos.y, pos.z + 0.003);
}

function bouquet(p: T.Group, rng: () => number, color: Finish, count: number) {
  for (let i = 0; i < count; i++) {
    const a = i * 2.4;
    const radius = 0.056 + rng() * 0.137;
    const x = radius * cos(a),
      z = radius * sin(a);
    const y = rng() * 0.51 - 0.236;
    leaf(
      p,
      foliage[i % foliage.length],
      new V(),
      new V(x, y, z),
      0.034 + rng() * 0.026,
      0.046 + rng() * 0.095,
    );
    if (i % 5 === 1) {
      const pos = new V(x * 0.64, 0.067 + Math.abs(y) * 0.66, z * 0.64);
      rose(p, pos, color, a);
      leaf(p, foliage[1], new V(), pos, 0.012, 0.01);
    }
  }
}

function vine(p: T.Group, rng: () => number, bloom: Finish) {
  const path: T.Vector3[] = [];
  for (let i = 0; i < 8; i++) {
    const x = 0.052 * sin(i * 1.25);
    const y = -i * 0.067;
    const z = 0.043 * i + 0.032;
    const base = new V(x, y, z);
    path.push(base);
    const s = i % 2 ? -1 : 1;
    leaf(p, foliage[i % 5], base, new V(x + s * (0.077 + rng() * 0.082), y - 0.073, z + 0.107), 0.049, 0.045);
    if (i === 3 || i === 6) rose(p, new V(x, y + 0.039, z + 0.036), bloom, i);
  }
  line(p, foliage[0], path, 0.012);
}

function pinnacle(p: T.Group, y: number, large: boolean) {
  const cap = bay(p, 0, 0, y);
  if (!large) cap.scale.setScalar(0.475);
  turn(
    cap,
    brass,
    [
      [0.16, 0],
      [0.189, 0.04],
      [0.182, 0.08],
      [0.112, 0.1],
      [0.064, 0.21],
      [0.053, 0.41],
      [0.032, 0.61],
      [0.014, 0.888],
      [0, 1.06],
    ],
    large ? 16 : 8,
  );
  bead(cap, gold, 0, 0.226, 0, 0.125, 0.113, 0.125);
  bead(cap, gem, 0, 0.532, 0, 0.087, 0.161, 0.087);
  if (large)
    for (let i = 0; i < 6; i++) {
      const petal = bay(cap, (tau * i) / 6, 0);
      line(
        petal,
        gold,
        [
          new V(0, 0.235, 0.065),
          new V(0, 0.405, 0.165),
          new V(0, 0.527, 0.176),
          new V(0, 0.666, 0.058),
          new V(0, 0.758, 0.021),
        ],
        0.019,
        9,
      );
    }
}

export function landmark(seed: number): T.Group {
  const p = new T.Group();
  p.name = 'The winter garden';
  const rng = generator(seed);
  const hue = palette[Math.floor(rng() * palette.length)];
  const bloom = flowers[Math.floor(rng() * flowers.length)];
  const n = 10;
  turn(
    p,
    sandstone,
    [
      [1.42, 0],
      [1.42, 0.067],
      [1.384, 0.097],
      [1.349, 0.098],
      [1.34, 0.151],
      [1.325, 0.184],
      [1.201, 0.184],
    ],
    40,
  );
  turn(
    p,
    brass,
    [
      [1.347, 0.084],
      [1.392, 0.088],
      [1.399, 0.112],
      [1.371, 0.127],
      [1.337, 0.13],
    ],
    40,
  );
  gallery(p, 0.178, 1.469, 1.281, n, true, true);
  for (let i = 0; i < n; i++) {
    const b = bay(p, (tau * (i + 0.5)) / n, 1.281, 0.174);
    turn(
      b,
      brass,
      [
        [0.095, 0],
        [0.095, 0.07],
        [0.065, 0.107],
        [0.052, 0.144],
        [0.046, 1.294],
        [0.066, 1.346],
        [0.087, 1.374],
        [0.09, 1.469],
      ],
      8,
    );
    turn(
      b,
      frame,
      [
        [0.095, 0.063],
        [0.098, 0.11],
        [0.071, 0.159],
        [0.059, 0.182],
      ],
      8,
    );
    const a = bay(p, (tau * (i + 0.5)) / n, 1.269, 1.495);
    bouquet(a, rng, bloom, 18);
    if (i !== 0) {
      const planter = bay(p, (tau * i) / n, 1.224, 0.373);
      block(planter, frame, 0, -0.071, 0, 0.54, 0.14, 0.151);
      block(planter, brass, 0, -0.019, 0, 0.562, 0.033, 0.168);
      for (const s of [-1, 1]) {
        const bunch = bay(planter, 0, 0.007);
        bunch.position.x = s * 0.101;
        bouquet(bunch, rng, bloom, 13);
      }
    }
  }
  turn(
    p,
    frame,
    [
      [1.22, 1.503],
      [1.34, 1.548],
      [1.398, 1.613],
      [1.389, 1.676],
      [1.281, 1.701],
    ],
    40,
  );
  band(p, gold, 1.626, 1.414, 0.029, 40);
  canopy(
    p,
    [
      [1.344, 1.681],
      [1.295, 1.782],
      [1.231, 1.925],
      [1.109, 2.056],
      [0.947, 2.182],
      [0.856, 2.292],
      [0.831, 2.405],
    ],
    20,
    hue,
  );
  turn(
    p,
    verdigris,
    [
      [0.809, 2.349],
      [0.929, 2.392],
      [0.949, 2.453],
      [0.929, 2.507],
      [0.86, 2.533],
    ],
    36,
  );
  band(p, brass, 2.417, 0.967, 0.036, 36);
  gallery(p, 2.478, 1.128, 0.869, 10, true, false);
  for (let i = 0; i < 10; i++) {
    const b = bay(p, (tau * (i + 0.5)) / 10, 0.865);
    line(
      b,
      brass,
      [
        new V(0, 2.465, 0),
        new V(0, 2.551, 0.13),
        new V(0, 2.735, 0.128),
        new V(0, 2.883, 0.009),
        new V(0, 3.439, 0.006),
        new V(0, 3.588, 0.132),
      ],
      0.023,
      11,
    );
    const planter = bay(p, (tau * i) / 10, 0.929, 2.574);
    bouquet(planter, rng, bloom, 19);
    if (i % 2 === 0) vine(bay(p, (tau * i) / 10, 0.921, 2.494), rng, bloom);
    // A gilded crest set into the lower half of each dome bay.
    const crest = bay(p, (tau * (i + 0.25)) / 10, 0);
    for (const s of [-1, 1]) {
      line(
        crest,
        brass,
        [
          new V(0, 3.69, 0.989),
          new V(0.149 * s, 3.871, 1.03),
          new V(0.136 * s, 4.092, 0.999),
          new V(0, 4.263, 0.948),
        ],
        0.014,
        7,
      );
    }
    bead(crest, gold, 0, 4.263, 0.939, 0.038, 0.063, 0.035, 6);
  }
  turn(
    p,
    frame,
    [
      [0.81, 3.511],
      [0.979, 3.576],
      [1.006, 3.647],
      [0.931, 3.703],
    ],
    40,
  );
  band(p, gold, 3.651, 1.014, 0.046, 40);
  canopy(
    p,
    [
      [0.952, 3.667],
      [1.002, 3.844],
      [0.987, 4.064],
      [0.908, 4.269],
      [0.746, 4.477],
      [0.558, 4.624],
      [0.417, 4.739],
      [0.344, 4.871],
    ],
    20,
    hue,
  );
  turn(
    p,
    brass,
    [
      [0.335, 4.8],
      [0.422, 4.867],
      [0.451, 4.91],
      [0.424, 4.974],
      [0.363, 4.982],
    ],
    28,
  );
  band(p, amber, 5.233, 0.321, 0.539, 12);
  for (let i = 0; i < 8; i++) {
    const post = bay(p, (i * tau) / 8, 0.342);
    turn(
      post,
      frame,
      [
        [0.041, 4.935],
        [0.041, 5.018],
        [0.026, 5.073],
        [0.026, 5.425],
        [0.049, 5.509],
      ],
      7,
    );
    const lancet = bay(p, ((i + 0.5) * tau) / 8, 0.339);
    for (const s of [-1, 1]) {
      line(
        lancet,
        brass,
        [new V(0, 4.98, 0), new V(0.083 * s, 5.13, 0), new V(0.105 * s, 5.301, 0), new V(0, 5.486, 0)],
        0.012,
        6,
      );
    }
  }
  band(p, brass, 5.504, 0.449, 0.073);
  canopy(
    p,
    [
      [0.417, 5.531],
      [0.43, 5.633],
      [0.382, 5.764],
      [0.258, 5.894],
      [0.128, 6.008],
    ],
    10,
    hue,
    true,
  );
  pinnacle(p, 5.964, true);
  return p;
}

export function dwelling(seed: number): T.Group {
  const rng = generator(seed);
  const p = new T.Group();
  p.name = 'Glasshouse cottage';
  const hue = palette[Math.floor(rng() * palette.length)];
  const bloom = flowers[Math.floor(rng() * flowers.length)];
  const n = rng() > 0.48 ? 8 : 7;
  const h = 0.946 + rng() * 0.211;
  const rise = 0.651 + rng() * 0.395;
  const eaves = h + 0.172;
  turn(
    p,
    sandstone,
    [
      [0.77, 0],
      [0.77, 0.047],
      [0.738, 0.079],
      [0.674, 0.086],
      [0.674, 0.179],
    ],
    24,
  );
  band(p, brass, 0.119, 0.707, 0.043);
  gallery(p, 0.132, h, 0.667, n, false, true);
  for (let i = 1; i < n; i++) {
    const b = bay(p, (i * tau) / n, 0.648, 0.325);
    block(b, verdigris, 0, -0.062, 0, 0.359, 0.121, 0.125);
    block(b, brass, 0, 0, 0, 0.393, 0.025, 0.139);
    bouquet(b, rng, bloom, 11);
  }
  turn(
    p,
    frame,
    [
      [0.647, eaves - 0.116],
      [0.744, eaves - 0.058],
      [0.753, eaves + 0.031],
      [0.677, eaves + 0.042],
    ],
    24,
  );
  band(p, brass, eaves, 0.771, 0.026);
  const bulb = rng() > 0.5;
  canopy(
    p,
    [
      [0.709, eaves + 0.015],
      [bulb ? 0.722 : 0.636, eaves + 0.25 * rise],
      [bulb ? 0.64 : 0.498, eaves + 0.516 * rise],
      [0.381, eaves + 0.723 * rise],
      [0.238, eaves + 0.867 * rise],
      [0.096, eaves + rise],
    ],
    n * 2,
    hue,
    true,
  );
  pinnacle(p, eaves + rise - 0.055, false);
  return p;
}
