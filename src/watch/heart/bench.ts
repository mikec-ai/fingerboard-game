import * as T from 'three';
import { benchTools } from './bench-tools.ts';

// Finished caseback reaches y = -4.25. Keep a hundredth for the depth
// buffer when viewing the entire assembly from high above.
const surface = -4.26;
const width = 100;
const grainWidth = 56;
const grainHeight = 40;
const roll = 0.12;

// One continuous walnut surface, with studio falloff, contact occlusion
// and projected shadows all painted into the diffuse channel. The grain
// stays independent for the raking highlights of the waxed finish.
function walnut(image: HTMLImageElement) {
  const size = Math.min(innerWidth, innerHeight) < 520 ? 1536 : 2048;
  const tile = document.createElement('canvas');
  tile.width = tile.height = size;
  const brush = tile.getContext('2d')!;
  brush.translate(size / 2, size / 2);
  brush.scale(size / width, size / width);
  brush.save();
  brush.rotate(-roll);
  // Burnish the darker growth rings with a second exposure.
  for (const mode of ['source-over', 'overlay'] as const) {
    brush.globalCompositeOperation = mode;
    for (const x of [-grainWidth, 0, grainWidth])
      for (const z of [-grainHeight, 0, grainHeight])
        brush.drawImage(image, x - grainWidth / 2, z - grainHeight / 2, grainWidth, grainHeight);
  }
  brush.restore();

  // Project the key light from the upper left. A second, tighter imprint
  // keeps even the smallest screws seated on the bench during a night orbit.
  function shade(x: number, z: number, rx: number, rz: number, opacity: number, turn = 0, hard = 0.48) {
    brush.save();
    brush.translate(x, z);
    brush.rotate(-turn);
    brush.scale(rx, rz);
    const edge = brush.createRadialGradient(0, 0, 0, 0, 0, 1);
    edge.addColorStop(hard, '#100706');
    edge.addColorStop(hard + 0.36 * (1 - hard), '#160b0899');
    edge.addColorStop(1, '#10070600');
    brush.globalAlpha = opacity;
    brush.fillStyle = edge;
    brush.fillRect(-1, -1, 2, 2);
    brush.restore();
  }
  shade(4.1, 1.8, 24, 23, 0.8, 0, 0.72);
  shade(0, 0, 22, 22, 0.98, 0, 0.892);
  shade(1.9, -22.3, 5, 5.7, 0.53);
  shade(0, -21.2, 2.6, 4.4, 0.52);
  const gradient = brush.createRadialGradient(2, 3, 14, 2, 3, 42);
  gradient.addColorStop(0, '#100b0900');
  gradient.addColorStop(0.27, '#100b092a');
  gradient.addColorStop(0.62, '#0a0b10c8');
  gradient.addColorStop(1, '#090c10');
  brush.fillStyle = gradient;
  brush.fillRect(-width / 2, -width / 2, width, width);
  return { tile, brush, shade };
}

export async function bench() {
  const image = await new T.ImageLoader().loadAsync('./bench-walnut.webp');
  const { tile, brush, shade } = walnut(image);
  const group = benchTools(shade);
  group.name = 'Watchmaker’s bench';
  group.position.y = surface;

  // Fade into the existing atmospheric backdrop at grazing angles.
  // Render this before the fireflies and smoke while retaining the
  // foreground depth for the macro lens.
  const horizon = brush.createRadialGradient(0, 0, 34, 0, 0, 49);
  horizon.addColorStop(0, '#ffffff00');
  horizon.addColorStop(0.2, '#ffffff18');
  horizon.addColorStop(0.8, '#ffffffe7');
  horizon.addColorStop(1, '#ffffff');
  brush.globalCompositeOperation = 'destination-out';
  brush.fillStyle = horizon;
  brush.fillRect(-width / 2, -width / 2, width, width);

  const map = new T.CanvasTexture(tile);
  map.colorSpace = T.SRGBColorSpace;
  map.anisotropy = 4;
  const grain = new T.Texture(image);
  grain.needsUpdate = true;
  grain.wrapS = grain.wrapT = T.RepeatWrapping;
  grain.anisotropy = 4;
  grain.center.set(0.5, 0.5);
  grain.repeat.set(width / grainWidth, width / grainHeight);
  // Canvas Y increases downward while the surface UVs point up.
  grain.rotation = roll;

  const wax = new T.MeshPhysicalMaterial({
    specularIntensity: 0.285,
    transparent: true,
    alphaTest: 0.004,
    map,
    color: 0x8490ae,
    bumpMap: grain,
    bumpScale: 0.078,
    roughness: 0.62,
  });
  const base = new T.PlaneGeometry(width, width).rotateX(-Math.PI / 2);
  const table = new T.Mesh(base, wax);
  table.renderOrder = -1;
  group.add(table);
  return group;
}
