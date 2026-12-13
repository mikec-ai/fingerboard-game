import * as T from 'three';
import { alloy } from '../mechanism/machining.ts';
import { brass, gild, copper, night, lapis, sin, cos, PI, step, hours } from './meridian/workshop.ts';

// These are the tower site from town() and the portal coordinates in
// entrance(). Apply the tower's vertical stretch to the mount only,
// keeping the clockmaker's turned bezel circular.
const portal = { y: 0.354, z: 0.769, scale: 1.12 };
const bezel = 0.218;

function jewel(x: number, y: number, color: number, name: string) {
  const gem = new T.Mesh(
    new T.IcosahedronGeometry(0.032, 1).scale(1, 1, 0.76),
    new T.MeshStandardMaterial({
      color,
      metalness: 0.16,
      roughness: 0.16,
      emissive: color,
      flatShading: true,
    }),
  );
  gem.name = name;
  gem.position.set(x, y, 0.045);
  gem.material.color.multiplyScalar(0.36);
  return gem;
}

export function seal() {
  const group = new T.Group();
  group.name = 'The seal of the thirteenth hour';
  group.position.set(0, (portal.y + 0.502) * portal.scale, -1.89);
  group.rotation.y = 0.23;
  group.translateZ(portal.z + 0.21);
  const p = alloy(
    new T.MeshStandardMaterial({
      vertexColors: true,
      metalness: 0.54,
      roughness: 0.31,
      emissive: 0x291305,
      emissiveIntensity: 0.53,
    }),
  );
  function turn(color: number, r: number, z: number, h: number) {
    p.add(color, new T.CylinderGeometry(r, r, h, 52).rotateX(PI / 2), 0, 0, z);
  }
  function hoop(color: number, r: number, w: number, z: number, x = 0, y = 0, n = 48) {
    p.add(color, new T.TorusGeometry(r, w, 5, n), x, y, z);
  }
  // The broad back plate seats on the raised oak and covers both handles.
  turn(copper, 0.237, -0.004, 0.054);
  turn(brass, 0.232, 0.023, 0.012);
  turn(night, 0.201, 0.031, 0.009);
  hoop(gild, 0.233, 0.006, 0.029);
  hoop(gild, 0.198, 0.004, 0.036);
  hoop(brass, 0.123, 0.0024, 0.04);
  for (let i = 0; i < 72; i++) {
    const a = (i * PI) / 36;
    if (i % 24 <= 2 || i % 24 >= 22) continue;
    p.add(
      i % 3 ? copper : gild,
      new T.BoxGeometry(0.005, i % 3 ? 0.013 : 0.021, 0.004).rotateZ(-a),
      bezel * sin(a),
      bezel * cos(a),
      0.031,
    );
  }
  const gems = [
    jewel(-0.866025 * bezel, -0.5 * bezel, 0xffa01b, 'Mainspring'),
    jewel(0.866025 * bezel, -0.5 * bezel, 0x14eadc, 'Balance'),
    jewel(0, bezel, 0xff193e, 'Ruby'),
  ];
  for (const gem of gems) {
    const { x, y } = gem.position;
    p.add(copper, new T.CylinderGeometry(0.043, 0.047, 0.042, 20).rotateX(PI / 2), x, y, 0.023);
    hoop(gild, 0.037, 0.005, 0.046, x, y, 20);
    hoop(night, 0.031, 0.003, 0.046, x, y, 16);
  }
  // Crossing ellipses frame the enamel centre and its engraved XIII.
  for (const angle of [-0.61, 0.61]) {
    p.add(
      gild,
      new T.TorusGeometry(0.128, 0.0035, 4, 40).scale(1, 0.47, 1).rotateZ(angle),
      0,
      0,
      angle < 0 ? 0.045 : 0.049,
    );
    const side = angle < 0 ? 1 : -1;
    p.add(
      gild,
      new T.SphereGeometry(0.011, 8, 6),
      side * 0.128 * cos(angle),
      side * 0.128 * sin(angle),
      0.05,
    );
  }
  p.add(copper, new T.SphereGeometry(0.013, 8, 6), 0, 0.123, 0.045);
  turn(brass, 0.065, 0.049, 0.012);
  turn(lapis, 0.06, 0.056, 0.006);
  hoop(gild, 0.061, 0.003, 0.059);
  for (const s of [-1, 1])
    p.add(gild, new T.BoxGeometry(0.006, 0.049, 0.005).rotateZ(s * 0.5), -0.026, 0, 0.061);
  for (let i = 0; i < 3; i++)
    p.add(gild, new T.BoxGeometry(0.005, 0.046, 0.005), 0.002 + 0.015 * i, 0, 0.061);
  const lit = new T.MeshBasicMaterial({ vertexColors: true });
  const sky = alloy(lit);
  for (let i = 0; i < hours; i++) {
    const a = i * step,
      r = 0.163;
    const x = r * sin(a),
      y = r * cos(a);
    const cx = r * Math.cos(step * 0.5) * sin(a + step * 0.5);
    const cy = r * Math.cos(step * 0.5) * cos(a + step * 0.5);
    sky.add(
      0x2969ce,
      new T.BoxGeometry(2 * r * sin(step * 0.5), 0.0031, 0.002).rotateZ(-a - step * 0.5),
      cx,
      cy,
      0.039,
    );
    for (const angle of [0, PI / 2]) {
      sky.add(0x67caff, new T.OctahedronGeometry(0.02).scale(0.26, 1, 0.23).rotateZ(angle), x, y, 0.044);
    }
    sky.add(0xb4edff, new T.IcosahedronGeometry(0.008), x, y, 0.046);
  }
  const stars = sky.finish('Thirteen bell stars');
  stars.castShadow = false;
  group.add(p.finish('Gilt armillary on lapis'), ...gems, stars);
  function update(seconds: number, spring: boolean, balance: boolean, ruby: boolean, complete: boolean) {
    const pulse = 0.5 + 0.5 * sin(seconds * 2.4);
    const active = 1.57 + pulse * 0.68;
    gems[0].material.emissiveIntensity = spring ? active : 0.043;
    gems[1].material.emissiveIntensity = balance ? active : 0.043;
    gems[2].material.emissiveIntensity = ruby ? active : 0.043;
    if (complete) lit.color.setRGB(0.67, 1.67 + pulse, 4.45 + pulse);
    else lit.color.setRGB(0.27, 0.18, 0.11);
  }
  update(0, false, false, false, false);
  return { group, update };
}
