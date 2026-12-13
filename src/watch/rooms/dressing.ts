import { workLinen } from './needlework.ts';
import * as T from 'three';
import type { RoomPlan } from '../world/blueprint.ts';
import { seed } from '../land.ts';
import { madder, indigo } from './joinery.ts';

// Block-printed wallcovering, curtain wool, woven rug, and accent thread.
// The quarters draw their colors from the craft practiced at the worktable.
const samples = {
  alpine: [0xb1c1ae, 0x254843, 0x8b3b2a, 0x2f5151],
  garden: [0xd7ccae, 0x4d6141, 0xa45046, 0x3a6355],
  ink: [0xb6c3cb, 0x345574, 0x713f35, 0x304e63],
  wine: [0xddbd9b, 0x793e45, 0x923a32, 0x32394c],
  indigo: [0xa5b6be, 0x2e425c, 0x254a5a, 0x984833],
  honey: [0xe8cca5, 0x5d6644, 0x9c5331, 0x39484a],
  violet: [0xbdb3b6, 0x64465a, 0x573846, 0x345658],
};
function swatches(room: RoomPlan) {
  const pieces = room.contents.map(([kind]) => kind);
  if (room.feature === 'reunion') return samples.honey;
  if (pieces.includes('violin')) return samples.violet;
  if (pieces.includes('bell')) return pieces.includes('books') ? samples.ink : samples.wine;
  if (pieces.includes('mechanism')) return pieces.includes('wheat') ? samples.alpine : samples.indigo;
  if (pieces.includes('sewing')) return pieces.includes('oven') ? samples.garden : samples.wine;
  if (pieces.includes('papers')) return pieces.includes('wheat') ? samples.ink : samples.alpine;
  if (pieces.includes('bouquet')) return samples.garden;
  return samples.honey;
}

type Textile = 'paper' | 'wool';
const patterns = new Map<Textile, T.DataTexture>();
function print(kind: Textile) {
  const cached = patterns.get(kind);
  if (cached) return cached.clone();
  const size = 192,
    pixels = new Uint8ClampedArray(size * size * 4);
  const rand = seed(8891);
  const tau = 2 * Math.PI;
  for (let j = 0; j < size; j++)
    for (let i = 0; i < size; i++) {
      let v;
      if (kind === 'paper') {
        const x = i / size - 0.5,
          y = j / size - 0.5;
        const diamond = Math.abs(x) + Math.abs(y);
        const cut = Math.abs(diamond - 0.46) < 0.011 || Math.abs(diamond - 0.395) < 0.005;
        const stem = Math.abs(x) < 0.012 && Math.abs(y) < 0.315;
        const leaf =
          (Math.abs(x) * 1.36 + Math.abs(y) * 0.75 - 0.211) ** 2 * 1700 +
            (Math.abs(x) * 0.6 - Math.abs(y) * 0.78 + 0.019) ** 2 * 160 <
          1;
        const theta = Math.atan2(y, x);
        const petals = Math.hypot(x, y) < 0.08 + 0.038 * Math.cos(theta * 6);
        const mark = stem || Math.abs(diamond - 0.18) < 0.01 || petals || leaf || cut;
        v = (mark ? 138 : 225) + rand() * 17 + 9 * Math.sin((tau * i) / 12);
      } else {
        v = 193 + 21 * Math.sin((tau * (i + j)) / 8) + 19 * Math.cos((tau * i) / 4) + rand() * 39;
      }
      pixels.set([v, v, v, 255], 4 * (j * size + i));
    }
  const map = new T.DataTexture(new Uint8Array(pixels.buffer), size, size);
  map.wrapS = map.wrapT = T.RepeatWrapping;
  map.minFilter = T.LinearMipmapLinearFilter;
  map.magFilter = T.LinearFilter;
  map.generateMipmaps = true;
  map.anisotropy = 2;
  map.needsUpdate = true;
  patterns.set(kind, map);
  return map.clone();
}

export function dress(root: T.Group, room: RoomPlan) {
  workLinen(root, room);
  const [paper, cloth, crimson, teal] = swatches(room);
  const wall = new T.MeshStandardMaterial({ color: paper, roughness: 0.86, map: print('paper') });
  wall.name = 'Block print';
  wall.bumpMap = wall.map;
  wall.bumpScale = 0.0013;
  const wool = new T.MeshStandardMaterial({
    color: cloth,
    roughness: 0.96,
    side: T.DoubleSide,
    map: print('wool'),
  });
  wool.name = 'Wool';
  wool.bumpMap = wool.map;
  wool.bumpScale = 0.001;
  const dyes = [madder, indigo].map((m, i) => {
    const dye = m.clone();
    dye.color.setHex(i ? teal : crimson);
    dye.userData.surface = 'textile';
    return dye;
  });
  root.traverse((obj) => {
    if (!(obj instanceof T.Mesh)) return;
    if (obj.material.name === 'Plaster') obj.material = wall;
    else if (obj.material.name === 'Curtain') obj.material = wool;
  });
  for (const piece of root.children)
    if (piece.name === 'bed' || piece.name === 'rug')
      piece.traverse((obj) => {
        if (!(obj instanceof T.Mesh)) return;
        if (obj.material === madder) obj.material = dyes[0];
        else if (obj.material === indigo) obj.material = dyes[1];
      });
}

// World projection keeps the motif registered across adjoining strips,
// irrespective of window and door openings or the width of this particular home.
export function alignPrints(group: T.Group) {
  for (const obj of group.children) {
    if (!(obj instanceof T.Mesh)) continue;
    const wall = obj.material.name === 'Block print';
    if (!wall && obj.material.name !== 'Wool') continue;
    const scale = wall ? 0.342 : 0.18;
    const { normal, uv, position } = obj.geometry.attributes;
    for (let i = 0; i < position.count; i++) {
      const u = Math.abs(normal.getZ(i)) > 0.5 ? position.getX(i) : position.getZ(i);
      uv.setXY(i, u / scale, position.getY(i) / scale);
    }
  }
}

// Bake soft occlusion around the base of each floor-standing object.
// A single translucent sheet preserves the grain and direct window light.
export function grounding(root: T.Group, room: RoomPlan) {
  const density = 36;
  const w = Math.ceil(room.width * density),
    h = Math.ceil(room.depth * density);
  const pixels = new Uint8Array(w * h * 4);
  const bounds = new T.Box3();
  const center = new T.Vector3();
  const size = new T.Vector3();
  function stamp(shape: T.Object3D, opacity: number, falloff: number) {
    bounds.setFromObject(shape);
    if (bounds.min.y > 0.034 || bounds.max.y < 0.048) return;
    bounds.getCenter(center);
    bounds.getSize(size);
    const x = (center.x / room.width + 0.5) * w,
      y = (0.5 - center.z / room.depth) * h;
    const rx = (size.x * 0.41 + falloff) * density,
      ry = (size.z * 0.41 + falloff) * density;
    for (let j = Math.max(0, Math.floor(y - ry)); j < Math.min(h, y + ry); j++)
      for (let i = Math.max(0, Math.floor(x - rx)); i < Math.min(w, x + rx); i++) {
        const d = ((i - x) / rx) ** 2 + ((j - y) / ry) ** 2;
        if (d >= 1) continue;
        const a = (j * w + i) * 4 + 3;
        pixels[a] = Math.max(pixels[a], opacity * (1 - d) ** 2);
      }
  }
  root.updateMatrixWorld(true);
  for (const item of root.children) {
    if (!item.name || item.name === 'rug' || item.position.y > 0.035) continue;
    stamp(item, 71, 0.34);
    item.traverse((o) => {
      if (o instanceof T.Mesh) stamp(o, 148, 0.133);
    });
  }
  const map = new T.DataTexture(pixels, w, h);
  map.minFilter = map.magFilter = T.LinearFilter;
  map.needsUpdate = true;
  const sheet = new T.Mesh(
    new T.PlaneGeometry(room.width, room.depth),
    new T.MeshBasicMaterial({
      map,
      transparent: true,
      depthWrite: false,
    }),
  );
  sheet.rotation.x = -Math.PI / 2;
  sheet.position.y = 0.002;
  return sheet;
}
