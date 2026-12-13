import { timberTexture } from './timber.ts';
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
  g.setAttribute(radial ? 'uv1' : 'uv', new T.BufferAttribute(uv, 2));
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
    if (m.userData.surface === 'wood') {
      m.map = m.bumpMap = timberTexture();
      m.bumpScale = 0.006;
      m.color.multiplyScalar(1.44);
      return;
    }
    project(obj.geometry, 1.12);
    m.map = m.bumpMap = lime;
    m.bumpScale = 0.014;
    m.color.multiplyScalar(1.68);
    m.needsUpdate = true;
  });
}
// Oxidation changes slowly across a watch face while machining marks wrap
// around the arbor. Separate planar and radial UVs keep fine cross-scratches
// from stretching along with the lathe marks.
function mill() {
  const n = 512;
  const rand = seed(9463);
  const canvas = () => {
    const c = document.createElement('canvas');
    c.width = c.height = n;
    return c.getContext('2d')!;
  };
  const stain = canvas(),
    grain = canvas();
  stain.fillStyle = '#b9b9b9';
  stain.fillRect(0, 0, n, n);
  grain.fillStyle = '#aeaeae';
  grain.fillRect(0, 0, n, n);
  // Tile a few octaves of mottling, then nick the surface at random angles.
  for (const size of [8, 24, 96, 512]) {
    const noise = document.createElement('canvas');
    noise.width = noise.height = size;
    const ctx = noise.getContext('2d')!,
      tile = ctx.createImageData(size, size);
    for (let i = 0; i < tile.data.length; i += 4) {
      const v = rand() * 255;
      tile.data[i] = tile.data[i + 1] = tile.data[i + 2] = v;
      tile.data[i + 3] = 255;
    }
    ctx.putImageData(tile, 0, 0);
    stain.globalAlpha = size === 512 ? 0.19 : 0.23;
    stain.drawImage(noise, 0, 0, n, n);
  }
  stain.globalAlpha = 1;
  for (let i = 0; i < 1320; i++) {
    const x = n * rand(),
      y = n * rand(),
      theta = rand() * Math.PI * 2;
    const len = 1 + rand() ** 5 * 119;
    stain.lineWidth = 0.35 + rand() * 0.78;
    stain.strokeStyle = rand() < 0.67 ? '#2c241777' : '#fff9ee99';
    stain.beginPath();
    stain.moveTo(x, y);
    stain.lineTo(x + Math.cos(theta) * len, y + Math.sin(theta) * len);
    stain.stroke();
  }
  for (let i = 0; i < 8200; i++) {
    grain.fillStyle = rand() < 0.56 ? '#ffffff4b' : '#09090941';
    grain.fillRect(-54 + rand() * 587, rand() * n, rand() * 123, 0.36 + rand() * 0.86);
  }
  const polish = repeat(grain.canvas);
  polish.channel = 1;
  return { polish, spots: repeat(stain.canvas) };
}
let stock: ReturnType<typeof mill> | undefined;
const engraved = new WeakSet<T.BufferGeometry>();
const finishes = new WeakMap<T.MeshStandardMaterial, T.MeshStandardMaterial>();

// A cloned material gets its own disposable texture handles. Their underlying
// sources are shared so the GPU can reuse the maps when switching worlds.
export function finishMetal(obj: T.Mesh) {
  const m = obj.material as T.MeshStandardMaterial;
  if (
    !m.isMeshStandardMaterial ||
    m.metalness < 0.51 ||
    m.transparent ||
    m.emissive.getHex() !== 0 ||
    m.map ||
    m.bumpMap ||
    m.roughnessMap
  )
    return;
  const g = obj.geometry as T.BufferGeometry;
  if (!g.hasAttribute('normal') || !g.hasAttribute('position')) return;
  const { polish, spots } = (stock ??= mill());
  if (!engraved.has(g)) {
    project(g, 2.14);
    project(g, 2.37, true);
    engraved.add(g);
  }
  const existing = finishes.get(m);
  if (existing) {
    obj.material = existing;
    return;
  }
  const finish = m.clone();
  finish.bumpMap = finish.roughnessMap = polish.clone();
  finish.map = spots.clone();
  finish.bumpScale = 0.0023;
  finish.roughness = Math.min(0.96, m.roughness * 1.45);
  const c = m.color;
  const luma = 0.21 * c.r + 0.72 * c.g + 0.07 * c.b;
  finish.color.lerp(new T.Color(luma, luma, luma), 0.085).multiplyScalar(1.48);
  finish.metalness = Math.min(0.96, m.metalness * 1.1);
  finishes.set(m, finish);
  obj.material = finish;
}
export function age(gear: T.Group) {
  gear.traverse((obj) => {
    if (obj instanceof T.Mesh) finishMetal(obj);
  });
}
