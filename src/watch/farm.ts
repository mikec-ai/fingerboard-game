import * as T from 'three';
import { nodes } from './map.ts';
import { seed } from './land.ts';

// The tracks divide the field into beds. Leave a wider threshing
// apron at the junction for the field hands and a margin at the fences.
const tracks = ['h0', 'h11', 'lane'].map((key) => {
  const [x, z] = nodes.farm;
  const dx = nodes[key][0] - x,
    dz = nodes[key][1] - z;
  return (u: number, v: number) => {
    const t = T.MathUtils.clamp(((u - x) * dx + (v - z) * dz) / (dx * dx + dz * dz), 0, 1);
    return Math.hypot(u - x - t * dx, v - z - t * dz);
  };
});

function margin(x: number, z: number) {
  return Math.min(
    x + 6.24,
    -3.47 - x,
    z - 1.66 - 0.13 * Math.cos(x * 4),
    4.8 - z,
    x - 0.84 * (z - 3.54) + 6.16,
    Math.hypot(x + 4.38, z - 3.06) - 0.78,
    Math.hypot(x + 5.09, z - 3.15) - 0.24,
    Math.hypot(x + 3.16, z - 5.81) - 1.17,
    Math.hypot(x + 2.97, z - 1.31) - 1.04,
    ...tracks.map((d) => d(x, z) - 0.34),
  );
}

export function farm(): T.Group {
  const group = new T.Group();
  group.name = 'Harvest field';
  const random = seed(8503);
  const positions: number[] = [],
    colors: number[] = [];
  const vec = (x: number, y: number, z: number) => new T.Vector3(x, y, z);
  const ray = (a: number, r: number, y = 0) => vec(r * Math.cos(a), y, r * Math.sin(a));
  const shift = (p: T.Vector3, d: T.Vector3, s = 1) => p.clone().addScaledVector(d, s);
  function triangle(a: T.Vector3, b: T.Vector3, c: T.Vector3, hue: T.Color, v = 1, w = v) {
    positions.push(a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z);
    colors.push(hue.r, hue.g, hue.b, hue.r * v, hue.g * v, hue.b * v, hue.r * w, hue.g * w, hue.b * w);
  }
  function stem(a: T.Vector3, b: T.Vector3, width: T.Vector3, hue: T.Color) {
    const p = shift(a, width, -1),
      q = shift(b, width);
    triangle(p, shift(a, width), q, hue, 1, 1.8);
    triangle(p, q, shift(b, width, -1), hue, 1.8);
  }

  function wheat(x: number, z: number) {
    const p = vec(x, 0.004, z);
    const phase = x * 5 + z * 3;
    const h = 0.245 + 0.105 * random() + 0.028 * Math.sin(phase);
    const a = random() * Math.PI * 2;
    const bend = ray(a, 0.055 * random(), h);
    bend.x += 0.035 + 0.017 * Math.sin(phase);
    const base = shift(p, bend);
    const straw = new T.Color(0xb07b26).lerp(new T.Color(0xe4b243), random());
    const glume = new T.Color(0xd58c21).lerp(new T.Color(0xffdf81), random());
    const axis = ray(a, 0.006);
    stem(p, base, axis, straw);
    stem(p, base, ray(a + Math.PI / 2, 0.005), straw);
    // Bent flag leaves with pale tips, alternating on opposite sides.
    for (const side of [-1, 1]) {
      const root = shift(p, bend, 0.39 + side * 0.19);
      const knee = shift(root, ray(a, side * 0.055, h * 0.25));
      const end = shift(knee, ray(a, side * 0.056, -0.04 * random()));
      const width = ray(a + Math.PI / 2, 0.014);
      const left = shift(knee, width),
        right = shift(knee, width, -1);
      triangle(root, left, right, straw, 1.6);
      triangle(left, right, end, straw, 1, 2);
    }
    // A pointed ear with overlapping scales and fine projecting awns.
    const tip = shift(base, bend, 0.39);
    const mid = base.clone().lerp(tip, 0.43);
    const ring = Array.from({ length: 4 }, (_, i) => shift(mid, ray(a + (i * Math.PI) / 2, 0.025)));
    for (let i = 0; i < 4; i++) {
      const u = ring[i],
        v = ring[(i + 1) % 4];
      triangle(base, u, v, glume, 1.25);
      triangle(tip, v, u, glume, 0.85);
      const angle = a + ((i + 0.5) * Math.PI) / 2;
      const outward = ray(angle, 0.017);
      const husk = shift(shift(u.clone().lerp(v, 0.5), bend, 0.1), outward);
      triangle(u, v, husk, glume, 1, 1.47);
      const scale = shift(shift(husk, bend, -0.12), outward, -0.28);
      triangle(base, u, scale, glume, 0.83, 1.2);
      triangle(base, scale, v, glume, 1.28, 0.91);
      const awn = shift(tip, ray(angle, 0.045, 0.027 + random() * 0.039));
      triangle(husk, husk.clone().lerp(v, 0.18), awn, glume, 1.4);
    }
  }

  function tuft(x: number, z: number) {
    const p = vec(x, 0.004, z);
    const leaf = new T.Color(0x3f571e).lerp(new T.Color(0x939333), random());
    for (let i = 0; i < 8; i++) {
      const a = i * 2.4 + random(),
        w = ray(a + Math.PI / 2, 0.018);
      triangle(
        shift(p, w),
        shift(p, w, -1),
        shift(p, ray(a, 0.04 + 0.08 * random(), 0.04 + 0.13 * random())),
        leaf,
        1,
        2.1,
      );
    }
    if (random() > 0.12) return;
    const centre = shift(p, ray(random() * 6, 0.047, 0.17 + 0.12 * random()));
    stem(p, centre, vec(0.006, 0, 0), leaf);
    const petal = new T.Color(random() < 0.68 ? 0xe93912 : 0xffefae);
    for (let i = 0; i < 7; i++) {
      const rim = (j: number) => shift(centre, ray((j * Math.PI * 2) / 7, 0.046, 0.012 + 0.017 * random()));
      triangle(centre, rim(i), rim(i + 1), petal, 0.95, 1.32);
    }
  }

  // Slightly curved drill lines, with ragged margins and occasional skips.
  for (let row = 0; row < 32; row++) {
    for (let j = 0; j < 43; j++) {
      const z = 1.54 + j * 0.079 + random() * 0.047;
      const x = -6.26 + row * 0.09 + random() * 0.059 + 0.043 * Math.sin(z * 4);
      const edge = margin(x, z);
      if (edge < -0.095) continue;
      if (edge < 0.02 || random() < 0.065) {
        if (random() < 0.62) tuft(x, z);
        continue;
      }
      // Mottled soil beneath the stems provides contact shading without
      // projecting hundreds of tiny high-frequency shadows onto the ground.
      const root = vec(x, 0.006 + random() * 0.003, z);
      const soil = new T.Color(0x59361c).multiplyScalar(0.65 + random() * 0.7);
      const points = Array.from({ length: 5 }, (_, i) => shift(root, ray(i * Math.PI * 0.4, 0.092)));
      for (let k = 1; k < 4; k++) triangle(points[0], points[k], points[k + 1], soil);
      wheat(x, z);
    }
  }
  const geometry = new T.BufferGeometry();
  geometry.setAttribute('position', new T.Float32BufferAttribute(positions, 3));
  geometry.setAttribute('color', new T.Float32BufferAttribute(colors, 3));
  geometry.computeVertexNormals();
  const field = new T.Mesh(
    geometry,
    new T.MeshStandardMaterial({
      vertexColors: true,
      side: T.DoubleSide,
      roughness: 0.89,
    }),
  );
  field.receiveShadow = true;
  group.add(field);
  return group;
}
