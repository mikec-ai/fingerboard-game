import * as T from 'three';
import { herbarium, florets, type Wildflower } from './herbarium.ts';

// Several strips lean out from each root. Arch the top away from the crown
// and taper the lower edge so a clump also reads from the overhead view.
export function meadow(random: () => number) {
  const points: number[] = [],
    normals: number[] = [],
    colors: number[] = [],
    uv: number[] = [],
    index: number[] = [];
  function litter(x: number, z: number, angle: number) {
    const dx = Math.cos(angle),
      dz = Math.sin(angle);
    const r = 0.012 + random() * 0.015;
    const tint = 0.46 + random() * 0.55;
    const i = points.length / 3;
    for (let j = 0; j < 3; j++) {
      for (let k = 0; k < 2; k++) {
        const u = (j - 1) * r,
          v = (2 * k - 1) * r;
        points.push(x + dx * u + dz * v, j === 1 ? 0.003 : 0.004 + random() * 0.009, z + dz * u - dx * v);
        normals.push((j - 1) * -0.36 * dx, 0.94, (j - 1) * -0.36 * dz);
        colors.push(tint, tint * (0.76 + random() * 0.35), tint * 0.85);
        uv.push((3 + j / 2) / 4, k / 4);
      }
    }
    for (let j = 0; j <= 2; j += 2) index.push(i + j, i + j + 1, i + j + 2, i + j + 2, i + j + 1, i + j + 3);
  }
  function clump(x: number, z: number, r: number, flowers = false, kind?: Wildflower) {
    const halfWidth = r * 0.68;
    const phase = random() * Math.PI * 2;
    const count = r < 0.085 ? 3 : 5;
    const bloom = (kind ? florets.indexOf(kind) : Math.floor(random() * florets.length)) + 8;
    const olive = random();
    for (let i = 0; i < count; i++) {
      const phi = phase + i * 2.4;
      const dx = Math.cos(phi),
        dz = Math.sin(phi);
      const bloomStem = flowers && i === 1;
      const tile = bloomStem ? bloom : Math.floor(8 * random());
      const height = (bloomStem ? 1.54 : 0.66 + 0.62 * random()) * r;
      const shade = 0.8 + random() * 0.34;
      const offset = points.length / 3;
      function pair(t: number, radius: number, width: number, light: number) {
        for (let j = 0; j < 2; j++) {
          const side = (j * 2 - 1) * halfWidth * width;
          const lift = r * radius;
          points.push(x + dx * lift + dz * side, t * height, z + dz * lift - dx * side);
          normals.push(dx * 0.44 + dz * side, 0.8, dz * 0.44 - dx * side);
          const value = shade * light;
          colors.push(value * (0.79 + olive * 0.35), value, value * (0.95 + random() * 0.08));
          uv.push(((tile % 4) + j) / 4, 1 - (Math.floor(tile / 4) + 1 - t) / 4);
        }
      }
      pair(0, 0.12, 0.72, 0.35);
      pair(0.54, 0.29, 0.98, 0.94);
      pair(1, bloomStem ? 0.33 : 0.85, 1.17, 1.16);
      for (let j = 0; j < 4; j += 2) {
        const v = offset + j;
        index.push(v, v + 1, v + 2, v + 2, v + 1, v + 3);
      }
    }
  }
  function build() {
    const geometry = new T.BufferGeometry();
    geometry.setAttribute('position', new T.Float32BufferAttribute(points, 3));
    geometry.setAttribute('normal', new T.Float32BufferAttribute(normals, 3));
    geometry.setAttribute('color', new T.Float32BufferAttribute(colors, 3));
    geometry.setAttribute('uv', new T.Float32BufferAttribute(uv, 2));
    geometry.setIndex(index);
    const material = new T.MeshStandardMaterial({
      map: herbarium(),
      side: T.DoubleSide,
      alphaTest: 0.32,
      vertexColors: true,
      roughness: 0.92,
    });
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
  return { clump, litter, build };
}
