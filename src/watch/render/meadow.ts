import * as T from 'three';

// The pale tips of leaves share a soft sky normal on both sides, so they
// remain luminous when the sun drops behind them. One indexed mesh per town.
export function meadow(random: () => number) {
  const points: number[] = [],
    normals: number[] = [],
    colors: number[] = [],
    index: number[] = [];
  const stem = new T.Color(0x678039),
    pollen = new T.Color(0xffae28);
  const green = [0x6b8238, 0x8d8637, 0x547331, 0x496938, 0x657432, 0x998a47].map((hex) => new T.Color(hex));
  const blooms = [0xffcc50, 0xe96442, 0xffeed1, 0x9279c4, 0xf4e5c3].map((hex) => new T.Color(hex));
  function vertex(x: number, y: number, z: number, c: T.Color, k: number, dx = 0, dz = 0) {
    points.push(x, y, z);
    colors.push(c.r * k, c.g * k, c.b * k);
    normals.push(dx, 0.86, dz);
    return points.length / 3 - 1;
  }
  function flower(x: number, z: number, h: number, tint: T.Color) {
    const a = random() * Math.PI * 2;
    const u = 0.027 * Math.sin(a),
      v = 0.027 * Math.cos(a);
    const i = vertex(x - 0.003, 0, z, stem, 0.35);
    vertex(x + 0.003, 0, z, stem, 0.35);
    x += u;
    z += v;
    vertex(x, h, z, stem, 1);
    vertex(x + 0.004, h, z, stem, 1);
    index.push(i, i + 2, i + 1, i + 1, i + 2, i + 3);
    const r = 0.018 + random() * 0.017;
    const center = vertex(x, h, z, pollen, 1.38);
    for (let p = 0; p < 6; p++) {
      const q = a + (p * Math.PI) / 3,
        dx = Math.cos(q) * r,
        dz = Math.sin(q) * r;
      const s = vertex(x + dx * 0.79 - dz * 0.38, h + 0.006, z + dz * 0.79 + dx * 0.38, tint, 0.82);
      vertex(x + dx, h + 0.013 + random() * 0.012, z + dz, tint, 1.5);
      vertex(x + dx * 0.79 + dz * 0.38, h + 0.01, z + dz * 0.79 - dx * 0.38, tint, 1.2);
      index.push(center, s, s + 1, center, s + 1, s + 2);
    }
  }
  function clump(x: number, z: number, r: number, flowers = false) {
    const tint = green[Math.floor(random() * green.length)];
    const count = Math.floor(6 + 94 * r);
    for (let j = 0; j < count; j++) {
      const a = j * 2.4 + random() * 0.4,
        dx = Math.sin(a),
        dz = Math.cos(a);
      const extent = r * (0.28 + 0.94 * random());
      const h = r * (0.57 + random() * 0.6) - extent * 0.32;
      const w = Math.min(0.02, r * 0.142) * (0.38 + 0.74 * random());
      const u = x + dx * extent * 0.54,
        v = z + dz * extent * 0.54;
      const i = vertex(u - w * dz, 0, v + w * dx, tint, 0.32);
      vertex(u + w * dz, 0, v - w * dx, tint, 0.32);
      vertex(
        u + dx * extent * 0.19 - w * dz,
        0.68 * h,
        v + dz * extent * 0.19 + w * dx,
        tint,
        0.88,
        0.51 * dx,
        0.51 * dz,
      );
      vertex(
        u + dx * extent * 0.19 + w * dz,
        0.68 * h,
        v + dz * extent * 0.19 - w * dx,
        tint,
        0.96,
        0.51 * dx,
        0.51 * dz,
      );
      vertex(x + dx * extent, h, z + dz * extent, tint, 1.07 + random() * 0.32, 0.15 * dx, 0.15 * dz);
      index.push(i, i + 1, i + 2, i + 2, i + 1, i + 3, i + 2, i + 3, i + 4);
    }
    if (!flowers) return;
    const bloom = blooms[Math.floor(random() * blooms.length)];
    for (let i = 0; i < 3; i++)
      flower(
        x + Math.sin(i * 2.4) * r * 0.51,
        z + Math.cos(i * 2.4) * r * 0.51,
        Math.max(0.09, r * 1.1) + random() * 0.072,
        bloom,
      );
  }
  function build() {
    const geometry = new T.BufferGeometry();
    geometry.setAttribute('position', new T.Float32BufferAttribute(points, 3));
    geometry.setAttribute('color', new T.Float32BufferAttribute(colors, 3));
    geometry.setAttribute('normal', new T.Float32BufferAttribute(normals, 3));
    geometry.setIndex(index);
    const material = new T.MeshStandardMaterial({ vertexColors: true, roughness: 0.87, side: T.DoubleSide });
    material.onBeforeCompile = (shader) => {
      shader.fragmentShader = shader.fragmentShader.replace(
        '#include <normal_fragment_begin>',
        T.ShaderChunk.normal_fragment_begin.replace('normal *= faceDirection;', ''),
      );
    };
    const field = new T.Mesh(geometry, material);
    field.name = 'Meadow';
    field.receiveShadow = true;
    return field;
  }
  return { clump, build };
}
