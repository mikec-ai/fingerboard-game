import * as T from 'three';
import { distance } from './floor.ts';
import type { Walker } from './journey.ts';

// Inlay the selected path with small brass chevrons. Space them back from
// the destination so they stay fixed on the ground as the player passes.
export function trail() {
  const arrow = new T.BufferGeometry();
  arrow.setAttribute(
    'position',
    new T.Float32BufferAttribute([-0.095, 0, 0.047, 0, 0, -0.054, 0.095, 0, 0.047, 0, 0, -0.008], 3),
  );
  arrow.setIndex([0, 1, 3, 3, 1, 2]);
  const mesh = new T.InstancedMesh(
    arrow,
    new T.MeshBasicMaterial({
      color: 0xffdc86,
      side: T.DoubleSide,
      depthWrite: false,
    }),
    10,
  );
  mesh.frustumCulled = false;
  mesh.visible = false;
  const pose = new T.Matrix4();
  function update(walker: Walker, street: boolean) {
    mesh.visible = street && walker.moving;
    if (!mesh.visible) return;
    const end = walker.ahead(Infinity);
    const gap = 0.55;
    let n = 0;
    for (let d = walker.metres % gap; d <= walker.metres && n < 10; d += gap) {
      if (d < 0.35) continue;
      const point = walker.ahead(d);
      const next = walker.ahead(d + 0.15);
      if (distance(point, end) < 0.08) break;
      const pitch = Math.atan2(walker.floor.level(next) - walker.floor.level(point), distance(point, next));
      pose.makeRotationFromEuler(
        new T.Euler(pitch, Math.atan2(point.x - next.x, point.z - next.z), 0, 'YXZ'),
      );
      pose.setPosition(point.x, walker.floor.level(point) + 0.055, point.z);
      mesh.setMatrixAt(n++, pose);
    }
    mesh.count = n;
    mesh.instanceMatrix.needsUpdate = true;
  }
  return { mesh, update };
}
