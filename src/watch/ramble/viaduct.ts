import * as T from 'three';
import { deck, spans } from './path.ts';
import { fittings, gilt, bronze, teal, iron, ivory, type Kit } from './viaduct/fittings.ts';
import { signs, lookouts } from './viaduct/signs.ts';

const half = 0.42;
const point = (id: string) => new T.Vector3(...deck[id]);
const heading = (a: string, b: string) => point(b).sub(point(a)).setY(0).normalize();
const side = (v: T.Vector3) => new T.Vector3(-v.z, 0, v.x);
const links = (id: string) => spans.flatMap(([a, b]) => (a === id ? [b] : b === id ? [a] : []));

// Carry the whole cross-section through each bend. Adjacent spans share
// the same miter, including its height, so the grating has no wedge gaps.
function joint(a: string, b: string) {
  const dir = heading(a, b),
    neighbors = links(a),
    origin = point(a);
  let normal = side(dir);
  if (neighbors.length === 2) {
    const incoming = heading(
      neighbors.find((n) => n !== b)!,
      a,
    );
    normal.add(side(incoming)).divideScalar(1 + incoming.dot(dir));
  } else if (neighbors.length > 2) {
    origin.lerp(point(b), 0.57 / Math.hypot(deck[b][0] - origin.x, deck[b][2] - origin.z));
  }
  return { origin, normal };
}

function walk(kit: Kit, a: string, b: string) {
  const start = joint(a, b),
    end = joint(b, a);
  const length = start.origin.distanceTo(end.origin);
  end.normal.negate();
  function at(t: number, l: number, h = 0) {
    const p = start.origin.clone().lerp(end.origin, t);
    p.addScaledVector(start.normal.clone().lerp(end.normal, t), l);
    p.y += h;
    return p;
  }
  // Extrude in deck coordinates. The height of the inlaid spine is exactly
  // the interpolated walking height, including the descending approach.
  function strip(color: number, t0: number, t1: number, l: number, w: number, y: number, h: number) {
    const shape = new T.BoxGeometry();
    const pos = shape.attributes.position;
    for (let i = 0; i < pos.count; i++) {
      const p = at(pos.getX(i) < 0 ? t0 : t1, l + w * pos.getZ(i), y + h * pos.getY(i));
      pos.setXYZ(i, p.x, p.y, p.z);
    }
    shape.computeVertexNormals();
    kit.add(color, shape);
  }

  strip(iron, 0, 1, 0, 0.116, -0.035, 0.058);
  strip(teal, 0, 1, 0, 0.088, -0.004, 0.008);
  for (const s of [-1, 1]) {
    // The two cast feet stand on the stationary town disk, just clear of
    // the station. Nothing touches the active railway or its moving gears.
    if (a === 'rise') {
      const foot = at(0, s * 0.316);
      const ankle = foot.clone().setY(0.163);
      kit.boss(iron, foot, -foot.y, 0.101, 0.146, 12);
      kit.boss(bronze, foot, 0.107 - foot.y, 0.106, 0.047, 12);
      kit.boss(teal, foot, 0.14 - foot.y, 0.066, foot.y - 0.189, 12);
      kit.boss(gilt, foot, -0.203, 0.079, 0.025, 12);
      kit.rod(bronze, ankle, at(0.152, s * 0.334, -0.063), 0.032);
      kit.rod(iron, at(0, s * 0.345, -0.092), at(0.152, s * 0.345, -0.096), 0.024);
    }
    strip(gilt, 0, 1, s * 0.049, 0.007, -0.003, 0.007);
    strip(iron, 0, 1, s * 0.36, 0.12, -0.057, 0.091);
    strip(bronze, 0, 1, s * 0.36, 0.115, -0.009, 0.018);
    strip(teal, 0, 1, s * 0.356, 0.078, 0.001, 0.005);
    strip(gilt, 0, 1, s * 0.315, 0.012, 0.002, 0.006);
    strip(gilt, 0, 1, s * 0.419, 0.008, -0.076, 0.011);
    strip(bronze, 0, 1, s * 0.174, 0.019, -0.047, 0.022);
    const outside = at(0.5, s * half).lengthSq() > at(0.5, 0).lengthSq();
    const sections = Math.max(1, Math.round(length / 0.74));
    const first = outside && lookouts.has(a) ? 1 : 0;
    const last = sections - (outside && lookouts.has(b) ? 1 : 0);
    if (first < last) {
      for (const [height, radius, tint] of [
        [0.321, 0.017, gilt],
        [0.147, 0.006, bronze],
      ]) {
        kit.rod(
          tint,
          at(first / sections, s * 0.385, height),
          at(last / sections, s * 0.385, height),
          radius,
        );
      }
      for (let i = first; i <= last; i++) {
        if (i === 0 && links(a).length === 2) continue;
        kit.post(at(i / sections, s * 0.385), i === first || i === last);
      }
    }
  }
  // Daylight shows between the treads and through the two longitudinal
  // slots. The narrow raised lip on each leading edge catches grazing sun.
  const steps = Math.max(3, Math.round(length / 0.132));
  for (let i = 0; i < steps; i++) {
    const t = i / steps;
    for (const s of [-1, 1]) {
      strip(i % 4 ? bronze : 0xd39752, t, t + 0.67 / steps, s * 0.18, 0.254, -0.02, 0.036);
      strip(gilt, t + 0.024 / steps, t + 0.104 / steps, s * 0.18, 0.243, -0.001, 0.006);
      if (i % 2 === 0) kit.boss(gilt, at(t + 0.35 / steps, s * 0.349), 0.003, 0.012, 0.006, 6);
    }
    if (i % 4 === 1) {
      kit.boss(bronze, at(t, 0), -0.003, 0.033, 0.007, 10);
      kit.boss(ivory, at(t, 0), 0.004, 0.018, 0.004, 4);
    }
  }
}

function fork(kit: Kit, id: string) {
  // Join the three different grades with folded triangular plates. Every
  // edge lands on the same walking height used by the navigation graph.
  const center = point(id);
  const rim = links(id).flatMap((next) => {
    const { origin, normal } = joint(id, next);
    return [-half, 0, half].map((d) => origin.clone().addScaledVector(normal, d));
  });
  const angle = (p: T.Vector3) => Math.atan2(p.x - center.x, p.z - center.z);
  rim.sort((a, b) => angle(a) - angle(b));
  for (let i = 0; i < rim.length; i++) {
    const a = rim[i],
      b = rim[(i + 1) % rim.length];
    const shape = new T.BufferGeometry();
    const vertices = [center, a, b, center, a, b].flatMap((p, j) => [p.x, p.y - (j < 3 ? 0 : 0.08), p.z]);
    shape.setAttribute('position', new T.Float32BufferAttribute(vertices, 3));
    shape.setIndex([0, 1, 2, 3, 5, 4, 1, 4, 5, 5, 2, 1]);
    const face = shape.toNonIndexed();
    face.computeVertexNormals();
    kit.add(i % 3 ? teal : iron, face);
    for (const t of [0.44, 0.87]) {
      kit.rod(gilt, center.clone().lerp(a, t), center.clone().lerp(b, t), 0.007);
    }
    kit.rod(bronze, center, a, 0.005);
  }
}

export function viaduct(): T.Group {
  const kit = fittings();
  for (const [a, b] of spans) walk(kit, a, b);
  fork(kit, 'junction');
  const faces = signs(kit);
  const group = kit.finish();
  if (faces) group.add(faces);
  return group;
}
