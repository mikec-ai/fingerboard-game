import * as T from 'three';
import { orbitPosition, type Pose } from '../camera/orbit.ts';
import { shaft } from '../world/instrument.ts';
import type { MovementPlan } from '../world/movement.ts';
import { ease, score } from './score.ts';

const { lerp } = T.MathUtils;
const frame = (x: number, y: number, z: number, yaw: number, tilt: number, distance: number): Pose => ({
  center: new T.Vector3(x, y, z),
  yaw,
  tilt,
  distance,
});
export const stone = new T.Vector3(0.38, 0.84, 0);
export function workshop(aspect: number) {
  const portrait = 1 - ease(aspect, 0.52, 1.18);
  return frame(-0.045 * portrait, 0.95, 0, 0.234, 0.21, 4.5 / Math.min(1, aspect * 1.19));
}

// The bridge and its much smaller world share the red center of a match
// cut. The lens never needs the two scales in the same depth buffer.
export function shot(plan: MovementPlan, aspect: number, t: number): Pose {
  const portrait = 1 - ease(aspect, 0.56, 1.22);
  const fit = Math.min(1, aspect * 1.02);
  if (t < score.dive) {
    const axle = shaft(plan, 'gears');
    const pan = ease(t, 0, 3.43),
      approach = ease(t, 0.72, 3.75),
      enter = ease(t, 3.45, score.dive);
    const sweep = ease(t, 0, score.dive);
    // Move quickly through the long distances. Spend the last second
    // over the engraved bridge instead of rushing past the wheel train.
    const from = 82 / Math.min(1.05, aspect * 0.94);
    const distance = lerp(lerp(from, 7.8 / fit, approach), 0.4, enter);
    return frame(
      axle.x * pan,
      lerp(-2.75, 0.7, pan),
      axle.z * pan,
      lerp(0.045, 0.99, sweep),
      lerp(0.51 + 0.3 * portrait, 1.15, pan),
      distance,
    );
  }
  if (t < score.town) {
    const open = ease(t, score.dive, 7.35),
      inspect = ease(t, 7.3, 9.2),
      back = ease(t, 9.25, 11.4);
    const target = workshop(aspect);
    const weight = open * (1 - 0.42 * (inspect - back) * (1 - portrait));
    return frame(
      lerp(0.38, target.center.x, weight),
      lerp(0.855, 0.9, weight),
      0,
      lerp(-0.135, 0.43, ease(t, 5.2, 11.45)),
      lerp(0.51, 0.18, open) + 0.1 * inspect,
      lerp(0.96 / fit, target.distance, open) - 0.6 * inspect * (1 - portrait) + 0.96 * back,
    );
  }
  // Reappear at the same shaft and leave a beat for the flash to
  // travel to the first lamp before revealing the rest of the square.
  const axle = shaft(plan, 'gears');
  const sweep = ease(t, score.town + 0.12, score.town + 1.89);
  const out = ease(t, score.town, score.end);
  const weight = 0.78 * sweep + 0.22 * out;
  return frame(
    axle.x * (1 - weight),
    0.77 - 0.53 * out,
    axle.z * (1 - weight),
    lerp(0.96, 0.38, sweep) - 0.2 * out,
    lerp(0.95, 0.33, sweep) + (0.29 + 0.17 * portrait) * out,
    (8 + 15 * sweep + 19 * out) / fit,
  );
}

export function setCamera(camera: T.PerspectiveCamera, pose: Pose, inside: boolean) {
  if (camera.view?.enabled) camera.clearViewOffset();
  orbitPosition(pose, camera.position);
  camera.near = Math.max(inside ? 0.015 : 0.025, pose.distance * 0.018);
  camera.far = pose.distance + (inside ? 26 : 95);
  camera.focus = pose.distance;
  camera.lookAt(pose.center);
  camera.updateProjectionMatrix();
  camera.updateMatrixWorld();
}
