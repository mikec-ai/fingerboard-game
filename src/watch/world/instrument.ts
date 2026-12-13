import { engagement, type MovementPlan } from './movement.ts';
import type { Lookout } from './blueprint.ts';
import { sections, type Department } from './duties.ts';

// The mount, camera and pick target use one spindle. Moving a part to
// another wheel moves every watch and its tour with it.
const positions = {
  spring: {
    angle: 22,
    y: 0.42,
    radius: 2.69,
    label: 'Mainspring',
    description: 'Wind the steel ribbon to store energy.',
    yaw: 0.39,
    elevation: 1.09,
    distance: 11.4,
  },
  gears: {
    angle: 52,
    y: 0.48,
    radius: 2.1,
    label: 'Wheel train',
    description: 'Small gears turn faster than the wheels driving them.',
    yaw: 0.82,
    elevation: 1.04,
    distance: 8.6,
  },
  dial: {
    angle: 311,
    y: 0.41,
    radius: 2.69,
    label: 'Time dial',
    description: 'Twelve minute-hand turns make one hour-hand turn.',
    yaw: 0.07,
    elevation: 1.2,
    distance: 11.65,
  },
  chime: {
    angle: 184,
    y: 1.47,
    radius: 2.1,
    label: 'Island bell',
    description: 'The hammer tests the bell once a minute. Three strokes mark the quarter hour.',
    yaw: 0.127,
    elevation: 0.237,
    distance: 8.55,
  },
} satisfies Record<
  Exclude<Department, 'balance'>,
  { angle: number; y: number; radius: number } & Pick<
    Lookout,
    'label' | 'description' | 'yaw' | 'elevation' | 'distance'
  >
>;
export type Spindle = keyof typeof positions;
export function shaft(plan: MovementPlan, part: Spindle) {
  const axle = plan.wheels.find((w) => w[0] === positions[part].angle);
  if (!axle) throw Error('No shaft for ' + part);
  return engagement(plan, axle[0], axle[1]);
}
export function balanceMount(plan: MovementPlan) {
  const angle = (plan.balanceAngle * Math.PI) / 180;
  return { x: 13.91 * Math.sin(angle), z: 13.91 * Math.cos(angle), angle };
}
const chime: Lookout = {
  id: 'chime',
  label: 'Hour bell',
  description: 'The hammer falls and the bronze bell swings.',
  target: [0.045, 4.56, -1.7],
  yaw: 0.31,
  elevation: 0.045,
  distance: 3.9,
};
function mounted(plan: MovementPlan, id: Spindle): Lookout {
  const { x, z, angle } = shaft(plan, id);
  const { label, description, distance, y, yaw, elevation, radius } = positions[id];
  return {
    id,
    label,
    description,
    distance,
    target: [x, y, z],
    yaw: id === 'chime' ? angle + yaw : yaw,
    elevation,
    pickRadius: radius,
  };
}
export function mechanicalViews(plan: MovementPlan, bell: 'tower' | 'island' = 'tower'): Lookout[] {
  const { x, z } = balanceMount(plan);
  return [
    mounted(plan, 'spring'),
    mounted(plan, 'gears'),
    {
      id: 'balance',
      label: 'Escapement',
      description: 'Each swing lets one tooth escape.',
      target: [x, -0.46, z],
      distance: 12.8,
      yaw: -0.11,
      elevation: 1.12,
      pickRadius: 2.69,
    },
    mounted(plan, 'dial'),
    bell === 'island' ? mounted(plan, 'chime') : chime,
  ];
}
export function instrument(id?: string): id is Department {
  return sections.some((part) => part === id);
}
