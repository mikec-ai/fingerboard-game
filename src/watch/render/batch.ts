import { Chime } from '../mechanism/chime.ts';
import { dressBoard } from './timber.ts';
import * as T from 'three';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

// Bake the static village into a handful of draws. Movable pivots keep their
// local coordinates so clock hands and sails never need a geometry rebuild.
export function batch(root: T.Group) {
  const out = new T.Group();
  root.updateMatrixWorld(true);
  const pivots: T.Object3D[] = [];
  const chimes: Chime[] = [];
  const smoke: T.Vector3[] = [];
  root.traverse((obj) => {
    if (obj instanceof Chime) chimes.push(obj);
    if (['sails', 'hour', 'minute'].includes(obj.name)) pivots.push(obj);
    if (obj.name === 'smoke') smoke.push(obj.getWorldPosition(new T.Vector3()));
  });
  for (const chime of chimes) out.attach(chime);
  for (const p of pivots) out.attach(p);
  const batches = new Map<T.Material, T.BufferGeometry[]>();
  const solids = [0.44, 0.77].map(
    (roughness) => new T.MeshStandardMaterial({ roughness, vertexColors: true }),
  );
  const timber = new T.MeshStandardMaterial({ roughness: 0.625, vertexColors: true });
  timber.name = 'Sawn timber';
  timber.userData.surface = 'wood';
  root.traverse((obj) => {
    if (!(obj instanceof T.Mesh)) return;
    const original: T.BufferGeometry = obj.geometry.index
      ? obj.geometry.toNonIndexed()
      : obj.geometry.clone();
    const m = obj.material as T.MeshStandardMaterial;
    const solid =
      m.isMeshStandardMaterial &&
      !m.map &&
      !m.transparent &&
      !m.vertexColors &&
      m.metalness < 0.12 &&
      m.emissive.getHex() === 0 &&
      m.side === T.FrontSide;
    const board = solid ? dressBoard(obj, m, original) : undefined;
    const g = board ?? original;
    g.applyMatrix4(obj.matrixWorld);
    if (!m.map && !board) g.deleteAttribute('uv');
    const key = board ? timber : solid ? solids[Number(m.roughness > 0.59)] : m;
    if (solid) {
      const pos = g.getAttribute('position');
      const colors = new Float32Array(pos.count * 3);
      const luma = 0.21 * m.color.r + 0.72 * m.color.g + 0.07 * m.color.b;
      const tint = m.color.clone().lerp(new T.Color(luma, luma, luma), 0.115);
      for (let i = 0; i < pos.count; i++) {
        const y = pos.getY(i);
        const ao = 0.47 + 0.53 * Math.min(1, Math.max(0, y * 2.9));
        colors[3 * i] = ao * tint.r;
        colors[3 * i + 1] = ao * tint.g;
        colors[3 * i + 2] = ao * tint.b;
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
    for (const chime of chimes) chime.update(minutes);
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
