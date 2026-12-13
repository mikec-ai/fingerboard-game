import * as T from 'three';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

// Bake the static village into a handful of draws. Movable pivots keep their
// local coordinates so clock hands and sails never need a geometry rebuild.
export function batch(root: T.Group) {
  const out = new T.Group();
  root.updateMatrixWorld(true);
  const pivots: T.Object3D[] = [];
  const smoke: T.Vector3[] = [];
  root.traverse((obj) => {
    if (['sails', 'hour', 'minute'].includes(obj.name)) pivots.push(obj);
    if (obj.name === 'smoke') smoke.push(obj.getWorldPosition(new T.Vector3()));
  });
  for (const p of pivots) out.attach(p);
  const batches = new Map<T.Material, T.BufferGeometry[]>();
  const solids = [0.44, 0.77].map(
    (roughness) => new T.MeshStandardMaterial({ roughness, vertexColors: true }),
  );
  root.traverse((obj) => {
    if (!(obj instanceof T.Mesh)) return;
    const g: T.BufferGeometry = obj.geometry.index ? obj.geometry.toNonIndexed() : obj.geometry.clone();
    g.applyMatrix4(obj.matrixWorld);
    const m = obj.material as T.MeshStandardMaterial;
    const solid =
      m.isMeshStandardMaterial &&
      !m.map &&
      !m.transparent &&
      !m.vertexColors &&
      m.metalness < 0.12 &&
      m.emissive.getHex() === 0 &&
      m.side === T.FrontSide;
    if (!m.map) g.deleteAttribute('uv');
    const key = solid ? solids[Number(m.roughness > 0.59)] : m;
    if (solid) {
      const pos = g.getAttribute('position');
      const colors = new Float32Array(pos.count * 3);
      for (let i = 0; i < pos.count; i++) {
        const y = pos.getY(i);
        const ao = 0.6 + 0.4 * Math.min(1, Math.max(0, y * 1.4));
        colors[3 * i] = ao * m.color.r;
        colors[3 * i + 1] = ao * m.color.g;
        colors[3 * i + 2] = ao * m.color.b;
      }
      g.setAttribute('color', new T.BufferAttribute(colors, 3));
    }
    if (!batches.has(key)) batches.set(key, []);
    batches.get(key)!.push(g);
  });
  for (const [material, geos] of batches) {
    const mesh = new T.Mesh(mergeGeometries(geos), material);
    mesh.castShadow = mesh.receiveShadow = true;
    out.add(mesh);
  }
  // Detached pivots inherit world orientation, including side-facing dials.
  // Compose in local space rather than replacing the original Euler angles.
  const drives = pivots.map((part) => ({ part, rest: part.quaternion.clone() }));
  function animate(minutes: number, seconds: number) {
    for (const { part, rest } of drives) {
      const angle =
        part.name === 'sails'
          ? -seconds * 0.32 - 0.46
          : (-minutes * Math.PI) / (part.name === 'hour' ? 360 : 30);
      part.quaternion.copy(rest);
      part.rotateZ(angle);
    }
  }
  return { out, smoke, animate };
}
