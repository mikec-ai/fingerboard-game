import * as T from 'three';
import { metal, paint } from '../render/finishes.ts';

const tau = 2 * Math.PI;
const brass = metal('brass');
const gold = metal('gilt');
const iron = metal('steel', 0x1b2837);
const copper = metal('copper', 0xb36934);
const ink = paint(0x11263f, 0.38, 0.24);
const ivory = paint(0xe5d6b6);
const stone = paint(0x91867a);
const cream = [ivory, paint(0xd8b98c), paint(0xb5c7cc), paint(0xd6ceb9)];
const glaze = [0x143664, 0x144652, 0x213955, 0x233263, 0x1c456a].map((c) => paint(c, 0.25, 0.43));
const amber = paint(0x8c6438, 0.33, 0.17, 0xb35f20);
const starlight = paint(0xffe3a4, 0.2, 0.27, 0xf8b64b);
const lens = paint(0x164e78, 0.095, 0.58, 0x083758);
amber.name = starlight.name = lens.name = 'light';

const cube = new T.BoxGeometry();
const orb = new T.SphereGeometry(1, 10, 6);

function randomSequence(seed: number) {
  let state = Math.imul(seed, 0x9e3779b1) >>> 0;
  return () => {
    state = (Math.imul(1664525, state) + 1013904223) >>> 0;
    return state / 4294967296;
  };
}

// Cylindrical copperplate, with a repeating angular scale and joined stars.
// Keep the paper dark at night by letting only the inked marks emit light.
function starChart(seed: number) {
  if (typeof document === 'undefined') return ink;
  const canvas = document.createElement('canvas');
  canvas.width = 1536;
  canvas.height = 320;
  const ctx = canvas.getContext('2d')!;
  const random = randomSequence(seed);
  ctx.fillStyle = '#031028';
  ctx.fillRect(0, 0, 1536, 320);
  ctx.fillStyle = '#ffdc91';
  ctx.strokeStyle = '#e0b268';
  ctx.lineWidth = 1.3;
  for (let i = 0; i < 144; i++) {
    const x = (i * 1536) / 144;
    const height = i % 3 ? 12 : 23;
    ctx.fillRect(x, 0, 2, height);
    ctx.fillRect(x, 320 - height, 2, height);
    if (!(i % 6)) {
      ctx.globalAlpha = 0.38;
      ctx.strokeRect(x, 24, 64, 272);
      ctx.globalAlpha = 1;
    }
  }
  for (let i = 0; i < 5; i++) {
    ctx.strokeStyle = 'rgba(201,173,123,.42)';
    ctx.beginPath();
    for (let x = 0; x <= 1536; x += 4) ctx.lineTo(x, 78 + 38 * i + 34 * Math.sin((x * tau) / 1536));
    ctx.stroke();
  }
  for (let i = 0; i < 700; i++) {
    ctx.globalAlpha = 0.3 + random() * 0.7;
    ctx.fillRect(random() * 1536, random() * 320, 2.5, 2.5);
  }
  ctx.strokeStyle = '#b6cbef';
  ctx.globalAlpha = 1;
  ctx.font = 'italic 21px Georgia, serif';
  ctx.textAlign = 'center';
  // Stylised stick figures in plate coordinates. Keep their shapes fixed
  // across islands and vary the longitude at which the engraving begins.
  const figures: [string, number[][]][] = [
    [
      'Lyra',
      [
        [2, 1],
        [1, 3],
        [3, 4],
        [7, 3],
        [8, 7],
        [4, 8],
        [3, 4],
        [2, 1],
        [1, 3],
      ],
    ],
    [
      'Cygnus',
      [
        [1, 8],
        [5, 4],
        [7, 2],
        [8, 1],
        [7, 2],
        [5, 4],
        [2, 1],
        [5, 4],
        [7, 6],
        [8, 8],
      ],
    ],
    [
      'Aquila',
      [
        [1, 2],
        [3, 3],
        [5, 4],
        [7, 5],
        [8, 7],
        [7, 5],
        [5, 4],
        [3, 7],
        [5, 4],
        [7, 1],
      ],
    ],
    [
      'Cassiopeia',
      [
        [0, 3],
        [2, 7],
        [5, 3],
        [7, 6],
        [9, 1],
      ],
    ],
    [
      'Perseus',
      [
        [0, 8],
        [2, 7],
        [4, 4],
        [6, 2],
        [8, 2],
        [6, 2],
        [4, 4],
        [7, 5],
        [8, 7],
      ],
    ],
    [
      'Draco',
      [
        [0, 1],
        [1, 5],
        [4, 8],
        [8, 8],
        [7, 5],
        [5, 4],
        [5, 2],
        [7, 1],
        [8, 3],
        [5, 4],
      ],
    ],
    [
      'Andromeda',
      [
        [0, 8],
        [3, 6],
        [6, 4],
        [9, 4],
        [6, 4],
        [4, 1],
        [6, 4],
        [3, 6],
        [2, 3],
      ],
    ],
    [
      'Orion',
      [
        [2, 1],
        [3, 4.5],
        [4.5, 4],
        [6, 3.5],
        [7, 1],
        [6, 3.5],
        [7, 8],
        [2, 8],
        [3, 4.5],
      ],
    ],
  ];
  const start = Math.floor(random() * figures.length);
  for (let i = 0; i < figures.length; i++) {
    const [name, stars] = figures[(start + i) % figures.length];
    const centre = i * 192 + 96;
    ctx.fillText(name, centre, 268);
    ctx.beginPath();
    for (const [sx, sy] of stars) ctx.lineTo(centre + (sx - 4.5) * 18, 42 + sy * 21);
    ctx.stroke();
    for (const [sx, sy] of stars) {
      const x = centre + (sx - 4.5) * 18,
        y = 42 + sy * 21;
      const length = sx % 3 ? 6 : 11;
      ctx.fillRect(x - 2, y - length, 4, length * 2);
      ctx.fillRect(x - length, y - 2, length * 2, 4);
    }
  }
  const atlas = new T.CanvasTexture(canvas);
  atlas.colorSpace = T.SRGBColorSpace;
  atlas.wrapS = T.RepeatWrapping;
  atlas.anisotropy = 4;
  const chart = paint(0xffffff, 0.26, 0.33, 0x9dceff);
  chart.map = chart.emissiveMap = atlas;
  chart.name = 'light';
  return chart;
}

type Finish = T.MeshStandardMaterial;
type Profile = [number, number][];

function build(seed: number, great: boolean) {
  const group = new T.Group();
  group.name = great ? 'The sidereal observatory' : 'Astronomer’s lodge';
  const random = randomSequence(seed);
  const pick = (palette: Finish[]) => palette[Math.floor(random() * palette.length)];
  const roof = pick(glaze),
    plaster = pick(cream);
  const sides = great ? 8 : random() > 0.55 ? 6 : 8;
  const count = great ? 48 : 24;
  const height = great ? 2.19 : 0.97 + random() * 0.32;
  const radius = great ? 1.012 : 0.521 + random() * 0.067;
  const front = Math.cos(Math.PI / sides) * radius;
  const base = great ? 0.312 : 0.128;
  let parent = group;

  function mount(x = 0, y = 0, z = 0, yaw = 0) {
    parent = new T.Group();
    parent.position.set(x, y, z);
    parent.rotation.y = yaw;
    group.add(parent);
  }
  function put(geometry: T.BufferGeometry, finish: Finish, x = 0, y = 0, z = 0) {
    const mesh = new T.Mesh(geometry, finish);
    mesh.position.set(x, y, z);
    mesh.castShadow = mesh.receiveShadow = true;
    parent.add(mesh);
    return mesh;
  }
  function box(m: Finish, x: number, y: number, z: number, w: number, h: number, d: number) {
    const mesh = put(cube, m, x, y, z);
    mesh.scale.set(w, h, d);
    return mesh;
  }
  function turn(m: Finish, profile: Profile, segments = count) {
    return put(
      new T.LatheGeometry(
        profile.map(([r, y]) => new T.Vector2(r, y)),
        segments,
      ),
      m,
    );
  }
  function drum(m: Finish, r: number, bottom: number, top: number, n = count) {
    return put(new T.CylinderGeometry(r, r, top - bottom, n), m, 0, (top + bottom) / 2, 0);
  }
  function bead(m: Finish, r: number, x: number, y: number, z: number) {
    put(orb, m, x, y, z).scale.setScalar(r);
  }
  function ring(m: Finish, r: number, y: number, thickness: number) {
    put(new T.TorusGeometry(r, thickness, great ? 6 : 4, count), m, 0, y).rotation.x = Math.PI / 2;
  }
  function star(m: Finish, radius: number, y: number, z: number) {
    const points = Array.from({ length: 16 }, (_, i) => {
      const a = (i * tau) / 16;
      const r = radius * (i % 2 ? 0.26 : i % 4 ? 0.62 : 1);
      return new T.Vector2(r * Math.sin(a), r * Math.cos(a));
    });
    const g = new T.ExtrudeGeometry(new T.Shape(points), { bevelEnabled: false, depth: radius * 0.16 });
    put(g, m, 0, y, z - 0.08 * radius);
  }
  function arch(m: Finish, width: number, bottom: number, top: number, depth: number, z: number) {
    const shape = new T.Shape();
    const r = width / 2;
    shape.moveTo(-r, bottom);
    shape.lineTo(-r, top - r);
    shape.absarc(0, top - r, r, Math.PI, 0, true);
    shape.lineTo(r, bottom);
    shape.closePath();
    put(
      new T.ExtrudeGeometry(shape, { bevelEnabled: false, curveSegments: great ? 6 : 3, depth }),
      m,
      0,
      0,
      z,
    );
  }

  // Step courses, alternating stone and metal. Set the octagon with its
  // first face centred on +Z so all the door reveals meet the wall.
  const foot = radius + (great ? 0.204 : 0.106);
  turn(stone, [
    [foot, 0],
    [foot, base * 0.36],
    [foot - 0.047, base * 0.47],
    [foot - 0.047, base * 0.8],
    [radius, base],
    [0, base],
  ]);
  turn(brass, [
    [foot - 0.041, base * 0.58],
    [foot - 0.037, base * 0.72],
    [foot - 0.043, base * 0.79],
    [radius, base * 0.91],
  ]);
  drum(plaster, radius, base - 0.016, height, sides).rotation.y = Math.PI / sides;
  for (let i = 0; i < sides; i++) {
    const a = (i * tau) / sides;
    mount(0, 0, 0, a);
    const entrance = i === 0;
    const width = great ? (entrance ? 0.589 : 0.442) : entrance ? 0.312 : 0.208;
    const bottom = entrance ? base : great ? 0.674 : 0.329;
    const top = height - (great ? 0.249 : 0.128);
    const trim = great ? 0.035 : 0.018;
    arch(ink, width + 2 * trim, bottom, top + trim, trim * 1.32, front - 0.004);
    arch(brass, width + trim, bottom, top + trim * 0.54, trim, front + trim);
    arch(amber, width - trim, bottom + trim, top - trim * 0.64, trim, front + trim * 1.18);
    const z = front + trim * 2.39;
    const cross = top - width / 2;
    box(iron, 0, cross, z, width, trim, trim);
    box(iron, 0, (bottom + top) / 2, z, trim, top - bottom, trim);
    // Sunburst glazing above the lintel.
    for (const side of [-1, 1]) {
      box(
        brass,
        side * width * 0.157,
        cross + width * 0.157,
        z + 0.002,
        trim * 0.58,
        width * 0.465,
        trim * 0.8,
      ).rotation.z = (-side * Math.PI) / 4;
    }
    if (entrance) {
      const panel = cross - bottom;
      box(ink, 0, bottom + panel / 2, z, width - trim, panel, trim * 1.23);
      for (const side of [-1, 1]) {
        const x = width * 0.22 * side;
        box(copper, x, bottom + panel / 2, z + trim, width * 0.38, panel * 0.92, trim);
        box(roof, x, bottom + panel / 2, z + trim * 1.6, width * 0.32, panel * 0.87, trim * 0.44);
        box(gold, side * 0.089 * width, bottom + panel * 0.49, z + trim * 2, trim, panel * 0.16, trim);
      }
      star(gold, width * 0.174, bottom + panel * 0.743, z + trim * 2.2);
      for (const side of [-1, 1]) {
        box(
          brass,
          side * width * 0.22,
          bottom + panel * 0.259,
          z + trim * 1.95,
          width * 0.315,
          trim * 0.9,
          trim * 0.48,
        );
      }
      const length = great ? 0.436 : 0.217;
      for (let j = 0; j < 3; j++) {
        const depth = (length * (3 - j)) / 3;
        box(
          j === 2 ? ivory : stone,
          0,
          (base * (j + 0.5)) / 3,
          front + depth / 2,
          width * 1.25,
          base / 3,
          depth,
        );
      }
    } else {
      box(iron, 0, (bottom + cross) / 2, z, width, trim, trim);
      box(ivory, 0, bottom, front + trim, width + 3 * trim, trim * 1.5, trim * 5);
      if (great) {
        for (const side of [-1, 1]) {
          box(brass, side * width * 0.27, (bottom + cross) / 2, z, 0.015, cross - bottom, 0.022);
        }
        star(gold, 0.097, 0.487, front + 0.012);
      }
    }
    const corner = a + Math.PI / sides;
    mount(Math.sin(corner) * radius, 0, Math.cos(corner) * radius, corner);
    if (great) {
      turn(
        brass,
        [
          [0.118, base - 0.032],
          [0.118, 0.408],
          [0.08, 0.455],
          [0.08, 0.527],
          [0.066, 0.546],
          [0.066, 1.881],
          [0.084, 1.921],
          [0.088, 1.993],
          [0.132, 2.046],
          [0.132, height],
        ],
        12,
      );
      drum(roof, 0.071, 0.56, 1.856, 12);
      box(ivory, 0, 2.077, 0, 0.245, 0.088, 0.245);
    } else {
      box(brass, 0, (height + base) / 2, 0, 0.044, height - base, 0.048);
    }
  }
  parent = group;

  if (great) {
    // The gallery overlooks the plaza. Its raised handrail leaves the
    // illuminated cylindrical plate legible from the other islands.
    turn(ink, [
      [1.028, 2.113],
      [1.211, 2.151],
      [1.315, 2.284],
      [1.315, 2.384],
      [0, 2.384],
    ]);
    // Gold dentils below the gallery and a turned cap on each corbel.
    for (let i = 0; i < 48; i++) {
      const a = (i * tau) / 48;
      mount(Math.sin(a) * 1.22, 2.204, Math.cos(a) * 1.22, a);
      box(brass, 0, 0, 0, 0.078, 0.122, 0.073).rotation.x = 0.54;
    }
    parent = group;
    ring(gold, 1.209, 2.163, 0.034);
    ring(brass, 1.321, 2.344, 0.041);
    ring(gold, 1.277, 2.765, 0.028);
    ring(brass, 1.277, 2.485, 0.017);
    for (let i = 0; i < 36; i++) {
      const a = (i * tau) / 36;
      mount(Math.sin(a) * 1.277, 0, Math.cos(a) * 1.277, a);
      drum(brass, i % 3 ? 0.014 : 0.028, 2.376, 2.769, 7);
      if (!(i % 3)) bead(gold, 0.046, 0, 2.792, 0);
    }
    parent = group;
    turn(brass, [
      [0.9, 2.36],
      [0.885, 2.488],
      [0.774, 2.575],
      [0.746, 2.684],
      [0.746, 2.768],
      [0.716, 2.795],
    ]);
    drum(starChart(seed), 0.713, 2.762, 3.674, 64);
    ring(gold, 0.723, 3.658, 0.035);
    turn(brass, [
      [0.736, 3.637],
      [0.762, 3.745],
      [0.887, 3.825],
      [0.89, 3.91],
      [0, 3.91],
    ]);

    // Telescope cradle and tangent adjustment wheel. Point the lens across
    // the face of the dome to keep its silhouette inside the island.
    const pivotY = 3.594;
    const axisZ = 1.037;
    mount(0, 0, axisZ);
    turn(
      brass,
      [
        [0.18, 2.377],
        [0.185, 2.444],
        [0.112, 2.486],
        [0.073, 2.571],
        [0.069, 3.231],
        [0.102, 3.277],
        [0.102, 3.336],
        [0.065, 3.361],
        [0.065, pivotY],
      ],
      22,
    );
    for (const side of [-1, 1]) {
      box(iron, 0, pivotY - 0.167, side * 0.154, 0.098, 0.343, 0.05);
    }
    box(brass, 0, 3.271, 0, 0.156, 0.104, 0.368);
    mount(0, pivotY, axisZ);
    parent.rotation.z = (random() > 0.5 ? 1 : -1) * (0.456 + random() * 0.156);
    turn(
      brass,
      [
        [0, -0.889],
        [0.077, -0.889],
        [0.078, -0.816],
        [0.048, -0.798],
        [0.05, -0.689],
        [0.094, -0.684],
        [0.114, -0.63],
        [0.131, -0.48],
        [0.139, 0.31],
        [0.174, 0.35],
        [0.178, 0.882],
        [0.212, 0.912],
        [0.214, 1.075],
        [0.181, 1.075],
        [0.181, 1.027],
      ],
      32,
    );
    drum(ink, 0.14, -0.434, -0.119, 32);
    drum(iron, 0.15, -0.119, 0.126, 32);
    drum(roof, 0.181, 0.415, 0.83, 32);
    drum(lens, 0.182, 1.015, 1.043, 32);
    for (const [y, r] of [
      [-0.441, 0.142],
      [-0.29, 0.14],
      [0.401, 0.179],
      [0.832, 0.182],
      [1.061, 0.213],
    ]) {
      put(new T.TorusGeometry(r, 0.014, 5, 24), gold, 0, y).rotation.x = Math.PI / 2;
    }
    mount(0, pivotY, axisZ);
    parent.rotation.x = Math.PI / 2;
    drum(copper, 0.128, -0.176, 0.222, 20);
    drum(iron, 0.102, 0.219, 0.241, 20);
    drum(gold, 0.063, 0.24, 0.263, 12);
    for (let i = 0; i < 18; i++) {
      const angle = (i * tau) / 18;
      box(brass, Math.sin(angle) * 0.127, 0.201, Math.cos(angle) * 0.127, 0.027, 0.042, 0.022).rotation.y =
        angle;
    }
    parent = group;
  }

  const spring = great ? 3.879 : height;
  const width = great ? 0.847 : radius + 0.068;
  const rise = great ? 1.562 + 0.383 * random() : 0.744 + 0.245 * random();
  const bulb = random() * 0.092;
  if (!great) {
    turn(ink, [
      [radius, spring - 0.064],
      [width, spring - 0.015],
      [width, spring + 0.05],
      [0, spring + 0.05],
    ]);
    ring(brass, width, spring, 0.022);
  }
  const profile: Profile = [
    [0.93, 0],
    [0.925, 0.053],
    [0.97, 0.145],
    [1, 0.231],
    [0.984, 0.311],
    [0.923, 0.391],
    [0.773 + bulb, 0.492],
    [0.55 + bulb, 0.611],
    [0.315, 0.755],
    [0.175, 0.844],
    [0.088, 0.943],
    [0.044, 1],
  ];
  const dome = profile.map(([r, h]): [number, number] => [r * width, spring + rise * h]);
  turn(roof, dome);
  const ribs = great ? 16 : sides;
  for (let i = 0; i < ribs; i++) {
    mount(0, 0, 0, (i * tau) / ribs);
    const meridian = new T.CatmullRomCurve3(dome.map(([r, y]) => new T.Vector3(0, y, r)));
    put(new T.TubeGeometry(meridian, great ? 16 : 10, great ? 0.019 : 0.012, great ? 6 : 4), brass);
    if (great || !(i % 2)) {
      mount(0, 0, 0, ((i + 0.5) * tau) / ribs);
      star(i % 2 ? gold : starlight, width * (i % 2 ? 0.061 : 0.112), spring + rise * 0.231, width + 0.003);
    }
  }
  parent = group;
  if (great) {
    ring(gold, width * 0.946, spring + rise * 0.084, 0.023);
    ring(brass, width * 0.572 + bulb * width, spring + rise * 0.608, 0.018);
  }

  const top = spring + rise;
  const s = great ? 1 : 0.51;
  mount(0, top);
  parent.scale.setScalar(s);
  turn(
    gold,
    [
      [0.097, -0.106],
      [0.14, -0.073],
      [0.144, -0.027],
      [0.073, 0.014],
      [0.045, 0.125],
      [0.046, 0.267],
      [0.019, 0.461],
      [0, 0.667],
    ],
    great ? 20 : 10,
  );
  bead(brass, 0.098, 0, 0.182, 0);
  if (great || random() > 0.5) {
    put(new T.TorusGeometry(0.263, 0.021, 5, great ? 36 : 18), gold, 0, 0.514, 0);
    star(starlight, 0.215, 0.514, 0);
  } else {
    star(starlight, 0.147, 0.498, 0);
  }
  return group;
}

export function landmark(seed: number): T.Group {
  return build(seed, true);
}

export function dwelling(seed: number): T.Group {
  return build(seed, false);
}
