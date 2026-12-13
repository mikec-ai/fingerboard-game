import * as T from 'three';
import { join } from '../../mechanism/machining.ts';
import { deck } from '../path.ts';
import { iron, bronze, gilt, ivory, type Kit } from './fittings.ts';

const plaques = [
  ['dial', 'TIME DIAL', '#1d335d'],
  ['balance', 'BALANCE', '#174d4a'],
  ['spring', 'MAINSPRING', '#65422c'],
  ['ruby', 'RUBY TRAIN', '#672538'],
];
export const lookouts = new Set(plaques.map(([id]) => id));

// The two faces read correctly from opposite directions. Every stop has
// a different enamel color, but all four share the same sheet and draw.
export function signs(kit: Kit) {
  const canvas = typeof document === 'undefined' ? null : document.createElement('canvas');
  if (canvas) canvas.width = canvas.height = 1024;
  const ctx = canvas?.getContext('2d');
  const faces: T.BufferGeometry[] = [];
  for (const [i, [id, label, color]] of plaques.entries()) {
    const p = new T.Vector3(...deck[id]);
    const radial = p.clone().setY(0).normalize();
    const yaw = Math.atan2(-radial.z, radial.x);
    const pole = p.clone().addScaledVector(radial, -0.383);
    const center = p.clone().addScaledVector(radial, -0.633);
    center.y += 0.766;
    kit.boss(iron, pole, 0.313, 0.024, 0.61);
    kit.boss(bronze, pole, 0.539, 0.026, 0.15);
    kit.boss(gilt, pole, 0.895, 0.042, 0.024);
    kit.lamp(pole.clone().setY(pole.y + 0.944), 0.033);
    kit.boss(bronze, pole, 0.967, 0.032, 0.015);
    kit.boss(gilt, pole, 0.979, 0.012, 0.019);
    kit.bar(iron, center.x, center.y, center.z, 0.553, 0.156, 0.038, yaw);
    kit.bar(gilt, center.x, center.y, center.z, 0.543, 0.147, 0.041, yaw);
    for (const side of [-1, 1]) {
      const shape = new T.PlaneGeometry(0.525, 0.132).translate(0, 0, 0.021);
      shape.rotateY(yaw + (side < 0 ? Math.PI : 0)).translate(center.x, center.y, center.z);
      const uv = shape.attributes.uv;
      for (let j = 0; j < uv.count; j++) uv.setY(j, (3 - i + uv.getY(j)) / 4);
      faces.push(shape);
    }
    if (!ctx) continue;
    ctx.save();
    ctx.translate(0, i * 256);
    ctx.fillStyle = color;
    ctx.fillRect(0, 0, 1024, 256);
    ctx.strokeStyle = '#f4c775';
    ctx.lineWidth = 5;
    ctx.strokeRect(21, 20, 982, 216);
    ctx.fillStyle = '#fff0c1';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.font = 'bold 133px Georgia, serif';
    ctx.fillText(label, 512, 138, 838);
    for (const x of [62, 962]) {
      ctx.beginPath();
      ctx.arc(x, 128, 13, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.restore();
  }
  if (!canvas) return;
  const atlas = new T.CanvasTexture(canvas);
  atlas.colorSpace = T.SRGBColorSpace;
  atlas.anisotropy = 4;
  const enamel = new T.MeshStandardMaterial({
    map: atlas,
    emissiveMap: atlas,
    emissive: ivory,
    emissiveIntensity: 0.42,
    metalness: 0.15,
    roughness: 0.39,
  });
  return join(faces, enamel, 'Enamel station markers');
}
