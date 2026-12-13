import * as T from 'three';
import { Chime } from './chime.ts';
import type { MovementPlan } from '../world/movement.ts';
import { shaft } from '../world/instrument.ts';

// The islands have no masonry tower. A freestanding strike train sits
// above the rear bearing and shares the exact same action as the tower.
export function belfry(plan: MovementPlan, deck: number, brass: T.Material, steel: T.Material) {
  const axis = shaft(plan, 'chime');
  const mount = new T.Group();
  mount.name = 'Island belfry';
  mount.position.set(axis.x, -deck, axis.z);
  mount.rotation.y = axis.angle;
  function add(m: T.Material, g: T.BufferGeometry, x: number, y: number, z: number) {
    const part = new T.Mesh(g, m);
    part.position.set(x, y, z);
    mount.add(part);
    return part;
  }
  function column(m: T.Material, x: number, y: number, r: number, h: number, n = 24) {
    add(m, new T.CylinderGeometry(r, r, h, n), x, y, 0);
  }
  function rim(m: T.Material, y: number, r: number, gauge: number) {
    add(m, new T.TorusGeometry(r, gauge, 6, 60).rotateX(Math.PI / 2), 0, y, 0);
  }
  // A fixed socket around the rotating wheel's cap. Its cap ends at .008.
  column(steel, 0, 0.172, 0.55, 0.326, 32);
  column(brass, 0, 0.245, 0.81, 0.097, 40);
  column(brass, 0, 0.326, 1.62, 0.096, 56);
  column(steel, 0, 0.428, 1.697, 0.148, 56);
  column(brass, 0, 0.525, 1.745, 0.064, 56);
  column(steel, 0, 0.567, 1.654, 0.056, 56);
  rim(brass, 0.439, 1.696, 0.019);
  rim(brass, 0.595, 1.58, 0.016);
  rim(brass, 0.595, 1.42, 0.013);
  for (let i = 0; i < 60; i++) {
    const a = (2 * Math.PI * i) / 60;
    add(
      brass,
      new T.BoxGeometry(i % 5 ? 0.015 : 0.043, 0.011, i % 5 ? 0.062 : 0.121),
      1.502 * Math.sin(a),
      0.596,
      1.502 * Math.cos(a),
    ).rotation.y = a;
  }
  for (const side of [-1, 1]) {
    const x = side * 1.31;
    const profile = [
      [0.188, 0.596],
      [0.188, 0.671],
      [0.161, 0.7],
      [0.152, 0.769],
      [0.104, 0.845],
      [0.089, 0.92],
      [0.075, 1.913],
      [0.135, 2.025],
      [0.14, 2.229],
      [0.1, 2.282],
      [0.01, 2.286],
    ];
    add(
      brass,
      new T.LatheGeometry(
        profile.map(([r, h]) => new T.Vector2(r, h)),
        18,
      ),
      x,
      0,
      0,
    );
    for (const y of [0.702, 0.79, 1.982, 2.177]) {
      column(steel, x, y, y > 2 ? 0.147 : 0.161, 0.033, 18);
    }
    for (let i = 0; i < 8; i++) {
      const a = (i * Math.PI) / 4;
      add(
        steel,
        new T.CylinderGeometry(0.012, 0.016, 0.96, 5),
        x + 0.081 * Math.sin(a),
        1.415,
        0.081 * Math.cos(a),
      );
    }
    add(brass, new T.SphereGeometry(0.118, 16, 10), x, 2.323, 0);
    add(steel, new T.CylinderGeometry(0.091, 0.091, 0.086, 18).rotateX(Math.PI / 2), x, 2.114, 0.144);
    add(brass, new T.CylinderGeometry(0.061, 0.061, 0.029, 14).rotateX(Math.PI / 2), x, 2.114, 0.194);
    add(steel, new T.BoxGeometry(0.104, 0.013, 0.009), x, 2.114, 0.21).rotation.z = side * 0.77;
  }
  add(steel, new T.BoxGeometry(2.61, 0.142, 0.17), 0, 2.14, -0.045);
  add(brass, new T.BoxGeometry(2.653, 0.027, 0.216), 0, 2.223, -0.045);
  // Twin curved mouldings enclose a sunburst above the suspension.
  for (const [radius, thickness] of [
    [1.22, 0.034],
    [1.08, 0.022],
  ]) {
    const bow = add(brass, new T.TorusGeometry(radius, thickness, 7, 36, Math.PI), 0, 2.24, 0);
    bow.scale.y = 0.32;
  }
  for (let i = 1; i <= 11; i++) {
    const a = (i * Math.PI) / 12;
    add(brass, new T.OctahedronGeometry(0.041), 1.13 * Math.cos(a), 2.24 + 0.368 * Math.sin(a), 0);
  }
  add(brass, new T.CylinderGeometry(0.27, 0.27, 0.094, 32).rotateX(Math.PI / 2), 0, 2.45, 0.055);
  add(steel, new T.CylinderGeometry(0.232, 0.232, 0.052, 32).rotateX(Math.PI / 2), 0, 2.45, 0.113);
  for (let i = 0; i < 8; i++) {
    const a = (Math.PI * i) / 8;
    add(
      brass,
      new T.OctahedronGeometry(1).scale(0.027, i % 2 ? 0.133 : 0.207, 0.02),
      0,
      2.45,
      0.146,
    ).rotation.z = a;
  }
  add(brass, new T.SphereGeometry(0.059, 12, 8), 0, 2.45, 0.147);
  // The shared rig uses the tower's coordinate system. Locate its two
  // rope ends on the plinth and fit each with a guide into the socket.
  const scale = 2.36;
  const movement = new Chime();
  movement.scale.setScalar(scale);
  movement.position.y = 0.588 - 3.727 * scale;
  for (const x of [-0.446, -0.285]) {
    add(brass, new T.CylinderGeometry(0.056, 0.072, 0.046, 12), x * scale, 0.615, 0.061 * scale);
    add(steel, new T.CylinderGeometry(0.033, 0.033, 0.017, 12), x * scale, 0.64, 0.061 * scale);
  }
  mount.add(movement);
  return mount;
}
