import { BufferGeometry, Float32BufferAttribute, Uint8BufferAttribute, Color } from 'three';
import type { Surface } from '../surface.ts';

export type Finish = readonly [surface: Surface, pigment: number];
type Ring = readonly [height: number, radius: number, depth?: number, forward?: number, shade?: number];
type Point = readonly [x: number, y: number, z: number];
type Axis = 'up' | 'front' | 1 | -1;

// One indexed sheet for all turned parts. Distances are in thousandths
// of a head. Adjacent profiles split normals at a hard machined edge.
export class Lathe {
  private positions: number[] = [];
  private colors: number[] = [];
  private surfaces: number[] = [];
  private indices: number[] = [];
  private pigment = new Color();

  // Minute marks, ribs and inlays follow the actual profile in angle
  // space. A tapered strip adds only two triangles per span.
  inlay(
    finish: Finish,
    axis: 'up' | 'front',
    center: Point,
    count: number,
    profile: readonly [height: number, radius: number, depth: number, angle: number, halfAngle: number][],
  ) {
    const [region, hex] = finish;
    const [cx, cy, cz] = center;
    const { r, g, b } = this.pigment.setHex(hex);
    for (let i = 0; i < count; i++) {
      let first = true;
      for (const [h, w, d, angle, halfAngle] of profile) {
        const a = this.surfaces.length;
        for (const side of [-1, 1]) {
          const theta = (i * Math.PI * 2) / count + angle + side * halfAngle;
          const u = w * Math.sin(theta),
            v = d * Math.cos(theta);
          this.positions.push(
            (cx + u) / 1000,
            (cy + (axis === 'up' ? h : -v)) / 1000,
            (cz + (axis === 'up' ? v : h)) / 1000,
          );
          this.colors.push(r, g, b);
          this.surfaces.push(region);
        }
        if (!first) this.indices.push(a - 2, a - 1, a, a, a - 1, a + 1);
        first = false;
      }
    }
  }

  turn(finish: Finish, axis: Axis, center: Point, sides: number, rings: readonly Ring[], flute = 0) {
    const [region, hex] = finish;
    const [cx, cy, cz] = center;
    const { r, g, b } = this.pigment.setHex(hex);
    let previous = -1,
      count = 0;
    for (const [h, w, d = w, offset = 0, shade = 1] of rings) {
      // At the pole join a fan to one vertex. This preserves the normal
      // at the tip of a domed lens and avoids collapsed triangles.
      const start = this.surfaces.length,
        n = w === 0 ? 1 : sides;
      for (let j = 0; j < n; j++) {
        const a = (j * Math.PI * 2) / sides;
        const cut = j % 2 ? flute : 0;
        const u = w * Math.sin(a) * (1 - cut),
          v = d * Math.cos(a) * (1 - cut) + offset;
        let x = u,
          y = h,
          z = v;
        if (axis === 'front') {
          y = -v;
          z = h;
        } else if (axis !== 'up') {
          x = h * axis;
          y = -u * axis;
        }
        this.positions.push((cx + x) / 1000, (cy + y) / 1000, (cz + z) / 1000);
        const tone = shade * (1 - 2 * cut);
        this.colors.push(r * tone, g * tone, b * tone);
        this.surfaces.push(region);
      }
      if (previous >= 0) {
        for (let j = 0; j < sides; j++) {
          const a = previous + (j % count),
            b = previous + ((j + 1) % count);
          const c = start + (j % n),
            d = start + ((j + 1) % n);
          if (a !== b) this.indices.push(a, b, c);
          if (c !== d) this.indices.push(c, b, d);
        }
      }
      previous = start;
      count = n;
    }
  }

  finish() {
    const g = new BufferGeometry();
    g.setAttribute('position', new Float32BufferAttribute(this.positions, 3));
    g.setAttribute('color', new Float32BufferAttribute(this.colors, 3));
    g.setAttribute('surface', new Uint8BufferAttribute(this.surfaces, 1));
    g.setIndex(this.indices);
    g.computeVertexNormals();
    return g;
  }
}
