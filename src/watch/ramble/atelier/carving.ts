import * as T from 'three';

export const { cos, sin, PI } = Math;
export const radius = 58;
export const width = 2 * radius * Math.tan(PI / 8);
export const floor = -4.26;
export const dusk = 0x151323,
  wood = 0x552f28,
  oak = 0x754030,
  gilt = 0xd59851,
  brass = 0x9e6238,
  iron = 0x25222b;
type XYZ = [number, number, number];
type Coat = number | T.Material;
const unit = new T.BoxGeometry();
const sheet = new T.PlaneGeometry();

// Every bay is built looking towards the centre of the room. Bake the
// window light and the recess shading once, then merge by painted finish.
export class Carving {
  private timber = new T.MeshBasicMaterial({ vertexColors: true });
  private groups = new Map<
    T.Material,
    { points: number[]; colors: number[]; uv: number[]; indices: number[] }
  >();
  bay = 0;
  private put(tone: Coat, shape: T.BufferGeometry, at: XYZ, scale: XYZ, roll = 0, lit = true) {
    const mat = typeof tone === 'number' ? this.timber : tone;
    if (!this.groups.has(mat)) this.groups.set(mat, { points: [], colors: [], uv: [], indices: [] });
    const data = this.groups.get(mat)!;
    const m = new T.Matrix4()
      .makeRotationZ(roll)
      .scale(new T.Vector3(...scale))
      .setPosition(...at);
    const p = shape.attributes.position,
      uv = shape.attributes.uv,
      n = shape.attributes.normal;
    const start = data.points.length / 3;
    const a = (PI * this.bay) / 4,
      c = cos(a),
      s = sin(a);
    const v = new T.Vector3(),
      color = new T.Color(typeof tone === 'number' ? tone : 0xffffff);
    for (let i = 0; i < p.count; i++) {
      const { x, y, z } = v.fromBufferAttribute(p, i).applyMatrix4(m);
      data.points.push(c * x + s * (z - radius), y, c * (z - radius) - s * x);
      data.uv.push(uv.getX(i), uv.getY(i));
      if (mat === this.timber) {
        const nx = n.getX(i) * cos(roll) - n.getY(i) * sin(roll);
        const ny = n.getY(i) * cos(roll) + n.getX(i) * sin(roll);
        const incidence = 0.53 + 0.33 * n.getZ(i) + 0.42 * ny - 0.29 * nx;
        const pool = Math.max(0.25, 1 - Math.abs(y - 13) * 0.028);
        const relief = Math.min(1, 0.52 + 0.061 * z);
        const beams = 0.87 + 0.14 * sin(x * 0.265 + a) + 0.067 * cos(y * 0.44 + x * 0.19);
        const light = lit ? Math.max(0.08, incidence) * pool * relief * beams : 1;
        data.colors.push(color.r * light + 0.004, color.g * light + 0.004, color.b * light + 0.009);
      }
    }
    if (shape.index) for (const i of shape.index.array) data.indices.push(start + i);
    else for (let i = 0; i < p.count; i++) data.indices.push(start + i);
  }
  box(color: number, x: number, y: number, z: number, w: number, h: number, d: number, angle = 0) {
    this.put(color, unit, [x, y, z], [w, h, d], angle);
  }
  plane(coat: Coat, x: number, y: number, z: number, w: number, h: number, angle = 0, uv?: [number, number]) {
    const plate = uv ? sheet.clone() : sheet;
    if (uv) {
      const attr = plate.attributes.uv;
      for (let i = 0; i < attr.count; i++) attr.setX(i, uv[0] + uv[1] * attr.getX(i));
    }
    this.put(coat, plate, [x, y, z], [w, h, 1], angle, false);
  }
  disc(coat: Coat, x: number, y: number, z: number, r: number, segments = 48) {
    this.put(coat, new T.CircleGeometry(r, segments), [x, y, z], [1, 1, 1], 0, false);
  }
  column(color: number, x: number, z: number, profile: [number, number][], sides = 12, lit = true) {
    const path = profile.map(([y, r]) => new T.Vector2(r, y));
    this.put(color, new T.LatheGeometry(path, sides), [x, 0, z], [1, 1, 1], 0, lit);
  }
  ring(color: number, x: number, y: number, z: number, r: number, t: number, arc = 2 * PI) {
    this.put(
      color,
      new T.TorusGeometry(r, t, 5, Math.ceil((r > 3 ? 8 : r > 1 ? 5 : 2.3) * arc), arc),
      [x, y, z],
      [1, 1, 1],
    );
  }
  band(color: number, x: number, y: number, z: number, r: number, tilt: number, slope: number) {
    this.put(color, new T.TorusGeometry(r, 0.18, 4, 36).rotateY(tilt), [x, y, z], [1, 1, 1], slope);
  }
  finish() {
    const group = new T.Group();
    group.name = 'The watchmaker’s atelier';
    for (const [m, b] of this.groups) {
      const g = new T.BufferGeometry();
      g.setAttribute('position', new T.Float32BufferAttribute(b.points, 3));
      g.setAttribute('uv', new T.Float32BufferAttribute(b.uv, 2));
      if (b.colors.length) g.setAttribute('color', new T.Float32BufferAttribute(b.colors, 3));
      g.setIndex(b.indices);
      const mesh = new T.Mesh(g, m);
      mesh.name = m.name || 'Carved walnut, brass and glass';
      group.add(mesh);
    }
    return group;
  }
}
