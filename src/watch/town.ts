import * as T from 'three';
import type { BuildingPlan } from './world/blueprint.ts';
import { house } from './houses.ts';
import { orrery } from './orrery.ts';
import { pond } from './pond.ts';
import { clockTower, windmill } from './landmarks.ts';
import { platform } from './platform.ts';
import { landscape } from './land.ts';
import { farm } from './farm.ts';
import { batch } from './render/batch.ts';

export function town(grass: HTMLImageElement, paving: HTMLImageElement, buildings: readonly BuildingPlan[]) {
  const root = new T.Group();
  function site(object: T.Group, x: number, z: number, yaw = 0, scale = 1) {
    object.position.set(x, 0, z);
    object.rotation.y = yaw;
    object.scale.setScalar(scale);
    root.add(object);
  }
  for (const { style, pose, scale } of buildings) site(house(style), ...pose, scale);
  const tower = clockTower();
  site(tower, 0, -1.89, 0.23);
  tower.scale.y = 1.12;
  site(windmill(), -4.64, -2.66, 0.195);

  site(platform(), 0, 7.77);
  const disk = landscape(root, grass, paving);
  const palette = new Map<number, T.MeshStandardMaterial>();
  const cube = new T.BoxGeometry(),
    globe = new T.IcosahedronGeometry(1, 0);
  const lamp = new T.MeshStandardMaterial({ color: 0xffe9aa, emissive: 0xffac43 });
  lamp.name = 'light';
  function make(
    parent: T.Group,
    color: number,
    x: number,
    y: number,
    z: number,
    w: number,
    h: number,
    d: number,
    geometry: T.BufferGeometry = cube,
  ) {
    if (!palette.has(color)) palette.set(color, new T.MeshStandardMaterial({ color, roughness: 0.73 }));
    const mesh = new T.Mesh(geometry, color === 0 ? lamp : palette.get(color));
    mesh.position.set(x, y, z);
    mesh.scale.set(w, h, d);
    parent.add(mesh);
    return mesh;
  }
  const oak = 0x704326,
    iron = 0x253536,
    gold = 0xe6a544;
  function stall(x: number, z: number, yaw: number, cloth: number) {
    const frame = new T.Group();
    for (const s of [-0.5, 0.5]) make(frame, oak, s, 0.5, 0, 0.055, 1, 0.06);
    make(frame, oak, 0, 0.16, 0, 1.08, 0.32, 0.46);
    for (let i = 0; i < 7; i++) {
      const hue = i % 2 ? 0xffe4ac : cloth;
      for (const s of [-1, 1])
        make(frame, hue, (i - 3) * 0.17, 0.94, s * 0.18, 0.17, 0.056, 0.42).rotation.x = s * 0.39;
      make(frame, hue, (i - 3) * 0.17, 0.817, 0.37, 0.17, 0.131, 0.03);
      make(frame, 0xc48243, (i - 3) * 0.15, 0.18, 0.24, 0.135, 0.288, 0.025);
      for (let j = 0; j < 3; j++)
        make(
          frame,
          [0xce3120, 0xed8926, 0x87a135][i % 3],
          (i - 3) * 0.14,
          0.37,
          j * 0.12 - 0.1,
          0.071,
          0.078,
          0.07,
          globe,
        );
    }
    site(frame, x, z, yaw);
  }
  stall(3.09, 0.78, -0.88, 0xb73423);
  stall(1.13, 0.1, -0.48, 0x237470);
  function fence(x: number, z: number, X: number, Z: number, n: number) {
    for (let i = 0; i <= n; i++)
      make(root, oak, x + ((X - x) * i) / n, 0.16, z + ((Z - z) * i) / n, 0.078, 0.34, 0.078);
    for (const h of [0.11, 0.25])
      make(root, 0xbd8549, (x + X) / 2, h, (z + Z) / 2, Math.hypot(X - x, Z - z), 0.053, 0.046).rotation.y =
        Math.atan2(z - Z, X - x);
  }
  fence(-6.36, 1.73, -6.36, 3.6, 4);
  fence(-5.28, 4.95, -4.05, 4.95, 3);
  fence(-6.31, 3.54, -5.17, 4.91, 4);
  fence(2.95, 6.76, 4.72, 5.79, 5);
  fence(-6.1, -1.45, -5.79, -3.27, 4);
  fence(-0.79, 6.97, -2.76, 6.69, 5);
  // A stone well with a copper cap.
  const well = new T.Group();
  const stone = new T.CylinderGeometry(0.42, 0.48, 0.38, 12);
  make(well, 0x9f917e, 0, 0.19, 0, 1, 1, 1, stone);
  make(well, 0x294347, 0, 0.381, 0, 0.75, 1, 0.75, new T.CylinderGeometry(0.45, 0.45, 0.01, 12));
  for (const s of [-1, 1]) {
    make(well, oak, s * 0.37, 0.69, 0, 0.058, 0.74, 0.058);
    make(well, 0x247069, 0, 1, s * 0.174, 1.06, 0.07, 0.404).rotation.x = s * 0.45;
  }
  site(well, 0.3, -4.99);
  const lamps: T.Vector3[] = [];
  for (const [x, z] of [
    [-1, 6.95],
    [0.74, 6.32],
    [-1.7, 3.68],
    [-1.24, 0.3],
    [0.58, 1.89],
    [2.78, 2.4],
    [4.58, 3.34],
    [5.65, 0.2],
    [2.01, -1.37],
    [0.71, -3.89],
    [-3.14, -0.25],
    [-5.46, 1.07],
    [-3.31, 3.53],
    [3.57, -3.26],
    [-3.03, -4.68],
  ]) {
    make(root, iron, x, 0.412, z, 0.048, 0.824, 0.048);
    make(root, iron, x, 0.113, z, 0.112, 0.226, 0.112);
    make(root, gold, x, 0.8, z, 0.171, 0.04, 0.171);
    make(root, 0, x, 0.91, z, 0.13, 0.18, 0.13);
    make(root, iron, x, 1.06, z, 1, 1, 1, new T.ConeGeometry(0.157, 0.134, 4)).rotation.y = Math.PI / 4;
    make(root, gold, x, 1.14, z, 0.035, 0.049, 0.035, globe);
    lamps.push(new T.Vector3(x, 0.91, z));
  }
  const { out, smoke, animate } = batch(root);
  const pool = pond(),
    sky = orrery();
  pool.group.position.set(4.6, 0, 4.55);
  sky.group.position.set(4.66, 0, 1.33);
  sky.group.rotation.y = -0.24;
  out.add(disk, farm(), pool.group, sky.group);
  function update(minutes: number, seconds: number) {
    pool.update(seconds);
    sky.update(seconds);
    animate(minutes, seconds);
  }
  return { group: out, update, lamps, smoke };
}
