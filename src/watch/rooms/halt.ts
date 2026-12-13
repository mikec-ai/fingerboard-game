import * as T from 'three';

const finish = (color: number, metalness = 0, roughness = 0.73) =>
  new T.MeshStandardMaterial({ color, metalness, roughness });
const midnight = finish(0x101e37, 0.1, 0.33),
  enamel = finish(0x203758, 0.1, 0.36);
const brass = finish(0xd4a059, 0.52, 0.33),
  gilt = finish(0xffda86, 0.58, 0.24);
const sleeper = finish(0x584238),
  wood = finish(0x795745),
  pale = finish(0x956f53);
const leaves = finish(0x3f6b49),
  sage = finish(0x708445),
  indigo = finish(0x1c2362);
const flowers = [0x3e69f3, 0x568aff, 0x879fe9].map((c) => finish(c));
const glass = new T.MeshStandardMaterial({ color: 0xffe8a3, emissive: 0xffb54a, emissiveIntensity: 2.7 });
glass.name = 'light';

function mesh(g: T.Group, m: T.Material, geometry: T.BufferGeometry, x: number, y: number, z: number) {
  const part = new T.Mesh(geometry, m);
  part.position.set(x, y, z);
  part.castShadow = part.receiveShadow = m !== glass;
  g.add(part);
  return part;
}

function box(g: T.Group, m: T.Material, x: number, y: number, z: number, w: number, h: number, d: number) {
  return mesh(g, m, new T.BoxGeometry(w, h, d), x, y, z);
}

function turned(
  g: T.Group,
  m: T.Material,
  x: number,
  y: number,
  z: number,
  r: number,
  top: number,
  h: number,
  sides = 10,
) {
  return mesh(g, m, new T.CylinderGeometry(top, r, h, sides), x, y, z);
}

function line(g: T.Group, m: T.Material, radius: number, points: number[][], steps: number) {
  const path = new T.CatmullRomCurve3(points.map(([x, y, z]) => new T.Vector3(x, y, z)));
  mesh(g, m, new T.TubeGeometry(path, steps, radius, 5), 0, 0, 0);
}

// A single hand-painted enamel insert with a curved shoulder and gold pinstripes.
function signFace() {
  if (typeof document === 'undefined') return midnight;
  const c = document.createElement('canvas');
  c.width = 1536;
  c.height = 420;
  const pen = c.getContext('2d');
  if (!pen) return midnight;
  const sky = pen.createLinearGradient(0, 0, 0, c.height);
  sky.addColorStop(0, '#1b3154');
  sky.addColorStop(0.85, '#0b162b');
  pen.fillStyle = sky;
  pen.fillRect(0, 0, c.width, c.height);
  pen.translate(768, 420);
  pen.strokeStyle = '#e1b864';
  pen.lineWidth = 5;
  pen.beginPath();
  pen.moveTo(-743, -24);
  pen.lineTo(-743, -273);
  pen.bezierCurveTo(-420, -435, 420, -435, 743, -273);
  pen.lineTo(743, -24);
  pen.closePath();
  pen.stroke();
  pen.textAlign = 'center';
  pen.fillStyle = '#fff9dd';
  pen.shadowColor = '#fbc881';
  pen.shadowBlur = 9;
  pen.font = 'bold 100px Georgia, serif';
  pen.fillText('T H E', 0, -243);
  pen.font = 'bold 204px Georgia, serif';
  pen.fillText('IN-BETWEEN', 0, -66, 1360);
  pen.shadowBlur = 0;
  pen.fillStyle = '#ffda84';
  for (const side of [-1, 1]) {
    pen.fillRect(side * 324 - 71, -279, 142, 4);
    for (const [x, y, r] of [
      [199, -276, 32],
      [461, -276, 23],
      [533, -258, 10],
    ]) {
      pen.beginPath();
      for (let i = 0; i < 16; i++) {
        const d = i % 2 ? r * 0.22 : i % 4 ? r * 0.53 : r;
        pen.lineTo(side * x + d * Math.cos((i * Math.PI) / 8), y + d * Math.sin((i * Math.PI) / 8));
      }
      pen.closePath();
      pen.fill();
    }
  }
  const map = new T.CanvasTexture(c);
  map.colorSpace = T.SRGBColorSpace;
  map.anisotropy = 4;
  return new T.MeshBasicMaterial({ map, toneMapped: false });
}

function board(g: T.Group) {
  const sign = new T.Group();
  sign.name = 'THE IN-BETWEEN';
  sign.position.set(0, 1.104, -0.265);
  sign.rotation.x = -0.202;
  g.add(sign);
  const outline = new T.Shape();
  outline.moveTo(-1.123, 0);
  outline.lineTo(1.123, 0);
  outline.lineTo(1.123, 0.419);
  outline.bezierCurveTo(0.624, 0.679, -0.624, 0.679, -1.123, 0.419);
  outline.closePath();
  mesh(
    sign,
    brass,
    new T.ExtrudeGeometry(outline, {
      depth: 0.068,
      bevelEnabled: true,
      bevelSize: 0.029,
      bevelThickness: 0.011,
      bevelSegments: 1,
      curveSegments: 18,
    }),
    0,
    0,
    -0.048,
  );
  const face = new T.ShapeGeometry(outline, 18);
  const { position, uv } = face.attributes;
  for (let i = 0; i < position.count; i++)
    uv.setXY(i, 0.5 + position.getX(i) / 2.246, position.getY(i) / 0.614);
  mesh(sign, signFace(), face, 0, 0, 0.033);
  for (const s of [-1, 1]) {
    for (const y of [0.063, 0.378]) {
      mesh(sign, gilt, new T.SphereGeometry(0.013, 7, 4), s * 1.057, y, 0.033);
    }
  }
}

function lantern(g: T.Group, x: number) {
  const z = 0.01;
  line(
    g,
    brass,
    0.017,
    [
      [x, 1.144, -0.316],
      [x, 1.171, -0.048],
      [x, 1.157, z],
      [x, 1.108, z],
    ],
    9,
  );
  turned(g, gilt, x, 1.069, z, 0.017, 0.017, 0.103);
  turned(g, brass, x, 1.012, z, 0.119, 0.032, 0.082, 6);
  turned(g, gilt, x, 0.964, z, 0.126, 0.126, 0.017, 6);
  turned(g, glass, x, 0.849, z, 0.068, 0.096, 0.216, 6);
  for (let j = 0; j < 6; j++) {
    const a = (Math.PI * j) / 3;
    const bar = box(g, brass, x + 0.083 * Math.sin(a), 0.851, z + 0.083 * Math.cos(a), 0.012, 0.232, 0.011);
    bar.rotation.set(0.129, a, 0, 'YXZ');
  }
  turned(g, brass, x, 0.739, z, 0.079, 0.085, 0.026, 6);
  turned(g, midnight, x, 0.71, z, 0.03, 0.075, 0.035, 6);
  turned(g, gilt, x, 0.673, z, 0.006, 0.032, 0.054, 6);
}

function post(g: T.Group, s: number) {
  const x = s * 1.182,
    z = -0.315;
  turned(g, midnight, x, 0.194, z, 0.118, 0.072, 0.302);
  turned(g, enamel, x, 0.849, z, 0.062, 0.042, 1.216);
  for (const [y, r] of [
    [0.086, 0.127],
    [0.305, 0.086],
    [0.368, 0.066],
    [1.114, 0.076],
    [1.477, 0.075],
  ]) {
    turned(g, brass, x, y, z, r, r, 0.033);
  }
  turned(g, midnight, x, 1.516, z, 0.087, 0.046, 0.065);
  mesh(g, gilt, new T.SphereGeometry(0.053, 10, 6), x, 1.575, z);
  turned(g, brass, x, 1.643, z, 0.022, 0, 0.083);
  // Wrought-iron volutes supporting the sign.
  line(
    g,
    midnight,
    0.022,
    [
      [x, 0.696, z],
      [s * 1.079, 0.908, z],
      [s * 0.832, 1.055, z],
      [s * 0.649, 1.038, z],
      [s * 0.616, 0.943, z],
      [s * 0.708, 0.902, z],
      [s * 0.748, 0.972, z],
    ],
    18,
  );
  line(
    g,
    brass,
    0.013,
    [
      [x, 0.904, z],
      [s * 1.066, 1.035, z],
      [s * 0.945, 1.083, z],
    ],
    6,
  );
  lantern(g, x);
}

// Seat tops are at y=.211. Two natural sitting positions are (±.19, .211, -.05).
function bench(g: T.Group) {
  for (let i = 0; i < 4; i++) {
    box(g, i % 2 ? enamel : midnight, 0, 0.197, -0.144 + i * 0.066, 1.144, 0.028, 0.059);
    box(g, enamel, 0, 0.258 + i * 0.061, -0.185 - i * 0.011, 1.142, 0.049, 0.027).rotation.x = -0.174;
  }
  box(g, brass, 0, 0.476, -0.224, 1.16, 0.017, 0.039);
  box(g, brass, 0, 0.189, 0.083, 1.149, 0.016, 0.013);
  for (const s of [-1, 1]) {
    const x = s * 0.508;
    for (const j of [-1, 1]) {
      box(g, midnight, x, 0.119, -0.042 + 0.114 * j, 0.047, 0.162, 0.034).rotation.x = -j * 0.187;
      box(g, brass, x, 0.069, -0.042 + 0.127 * j, 0.064, 0.021, 0.047);
    }
    box(g, midnight, x, 0.172, -0.041, 0.056, 0.038, 0.271);
    box(g, midnight, x, 0.328, -0.226, 0.047, 0.296, 0.032).rotation.x = -0.174;
    for (const i of [0, 1, 2, 3]) {
      mesh(g, brass, new T.SphereGeometry(0.009, 6, 4), x, 0.258 + i * 0.061, -0.171 - i * 0.011);
    }
    line(
      g,
      brass,
      0.016,
      [
        [x, 0.318, -0.199],
        [x, 0.333, 0.032],
        [x, 0.286, 0.075],
        [x, 0.237, 0.029],
        [x, 0.217, 0.043],
      ],
      10,
    );
  }
}

function cornflowers(g: T.Group) {
  // A strip of earth between the split sleepers continues under the seat.
  box(g, finish(0x342822), 0, 0.055, -0.065, 2.084, 0.007, 0.243);
  for (let i = 0; i < 47; i++) {
    const x = (i - 23) * 0.043;
    box(
      g,
      i % 2 ? sage : leaves,
      x,
      0.061,
      0.059 * Math.sin(i * 3.84) - 0.059,
      0.042,
      0.009,
      0.052,
    ).rotation.y = i * 1.833;
  }
  const bloom = new T.Shape();
  for (let i = 0; i < 24; i++) {
    const a = (i * Math.PI) / 12;
    const r = i % 3 ? 0.037 : 0.018;
    if (!i) bloom.moveTo(r, 0);
    else bloom.lineTo(Math.cos(a) * r, Math.sin(a) * r);
  }
  bloom.closePath();
  const petals = new T.ShapeGeometry(bloom);
  const center = new T.CircleGeometry(0.013, 7);
  for (let i = 0; i < 24; i++) {
    const s = i % 2 ? 1 : -1;
    const x = s * (0.289 + 0.728 * ((i * 0.363) % 1));
    const z = 0.116 * Math.sin(i * 2.12) - 0.076;
    const h = (Math.abs(x) < 0.568 ? 0.049 : 0.138) + 0.079 * (1 + Math.sin(i * 2.46)) * 0.5;
    const yaw = Math.sin(i * 4.331) * 0.437;
    box(g, leaves, x, 0.048 + h / 2, z, 0.009, h + 0.012, 0.009).rotation.z = yaw;
    for (const j of [-1, 1]) {
      box(g, j < 0 ? leaves : sage, x + j * 0.018, 0.058 + h * 0.34, z, 0.018, 0.073, 0.011).rotation.z =
        -j * 0.686;
    }
    const cx = x - (h * Math.sin(yaw)) / 2,
      cy = 0.048 + (h * (1 + Math.cos(yaw))) / 2;
    const head = mesh(g, flowers[i % 3], petals, cx, cy, z);
    head.rotation.set(-0.73 + 0.271 * Math.sin(i), yaw, i);
    const eye = mesh(g, indigo, center, cx, cy, z);
    eye.rotation.copy(head.rotation);
    eye.translateZ(0.003);
  }
}

/** A platform open to the train on local +Z. Its two lamp glasses use town lighting. */
export function halt(): T.Group {
  const g = new T.Group();
  g.name = 'The In-Between';
  box(g, sleeper, 0, 0.016, 0, 2.785, 0.032, 1.144);
  for (let j = 0; j < 9; j++) {
    box(g, [wood, pale, wood, sleeper][j % 4], 0, 0.043, (j - 4) * 0.126, 2.759, 0.026, 0.119);
  }
  box(g, midnight, 0, 0.031, 0.561, 2.798, 0.062, 0.047);
  box(g, brass, 0, 0.054, 0.566, 2.799, 0.017, 0.042);
  for (const s of [-1, 1]) post(g, s);
  board(g);
  bench(g);
  cornflowers(g);
  return g;
}
