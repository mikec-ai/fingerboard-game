import * as T from 'three';
import { Carving, PI, radius, width, floor, wood, oak, brass, iron } from './atelier/carving.ts';
import { casework, lamp, regulator, windowBay } from './atelier/furniture.ts';
import { clock } from './atelier/movement.ts';
import { sphere, spares } from './atelier/collection.ts';
import { finishes } from './atelier/finishes.ts';

function shell(name: string, y: number, inner: number, color: number) {
  const cap = new T.RingGeometry(inner, 65, inner ? 32 : 8, 1, PI / 8);
  cap.rotateX(y > 0 ? PI / 2 : -PI / 2);
  const mesh = new T.Mesh(cap, new T.MeshBasicMaterial({ color }));
  mesh.name = name;
  mesh.position.y = y;
  return mesh;
}

export function atelier() {
  const movements: ReturnType<typeof clock>[] = [];
  const p = new Carving(),
    f = finishes();
  for (let i = 0; i < 8; i++) {
    p.bay = i;
    p.box(0x352531, 0, 18, 0, width + 0.66, 46, 1.7);
    for (const [y, h, z] of [
      [-0.61, 1.2, 2],
      [33, 0.55, 3],
      [36, 1.46, 4],
      [38, 1.24, 5],
      [39.8, 2.41, 7],
    ]) {
      if (!i && y < 38 && y > 30) continue;
      p.box(y === 33 ? brass : wood, 0, y, z / 2, width, h, z);
      p.box(oak, 0, y - h * 0.5, z, width, 0.3, 0.42);
    }
    p.column(oak, width / 2 - 1.35, 4, [
      [floor, 2.3],
      [-1, 2.3],
      [1, 1.59],
      [30, 1.5],
      [32, 2.1],
      [33, 1.92],
      [35, 2.51],
      [38, 2.54],
    ]);
    for (const d of [17, 33, 46]) {
      p.box(wood, 0, 40.25, radius - d, 2 * d * Math.tan(PI / 8) + 0.59, 1.39, 1.27);
      p.box(brass, 0, 39.54, radius - d, 2 * d * Math.tan(PI / 8), 0.41, 0.27);
    }
    p.box(iron, 0, 40, radius / 2, 2, 2, radius);
    p.box(brass, 0, 38.9, radius / 2, 0.28, 0.38, radius);
    if (i === 0) {
      windowBay(p, f, 0, 11.8);
      for (const s of [-1, 1]) casework(p, f, s * 17.7, 8.8, 1);
    } else if (i === 4 || i === 1) {
      const r = i === 4 ? 10 : 8.6;
      regulator(p, f, 0, r);
      movements.push(clock(i, r));
      for (const s of [-1, 1]) casework(p, f, s * 17.72, 8.6, 2);
    } else if (i === 2 || i === 6) {
      for (const s of [-1, 1]) windowBay(p, f, s * 10.76, 8.75);
      sphere(p, i === 2 ? -3 : 4, 12.5);
    } else {
      casework(p, f, -10.73, 21, i === 3 ? 2 : 1);
      casework(p, f, 10.73, 21, i === 5 ? 3 : 2);
      if (i !== 7) spares(p, i === 3 ? 5 : -9);
    }
    if (i % 2 === 1) lamp(p, f, i === 3 ? 8 : i === 1 ? 15 : -3, 14 + (i % 3) * 4, 13);
  }
  p.column(
    wood,
    0,
    radius,
    [
      [35, 0.08],
      [35.6, 1.53],
      [36.9, 1.88],
      [37.5, 2.97],
      [37.66, 5.92],
      [38.22, 7],
      [39.67, 7.35],
    ],
    32,
  );
  p.column(
    brass,
    0,
    radius,
    [
      [37.33, 2.77],
      [37.56, 4.54],
      [37.75, 4.8],
    ],
    32,
  );
  const group = p.finish();
  // The annulus clears the thirty-unit circle. Its outer
  // edge continues the translucent worktop under the cabinets.
  group.add(
    shell('Coffered ceiling', 41, 0, 0x211b24),
    shell('Edge of the worktop', floor - 0.03, 30.5, 0x21181f),
  );
  for (const movement of movements) group.add(movement.group);
  function update(seconds: number, minutes: number) {
    for (const movement of movements) movement.update(seconds, minutes);
  }
  update(0, 609);
  return Object.assign(group, { update });
}
