import { surface, type Surface } from './surface.ts';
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
  caps?: boolean;
  angle?: number;
  warp?: (
    x: number,
    y: number,
    z: number,
    angle: number,
    row: number,
  ) => [x: number, y: number, z: number, tone: number];
};

// Soft form shadows that fit through the seams between garments, where
// a whole-watch shadow texel can cover an entire arm. Bake once on the
// close portrait. Integrate projected areas of the main body volumes
// against each vertex normal in the resting pose.
const volumes = [
  [0, 352, 0, 20],
  [0, 306, 0, 19],
  [0, 271, 0, 33],
  [0, 211, 0, 30],
  [0, 164, 0, 31],
  [-48, 275, 0, 18],
  [48, 275, 0, 18],
  [-50, 239, 0, 15],
  [50, 239, 0, 15],
];
function occlude(geometry: T.BufferGeometry) {
  const { position, normal, color } = geometry.attributes;
  for (let i = 0; i < position.count; i++) {
    const y = position.getY(i);
    if (y < 100) continue;
    const x = position.getX(i),
      z = position.getZ(i);
    const nx = normal.getX(i),
      ny = normal.getY(i),
      nz = normal.getZ(i);
    let projected = 0;
    for (let j = 0; j < volumes.length; j++) {
      const sphere = volumes[j];
      const dx = sphere[0] - x,
        dy = sphere[1] - y,
        dz = sphere[2] - z;
      const facing = dx * nx + dy * ny + dz * nz;
      if (facing <= 0) continue;
      const r2 = sphere[3] * sphere[3];
      const d2 = dx * dx + dy * dy + dz * dz + r2 * 0.56;
      projected += (facing * r2) / (d2 * Math.sqrt(d2));
    }
    const factor = 1 / (1 + 0.89 * projected * T.MathUtils.smoothstep(y, 100, 167));
    color.setXYZ(i, color.getX(i) * factor, color.getY(i) * factor, color.getZ(i) * factor);
  }
}

// Tailoring uses horizontal cross sections. A partial angular sweep makes
// an apron. A full sweep makes a closed garment with softly shaded pleats.
export class Tailor {
  private positions: number[] = [];
  private colors: number[] = [];
  private surfaces: number[] = [];
  private finishes = new Map<number, Surface>();
  private finishId: number = surface.wool;
  finishFor(color: number, id: Surface) {
    this.finishes.set(color, id);
  }
  resetFinishes() {
    this.finishes.clear();
  }
  private dye(color: number) {
    this.shade.setHex(color);
    this.finishId = this.finishes.get(color) ?? surface.wool;
  }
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
    this.surfaces.push(this.finishId);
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
    this.dye(color);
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
        const px = x + w * r * Math.sin(angle),
          pz = z + d * r * Math.cos(angle);
        if (cut.warp) {
          const [u, v, t, tone] = cut.warp(px, y, pz, angle, row);
          this.vertex(u, v, t, skin, shade * tone);
        } else this.vertex(px, y, pz, skin, shade);
        if (row === 0 || j === sides) continue;
        const a = base + j,
          b = base + ((j + 1) % count);
        this.triangles.push(a - count, b - count, a, a, b - count, b);
      }
    }
    if (!open && cut.caps !== false) {
      const top = start + last * count;
      for (let j = 1; j < sides - 1; j++) {
        this.triangles.push(start, start + j + 1, start + j, top, top + j, top + j + 1);
      }
    }
  }

  // Turn one profile directly into the shared mesh. Depth increases out
  // from a shoulder, breast or back. A change of metal starts a new ring
  // so a sharp lip retains both its highlight and its own material ID.
  bezel(
    joint: number,
    center: [number, number, number],
    axis: 'front' | 'back' | number,
    sides: number,
    rings: readonly [radius: number, depth: number, color: number][],
  ) {
    const [x, y, z] = center;
    const side = typeof axis === 'number' ? axis : axis === 'front' ? 1 : -1;
    let first = this.positions.length / 3;
    const ring = (radius: number, depth: number) => {
      const start = this.positions.length / 3;
      for (let i = 0; i < sides; i++) {
        const a = (i * 2 * Math.PI) / sides;
        const u = radius * Math.cos(a),
          v = radius * Math.sin(a);
        if (typeof axis === 'number') this.vertex(x + side * depth, y + v, z - side * u, joint, 1);
        else this.vertex(x + side * u, y + v, z + side * depth, joint, 1);
      }
      return start;
    };
    for (let k = 0; k < rings.length; k++) {
      const [radius, depth, paint] = rings[k];
      this.dye(paint);
      if (k && paint !== rings[k - 1][2]) first = ring(rings[k - 1][0], rings[k - 1][1]);
      const next = ring(radius, depth);
      if (k)
        for (let i = 0; i < sides; i++) {
          const j = (i + 1) % sides;
          this.triangles.push(first + i, first + j, next + i, next + i, first + j, next + j);
        }
      first = next;
    }
    for (let i = 1; i < sides - 1; i++) this.triangles.push(first, first + i, first + i + 1);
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
    // Most seams span just three control points. Limit the arc-length
    // table in proportion to the number of samples that will use it.
    curve.arcLengthDivisions = Math.min(200, points.length * 8);
    const geometry = new T.TubeGeometry(curve, points.length * 2, width, 5, false);
    this.dye(color);
    this.append(joint, geometry, 1, 0, false);
  }

  append(joint: number, geometry: T.BufferGeometry, scale: number, chin: number, face = true) {
    const { position, normal, color, surface: region } = geometry.attributes;
    const base = this.positions.length / 3;
    if (face) this.faceNormals.push({ first: base, normal });
    for (let i = 0; i < position.count; i++) {
      if (color) this.shade.fromBufferAttribute(color, i);
      if (face) this.finishId = region?.getX(i) ?? surface.enamel;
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
    g.setAttribute('surface', new T.Uint8BufferAttribute(this.surfaces, 1));
    g.setAttribute('skinIndex', new T.Uint16BufferAttribute(this.joints, 4));
    g.setAttribute('skinWeight', new T.Float32BufferAttribute(this.weights, 4));
    g.setIndex(this.triangles);
    g.computeVertexNormals();
    const normals = g.getAttribute('normal');
    for (const { first, normal } of this.faceNormals) {
      for (let i = 0; i < normal.count; i++)
        normals.setXYZ(first + i, normal.getX(i), normal.getY(i), normal.getZ(i));
    }
    if (this.detailed) occlude(g);
    return g;
  }
}
