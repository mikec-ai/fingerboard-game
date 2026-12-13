import type { Department, Tool } from '../world/duties.ts';
import { business } from './business.ts';
import { heldLoad, hold, present } from './work.ts';
import { Bone, Group } from 'three';

export interface Person {
  x: number;
  z: number;
  walking: boolean;
  job: string;
  name?: string;
  tool?: Tool;
  section?: Department;
  carrying?: boolean;
  activity?: string;
  destination?: string;
  yaw?: number;
  // Optional art direction for story figures and authored populations.
  costume?: { palette?: number; longCoat?: boolean };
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
  const hem = joint('Coat tails', root, 0, 200);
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
  let phase = (index * 0.37) % 1,
    motion = 0;
  let longCoat = false;
  // Project both leg segments onto the vertical. The bind pose puts a
  // knee 3 units forward of its hip and ankle and leaves a slight bend.
  const restBend = 0.055;
  function legHeight(flex: number) {
    return 164 * Math.cos(flex) - 6 * Math.sin(flex);
  }
  const standing = legHeight(restBend);
  const femur = Math.hypot(83, 3),
    shin = Math.hypot(81, 3);
  const thighOffset = Math.atan2(3, 83),
    calfOffset = Math.atan2(3, 81);
  function move(person: Person, time: number, dt: number) {
    const { x, z, walking } = person;
    const dx = x - lastX,
      dz = z - lastZ;
    const distance = Number.isFinite(lastX) ? Math.hypot(dx, dz) : 0;
    const speed = dt > 0 ? distance / dt : 0;
    const locomotion = speed > 0.004;
    // Lengths in bind units. A foot advances one full stride per cycle.
    // Shorter strides keep the knees below the drape of a long coat.
    const length = longCoat ? 253 : 298;
    const targetYaw = locomotion ? Math.atan2(dx, dz) : person.yaw;
    if (targetYaw !== undefined) {
      if (!Number.isFinite(lastX)) yaw = targetYaw;
      else {
        const delta = targetYaw - yaw;
        yaw += Math.atan2(Math.sin(delta), Math.cos(delta)) * (1 - Math.exp(-dt * (locomotion ? 22 : 6)));
      }
    }
    if (locomotion) phase = (phase + Math.min(distance / (length * scale), 0.34)) % 1;
    lastX = x;
    lastZ = z;
    motion += (Math.min(1, speed / 0.11) - motion) * (1 - Math.exp(-dt * 21));
    const stride = Math.cos(phase * Math.PI * 2) * motion;
    const swing = Math.sin(phase * Math.PI * 2) * motion;
    const breath = Math.sin(time * 2.05 + index * 1.23);
    const rest = Math.sin(index * 3.5 + time * 0.72) * (1 - motion);
    const weightShift = Math.cos(index * 2.4) * 0.029 * (1 - motion);
    const goods = heldLoad(person);
    // Keep the worker's glance and weight shift while their forearms are
    // occupied. Reduce the upper-body amplitude under a load.
    const task = !walking ? business(person, time, index) : undefined;
    const restBlend = 1 - motion;
    const attention = restBlend * (goods ? 0.46 : 1);
    const bow = (task?.bow ?? 0) * attention;
    const turn = (task?.turn ?? 0) * attention;
    const lean = (task?.lean ?? 0) * attention;
    const nod = (task?.nod ?? 0) * attention;
    const look = (task?.look ?? 0) * attention;
    const lower = present(load.node, goods, time, index, walking ? 0 : restBlend, breath);
    const inspect = goods ? Math.max(0, load.node.position.y + 17) / 24 : 0;
    const crouch = (longCoat ? 0.36 : 0.59) * lower;
    // The pelvis drops into double support and rises over the planted
    // foot. Reserve a few degrees of knee bend even at full extension.
    const rise = (longCoat ? 10 : 13) + (longCoat ? 5 : 7) * Math.cos(phase * 4 * Math.PI);
    const drop = standing - legHeight(crouch + restBend) + rise * motion;
    root.node.scale.setScalar(scale);
    root.node.position.set(x, scale * (181 - drop), z);
    root.node.rotation.set(0, yaw, weightShift, 'YXZ');
    chest.node.rotation.set(
      0.025 + 0.065 * motion + 0.014 * breath + lower * 0.53 + bow,
      -0.118 * stride + 0.073 * rest + turn,
      -weightShift + 0.045 * swing + lean,
    );
    head.node.rotation.set(
      -0.027 - 0.04 * motion + 0.018 * breath + (goods ? 0.09 : 0) + 0.085 * lower + nod + 0.19 * inspect,
      0.085 * stride + 0.21 * rest + look,
      weightShift * 0.38 - 0.02 * rest,
    );
    hem.node.position.z = 7 * motion;
    hem.node.rotation.set(
      -0.077 * lower - 0.019 * motion + 0.03 * Math.sin(phase * Math.PI * 4) * motion,
      0.08 * swing,
      0.019 * stride,
    );
    for (const { side, shoulder, elbow, hip, knee, ankle } of limbs) {
      const forward = side * stride;
      // In stance, subtract world travel exactly. In swing, a smooth
      // polynomial returns the boot with matching velocity at both ends.
      const cycle = (phase + (side < 0 ? 0.5 : 0)) % 1;
      const t = Math.max(0, 2 * cycle - 1);
      const lift = Math.sin(t * Math.PI) ** 2 * motion;
      const reach = length * (0.25 - cycle + t * t * (3 - 2 * t)) * motion;
      const toe = 0.39 * lift * (1.6 - 2 * t);
      const vertical = 163.4 - drop + 0.6 * motion - (longCoat ? 18 : 23) * lift;
      // Solve both leg segments in the sagittal plane. Bind offsets
      // place the knees slightly forward of the hips and ankles.
      const extension = Math.min(femur + shin - 0.1, Math.hypot(vertical, reach));
      const thigh =
        Math.atan2(reach, vertical) +
        Math.acos((femur * femur + extension * extension - shin * shin) / (2 * femur * extension));
      const flexion = Math.acos((extension * extension - femur * femur - shin * shin) / (2 * femur * shin));
      const step = thigh - thighOffset;
      const bend = flexion - thighOffset - calfOffset;
      hip.node.rotation.set(-step, 0, 0.022 * side);
      knee.node.rotation.x = bend;
      ankle.node.rotation.set(step - bend + toe, side * 0.085, -0.022 * side);
      if (goods) {
        hold(shoulder.node, elbow.node, side, longCoat, load.node, goods);
        continue;
      }
      const reachArm = (task ? (side > 0 ? task.reach : task.otherReach) : 0) * restBlend;
      const bendArm = (task ? (side > 0 ? task.bend : task.otherBend) : 0) * restBlend;
      const raised =
        (1 - motion) * (0.13 + 0.11 * Math.cos(index + side * 2)) * Number(index % 3 === 1 || longCoat);
      shoulder.node.rotation.set(
        0.086 + 0.34 * forward + 0.038 * rest - raised * 0.32 - reachArm,
        (-0.18 - 0.19 * bendArm) * side,
        side * (0.008 + 0.02 * motion + 0.009 * breath),
      );

      elbow.node.rotation.set(
        -0.265 - raised - 0.16 * motion + 0.13 * forward - bendArm,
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
    set longCoat(value: boolean) {
      longCoat = value;
    },
    get yaw() {
      return yaw;
    },
  };
}
export type Rig = ReturnType<typeof rig>;
