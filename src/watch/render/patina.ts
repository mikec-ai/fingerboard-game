import * as T from 'three';
import { seed } from '../land.ts';

// UV the finished assembly, so weathering runs across multiple courses of
// plaster or the individual tile meshes without stretching across corners.
function project(g: T.BufferGeometry, tile: number, radial = false) {
  const pos = g.getAttribute('position'),
    n = g.getAttribute('normal');
  const uv = new Float32Array(2 * pos.count);
  for (let i = 0; i < pos.count; i++) {
    const x = pos.getX(i),
      y = pos.getY(i),
      z = pos.getZ(i);
    const axis = Math.abs(n.getY(i)) > 0.65;
    const u = axis ? x : Math.abs(n.getX(i)) > 0.65 ? z : x;
    const v = axis ? z : y;
    uv[2 * i] = u / tile;
    uv[2 * i + 1] = (radial && axis ? Math.hypot(x, z) : v) / tile;
  }
  g.setAttribute('uv', new T.BufferAttribute(uv, 2));
}
function repeat(image: HTMLCanvasElement | HTMLImageElement) {
  const t = new T.Texture(image);
  t.wrapS = t.wrapT = T.RepeatWrapping;
  t.anisotropy = 4;
  t.needsUpdate = true;
  return t;
}
export function weather(village: T.Group, plaster: HTMLImageElement) {
  const lime = repeat(plaster);
  village.traverse((obj) => {
    if (!(obj instanceof T.Mesh) || obj.parent !== village) return;
    let m = obj.material as T.MeshStandardMaterial;
    if (!m.isMeshStandardMaterial || m.map || m.emissive.getHex() || m.metalness > 0.32) return;
    obj.material = m = m.clone();
    project(obj.geometry, 1.51);
    m.map = m.bumpMap = lime;
    m.bumpScale = 0.009;
    m.color.multiplyScalar(1.76);
    m.needsUpdate = true;
  });
}
export function age(gear: T.Group) {
  // Lathe grain in radial UV space. The long streaks modify roughness and
  // reflectance, with finer breaks at the scale of hairline polishing marks.
  const c = document.createElement('canvas');
  c.width = c.height = 768;
  const ctx = c.getContext('2d')!,
    rand = seed(9463);
  ctx.fillStyle = '#b1aca2';
  ctx.fillRect(0, 0, 768, 768);
  for (let i = 0; i < 10800; i++) {
    ctx.fillStyle = rand() < 0.51 ? 'rgba(255,247,230,.17)' : 'rgba(31,23,17,.14)';
    ctx.fillRect(rand() * 800 - 50, rand() * 768, rand() * 247, 0.25 + rand());
  }
  const texture = repeat(c);
  gear.traverse((obj) => {
    if (!(obj instanceof T.Mesh)) return;
    const m = obj.material as T.MeshStandardMaterial;
    project(obj.geometry, 2.6, true);
    m.bumpMap = m.roughnessMap = m.map = texture;
    m.bumpScale = 0.0019;
    m.roughness *= 1.35;
    m.color.multiplyScalar(1.2);
    m.metalness = Math.min(0.95, m.metalness * 1.12);
    m.needsUpdate = true;
  });
}
