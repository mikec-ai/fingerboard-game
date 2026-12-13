import * as T from 'three';
import type { Pinch, Pixel } from './gestures.ts';

const clamp = T.MathUtils.clamp;
export type Pose = { center: T.Vector3; yaw: number; tilt: number; distance: number };
export function copyPose(view: Pose): Pose {
  return { ...view, center: view.center.clone() };
}
export function nearestTurn(from: number, to: number) {
  return from + Math.atan2(Math.sin(to - from), Math.cos(to - from));
}
export function orbitPosition(view: Pose, position: T.Vector3) {
  return position.setFromSphericalCoords(view.distance, Math.PI / 2 - view.tilt, view.yaw).add(view.center);
}
export function approach(view: Pose, goal: Pose, blend: number) {
  view.center.lerp(goal.center, blend);
  view.yaw += (goal.yaw - view.yaw) * blend;
  view.tilt += (goal.tilt - view.tilt) * blend;
  view.distance += (goal.distance - view.distance) * blend;
}

// Each pinch uses one initial pose, one surface point, and absolute screen
// coordinates. Event ordering, unequal finger speeds and missed frames must
// not accumulate translation or zoom errors.
export function grip(pose: Pose, at: Pinch, anchor: T.Vector3, camera: T.PerspectiveCamera, height: number) {
  const initial = copyPose(pose);
  const right = new T.Vector3().setFromMatrixColumn(camera.matrixWorld, 0);
  const up = new T.Vector3().setFromMatrixColumn(camera.matrixWorld, 1);
  const depth = -anchor.clone().applyMatrix4(camera.matrixWorldInverse).z;
  const pitch = (2 * depth * Math.tan(T.MathUtils.degToRad(camera.fov / 2))) / height;
  return (view: Pose, now: Pinch, min: number, max: number, locked = false) => {
    view.distance = clamp((initial.distance * at.span) / now.span, min, Math.max(max, initial.distance));
    if (locked) return;
    const ratio = view.distance / initial.distance;
    view.center
      .copy(initial.center)
      .lerp(anchor, 1 - ratio)
      .addScaledVector(right, (at.x - now.x) * pitch * ratio)
      .addScaledVector(up, (now.y - at.y) * pitch * ratio);
  };
}

export function surfacePoint(ray: T.Ray, view: Pose, camera: T.PerspectiveCamera, hit?: T.Vector3) {
  // A ray grazing the horizon must not transfer its enormous depth to a
  // pinch. Use the focal plane outside the watch or over empty sky.
  const ground = ray.intersectPlane(new T.Plane(new T.Vector3(0, 1, 0), 0), new T.Vector3());
  if (hit) return hit;
  if (ground && ground.length() <= 20.6) return ground;
  const forward = camera.getWorldDirection(new T.Vector3());
  return ray.at(view.distance / forward.dot(ray.direction), new T.Vector3());
}

export function confine(view: Pose, room?: { width: number; depth: number }) {
  const c = view.center;
  const limit = room ? Math.max(room.width, room.depth) * 0.52 : 19.6;
  const r = Math.hypot(c.x, c.z);
  if (r > limit) {
    c.x *= limit / r;
    c.z *= limit / r;
  }
  // In the overview the focus is intentionally below the face plate.
  // Bring it above ground as the camera comes down to street height.
  const floor = room ? 0.09 : r > 10 ? -1.65 : 0.08;
  c.y = clamp(
    c.y,
    floor - Math.min(6, 0.1 * view.distance) * T.MathUtils.smoothstep(view.distance, 3, 10),
    room ? 3.3 : 7.1,
  );
}

export function pixelRay(ray: T.Raycaster, point: Pixel, camera: T.PerspectiveCamera) {
  ray.setFromCamera(new T.Vector2((point.x / innerWidth) * 2 - 1, 1 - (point.y / innerHeight) * 2), camera);
  return ray.ray;
}
