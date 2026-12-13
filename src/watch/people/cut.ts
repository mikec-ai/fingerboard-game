import * as T from 'three';

type Section = readonly [
  height: number,
  halfWidth: number,
  halfDepth: number,
  lateral?: number,
  forward?: number,
];
type Skin = number | readonly [joint: number, next: number, start: number, end: number];
type Cut = {
  sections?: number;
  folds?: number;
  pleat?: number;
  arc?: number;
  angle?: number;
};

// Tailoring uses horizontal cross sections. A partial angular sweep makes
// an apron. A full sweep makes a closed garment with softly shaded pleats.
export class Tailor {
  private positions: number[] = [];
  private colors: number[] = [];
  private joints: number[] = [];
  private weights: number[] = [];
  private triangles: number[] = [];
  private shade = new T.Color();
  private faceNormals: { first: number; normal: T.BufferAttribute | T.InterleavedBufferAttribute }[] = [];
  readonly detailed: boolean;
  constructor(detailed: boolean) {
    this.detailed = detailed;
  }
  get indexCount() {
    return this.triangles.length;
  }

  private vertex(x: number, y: number, z: number, skin: Skin, light: number) {
    const i = this.positions.length / 3;
    this.positions.push(x, y, z);
    const c = this.shade;
    this.colors.push(c.r * light, c.g * light, c.b * light);
    if (typeof skin === 'number') {
      this.joints.push(skin, 0, 0, 0);
      this.weights.push(1, 0, 0, 0);
    } else {
      const [a, b, lo, hi] = skin;
      const t = T.MathUtils.smoothstep(y, lo, hi);
      this.joints.push(a, b, 0, 0);
      this.weights.push(1 - t, t, 0, 0);
    }
    return i;
  }

  loft(skin: Skin, color: number, rings: readonly Section[], cut: Cut = {}) {
    this.shade.setHex(color);
    const arc = cut.arc ?? Math.PI;
    const sides = cut.sections ?? (this.detailed ? 14 : 7);
    const open = arc < Math.PI;
    const count = sides + Number(open);
    const start = this.positions.length / 3;
    const last = rings.length - 1;
    for (let row = 0; row <= last; row++) {
      const [y, w, d, x = 0, z = 0] = rings[row];
      const base = start + row * count;
      for (let j = 0; j < count; j++) {
        const angle = (cut.angle ?? 0) + arc * ((j * 2) / sides - 1);
        const fold = cut.folds ? Math.cos(cut.folds * angle + (0.38 * row) / last) : 0;
        const r = 1 + fold * (cut.pleat ?? 0.03);
        const shade = 0.94 + fold * 0.15 - 0.15 * Number(row === 0) - 0.07 * Number(row === last);
        this.vertex(x + w * r * Math.sin(angle), y, z + d * r * Math.cos(angle), skin, shade);
        if (row === 0 || j === sides) continue;
        const a = base + j,
          b = base + ((j + 1) % count);
        this.triangles.push(a - count, b - count, a, a, b - count, b);
      }
    }
    if (!open) {
      const top = start + last * count;
      for (let j = 1; j < sides - 1; j++) {
        this.triangles.push(start, start + j + 1, start + j, top, top + j, top + j + 1);
      }
    }
  }

  // Small domed details like brass buttons, thumbs and gathered knots.
  bead(joint: number, color: number, x: number, y: number, z: number, w: number, h = w, d = w) {
    this.loft(
      joint,
      color,
      [
        [y - h, w * 0.22, d * 0.22, x, z],
        [y - h * 0.62, w * 0.79, d * 0.79, x, z],
        [y, w, d, x, z],
        [y + h * 0.62, w * 0.79, d * 0.79, x, z],
        [y + h, w * 0.22, d * 0.22, x, z],
      ],
      { sections: 7 },
    );
  }

  line(joint: number, color: number, width: number, ...points: [number, number, number][]) {
    const curve = new T.CatmullRomCurve3(points.map(([x, y, z]) => new T.Vector3(x, y, z)));
    const geometry = new T.TubeGeometry(curve, points.length * 2, width, 5, false);
    this.shade.setHex(color);
    this.append(joint, geometry, 1, 0, false);
  }

  append(joint: number, geometry: T.BufferGeometry, scale: number, chin: number, face = true) {
    const { position, normal, color } = geometry.attributes;
    const base = this.positions.length / 3;
    if (face) this.faceNormals.push({ first: base, normal });
    for (let i = 0; i < position.count; i++) {
      if (color) this.shade.fromBufferAttribute(color, i);
      this.vertex(
        position.getX(i) * scale,
        position.getY(i) * scale + chin,
        position.getZ(i) * scale,
        joint,
        1,
      );
    }
    const index = geometry.getIndex();
    if (index) {
      for (let i = 0; i < index.count; i++) this.triangles.push(base + index.getX(i));
    } else {
      for (let i = 0; i < position.count; i++) this.triangles.push(base + i);
    }
  }

  finish() {
    const g = new T.BufferGeometry();
    g.setAttribute('position', new T.Float32BufferAttribute(this.positions, 3));
    g.setAttribute('color', new T.Float32BufferAttribute(this.colors, 3));
    g.setAttribute('skinIndex', new T.Uint16BufferAttribute(this.joints, 4));
    g.setAttribute('skinWeight', new T.Float32BufferAttribute(this.weights, 4));
    g.setIndex(this.triangles);
    g.computeVertexNormals();
    const normals = g.getAttribute('normal');
    for (const { first, normal } of this.faceNormals) {
      for (let i = 0; i < normal.count; i++)
        normals.setXYZ(first + i, normal.getX(i), normal.getY(i), normal.getZ(i));
    }
    return g;
  }
}
