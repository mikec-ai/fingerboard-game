import * as T from 'three';
import {
  type Foundry,
  type Cast,
  sin,
  cos,
  step,
  tau,
  hours,
  PI,
  lapis,
  night,
  smoke,
  brass,
  gild,
} from './workshop.ts';

function numeral(p: Cast, roman: string, a: number) {
  let width = 0;
  const advance = (letter: string) => (letter === 'I' ? 0.115 : 0.27);
  for (const c of roman) width += advance(c);
  let cursor = -width / 2;
  for (const c of roman) {
    const tangent = -(cursor + advance(c) / 2);
    const x = 4.066 * sin(a) + tangent * cos(a);
    const z = 4.066 * cos(a) - tangent * sin(a);
    for (const side of c === 'I' ? [0] : [-1, 1]) {
      const bend = side * (c === 'V' ? 0.056 : 0);
      p.bar(
        gild,
        x + bend * cos(a),
        0.011,
        z - bend * sin(a),
        0.028,
        0.007,
        side ? 0.376 : 0.35,
        a + side * 0.32,
      );
    }
    cursor += advance(c);
  }
}

export function dial(scene: T.Scene, mill: Foundry) {
  const dial = mill();
  const floor = mill('enamel');
  const wick = mill('light');
  floor.add(night, new T.CylinderGeometry(5.89, 5.89, 0.23, 104), 0, -0.115, 0);
  for (const [outer, inner, tint] of [
    [2.18, 1.7, smoke],
    [2.25, 2.18, lapis],
    [3.79, 2.25, 0x192945],
    [4.42, 3.79, smoke],
    [5.43, 4.42, lapis],
  ]) {
    floor.turn(
      tint,
      [
        [outer, 0.003],
        [inner, 0.003],
      ],
      104,
    );
    dial.turn(
      brass,
      [
        [outer, 0.005],
        [outer - 0.022, 0.005],
      ],
      104,
    );
  }
  for (const r of [1.773, 2.065, 2.366, 3.63, 3.883, 4.281, 4.474, 5.247]) {
    dial.turn(
      gild,
      [
        [r + 0.008, 0.008],
        [r - 0.008, 0.008],
      ],
      104,
    );
  }
  const numerals = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII', 'XIII'];
  for (let i = 0; i < hours; i++) {
    const angle = PI + i * step;
    numeral(dial, numerals[i], angle);
    const a = angle + step / 2;
    dial.bar(brass, 3.01 * sin(a), 0.006, 3.01 * cos(a), 0.012, 0.009, 1.33, a);
    dial.bar(brass, 4.069 * sin(a), 0.006, 4.069 * cos(a), 0.018, 0.008, 0.43, a);
    dial.add(
      gild,
      new T.OctahedronGeometry(0.173).scale(0.31, 0.047, 1).rotateY(angle),
      3.43 * sin(angle),
      0.011,
      3.43 * cos(angle),
    );
    for (const sign of [-1, 1]) {
      const b = angle + 0.065 * sign;
      dial.bar(brass, 3.148 * sin(b), 0.008, 3.148 * cos(b), 0.012, 0.008, 0.628, b - sign * 0.62);
    }
    dial.ring(brass, 3.046 * sin(angle), 0.009, 3.046 * cos(angle), 0.149, 0.011, 20);
    wick.add(
      0xffa048,
      new T.OctahedronGeometry(0.062).scale(1, 0.18, 1),
      3.046 * sin(angle),
      0.012,
      3.046 * cos(angle),
    );
  }
  for (let i = 0; i < 156; i++) {
    const a = (tau * i) / 156;
    dial.bar(
      i % 3 ? brass : gild,
      1.92 * sin(a),
      0.009,
      1.92 * cos(a),
      i % 12 ? 0.014 : 0.063,
      0.014,
      i % 3 ? 0.074 : 0.224,
      a,
    );
    dial.bar(
      i % 3 ? brass : gild,
      3.71 * sin(a),
      0.009,
      3.71 * cos(a),
      0.018,
      0.014,
      i % 3 ? 0.037 : 0.098,
      a,
    );
  }
  scene.add(
    dial.finish('Thirteen hours underfoot'),
    floor.finish('Midnight lacquer'),
    wick.finish('The hour points'),
  );

  const crown = mill();
  crown.band(smoke, 1.682, 0.86, 8.38, 0.245, 76);
  for (const r of [0.88, 1.06, 1.34, 1.628]) crown.ring(brass, 0, 8.364, 0, r, 0.034, 64);
  for (let i = 0; i < 52; i++) {
    const a = (tau * i) / 52;
    crown.bar(gild, 0.81 * sin(a), 8.51, 0.81 * cos(a), 0.064, 0.145, 0.152, a);
    crown.add(
      i % 4 ? brass : gild,
      new T.OctahedronGeometry(0.118).scale(0.45, 0.63, 1).rotateY(a),
      1.19 * sin(a),
      8.378,
      1.19 * cos(a),
    );
  }
  const oculus = crown.finish('The open crown');
  // Every bay contributes one vertex to a star traced overhead. Coprime
  // step and station counts close the line only on the thirteenth note.
  const constellation = mill('light');
  const r = 3.36,
    y = 7.13;
  for (let i = 0; i < hours; i++) {
    const a = i * step;
    const s = step * 2;
    constellation.add(0x8adfff, new T.OctahedronGeometry(0.117), r * sin(a), y, r * cos(a));
    constellation.bar(0x4eb8e3, r * cos(s) * sin(a), y, r * cos(s) * cos(a), 2 * r * sin(s), 0.011, 0.011, a);
    constellation.bar(
      0xffaf50,
      r * cos(step) * sin(a),
      y + 0.14,
      r * cos(step) * cos(a),
      2 * r * sin(step),
      0.008,
      0.008,
      a,
    );
  }
  const sky = constellation.finish('Thirteen-note constellation');
  // Animate the new light independently of the permanent lamps.
  sky.material = sky.material.clone();
  scene.add(oculus, sky);
  return (t: number, complete: number) => {
    oculus.rotation.y = -0.083 * t;
    sky.visible = complete > 0;
    if (sky.visible) {
      sky.rotation.y = t * 0.043;
      const m = sky.material as T.MeshBasicMaterial;
      m.color.setScalar(complete * 2.6);
    }
  };
}
