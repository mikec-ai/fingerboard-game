import * as T from 'three';
import {
  type Foundry,
  type Cast,
  sin,
  cos,
  tau,
  step,
  hours,
  PI,
  brass,
  gild,
  copper,
  lapis,
  smoke,
  copies,
} from './workshop.ts';

const station = 5.62,
  axle = 2.73;
const chord = station * sin(step / 2),
  plane = station * cos(step / 2);
// A bell, an independent tongue and a fixed bearing in every bay.
function castBell(mill: Foundry) {
  const p = mill();
  p.turn(
    0xd18a43,
    [
      [0, -0.261],
      [0.23, -0.277],
      [0.267, -0.34],
      [0.302, -0.593],
      [0.374, -0.771],
      [0.492, -0.925],
      [0.556, -0.944],
      [0.603, -0.92],
      [0.604, -0.888],
      [0.552, -0.845],
      [0.465, -0.772],
      [0.384, -0.623],
      [0.339, -0.457],
      [0.328, -0.266],
      [0.293, -0.201],
      [0.254, -0.161],
      [0.092, -0.129],
      [0, -0.125],
    ],
    28,
  );
  for (const [r, y, g] of [
    [0.593, -0.922, 0.015],
    [0.526, -0.82, 0.014],
    [0.482, -0.779, 0.008],
    [0.338, -0.347, 0.012],
    [0.317, -0.23, 0.009],
  ])
    p.ring(gild, 0, y, 0, r, g, 20);
  for (let i = 0; i < 12; i++) {
    const a = (tau * i) / 12;
    p.add(
      gild,
      new T.OctahedronGeometry(0.047).scale(0.85, 1.94, 0.38).rotateX(-0.24).rotateY(a),
      0.361 * sin(a),
      -0.52,
      0.361 * cos(a),
    );
  }
  for (const side of [-1, 1]) p.add(brass, new T.TorusGeometry(0.078, 0.019, 5, 10), side * 0.077, -0.119, 0);
  p.bar(smoke, 0, 0, 0, 0.79, 0.113, 0.134);
  p.add(gild, new T.CylinderGeometry(0.08, 0.08, 0.24, 12).rotateX(PI / 2));
  return copies(p.finish('The thirteen swinging bells'));
}

function bellArch(p: Cast) {
  const x = chord,
    z = plane;
  p.turn(
    smoke,
    [
      [0.27, 0.015],
      [0.26, 0.16],
      [0.214, 0.258],
      [0.166, 0.328],
      [0.12, 0.47],
      [0.108, 2.387],
      [0.184, 2.568],
      [0.235, 2.645],
      [0.22, 2.77],
      [0.13, 2.88],
      [0.12, 4.14],
      [0.164, 4.25],
      [0.105, 4.419],
    ],
    14,
    x,
    z,
  );
  for (const y of [0.21, 0.395, 2.5, 2.627, 2.74, 4.233]) {
    const r = y === 0.21 || y === 2.627 || y === 2.74 ? 0.238 : 0.16;
    p.add(brass, new T.CylinderGeometry(r - 0.014, r, 0.047, 14), x, y, z);
  }
  for (let i = 0; i < 8; i++) {
    const a = (tau * i) / 8;
    p.bar(gild, x + 0.116 * sin(a), 1.42, z + 0.116 * cos(a), 0.022, 1.948, 0.016, a);
  }
  p.bar(brass, 0, axle + 0.144, z, 2 * chord, 0.065, 0.072);
  p.bar(smoke, 0, axle + 0.082, z + 0.117, 0.091, 0.244, 0.081);
  p.bar(gild, 0, axle + 0.109, z + 0.07, 0.029, 0.169, 0.039);
  p.add(brass, new T.CylinderGeometry(0.034, 0.034, 0.278, 12).rotateX(PI / 2), 0, axle, z + 0.05);
  // Graduated archivolts hold a star above each bell.
  for (const [r, thickness, color] of [
    [chord, 0.089, lapis],
    [chord + 0.098, 0.019, gild],
    [chord - 0.086, 0.026, brass],
  ]) {
    p.add(color, new T.TorusGeometry(r, thickness, 6, 22, PI), 0, axle, z);
  }
  p.stars(gild, 0, 3.466, z - 0.014, 0.261);
  p.add(brass, new T.TorusGeometry(0.274, 0.012, 5, 22), 0, 3.466, z);
  p.bar(brass, 0, 3.895, z, 0.026, 0.316, 0.028);
  // Rib springs from a full-height column into the overhead escapement.
  const curve = new T.CubicBezierCurve3(
    new T.Vector3(x, 4.21, z),
    new T.Vector3(x, 6.94, z),
    new T.Vector3(x * 0.52, 8.39, z * 0.52),
    new T.Vector3(x * 0.27, 8.51, z * 0.27),
  );
  p.add(brass, new T.TubeGeometry(curve, 18, 0.074, 6));
  p.add(gild, new T.TubeGeometry(curve, 18, 0.016, 5), 0, -0.089, -0.015);
  p.bar(smoke, 0, 0.41, z, chord * 2, 0.152, 0.21);
  p.bar(brass, 0, 0.49, z, chord * 2, 0.032, 0.223);
  for (let i = 1; i <= 9; i++) {
    p.bar(brass, (i / 5 - 1) * chord, 0.193, z, 0.039, 0.389, 0.047);
  }
}

function highWheel(mill: Foundry) {
  const p = mill();
  p.band(lapis, 1.83, 1.494, -0.076, 0.152, 40);
  p.ring(gild, 0, 0.078, 0, 1.76, 0.028, 32);
  p.ring(brass, 0, 0.078, 0, 1.526, 0.026, 32);
  for (let i = 0; i < 36; i++) {
    const a = (tau * i) / 36;
    p.bar(brass, 1.893 * sin(a), 0, 1.893 * cos(a), 0.163, 0.133, 0.18, a);
    if (i % 6 === 0) {
      p.bar(brass, 0.872 * sin(a), 0, 0.872 * cos(a), 0.138, 0.117, 1.312, a);
      p.bar(gild, 0.872 * sin(a), 0.062, 0.872 * cos(a), 0.027, 0.015, 1.312, a);
    }
  }
  p.add(copper, new T.CylinderGeometry(0.326, 0.346, 0.18, 16));
  p.add(gild, new T.CylinderGeometry(0.116, 0.166, 0.31, 16));
  return copies(p.finish('The far wheels'));
}

export function choir(scene: T.Scene, mill: Foundry, halo: T.Texture) {
  const arches = mill();
  bellArch(arches);
  const gallery = copies(arches.finish('Thirteen ribbed bays'));
  const bells = castBell(mill);
  const clapper = mill();
  clapper.add(smoke, new T.CylinderGeometry(0.031, 0.026, 0.81, 9), 0, -0.405, 0);
  clapper.add(gild, new T.SphereGeometry(0.102, 12, 8), 0, -0.788, 0);
  const tongues = copies(clapper.finish('The tongues'));
  const wheels = highWheel(mill);
  const lamps = mill('light');
  const fixed = mill();

  for (let i = 0; i < hours; i++) {
    const a = step * i,
      angle = a + PI + step / 2;
    const y = 2.25 + 0.83 * sin(2 * a);
    const x = 8.58 * sin(angle),
      z = 8.58 * cos(angle);
    fixed.bar(smoke, x, 2.49, z, 0.192, 5.9, 0.18, angle);
    fixed.bar(brass, x, 2.49, z, 0.045, 5.9, 0.192, angle);
    fixed.add(copper, new T.CylinderGeometry(0.094, 0.11, 0.64, 12).rotateX(PI / 2).rotateY(angle), x, y, z);
    fixed.add(
      gild,
      new T.TorusGeometry(0.246, 0.026, 5, 18).rotateY(angle),
      8.22 * sin(angle),
      y,
      8.22 * cos(angle),
    );
  }
  fixed.band(smoke, 8.87, 8.42, 5.21, 0.33, 78);
  fixed.ring(brass, 0, 5.223, 0, 8.42, 0.046, 78);
  fixed.band(lapis, 8.87, 8.42, -0.586, 0.33, 78);
  fixed.ring(brass, 0, -0.29, 0, 8.42, 0.046, 78);
  scene.add(fixed.finish('The thirteen wheel bearings'));
  const x = chord,
    z = plane;
  lamps.add(0xffb554, new T.CylinderGeometry(0.078, 0.078, 1.79, 12), x, 1.41, z - 0.049);
  const jewels = mill('light');
  jewels.add(0xffffff, new T.IcosahedronGeometry(0.079, 1), 0, 3.466, z - 0.052);
  const lights = copies(jewels.finish('Stars of the heard bells'));
  lamps.add(0x78edff, new T.OctahedronGeometry(0.079), x, 4.41, z - 0.021);
  const sockets = copies(lamps.finish('Altair lamps'));
  const bases: T.Matrix4[] = [];
  for (let i = 0; i < hours; i++) {
    const pose = new T.Matrix4().makeRotationY(step * i + PI);
    gallery.setMatrixAt(i, pose);
    sockets.setMatrixAt(i, pose);
    lights.setMatrixAt(i, pose);
    bases.push(pose);
  }
  // The luminous stars above the bays respond to the visitor. Their
  // halos are shallow quads clear of the physical metal under each arch.
  const glows = new T.InstancedMesh(
    new T.PlaneGeometry(2.2, 2.2),
    new T.MeshBasicMaterial({
      map: halo,
      transparent: true,
      depthWrite: false,
      blending: T.AdditiveBlending,
      side: T.DoubleSide,
    }),
    hours * 2,
  );
  glows.material.forceSinglePass = true;
  glows.name = 'Reflections of the struck notes';
  const feet = new T.InstancedMesh(
    new T.PlaneGeometry(2.65, 2.65),
    new T.MeshBasicMaterial({
      map: halo,
      transparent: true,
      depthWrite: false,
      blending: T.AdditiveBlending,
    }),
    hours,
  );
  const centers = Array.from({ length: hours }, () => new T.Vector3());
  const strikes = new Float64Array(hours).fill(-Infinity);
  let now = 0;
  let heard = 0;
  let completion = Infinity;
  const ice = new T.Color(0x53dcff);
  // A damped impulse leaves the current displacement continuous, even
  // when the visitor taps several times while the same bell rebounds.
  const displacement = new Float64Array(hours);
  const speed = new Float64Array(hours);
  const motion = (i: number, t: number) =>
    Math.exp(-0.91 * t) * (displacement[i] * cos(t * 6.84) + speed[i] * sin(t * 6.84));
  const amber = new T.Color(0xff9d38);
  const bellColor = new T.Color();
  const local = new T.Matrix4(),
    spin = new T.Matrix4(),
    then = new T.Matrix4();
  scene.add(gallery, bells, tongues, wheels, sockets, glows, feet, lights);
  for (let i = 0; i < hours; i++) {
    glows.setMatrixAt(i, local.copy(bases[i]).multiply(then.makeTranslation(0, 3.466, plane - 0.12)));
    glows.setMatrixAt(
      i + hours,
      local.copy(bases[i]).multiply(then.makeTranslation(chord, 1.41, plane - 0.16)),
    );
    glows.setColorAt(i + hours, bellColor.copy(amber).multiplyScalar(0.48));
    feet.setMatrixAt(
      i,
      local
        .copy(bases[i])
        .multiply(then.makeTranslation(chord, 0.019, plane - 0.48))
        .multiply(spin.makeRotationX(-PI / 2)),
    );
    feet.setColorAt(i, bellColor.copy(amber).multiplyScalar(0.62));
  }
  function update(t: number) {
    now = t;
    for (let i = 0; i < hours; i++) {
      const a = i * step;
      const beat = t * 2.2 + a * 3;
      const passage = 0.5 + 0.5 * cos(a - (t * tau) / 26);
      const amplitude = 0.091 + 0.42 * passage ** 8;
      const delta = t - strikes[i];
      const age = Number.isFinite(delta) ? Math.max(0, delta) : 100;
      const impulse = motion(i, age);
      const flash = Math.exp(-age * 1.76);
      const tilt = 0.73 * Math.tanh((amplitude * sin(beat) + impulse) / 0.73);
      const tint = Number.isFinite(delta) ? ice : amber;
      lights.setColorAt(i, tint);
      glows.setColorAt(i, bellColor.copy(tint).multiplyScalar(0.48 + passage ** 8 + flash * 4.5));
      bells.setColorAt(i, bellColor.setRGB(1 + flash * 4.8, 1 + flash * 2.9, 1 + flash * 1.63));
      local
        .copy(bases[i])
        .multiply(then.makeTranslation(0, axle, plane))
        .multiply(spin.makeRotationZ(tilt));
      bells.setMatrixAt(i, local);
      centers[i].set(0, -0.616, 0).applyMatrix4(local);
      local
        .multiply(then.makeTranslation(0, -0.232, 0))
        .multiply(
          spin.makeRotationZ(
            -0.64 * Math.tanh((0.91 * amplitude * sin(beat + 0.55) + 1.54 * impulse) / 0.64),
          ),
        );
      tongues.setMatrixAt(i, local);
      local
        .makeRotationY(a + PI + step / 2)
        .multiply(then.makeTranslation(0, 2.25 + 0.83 * sin(2 * a), 8.35));
      local
        .multiply(spin.makeRotationX(-PI / 2))
        .multiply(spin.makeRotationY(t * 0.092 * (i % 2 ? 1 : -1) + a));
      wheels.setMatrixAt(i, local);
    }
    for (const part of [bells, tongues, wheels]) part.instanceMatrix.needsUpdate = true;
    bells.instanceColor!.needsUpdate = true;
    glows.instanceColor!.needsUpdate = true;
    lights.instanceColor!.needsUpdate = true;
    return T.MathUtils.smoothstep(t - completion, 0, 2.1);
  }
  return {
    update,
    bells: centers,
    strike(index: number) {
      if (!Number.isInteger(index) || index < 0 || index >= hours) return;
      const last = strikes[index];
      if (!Number.isFinite(last) && ++heard === hours) completion = now;
      const elapsed = now - last;
      displacement[index] = Number.isFinite(last) ? motion(index, elapsed) : 0;
      speed[index] = displacement[index] > 0.08 ? -0.99 : 0.99;
      strikes[index] = now;
    },
  };
}
