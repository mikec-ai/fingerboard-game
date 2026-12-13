import * as T from 'three';
import { mask } from './keeper/mask.ts';
import { jacket, boots } from './keeper/costume.ts';
import { arm, steadyHand, stylus, serviceWrist } from './keeper/arms.ts';
import { materials, vec, sin, cos } from './keeper/joinery.ts';

// The setter works in watch coordinates. The tip drives the pose, then
// each elbow solves back from its hand to the actual moving shoulder.
export function keeper() {
  const group = new T.Group();
  group.name = 'The jewel setter';
  const kit = materials(),
    base = boots(kit),
    trunk = jacket(kit),
    face = mask(kit);
  const left = arm(kit, -1),
    right = arm(kit, 1),
    key = steadyHand(kit),
    tool = stylus(kit);
  group.add(base, trunk, face.group, key, tool, left.upper, left.lower, right.upper, right.lower);
  const foot = vec([-0.82, 0, -0.06]);
  base.position.copy(foot);
  base.rotation.y = 1.13;
  trunk.position.copy(foot).setY(0.842);
  trunk.rotation.order = face.group.rotation.order = 'YXZ';
  const shoulder = new T.Vector3(),
    wrist = new T.Vector3(),
    grip = vec(serviceWrist);
  function update(time: number, press: number, impulse: number) {
    const rest = 1 - press;
    const breath = sin(time * 1.39) * 0.005;
    const scan = sin(time * 0.87) * rest;
    trunk.rotation.set(0.192 + 0.252 * press + breath, 1.13 + 0.018 * scan, 0.01 * cos(time * 0.85));
    trunk.updateMatrix();
    face.group.position.set(0, 0.753, 0.025).applyMatrix4(trunk.matrix);
    face.group.rotation.set(
      0.453 + 0.185 * press + breath * 3 - 0.074 * impulse,
      1.097 + 0.094 * scan + 0.217 * press,
      -0.059 - 0.065 * scan,
    );
    face.glass.emissiveIntensity = 0.5 + 0.3 * press + 2.4 * impulse;
    face.glow.color.setRGB(1.2 + impulse * 3, 2.8 + impulse * 3, 2.1 + impulse * 3);
    tool.position.set(
      0.38 - 0.132 * rest + scan * 0.016,
      0.94 + rest * (0.17 + 0.011 * sin(time * 1.84)),
      0.017 * scan,
    );
    tool.rotation.set(0.054 * scan, 0.037 * scan + 0.052 * impulse, 0.072 * rest);
    wrist.copy(grip).applyQuaternion(tool.quaternion).add(tool.position);
    right.reach(shoulder.set(0.194, 0.449, 0.023).applyMatrix4(trunk.matrix), wrist);
    key.position.set(-0.395 + 0.044 * press, 1.025 + breath * 2 - 0.054 * press, 0.254 + 0.016 * scan);
    key.rotation.set(0.16 + 0.052 * scan, 0.18 + 0.09 * scan, -0.27 + 0.05 * impulse);
    left.reach(shoulder.set(-0.194, 0.449, 0.023).applyMatrix4(trunk.matrix), key.position);
  }
  update(0, 0, 0);
  return { group, update };
}
