import {
  BoxGeometry, BufferGeometry, CylinderGeometry, ExtrudeGeometry, Group, LatheGeometry,
  Mesh, MeshStandardMaterial, Path, Shape, TorusGeometry, Vector2,
} from 'three';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

function finish(color: number, metalness: number, roughness: number) {
  return new MeshStandardMaterial({ color, metalness, roughness });
}

const brass = finish(0xe3a851, 0.88, 0.26);
const bright = finish(0xffd784, 0.9, 0.2);
const patina = finish(0x905729, 0.77, 0.38);
const enamel = finish(0x12605a, 0.31, 0.27);
const ebony = finish(0x162623, 0.38, 0.23);
const rubber = finish(0x141410, 0.08, 0.65);
const nickel = finish(0xcbd5d6, 0.91, 0.2);

// Bake static fittings by finish so a bank of screws or graduations costs
// one draw call. Keep the moving bell parts in their own local frames.
class Assembly {
  private parts = new Map<MeshStandardMaterial, BufferGeometry[]>();

  add(material: MeshStandardMaterial, geometry: BufferGeometry) {
    let batch = this.parts.get(material);
    if (!batch) {
      batch = [];
      this.parts.set(material, batch);
    }
    batch.push(geometry.index ? geometry.toNonIndexed() : geometry);
  }

  turn(material: MeshStandardMaterial, profile: [number, number][]) {
    const points = profile.map(([radius, height]) => new Vector2(radius, height));
    this.add(material, new LatheGeometry(points, 72));
  }

  build(name: string) {
    const group = new Group();
    group.name = name;
    for (const [material, parts] of this.parts) {
      const mesh = new Mesh(mergeGeometries(parts), material);
      mesh.castShadow = true;
      mesh.receiveShadow = true;
      group.add(mesh);
    }
    return group;
  }
}

export function makeBell(): Group {
  const foot = new Assembly();
  foot.turn(rubber, [[0, 0], [0.74, 0], [0.764, 0.015], [0.764, 0.056], [0, 0.056]]);
  foot.turn(ebony, [
    [0, 0.035], [0.775, 0.035], [0.803, 0.048], [0.82, 0.072], [0.82, 0.098],
    [0.812, 0.114], [0.784, 0.133], [0.759, 0.138], [0.748, 0.15],
    [0.737, 0.191], [0.68, 0.236], [0.647, 0.247], [0, 0.247],
  ]);
  foot.turn(brass, [[0.748, 0.144], [0.76, 0.15], [0.76, 0.169], [0.753, 0.177], [0.732, 0.177]]);
  foot.turn(patina, [[0.22, 0.24], [0.22, 0.344], [0, 0.344]]);
  const bell = foot.build('Bell');

  const dome = new Assembly();
  // A turned lip and two recessed witness lines catch the studio highlights.
  dome.turn(brass, [
    [0.648, 0.32], [0.67, 0.3], [0.703, 0.3], [0.724, 0.315], [0.726, 0.337],
    [0.719, 0.355], [0.693, 0.377], [0.68, 0.392], [0.67, 0.423], [0.663, 0.475],
    [0.659, 0.54], [0.644, 0.646], [0.614, 0.752], [0.569, 0.85], [0.508, 0.933],
    [0.44, 0.999], [0.359, 1.052], [0.273, 1.088], [0.18, 1.11], [0.082, 1.117],
    [0.067, 1.11], [0.067, 1.074], [0.28, 1.04], [0.57, 0.83], [0.648, 0.32],
  ]);
  dome.turn(bright, [[0.721, 0.317], [0.73, 0.322], [0.73, 0.334], [0.722, 0.34]]);
  for (const [radius, y] of [[0.671, 0.425], [0.667, 0.449]]) {
    dome.add(patina, new TorusGeometry(radius, 0.005, 6, 72).rotateX(Math.PI / 2).translate(0, y, 0));
  }
  dome.turn(bright, [[0.17, 1.105], [0.17, 1.117], [0.146, 1.135], [0.125, 1.135],
    [0.115, 1.155], [0.082, 1.155], [0.082, 1.108]]);
  bell.add(dome.build('Dome'));

  const button = new Assembly();
  button.turn(ebony, [[0.067, 0.98], [0.067, 1.32], [0, 1.32]]);
  button.turn(brass, [[0.063, 1.259], [0.1, 1.286], [0.179, 1.308], [0.205, 1.329],
    [0.216, 1.348], [0.216, 1.382], [0.202, 1.403], [0.17, 1.424], [0.105, 1.443], [0, 1.45]]);
  button.turn(bright, [[0.214, 1.349], [0.22, 1.355], [0.22, 1.365], [0.214, 1.37]]);
  bell.add(button.build('Plunger'));
  return bell;
}

const run = 3.45;
const rise = 1.18;
const slope = Math.atan2(rise, run);
const railStart = -3.76;

function surface(x: number) {
  return -x * rise / run;
}

function beam(from: number, to: number, width: number, height: number, offset: number, z: number) {
  const x = (from + to) / 2;
  return new BoxGeometry((to - from) / Math.cos(slope), height, width)
    .rotateZ(-slope).translate(x, surface(x) + offset, z);
}

function frame() {
  const casting = new Shape();
  casting.moveTo(-3.79, 0.065);
  casting.lineTo(-0.025, 0.065);
  casting.lineTo(-0.025, 0.104);
  casting.lineTo(-3.7, surface(-3.7) + 0.095);
  casting.quadraticCurveTo(-3.79, 1.38, -3.79, 1.282);
  casting.closePath();
  // Circular lightening ports follow the rising height of the casting.
  for (const [x, radius] of [[-3.105, 0.404], [-2.16, 0.268], [-1.47, 0.163], [-0.967, 0.088]]) {
    const hole = new Path();
    hole.absarc(x, surface(x) / 2 + 0.043, radius, 0, Math.PI * 2, true);
    casting.holes.push(hole);
  }
  return new ExtrudeGeometry(casting, {
    depth: 0.065, bevelThickness: 0.012, bevelSize: 0.012, bevelSegments: 2, curveSegments: 16,
  }).translate(0, 0, -0.0325);
}

export function makeRamp(): Group {
  const ramp = new Assembly();
  const side = frame();
  const railRadius = 0.05;
  const spacing = 0.235;
  // The marble is tangent to both rods along the programmed centerline.
  const railOffset = 0.3 - Math.sqrt((0.3 + railRadius) ** 2 - spacing ** 2) / Math.cos(slope);
  // End the circular rods just before they would intersect the worktop.
  const railEnd = -0.068;
  const rodCenter = (railStart + railEnd) / 2;
  const rodLength = (railEnd - railStart) / Math.cos(slope);
  const rod = new CylinderGeometry(railRadius, railRadius, rodLength, 20)
    .rotateZ(Math.PI / 2 - slope);
  for (const sign of [-1, 1]) {
    ramp.add(enamel, side.clone().translate(0, 0, sign * 0.355));
    ramp.add(nickel, rod.clone().translate(rodCenter, surface(rodCenter) + railOffset, sign * spacing));
    ramp.add(brass, beam(-3.73, -0.045, 0.092, 0.026, 0.12, sign * 0.355));
    ramp.add(brass, new BoxGeometry(3.79, 0.042, 0.112).translate(-1.948, 0.043, sign * 0.355));
    ramp.add(ebony, new BoxGeometry(3.81, 0.032, 0.13).translate(-1.948, 0.016, sign * 0.355));

    for (const x of [-3.68, -2.56, -1.77, -1.18, -0.71, -0.38]) {
      const y = surface(x) - 0.045;
      ramp.add(patina, new CylinderGeometry(0.064, 0.064, 0.025, 20)
        .rotateX(Math.PI / 2).translate(x, y, 0.407 * sign));
      ramp.add(bright, new CylinderGeometry(0.048, 0.048, 0.032, 6)
        .rotateX(Math.PI / 2).translate(x, y, 0.426 * sign));
    }
  }
  // A dark inset track and engraved brass scale between the rails.
  ramp.add(ebony, beam(-3.745, -0.33, 0.68, 0.07, -0.072, 0));
  for (let index = 0; index < 29; index++) {
    const x = -3.3 + index * 0.1;
    const major = index % 5 === 0;
    ramp.add(brass, beam(x, x + 0.016, major ? 0.219 : 0.082, 0.007, -0.034, 0));
  }
  // Rounded upper stop with a machined brass retaining pin.
  ramp.add(enamel, new BoxGeometry(0.105, 0.389, 0.717).translate(-3.787, 1.438, 0));
  ramp.add(brass, new CylinderGeometry(0.066, 0.066, 0.84, 24)
    .rotateX(Math.PI / 2).translate(-3.787, 1.634, 0));
  return ramp.build('Ramp');
}
