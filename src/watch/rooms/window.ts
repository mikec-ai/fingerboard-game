import * as T from 'three';
import { seed } from '../land.ts';
import type { sunPosition } from '../render/daylight.ts';

// A distant tree line seen through old, uneven, softly diffusing glass.
// The shared transmittance map is multiplied by the day's solar tint.
let transmittance: T.DataTexture | undefined;
export function viewThroughGlass() {
  if (transmittance) return transmittance.clone();
  const width = 320,
    height = 256;
  const pixels = new Uint8ClampedArray(width * height * 4);
  const rand = seed(79);
  for (let j = 0; j < height; j++)
    for (let i = 0; i < width; i++) {
      const u = i / width,
        v = j / height;
      const map = (x: number, y: number) => T.MathUtils.smoothstep(x - y, -0.035, 0.035);
      const firs = 0.21 + 0.1 * Math.cos(u * 13) + 0.041 * Math.sin(43 * u) + 0.064 * Math.sin(u * 114);
      const hills = 0.33 + 0.143 * Math.sin(u * 6.5) + 0.079 * Math.cos(u * 14) + 0.03 * Math.cos(u * 31);
      const snow = 0.52 + 0.11 * Math.cos(u * 6) + 0.051 * Math.sin(u * 17) + 0.022 * Math.sin(u * 55);
      const t = 0.057 + 0.108 * map(v, firs) + 0.124 * map(v, hills) + 0.61 * map(v, snow);
      const n = rand() * 8;
      pixels.set([t * 250 + n, t * 248 + n, t * 249 + n, 255], 4 * (j * width + i));
    }
  const texture = new T.DataTexture(new Uint8Array(pixels.buffer), width, height);
  texture.generateMipmaps = true;
  texture.minFilter = T.LinearMipmapLinearFilter;
  texture.magFilter = T.LinearFilter;
  texture.needsUpdate = true;
  transmittance = texture;
  return texture.clone();
}

// Preserve the roof's shadow in the cutaway, while leaving the miniature
// open to the camera. Mask the key through the actual casement geometry.
export function windowLight(scene: T.Scene, width: number, depth: number) {
  const key = scene.children.find(
    (o): o is T.DirectionalLight => o instanceof T.DirectionalLight && o.castShadow,
  )!;
  const fill = scene.children.find(
    (o): o is T.DirectionalLight => o instanceof T.DirectionalLight && !o.castShadow,
  )!;
  const roof = new T.Mesh(
    new T.PlaneGeometry(width + 0.02, depth + 0.02),
    new T.MeshBasicMaterial({ side: T.DoubleSide, colorWrite: false, depthWrite: false }),
  );
  roof.rotation.x = -Math.PI / 2;
  roof.position.y = 2.813;
  roof.castShadow = true;
  scene.add(roof);
  for (const o of scene.children)
    if (o instanceof T.Group)
      for (const part of o.children) {
        if (part instanceof T.Mesh && part.material.name === 'Sunlit panes') part.castShadow = false;
      }

  const dust = new T.BufferGeometry(),
    points = new Float32Array(162 * 3);
  const dustLight = new T.PointsMaterial({
    size: 0.014,
    color: 0xffda91,
    blending: T.AdditiveBlending,
    depthWrite: false,
    transparent: true,
  });
  const particles = new T.Points(dust, dustLight);
  dust.setAttribute('position', new T.BufferAttribute(points, 3));
  particles.frustumCulled = false;
  scene.add(particles);
  const glow = new T.PointLight(0xffa850, 2.6, 3.38);
  glow.position.set(-width / 2 + 0.55, 2.22, depth / 2 - 1.347);
  scene.add(glow);
  return (seconds: number, sun: ReturnType<typeof sunPosition>) => {
    const dx = 1.55 + sun.warm * 1.72;
    const h = 2.98 + 3.7 * Math.max(0, sun.altitude);
    key.position.set(-dx, h, -8);
    key.color.setHex(sun.daylight < 0.1 ? 0xa5beff : 0xffdc9e);
    key.intensity = 0.97 + sun.daylight * 7.8;
    fill.position.set(3, 6, 4);
    fill.color.setHex(0xffefda);
    fill.intensity = 0.61 + 1.32 * sun.daylight;
    glow.intensity = 1.68 + 1.93 * (1 - sun.daylight) + 0.077 * Math.sin(seconds * 7);
    dustLight.opacity = 0.038 + sun.daylight * 0.32;
    const wrapping = (x: number) => x - Math.floor(x);
    for (let i = 0; i < 162; i++) {
      const d = 0.27 + wrapping(i * 0.7631) * 2.72;
      points[3 * i] =
        (wrapping(i * 2.37546) - 0.5) * 1.53 + Math.sin(i * 0.42 + seconds * 0.43) * 0.073 + (d * dx) / 8;
      points[3 * i + 1] = 1.08 + wrapping(i * 2.9371 + seconds * 0.019) * 1.02 - (h * d) / 8;
      points[3 * i + 2] = -depth * 0.5 + d;
    }
    dust.attributes.position.needsUpdate = true;
  };
}
