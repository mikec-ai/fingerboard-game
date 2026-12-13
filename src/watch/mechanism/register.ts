import * as T from 'three';
import { join, plate, lathe, type Profile } from './machining.ts';
import { metal } from '../render/finishes.ts';
import { enamel } from './register/enamel.ts';

const turn = 2 * Math.PI;

// Model-space +Y is up. On the dial twelve lies along -Z, so clockwise
// turns have negative yaw. Fractional minutes couple all three hands.
export function handAngles(minutes: number) {
  return [-((minutes % 720) / 720) * turn, -((minutes % 60) / 60) * turn, -(minutes % 1) * turn] as const;
}

function casting() {
  const pieces = new Map<T.Material, T.BufferGeometry[]>();
  function add(m: T.Material, g: T.BufferGeometry) {
    if (!pieces.has(m)) pieces.set(m, []);
    pieces.get(m)!.push(g.index ? g.toNonIndexed() : g);
  }
  function turned(m: T.Material, profile: Profile, count = 80) {
    add(m, lathe(profile, count));
  }
  function disk(m: T.Material, r: number, y: number, height: number, count = 40) {
    add(m, new T.CylinderGeometry(r, r, height, count).translate(0, y + height / 2, 0));
  }
  function strip(m: T.Material, x: number, y: number, z: number, w: number, h: number, d: number, a: number) {
    add(m, new T.BoxGeometry(w, h, d).translate(x, y, z).rotateY(a));
  }
  function finish(name: string) {
    const root = new T.Group();
    root.name = name;
    for (const [m, parts] of pieces) root.add(join(parts, m));
    return root;
  }
  return { add, disk, turned, strip, finish };
}

function chapters(dial: ReturnType<typeof casting>, blue: T.Material, gold: T.Material, red: T.Material) {
  const letters = ['XII', 'I', 'II', 'III', 'IIII', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI'];
  for (let i = 0; i < 12; i++) {
    const a = (-i * turn) / 12,
      text = letters[i],
      upper = i < 4 || i > 8;
    const ink = i === 0 ? red : blue;
    const width: number[] = [...text].map((c) => (c === 'I' ? 0.125 : 0.26));
    const total = width.reduce((a, b) => a + b);
    let cursor = -total / 2;
    for (let j = 0; j < text.length; j++) {
      const glyph = text[j];
      const x = cursor + width[j] / 2;
      // Serif strokes have an intentionally unequal weight.
      const stroke = (offset: number, end: number, weight: number) => {
        const h = 0.365,
          top = offset + x,
          bottom = end + x;
        const g = plate(
          [
            [bottom - weight / 2, -h / 2],
            [top - weight / 2, h / 2],
            [top + weight / 2, h / 2],
            [bottom + weight / 2, -h / 2],
          ],
          0.438,
          0.02,
          0.003,
        );
        g.rotateY(upper ? 0 : Math.PI)
          .translate(0, 0, -1.54)
          .rotateY(a);
        dial.add(ink, g);
        for (const [u, v] of [
          [top, h / 2],
          [bottom, -h / 2],
        ]) {
          dial.strip(ink, upper ? u : -u, 0.45, -1.54 + (upper ? -v : v), 0.097, 0.023, 0.018, a);
        }
      };
      if (glyph === 'I') stroke(0, 0, 0.045);
      if (glyph === 'V') {
        stroke(-0.098, 0, 0.042);
        stroke(0.098, 0, 0.016);
      }
      if (glyph === 'X') {
        stroke(-0.093, 0.093, 0.043);
        stroke(0.093, -0.093, 0.018);
      }
      cursor += width[j];
    }
    dial.add(
      gold,
      new T.OctahedronGeometry(1).scale(0.051, 0.031, 0.076).translate(0, 0.458, -1.905).rotateY(a),
    );
  }
}

export function register() {
  const edge = metal('brass', 0xce8841),
    gold = metal('gilt', 0xfed07a),
    steel = metal('steel', 0x172f46);
  const ink = new T.MeshStandardMaterial({ color: 0x071525, roughness: 0.3, metalness: 0.22 });
  const red = new T.MeshStandardMaterial({ color: 0x9a1418, metalness: 0.16, roughness: 0.28 });
  const jewel = new T.MeshPhysicalMaterial({
    color: 0xc90938,
    roughness: 0.18,
    clearcoat: 1,
    emissive: 0x4e0005,
  });
  const dial = casting();
  dial.disk(steel, 2.337, 0.159, 0.219, 80);
  dial.turned(edge, [
    [2.27, 0.16],
    [2.325, 0.16],
    [2.36, 0.19],
    [2.36, 0.25],
    [2.31, 0.29],
    [2.31, 0.344],
    [2.35, 0.367],
    [2.35, 0.414],
    [2.29, 0.452],
    [2.22, 0.46],
    [2.22, 0.29],
  ]);
  for (let i = 0; i < 144; i++) dial.strip(gold, 0, 0.317, -2.32, 0.046, 0.074, 0.047, (i * turn) / 144);
  dial.turned(steel, [
    [2.02, 0.34],
    [2.24, 0.34],
    [2.27, 0.405],
    [2.23, 0.462],
    [2.08, 0.462],
    [2.02, 0.422],
    [2.02, 0.34],
  ]);
  dial.add(enamel(), new T.CircleGeometry(2.04, 96).rotateX(-Math.PI / 2).translate(0, 0.432, 0));
  for (const [r, w, y] of [
    [2.304, 0.06, 0.437],
    [2.226, 0.027, 0.46],
    [2.06, 0.048, 0.47],
    [1.225, 0.021, 0.437],
  ]) {
    dial.turned(gold, [
      [r - w, y - 0.038],
      [r + w, y - 0.038],
      [r + w, y - 0.013],
      [r + 0.3 * w, y + 0.015],
      [r - 0.4 * w, y + 0.015],
      [r - w, y],
      [r - w, y - 0.038],
    ]);
  }
  for (let i = 0; i < 60; i++) {
    const a = (i * turn) / 60;
    dial.strip(gold, 0, 0.464, -2.152, i % 5 ? 0.012 : 0.04, 0.009, i % 5 ? 0.044 : 0.119, a);
  }
  chapters(dial, ink, gold, red);

  function hand(name: string, length: number, width: number, y: number) {
    const piece = casting(),
      eye = length * 0.76,
      r = width * 1.24;
    piece.add(
      steel,
      plate(
        [
          [-width * 0.5, -0.108],
          [-width, 0.09],
          [-width * 0.53, eye - r * 0.55],
          [width * 0.53, eye - r * 0.55],
          [width, 0.09],
          [width * 0.5, -0.108],
        ],
        y,
        0.035,
        0.009,
      ),
    );
    piece.add(
      gold,
      plate(
        [
          [-0.022, 0.14],
          [0, eye - r],
          [0.022, 0.14],
        ],
        y + 0.044,
        0.005,
        0.002,
      ),
    );
    piece.add(
      steel,
      plate(
        [
          [-0.045, eye + r * 0.65],
          [0, length],
          [0.045, eye + r * 0.65],
        ],
        y,
        0.032,
        0.008,
      ),
    );
    piece.add(steel, new T.TorusGeometry(r, 0.038, 6, 24).rotateX(Math.PI / 2).translate(0, y + 0.017, -eye));
    piece.add(
      gold,
      new T.TorusGeometry(r - 0.02, 0.009, 5, 24).rotateX(Math.PI / 2).translate(0, y + 0.048, -eye),
    );
    piece.disk(steel, 0.161, y - 0.004, 0.04);
    return piece.finish(name);
  }
  const hour = hand('Hour', 1.29, 0.109, 0.537);
  const minute = hand('Minute', 1.858, 0.074, 0.634);
  const sweep = casting();
  sweep.add(
    red,
    plate(
      [
        [-0.022, -0.525],
        [-0.012, 1.92],
        [0.012, 1.92],
        [0.022, -0.525],
      ],
      0.736,
      0.016,
      0.003,
    ),
  );
  sweep.add(red, new T.TorusGeometry(0.091, 0.021, 6, 24).rotateX(Math.PI / 2).translate(0, 0.746, 0.6));
  const second = sweep.finish('Second');
  dial.disk(gold, 0.135, 0.762, 0.046);
  dial.disk(steel, 0.102, 0.808, 0.01);
  dial.add(jewel, new T.SphereGeometry(0.078, 20, 10).scale(1, 0.6, 1).translate(0, 0.82, 0));
  const group = dial.finish('Time register');
  group.add(hour, minute, second);
  const update = (minutes: number) => {
    const [h, m, s] = handAngles(minutes);
    hour.rotation.y = h;
    minute.rotation.y = m;
    second.rotation.y = s;
  };
  return { group, update };
}
