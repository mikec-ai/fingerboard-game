import { heldLoad, hold } from './work.ts';
import { Bone, Group } from 'three';

export interface Person {
  x: number;
  z: number;
  walking: boolean;
  job: string;
  name?: string;
  activity?: string;
  destination?: string;
  yaw?: number;
  // Optional art direction for story figures and authored populations.
  costume?: { palette?: number; feminine?: boolean; skin?: number; hair?: number };
}

// Bind positions are in thousandths of one scene unit, with forward along +Z.
// The crowd shares a bone palette, so weighted seams can bend in a single draw.
export function rig(group: Group, palette: Bone[], index: number) {
  type Pivot = { node: Bone; id: number; x: number; y: number; z: number };
  function joint(name: string, parent: Pivot | undefined, x: number, y: number, z = 0) {
    const node = new Bone();
    node.name = name;
    node.position.set(x - (parent?.x ?? 0), y - (parent?.y ?? 0), z - (parent?.z ?? 0));
    (parent?.node ?? group).add(node);
    return { node, id: palette.push(node) - 1, x, y, z };
  }
  const root = joint('Pelvis', undefined, 0, 181);
  const chest = joint('Spine', root, 0, 214);
  const head = joint('Neck', chest, 0, 322, -3);
  const load = joint('Load', chest, 0, 0);
  const hem = joint('Skirt', root, 0, 200);
  const limbs = [-1, 1].map((side) => {
    const shoulder = joint('Shoulder', chest, side * 44, 298);
    const elbow = joint('Elbow', shoulder, side * 52, 232, -5);
    const hip = joint('Hip', root, side * 18, 184);
    const knee = joint('Knee', hip, side * 20, 101, 3);
    const ankle = joint('Ankle', knee, side * 22, 20);
    return { side, shoulder, elbow, hip, knee, ankle };
  });
  const scale = (0.95 + 0.026 * ((index * 7) % 5)) * 0.001;
  let lastX = NaN,
    lastZ = NaN,
    yaw = Math.sin(index * 3.57) * 1.4;
  let phase = index * 2.3,
    motion = 0;
  let skirted = false;
  // Project both leg segments onto the vertical. The bind pose puts a
  // knee 3 units forward of its hip and ankle and leaves a slight bend.
  const restBend = 0.055;
  function legHeight(flex: number) {
    return 164 * Math.cos(flex) - 6 * Math.sin(flex);
  }
  const standing = legHeight(restBend);
  function move(person: Person, time: number, dt: number) {
    const { x, z, walking } = person;
    const dx = x - lastX,
      dz = z - lastZ;
    if (person.yaw !== undefined) yaw = person.yaw;
    if (walking && dx * dx + dz * dz > 1e-12) {
      const delta = Math.atan2(dx, dz) - yaw;
      yaw += Math.atan2(Math.sin(delta), Math.cos(delta)) * (1 - Math.exp(-dt * 22));
      // Ground travel drives the stride. Bound the change at high time scales
      // to avoid strobing when an entire street passes between frames.
      phase += Math.min(((Math.hypot(dx, dz) / scale) * Math.PI) / 170, Math.PI * 0.68);
    }
    lastX = x;
    lastZ = z;
    motion += (Number(walking) - motion) * (1 - Math.exp(-dt * 17));
    const stride = Math.sin(phase) * motion;
    const swing = Math.cos(phase) * motion;
    const breath = Math.sin(time * 2.05 + index * 1.23);
    const rest = Math.sin(index * 3.5 + time * 0.72) * (1 - motion);
    const weightShift = Math.cos(index * 2.4) * 0.029 * (1 - motion);
    const goods = heldLoad(person);
    // Stagger work cycles across the group. Keep an upright carrying
    // posture while crossing the square. Ease into the knees to unload.
    const arc = 0.5 - 0.5 * Math.cos(time * 1.13 + index * 1.97);
    const lower = goods && !walking ? (1 - motion) * Math.pow(arc, 4) : 0;
    load.node.scale.setScalar(goods ? 1 : 0);
    load.node.position.set(0, -17 - 15 * lower + breath * 1.5, 72 + 2 * lower);
    load.node.rotation.set(-0.13 + 0.1 * lower, 0, 0.022 * breath);
    const crouch = (skirted ? 0.36 : 0.59) * lower;
    const amplitude = skirted ? 0.307 : 0.435;
    const drop = standing - Math.cos(amplitude * stride) * legHeight(crouch + restBend);
    root.node.scale.setScalar(scale);
    root.node.position.set(x, scale * (181 - drop), z);
    root.node.rotation.set(0, yaw + 0.079 * stride, weightShift - 0.032 * swing, 'YXZ');
    chest.node.rotation.set(
      0.017 + 0.082 * motion + 0.009 * breath + lower * 0.53,
      -0.168 * stride + 0.04 * rest,
      -weightShift + 0.028 * swing,
    );
    head.node.rotation.set(
      -0.027 - 0.04 * motion + 0.018 * breath + (goods ? 0.09 : 0) + 0.085 * lower,
      0.125 * stride + 0.21 * rest,
      weightShift * 0.38 - 0.02 * rest,
    );
    hem.node.rotation.set(
      -0.077 * lower - 0.019 * motion + 0.03 * Math.sin(phase * 2) * motion,
      0.08 * swing,
      0.019 * stride,
    );
    for (const { side, shoulder, elbow, hip, knee, ankle } of limbs) {
      const forward = side * stride;
      // A thigh swings forward as the opposite arm moves forward. Knee
      // flexion shortens the swinging leg, then the boot settles onto its sole.
      const lift = Math.max(0, side * swing);
      const bend = 2 * (restBend + crouch) + (skirted ? 0.58 : 0.78) * lift;
      const step = crouch + amplitude * forward + (skirted ? 0.25 : 0.38) * lift;
      hip.node.rotation.set(-step - restBend, 0, 0.022 * side);
      knee.node.rotation.x = bend;
      ankle.node.rotation.set(step + restBend - bend + 0.39 * lift, side * 0.085, -0.022 * side);
      if (goods) {
        hold(shoulder.node, elbow.node, side, skirted, load.node, goods);
        continue;
      }
      const raised =
        (1 - motion) * (0.13 + 0.11 * Math.cos(index + side * 2)) * Number(index % 3 === 1 || skirted);
      shoulder.node.rotation.set(
        0.075 + 0.3 * forward + 0.022 * rest - raised * 0.32,
        -0.17 * side,
        side * (0.008 + 0.02 * motion + 0.009 * breath),
      );

      elbow.node.rotation.set(
        -0.235 - raised - 0.12 * motion + 0.095 * forward,
        0,
        -side * (raised * 0.38 + 0.018),
      );
    }
  }
  return {
    root,
    chest,
    load,
    head,
    hem,
    limbs,
    move,
    set skirted(value: boolean) {
      skirted = value;
    },
    get yaw() {
      return yaw;
    },
  };
}
export type Rig = ReturnType<typeof rig>;
