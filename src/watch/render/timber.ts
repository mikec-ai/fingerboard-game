import * as T from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';

// Work before the static merge. Once a beam has joined the building its local
// axes would be lost and the grain would run across diagonals and corner posts.
export function dressBoard(mesh: T.Mesh, material: T.MeshStandardMaterial, geometry: T.BufferGeometry) {
  if (!(mesh.geometry instanceof T.BoxGeometry || mesh.geometry instanceof T.ExtrudeGeometry)) return;
  const { r, g, b } = material.color;
  const marked = material.userData.surface;
  const warm = r > g * 1.39 && g > b * 1.25 && r < 0.61 && material.roughness > 0.5;
  if (marked ? marked !== 'wood' : !warm) return;
  const scale = new T.Vector3().setFromMatrixScale(mesh.matrixWorld);
  geometry.computeBoundingBox();
  const bounds = geometry.boundingBox!;
  const size = bounds.getSize(new T.Vector3()).multiply(scale);
  const [along, across, short] = (['x', 'y', 'z'] as const).slice().sort((a, b) => size[b] - size[a]);
  const length = size[along];
  if (length < 0.105 || size[short] < 0.007) return;
  // Legacy models supply only tint and roughness. Accept warm, elongated
  // lumber and leave plaster walls, bricks and ceramic tiles in their own batch.
  if (!marked && length <= size[across] * 1.62) return;
  // A narrow eased edge on substantial boards, omitting mouldings and rails.
  if (
    mesh.geometry instanceof T.BoxGeometry &&
    length > 0.44 &&
    size[across] > 0.115 &&
    size[short] > 0.024
  ) {
    const bevel = Math.min(0.012, size[short] * 0.16);
    const round = new RoundedBoxGeometry(size.x, size.y, size.z, 1, bevel);
    const center = bounds.getCenter(new T.Vector3());
    round.scale(1 / scale.x, 1 / scale.y, 1 / scale.z);
    round.translate(center.x, center.y, center.z);
    geometry = round;
  }
  const pos = geometry.getAttribute('position');
  const uv = new Float32Array(pos.count * 2);
  const translation = mesh.matrixWorld.elements;
  const u = translation[12] * 0.37 + translation[14] * 0.27;
  const v = translation[13] * 0.93 + translation[14] * 0.57 + translation[12] * 0.73;
  const p = new T.Vector3();
  for (let j = 0; j < pos.count; j++) {
    p.fromBufferAttribute(pos, j).multiply(scale);
    uv[2 * j] = p[along] / 1.72 + u;
    uv[2 * j + 1] = (p[across] + p[short]) / 0.74 + v;
  }
  geometry.setAttribute('uv', new T.BufferAttribute(uv, 2));
  return geometry;
}

// Saw marks and a wavy growth pattern. Bake a seamless linear grayscale
// modulation once. The output shares its pixels with the room texture copies.
let source: T.DataTexture | undefined;
export function timberTexture() {
  if (source) return source.clone();
  const w = 512,
    h = 256;
  const pixels = new Uint8ClampedArray(w * h * 4);
  const tau = 2 * Math.PI;
  let n = 927;
  const rand = () => (n = (Math.imul(n, 1664525) + 1013904223) >>> 0) / 4294967296;
  const fibres = Float32Array.from({ length: h }, () => rand() - 0.5);
  for (let j = 0; j < h; j++)
    for (let i = 0; i < w; i++) {
      const x = i / w,
        y = j / h;
      const wave = Math.sin(tau * (x + 2 * y)) * 0.009 + Math.sin(tau * (2 * x - y)) * 0.003;
      const dx = (x - 0.35) * 4,
        dy = (y - 0.47) * 6;
      const knot = Math.exp(-dx * dx - dy * dy);
      const r = y + wave + knot * dy * 0.095;
      const ring = r * 24 + 0.35 * Math.sin(9 * tau * r) + 0.05 * Math.sin(2 * tau * x);
      const pore = Math.pow((1 + Math.cos(tau * ring)) * 0.5, 5);
      const fine = fibres[Math.floor((r + 1) * h) % h] + (rand() - 0.5) * 0.69;
      const tint = 182 + fine * 65 + 18 * Math.sin(5 * tau * r) - 54 * pore - 97 * knot ** 8;
      const k = (j * w + i) * 4;
      pixels[k] = tint;
      pixels[k + 1] = tint * 0.98;
      pixels[k + 2] = tint * 0.96;
      pixels[k + 3] = 255;
    }
  source = new T.DataTexture(new Uint8Array(pixels.buffer), w, h);
  source.wrapS = source.wrapT = T.RepeatWrapping;
  source.magFilter = T.LinearFilter;
  source.minFilter = T.LinearMipmapLinearFilter;
  source.generateMipmaps = true;
  source.anisotropy = 4;
  source.needsUpdate = true;
  return source.clone();
}
