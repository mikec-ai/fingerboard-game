import { barrel } from './mechanism/barrel.ts';
import { bridge } from './mechanism/bridge.ts';
import { register } from './mechanism/register.ts';
import { balanceMount, type Spindle, shaft } from './world/instrument.ts';
import * as T from 'three';
import { join, lathe, type Profile } from './mechanism/machining.ts';
import { balance } from './balance.ts';
import { engagement, type MovementPlan } from './world/movement.ts';

import { metal } from './render/finishes.ts';
const tau = 2 * Math.PI;
const brass = metal('brass'),
  burnish = metal('gilt'),
  blued = metal('steel'),
  platinum = metal('silver');
const jewel = new T.MeshPhysicalMaterial({
  color: 0xb3002f,
  emissive: 0x540010,
  roughness: 0.18,
  clearcoat: 1,
});

function assembly() {
  const parts = new Map<T.Material, T.BufferGeometry[]>();
  function add(m: T.Material, g: T.BufferGeometry, x = 0, y = 0, z = 0) {
    if (!parts.has(m)) parts.set(m, []);
    parts.get(m)!.push((g.index ? g.toNonIndexed() : g).translate(x, y, z));
  }
  function rim(m: T.Material, r: number, depth: number, y: number, w: number) {
    const points: Profile = [
      [r - w, -depth],
      [r - 0.035, -depth],
      [r, -depth + 0.035],
      [r, -0.032],
      [r - 0.031, 0],
      [r - w, 0],
      [r - w, -depth],
    ];
    add(m, lathe(points, 48), 0, y);
  }
  function build() {
    const g = new T.Group();
    for (const [m, all] of parts) {
      g.add(join(all, m));
    }
    return g;
  }
  return { add, rim, build };
}
function cog(n: number, r: number, spokes: number, metal: T.Material) {
  const { add, rim, build } = assembly();
  const root = r - 0.545,
    inner = root - 0.26;
  const shape = new T.Shape();
  for (let i = 0; i < n; i++) {
    const pitch = tau / n;
    for (const [a, radius] of [
      [-0.47, root],
      [-0.259, root],
      [-0.199, root + 0.12],
      [-0.121, r + 0.375],
      [-0.084, r + 0.421],
      [0.084, r + 0.421],
      [0.121, r + 0.375],
      [0.199, root + 0.12],
      [0.259, root],
      [0.47, root],
    ]) {
      const t = (i + a) * pitch;
      const x = radius * Math.sin(t),
        y = -radius * Math.cos(t);
      if (!i && a === -0.47) shape.moveTo(x, y);
      else shape.lineTo(x, y);
    }
  }
  shape.closePath();
  const hole = new T.Path();
  hole.absarc(0, 0, inner, 0, tau, true);
  shape.holes.push(hole);
  add(
    metal,
    new T.ExtrudeGeometry(shape, {
      depth: 0.45,
      curveSegments: 20,
      bevelSize: 0.027,
      bevelThickness: 0.033,
      bevelSegments: 1,
    }).rotateX(-Math.PI / 2),
    0,
    -0.45,
  );
  rim(burnish, root - 0.045, 0.12, 0.063, 0.055);
  for (let i = 0; i < spokes; i++) {
    const t = (i * tau) / spokes;
    const length = inner - 0.24,
      mid = length / 2 + 0.33;
    const x = Math.sin(t) * mid,
      z = Math.cos(t) * mid;
    add(metal, new T.BoxGeometry(0.23, 0.25, length).rotateY(t), x, -0.15, z);
    add(burnish, new T.BoxGeometry(0.093, 0.061, length).rotateY(t), x, -0.019, z);
    add(
      blued,
      new T.CylinderGeometry(0.085, 0.085, 0.06, 10),
      Math.sin(t) * (root - 0.154),
      0.039,
      Math.cos(t) * (root - 0.154),
    );
  }
  rim(metal, 0.61, 0.57, 0.105, 0.36);
  rim(burnishedMetal(metal), 0.457, 0.13, 0.184, 0.247);
  add(blued, new T.CylinderGeometry(0.284, 0.28, 0.19, 24), 0, 0.153);
  add(jewel, new T.SphereGeometry(0.176, 16, 7).scale(1, 0.46, 1), 0, 0.247);
  return build();
}
function burnishedMetal(m: T.Material) {
  return m === brass ? platinum : brass;
}
function dial() {
  const canvas = document.createElement('canvas');
  canvas.width = 4096;
  canvas.height = 256;
  const ctx = canvas.getContext('2d')!;
  ctx.fillStyle = '#ffe3a2';
  for (let i = 0; i < 300; i++) {
    const major = i % 5 === 0;
    const x = ((i + 0.5) * 4096) / 300;
    ctx.fillRect(x - (major ? 2 : 1), 11, major ? 4 : 2, major ? 48 : 26);
  }
  ctx.font = 'bold 162px Georgia,serif';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillRect(0, 71, 4096, 3);
  ctx.fillRect(0, 244, 4096, 3);
  const hours = ['XII', 'I', 'II', 'III', 'IIII', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI'];
  hours.forEach((text, i) => {
    ctx.fillText(text, ((i + 0.5) * 4096) / 12, 167, 191);
    ctx.save();
    ctx.translate((i * 4096) / 12, 162);
    ctx.rotate(0.785);
    ctx.fillRect(-10, -10, 20, 20);
    ctx.restore();
  });
  const tex = new T.CanvasTexture(canvas);
  tex.colorSpace = T.SRGBColorSpace;
  tex.anisotropy = 4;
  const g = new T.PlaneGeometry(1, 1, 384, 1);
  const p = g.getAttribute('position');
  for (let i = 0; i < p.count; i++) {
    const uv = g.getAttribute('uv'),
      a = (uv.getX(i) - 1 / 24) * tau,
      r = 17.46 + 1.58 * uv.getY(i);
    p.setXYZ(i, Math.sin(a) * r, -0.303, -Math.cos(a) * r);
  }
  const m = new T.MeshBasicMaterial({ map: tex, transparent: true, depthWrite: false, side: T.DoubleSide });
  return new T.Mesh(g, m);
}

export function clockwork(driver: T.Group, plan: MovementPlan) {
  const group = new T.Group();
  const regulator = balance();
  const bearing = balanceMount(plan);
  regulator.group.position.set(bearing.x, 0, bearing.z);
  regulator.group.rotation.y = bearing.angle;
  group.add(regulator.group, dial());
  const spring = barrel(),
    transmission = bridge(),
    hands = register();
  function install(unit: T.Group, part: Spindle) {
    const mount = shaft(plan, part);
    unit.position.set(mount.x, 0, mount.z);
    group.add(unit);
  }
  install(spring.group, 'spring');
  install(transmission.group, 'gears');
  install(hands.group, 'dial');
  const input = shaft(plan, 'gears');
  const shafts = assembly();
  const wheels = plan.wheels.map(([degrees, teeth, spokes], index) => {
    const info = engagement(plan, degrees, teeth);
    const wheel = cog(teeth, info.radius, spokes, index % 3 === 1 ? platinum : brass);
    wheel.position.set(info.x, -0.32, info.z);
    group.add(wheel);
    shafts.add(blued, new T.CylinderGeometry(0.31, 0.62, 2.87, 24), info.x, -1.9, info.z);
    shafts.add(burnish, new T.CylinderGeometry(0.67, 0.81, 0.18, 32), info.x, -3.25, info.z);
    return { wheel, info };
  });
  // A recessed train of finer wheels is visible through the spoke openings.
  // A single instance buffer moves all finishes of the buried wheels.
  // They receive light through the spokes. Their shadows fall inside the case.
  const low: T.Matrix4[] = [];
  for (let i = 0; i < 12; i++) {
    const a = ((i + 0.1) * tau) / 12;
    const at = new T.Vector3(14.01 * Math.sin(a), -2.41, 14.01 * Math.cos(a));
    if (at.distanceTo(regulator.group.position) >= 6) low.push(new T.Matrix4().setPosition(at));
  }
  const transforms = new T.InstancedBufferAttribute(new Float32Array(16 * low.length), 16).setUsage(
    T.DynamicDrawUsage,
  );
  const turn = new T.Matrix4();
  function recess(angle: number) {
    low.forEach((base, i) =>
      turn
        .makeRotationY(angle * (i % 2 ? 1.8 : -1.8))
        .copyPosition(base)
        .toArray(transforms.array, i * 16),
    );
    transforms.needsUpdate = true;
  }
  recess(0);
  for (const mesh of cog(22, 2.88, 8, blued).children as T.Mesh[]) {
    const layer = new T.InstancedMesh(mesh.geometry, mesh.material, low.length);
    layer.instanceMatrix = transforms;
    layer.receiveShadow = true;
    group.add(layer);
  }
  shafts.rim(blued, 16.99, 0.73, -2.67, 0.38);
  shafts.rim(burnish, 16.88, 0.15, -2.57, 0.13);
  shafts.rim(brass, 11.23, 0.8, -2.6, 0.25);
  group.add(shafts.build());
  return {
    group,
    balance: regulator.group.position,
    update(seconds: number, minutes: number, wind: number, reserve: number, error = 0) {
      const angle = (seconds * tau) / plan.secondsPerTurn;
      driver.rotation.y = angle;
      spring.update(seconds, wind, reserve);
      transmission.update(input.rotation(angle));
      hands.update(minutes);
      for (const { wheel, info } of wheels) wheel.rotation.y = info.rotation(angle);
      recess(angle);
      regulator.update(seconds, error);
    },
  };
}
