import * as T from 'three';
import type { BuildingPlan } from '../world/blueprint.ts';
import type { Stop } from './journey.ts';
import { distance, type Floor, type Location } from './floor.ts';
import { deck, spans, halfWidth } from './path.ts';

type Pick = { point: Location; stop?: Stop; door?: boolean };

// Pick the whole width of the grating, including gaps between treads.
// The walking surface is deliberately narrower to keep eyes inside the rail.
function bridgeHit(ray: T.Ray, limit: number) {
  let result: Location | undefined;
  const { origin: p, direction: d } = ray;
  for (const [a, b] of spans) {
    const [x, y, z] = deck[a],
      [u, v, w] = deck[b];
    const dx = u - x,
      dz = w - z,
      rise = v - y,
      length2 = dx * dx + dz * dz;
    const start = ((p.x - x) * dx + (p.z - z) * dz) / length2;
    const rate = (d.x * dx + d.z * dz) / length2;
    const slope = d.y - rise * rate;
    if (slope >= -1e-6) continue;
    const t = (y + rise * start - p.y) / slope;
    const along = start + rate * t;
    if (t < 0 || t > limit || along < -0.09 || along > 1.09) continue;
    const fraction = T.MathUtils.clamp(along, 0, 1);
    const center = { x: x + dx * fraction, z: z + dz * fraction };
    if (distance(center, ray.at(t, new T.Vector3())) > halfWidth + 0.01) continue;
    limit = t;
    result = center;
  }
  return result;
}

function stone(ray: T.Ray, floor: Floor): Pick | undefined {
  if (ray.direction.y >= 0) return;
  const hit = ray.at(-ray.origin.y / ray.direction.y, new T.Vector3());
  if (floor.level(hit) === 0) return { point: hit };
}

// Static batches are raycast once on tap. A loaf or a roof must occlude
// the floor behind it even if that floor is reachable by another route.
export function pick(
  ray: T.Raycaster,
  floor: Floor,
  scenery: T.Object3D,
  street?: {
    stops: Stop[];
    buildings: readonly BuildingPlan[];
    bridge: T.Group;
    meet?: (ray: T.Ray, depth: number) => boolean;
  },
): Pick | undefined {
  const surface = ray
    .intersectObject(scenery)
    .find(({ object }) => object.visible && object instanceof T.Mesh && !object.material.transparent);
  if (!street) {
    if (surface && surface.point.y > 0.17) return;
    return stone(ray.ray, floor);
  }
  const { stops, buildings, bridge } = street;
  const hardware = ray.intersectObject(bridge)[0];
  const limit = surface?.distance ?? Infinity;
  if (street.meet?.(ray.ray, Math.min(limit, hardware?.distance ?? Infinity))) return;
  const path = bridgeHit(ray.ray, limit);
  if (hardware && hardware.distance < limit) {
    const hit = hardware.point;
    for (const stop of stops) {
      if (!deck[stop.id] || stop.id === 'junction') continue;
      if (distance(hit, stop) < 0.99 && hit.y > deck[stop.id][1] + 0.55) return { point: stop, stop };
    }
    if (!path && hit.y > 0.18) return;
  }
  if (path) return { point: path };
  if (surface && surface.point.y > 0.14) {
    const hit = surface.point;
    const landmark = (id: string): Pick => {
      const stop = stops.find((s) => s.id === id)!;
      return {
        point: stop,
        stop,
        door: distance(hit, stop.aim) < (stop.door ? 0.33 : 0.67) && hit.y < (stop.door ? 0.86 : 1.85),
      };
    };
    if (Math.abs(hit.x) < 1.07 && Math.abs(hit.z + 1.89) < 1.07) return landmark('square');
    for (const {
      id,
      pose: [x, z, a],
      scale,
    } of buildings) {
      const dx = hit.x - x,
        dz = hit.z - z;
      const side = dx * Math.cos(a) - dz * Math.sin(a),
        front = dz * Math.cos(a) + dx * Math.sin(a);
      if (Math.abs(side) < 0.77 * scale && Math.abs(front) < 0.75 * scale && stops.some((s) => s.id === id))
        return landmark(id);
    }
    return;
  }
  if (!surface) {
    let best = Infinity,
      station: Stop | undefined;
    for (const stop of stops) {
      if (!deck[stop.id] || stop.id === 'junction') continue;
      const center = new T.Vector3(stop.aim.x, 0.32, stop.aim.z);
      const d = ray.ray.origin.distanceTo(center);
      if (d < 5.5 && d < best && ray.ray.distanceToPoint(center) < 1.15) {
        best = d;
        station = stop;
      }
    }
    if (station) return { point: station, stop: station, door: true };
  }
  return stone(ray.ray, floor);
}
