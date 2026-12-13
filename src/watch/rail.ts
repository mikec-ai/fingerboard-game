import * as THREE from 'three';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

import { metal } from './render/finishes.ts';
const LAP_SECONDS = 65;
const TRACK_GAUGE = 0.45;
const AXLE_HEIGHT = 0.185;
const DRIVER_RADIUS = 0.139;
const COACH_SPACING = 1.79;
const START_OFFSET = 3.0017686; // Arc length from x = −3 to the station midpoint.
const TAU = 2 * Math.PI;

/** Evaluate the analytic route by distance so car spacing stays fixed over the climbs. */
class Route extends THREE.Curve<THREE.Vector3> {
  constructor() {
    super();
  }
  override arcLengthDivisions = 2048;

  override getPoint(t: number, target = new THREE.Vector3()) {
    const a = t * TAU,
      s = Math.sin(a);
    const r = 9.15 + 5.7 * s ** 10;
    return target.set(r * s, 0.16 + 0.65 * s * s, r * Math.cos(a));
  }

  pose(node: THREE.Object3D, fraction: number) {
    const t = this.getUtoTmapping(THREE.MathUtils.euclideanModulo(fraction, 1), 0);
    const a = t * TAU,
      s = Math.sin(a),
      c = Math.cos(a);
    const r = 9.15 + 5.7 * s ** 10,
      dr = 57 * s ** 9 * c;
    this.getPoint(t, node.position);
    // Heading around world Y, then grade around local Z. The train faces +X.
    node.rotation.set(0, a - Math.atan2(dr, r), Math.atan2(1.3 * s * c, Math.hypot(r, dr)), 'YXZ');
  }
}

// The train's local +X points down the line. The outside of the curve is +Z.
export function railway() {
  const group = new THREE.Group();
  group.name = 'The lake express';
  const engine = new THREE.Group();
  engine.name = 'Locomotive';
  group.add(engine);

  const brass = metal('brass', 0xffffff, true);
  const iron = new THREE.MeshStandardMaterial({ vertexColors: true, metalness: 0.55, roughness: 0.43 });
  const enamel = new THREE.MeshStandardMaterial({ vertexColors: true, metalness: 0.21, roughness: 0.35 });
  const light = new THREE.MeshStandardMaterial({
    color: 0xffedb3,
    emissive: 0x924721,
    emissiveIntensity: 0.75,
    vertexColors: true,
  });
  light.name = 'light';
  const glass = new THREE.MeshStandardMaterial({
    vertexColors: true,
    metalness: 0.51,
    roughness: 0.14,
    emissive: 0x50301d,
  });
  glass.name = 'light';
  const gold = 0xefbb67;
  const black = 0x192021;
  const crimson = 0x83201b;
  const ivory = 0xe4c186;
  const steel = 0xc3bbb1;
  const parts = new Map<THREE.Material, THREE.BufferGeometry[]>();
  const frame = new THREE.Matrix4();
  const local = new THREE.Matrix4();
  const rotation = new THREE.Quaternion();
  const scale = new THREE.Vector3();
  const position = new THREE.Vector3();
  const cube = new THREE.BoxGeometry();
  const drum = new THREE.CylinderGeometry(1, 1, 1, 16);
  const cap = new THREE.SphereGeometry(1, 12, 6, 0, TAU, 0, Math.PI / 2);

  // Bake the rigid details together by finish. The vertex tints allow each
  // carriage to have its own livery without creating a draw call per part.
  function part(
    geometry: THREE.BufferGeometry,
    material: THREE.Material,
    tint: number,
    x: number,
    y: number,
    z: number,
    sx: number,
    sy: number,
    sz: number,
    rx = 0,
    ry = 0,
    rz = 0,
  ) {
    rotation.setFromEuler(new THREE.Euler(rx, ry, rz));
    local.compose(position.set(x, y, z), rotation, scale.set(sx, sy, sz));
    const shape = geometry.clone().applyMatrix4(local.premultiply(frame));
    const count = shape.getAttribute('position').count;
    const colors = new Float32Array(count * 3);
    const color = new THREE.Color(tint);
    for (let i = 0; i < count; i++) color.toArray(colors, i * 3);
    shape.setAttribute('color', new THREE.BufferAttribute(colors, 3));
    if (!parts.has(material)) parts.set(material, []);
    parts.get(material)!.push(shape);
  }

  function assemble(parent: THREE.Group) {
    for (const [material, geometries] of parts) {
      const mesh = new THREE.Mesh(mergeGeometries(geometries), material);
      mesh.castShadow = material.name !== 'light';
      mesh.receiveShadow = true;
      parent.add(mesh);
      for (const geometry of geometries) geometry.dispose();
    }
    parts.clear();
    frame.identity();
  }

  function box(
    material: THREE.Material,
    tint: number,
    x: number,
    y: number,
    z: number,
    length: number,
    height: number,
    width: number,
    tilt = 0,
  ) {
    part(cube, material, tint, x, y, z, length, height, width, 0, 0, tilt);
  }

  function cylinder(
    material: THREE.Material,
    tint: number,
    x: number,
    y: number,
    z: number,
    radius: number,
    height: number,
    axis: 'x' | 'y' | 'z' = 'y',
  ) {
    part(
      drum,
      material,
      tint,
      x,
      y,
      z,
      radius,
      height,
      radius,
      axis === 'z' ? Math.PI / 2 : 0,
      0,
      axis === 'x' ? Math.PI / 2 : 0,
    );
  }

  const route = new Route();
  const distance = route.getLength();
  const spans = 24;
  const steps = 8;
  const samples = spans * steps;
  const blue = 0x1b4052;
  const edge = 0x41697b;
  const marker = new THREE.Object3D();
  function at(fraction: number) {
    route.pose(marker, fraction);
    marker.updateMatrix();
    frame.copy(marker.matrix);
  }

  // Each profile is swept along the grade. Duplicate each crease, so polished
  // railheads catch the light independently of their webs and the dark deck.
  type Profile = [number, number][];
  function sweep(material: THREE.Material, tint: number, profile: Profile, divisions = samples) {
    const coords: number[] = [],
      indices: number[] = [];
    const stride = 2 * (profile.length - 1);
    const point = new THREE.Vector3();
    for (let j = 0; j <= divisions; j++) {
      at(j / divisions);
      for (let k = 0; k < profile.length - 1; k++) {
        const base = coords.length / 3;
        for (const [z, y] of [profile[k], profile[k + 1]]) {
          point.set(0, y, z).applyMatrix4(frame);
          coords.push(point.x, point.y, point.z);
        }
        if (j < divisions)
          indices.push(base, base + stride, base + 1, base + 1, base + stride, base + stride + 1);
      }
    }
    const strip = new THREE.BufferGeometry();
    strip.setAttribute('position', new THREE.Float32BufferAttribute(coords, 3));
    strip.setAttribute('uv', new THREE.Float32BufferAttribute(new Float32Array((coords.length / 3) * 2), 2));
    strip.setIndex(indices);
    strip.computeVertexNormals();
    frame.identity();
    part(strip, material, tint, 0, 0, 0, 1, 1, 1);
    strip.dispose();
  }
  sweep(iron, blue, [
    [0.44, -0.1],
    [0.44, -0.01],
    [0.42, 0],
    [-0.42, 0],
    [-0.44, -0.01],
    [-0.44, -0.1],
    [0.44, -0.1],
  ]);
  for (const side of [-1, 1]) {
    const z = (side * TRACK_GAUGE) / 2;
    sweep(iron, steel, [
      [z + 0.014, 0.033],
      [z + 0.014, 0.068],
      [z + 0.028, 0.071],
      [z + 0.028, 0.092],
      [z - 0.028, 0.092],
      [z - 0.028, 0.071],
      [z - 0.014, 0.068],
      [z - 0.014, 0.033],
    ]);
    const lip: Profile = [
      [0.447 * side, -0.076],
      [0.447 * side, -0.055],
    ];
    sweep(brass, gold, side > 0 ? lip : lip.reverse());
  }
  for (let i = 0; i < samples * 1.25; i++) {
    at(i / (samples * 1.25));
    box(enamel, i % 3 === 0 ? 0x54382e : 0x342925, 0, 0.016, 0, 0.134, 0.04, 0.807);
  }

  // Suspended bowstring trusses taper at both approaches. Only the two
  // abutments touch the watch face, leaving the wheel train free to turn.
  const ends = new THREE.Vector3(),
    start = new THREE.Vector3();
  const strap = new THREE.PlaneGeometry();
  const rivet = new THREE.CircleGeometry(1, 6);
  function beam(a: THREE.Vector3, b: THREE.Vector3, thickness: number, width: number, tint: number) {
    const delta = b.clone().sub(a);
    frame.makeRotationFromEuler(
      new THREE.Euler(
        0,
        Math.atan2(-delta.z, delta.x),
        Math.atan2(delta.y, Math.hypot(delta.x, delta.z)),
        'YXZ',
      ),
    );
    frame.setPosition(position.lerpVectors(a, b, 0.5));
    box(iron, tint, 0, 0, 0, delta.length() + 0.011, thickness, width);
  }
  for (let span = 0; span < spans; span++) {
    const ground = span === 0 || span === spans / 2;
    at(span / spans);
    if (ground) {
      box(iron, blue, 0, -0.128, 0, 0.85, 0.072, 0.814);
      box(brass, gold, 0, -0.143, 0, 0.88, 0.014, 0.847);
    }
    const depth = Math.min(0.476, marker.position.y - 0.032);
    if (!ground) {
      box(iron, blue, 0, -depth, 0, 0.089, 0.047, 0.831);
      for (const side of [-1, 1]) {
        box(iron, edge, 0, -(depth + 0.1) / 2, side * 0.405, 0.094, depth - 0.061, 0.078);
        box(brass, gold, 0, -depth, side * 0.405, 0.121, 0.049, 0.102);
      }
    }
    for (const side of [-1, 1]) {
      for (let k = 0; k <= steps; k++) {
        const u = k / steps;
        at((span + u) / spans);
        const clearance = Math.min(0.476, marker.position.y - 0.032);
        const sag = 0.108 + (clearance - 0.108) * (1 - 2.85 * u * (1 - u));
        ends.set(0, -sag, side * 0.402).applyMatrix4(frame);
        if (k > 0 && k < steps && sag > 0.169) {
          box(iron, edge, 0, -(sag + 0.1) / 2, side * 0.402, 0.032, sag - 0.082, 0.037);
          part(rivet, brass, gold, 0, -sag, side * 0.433, 0.027, 0.027, 1, 0, side < 0 ? Math.PI : 0);
        }
        if (k > 0 && sag > 0.153) {
          // Cross braces are thin brass straps on the outer face of each arch.
          const upper = ends.clone().addScaledVector(new THREE.Vector3(0, 1, 0), sag - 0.093);
          const delta = upper.clone().sub(start);
          frame.makeRotationFromEuler(
            new THREE.Euler(
              0,
              Math.atan2(-delta.z, delta.x),
              Math.atan2(delta.y, Math.hypot(delta.x, delta.z)),
              'YXZ',
            ),
          );
          frame.setPosition(position.lerpVectors(start, upper, 0.5));
          part(
            strap,
            brass,
            0xbc8e52,
            0,
            0,
            side * 0.025,
            delta.length(),
            0.022,
            1,
            0,
            side < 0 ? Math.PI : 0,
          );
        }
        if (k > 0) {
          beam(start, ends, 0.054, 0.056, blue);
          part(
            strap,
            brass,
            gold,
            0,
            -0.017,
            side * 0.029,
            start.distanceTo(ends) + 0.006,
            0.009,
            1,
            0,
            side < 0 ? Math.PI : 0,
          );
        }
        start.copy(ends);
      }
    }
  }
  strap.dispose();
  rivet.dispose();
  assemble(group);

  function chassis(length: number, color: number) {
    box(iron, black, 0, 0.268, 0, length, 0.096, 0.523);
    box(enamel, color, 0, 0.312, 0, length + 0.02, 0.065, 0.602);
    box(iron, 0x383738, 0, 0.35, 0, length + 0.025, 0.009, 0.607);
    for (const side of [-1, 1]) box(brass, gold, 0, 0.35, side * 0.304, length + 0.025, 0.011, 0.009);
    for (const end of [-1, 1]) {
      box(iron, black, end * (length / 2 + 0.055), 0.265, 0, 0.145, 0.05, 0.087);
      for (const side of [-1, 1]) {
        cylinder(iron, black, end * (length / 2 + 0.03), 0.304, side * 0.18, 0.046, 0.065, 'x');
      }
    }
  }

  chassis(1.59, crimson);
  // Cover the tops of the driving wheels with rolled mudguards.
  const drivers = [-0.526, -0.19, 0.146, 0.482];
  const guard = new THREE.CylinderGeometry(0.154, 0.154, 1, 16, 1, false, Math.PI - 0.71, 1.42);
  const points = guard.getAttribute('position');
  for (let i = 0; i < points.count; i++) {
    if (points.getX(i) === 0 && points.getZ(i) === 0) points.setZ(i, -0.154 * Math.cos(0.71));
  }
  for (const x of drivers) {
    for (const side of [-1, 1]) {
      part(guard, iron, black, x, 0.093 + DRIVER_RADIUS, side * 0.264, 1, 0.088, 1, Math.PI / 2);
      part(guard, brass, gold, x, 0.093 + DRIVER_RADIUS, side * 0.309, 0.97, 0.007, 0.97, Math.PI / 2);
    }
  }
  guard.dispose();
  // Bend a subdivided sheet across the car, including the thin end returns.
  function canopy(x: number, y: number, length: number, seams: number, color: number) {
    const sheet = new THREE.BoxGeometry(1, 1, 1, 1, 1, 14);
    const positions = sheet.getAttribute('position');
    for (let i = 0; i < positions.count; i++) {
      const z = positions.getZ(i);
      positions.setY(i, positions.getY(i) * 0.026 + 0.085 * (1 - z * z * 4));
    }
    sheet.computeVertexNormals();
    part(sheet, iron, color, x, y, 0, length, 1, 0.66);
    for (let j = 0; j <= seams; j++) {
      const at = x + (length - 0.033) * (j / seams - 0.5);
      part(sheet, iron, 0x35404a, at, y + 0.005, 0, 0.012, 1, 0.663);
    }
    // Close the arched gable under the end of the metal sheeting.
    const end = sheet.clone();
    const verts = end.getAttribute('position');
    for (let i = 0; i < verts.count; i++) {
      if (positions.getY(i) < 0.085 * (1 - positions.getZ(i) ** 2 * 4)) verts.setY(i, -0.04);
    }
    end.computeVertexNormals();
    part(end, iron, 0x25343b, x, y - 0.006, 0, length - 0.072, 1, 0.58);
    end.dispose();
    sheet.dispose();
    for (const side of [-1, 1]) {
      box(iron, black, x, y - 0.024, side * 0.311, length, 0.032, 0.03);
      box(brass, gold, x, y - 0.01, side * 0.33, length, 0.013, 0.006);
    }
  }

  const pin = new THREE.CylinderGeometry(1, 1, 1, 6);
  function stud(x: number, y: number, z: number, r = 0.009) {
    part(pin, brass, gold, x, y, z, r, r, r, Math.PI / 2);
  }
  // Rolled steel boiler with a riveted smokebox flange and polished bands.
  cylinder(iron, 0x2a3333, 0.203, 0.551, 0, 0.201, 1.026, 'x');
  cylinder(iron, black, 0.588, 0.551, 0, 0.208, 0.27, 'x');
  for (const x of [-0.278, -0.121, 0.151, 0.448, 0.713]) {
    cylinder(brass, gold, x, 0.551, 0, 0.211, 0.017, 'x');
  }
  cylinder(iron, black, 0.73, 0.551, 0, 0.195, 0.034, 'x');
  cylinder(iron, steel, 0.751, 0.551, 0, 0.16, 0.012, 'x');
  cylinder(iron, black, 0.765, 0.551, 0, 0.149, 0.023, 'x');
  for (let i = 0; i < 16; i++) {
    const a = (TAU * i) / 16;
    part(
      pin,
      iron,
      steel,
      0.749,
      0.551 + 0.18 * Math.cos(a),
      0.18 * Math.sin(a),
      0.009,
      0.012,
      0.009,
      0,
      0,
      Math.PI / 2,
    );
  }
  cylinder(brass, gold, 0.788, 0.551, 0, 0.038, 0.031, 'x');
  box(iron, steel, 0.807, 0.551, 0, 0.019, 0.019, 0.166);
  box(iron, black, 0.747, 0.747, 0, 0.085, 0.138, 0.072);
  cylinder(brass, gold, 0.758, 0.796, 0, 0.071, 0.107, 'x');
  cylinder(iron, black, 0.814, 0.796, 0, 0.061, 0.012, 'x');
  cylinder(light, 0xffffff, 0.822, 0.796, 0, 0.051, 0.009, 'x');
  for (const side of [-1, 1]) {
    cylinder(brass, gold, 0.22, 0.599, side * 0.225, 0.009, 0.979, 'x');
    cylinder(iron, 0xc97e49, 0.176, 0.457, side * 0.207, 0.013, 0.899, 'x');
    for (const x of [-0.19, 0.275, 0.616]) box(brass, gold, x, 0.599, side * 0.207, 0.014, 0.021, 0.047);
    cylinder(iron, black, 0.622, 0.285, side * 0.271, 0.064, 0.19, 'x');
    cylinder(brass, gold, 0.712, 0.285, side * 0.271, 0.066, 0.018, 'x');
    for (let i = 0; i < 15; i++) stud(-0.75 + i * 0.107, 0.317, side * 0.303);
    for (const x of [-0.702, -0.404]) {
      cylinder(brass, gold, x, 0.544, side * 0.307, 0.008, 0.316);
      box(iron, black, x, 0.226, side * 0.321, 0.02, 0.162, 0.013);
    }
    for (const y of [0.16, 0.241]) box(iron, steel, -0.553, y, side * 0.337, 0.333, 0.015, 0.051);
  }

  const stack = new THREE.LatheGeometry(
    [
      [0.12, 0.71],
      [0.12, 0.77],
      [0.084, 0.784],
      [0.07, 0.806],
      [0.072, 0.897],
      [0.108, 0.968],
      [0.109, 0.987],
      [0.086, 0.987],
      [0.052, 0.855],
      [0, 0.855],
    ].map(([r, y]) => new THREE.Vector2(r, y)),
    24,
  );
  part(stack, iron, black, 0.514, 0, 0, 1, 1, 1);
  stack.dispose();
  cylinder(brass, gold, 0.514, 0.786, 0, 0.092, 0.013);
  const rim = new THREE.TorusGeometry(0.109, 0.009, 6, 24);
  part(rim, brass, gold, 0.514, 0.978, 0, 1, 1, 1, Math.PI / 2);
  rim.dispose();
  for (const [x, r] of [
    [-0.034, 0.102],
    [0.289, 0.068],
  ]) {
    cylinder(iron, black, x, 0.754, 0, r + 0.018, 0.063);
    cylinder(brass, gold, x, 0.783, 0, r, 0.108);
    part(cap, brass, gold, x, 0.836, 0, r, r * 0.72, r);
    cylinder(brass, gold, x, 0.839, 0, r + 0.007, 0.009);
  }
  for (const side of [-1, 1]) {
    cylinder(iron, black, -0.205, 0.819, side * 0.062, 0.018, 0.178);
    cylinder(brass, gold, -0.205, 0.892, side * 0.062, 0.034, 0.049);
  }
  box(enamel, crimson, -0.543, 0.577, 0, 0.488, 0.454, 0.56);
  box(brass, gold, -0.543, 0.814, 0, 0.553, 0.029, 0.64);
  canopy(-0.543, 0.838, 0.601, 4, 0x283338);
  box(iron, black, -0.556, 0.938, 0, 0.215, 0.027, 0.193);
  box(iron, 0x46575c, -0.556, 0.958, 0, 0.232, 0.019, 0.214);
  for (const side of [-1, 1]) {
    box(brass, gold, -0.544, 0.651, side * 0.282, 0.375, 0.233, 0.019);
    for (const x of [-0.628, -0.46]) box(glass, 0x626363, x, 0.651, side * 0.296, 0.139, 0.192, 0.011);
    box(iron, black, -0.543, 0.696, side * 0.302, 0.344, 0.014, 0.008);
    box(brass, gold, -0.543, 0.44, side * 0.283, 0.246, 0.09, 0.02);
    box(iron, black, -0.543, 0.44, side * 0.295, 0.227, 0.072, 0.008);
    for (const x of [-0.63, -0.456]) stud(x, 0.44, side * 0.301);
    for (const x of [-0.593, -0.558, -0.528, -0.493]) {
      box(brass, gold, x, 0.44, side * 0.303, 0.009, 0.043, 0.008);
    }
    for (const y of [0.421, 0.459]) {
      box(brass, gold, -0.543, y, side * 0.303, 0.033, 0.007, 0.008);
    }
  }

  assemble(engine);
  const cars = [engine];
  const coaches = [0x12514c, 0x1c394c, 0x12514c];
  for (const [index, color] of coaches.entries()) {
    const coach = new THREE.Group();
    coach.name = 'Coach ' + (index + 1);
    group.add(coach);
    cars.push(coach);
    chassis(1.594, color);
    box(enamel, color, 0, 0.564, 0, 1.505, 0.424, 0.56);
    box(enamel, ivory, 0, 0.654, 0, 1.512, 0.238, 0.572);
    box(brass, gold, 0, 0.527, 0, 1.526, 0.02, 0.585);
    canopy(0, 0.794, 1.622, 9, 0x50606a);
    for (const x of [-0.48, 0, 0.48]) {
      cylinder(iron, black, x, 0.902, 0, 0.042, 0.039);
      cylinder(iron, steel, x, 0.925, 0, 0.057, 0.012);
      part(cap, iron, 0x808786, x, 0.93, 0, 0.057, 0.013, 0.057);
    }
    for (const side of [-1, 1]) {
      box(iron, black, side * 0.763, 0.553, 0, 0.039, 0.38, 0.215);
      box(enamel, color, side * 0.785, 0.557, 0, 0.009, 0.352, 0.177);
      box(glass, 0x614634, side * 0.795, 0.643, 0, 0.009, 0.135, 0.121);
      for (let window = -3; window <= 3; window++) {
        const x = window * 0.205;
        const end = Math.abs(window) === 3;
        if (end) {
          box(enamel, color, x, 0.553, side * 0.286, 0.201, 0.406, 0.01);
          cylinder(brass, gold, x + 0.091, 0.523, side * 0.314, 0.007, 0.253);
          box(iron, steel, x, 0.246, side * 0.308, 0.204, 0.016, 0.068);
        }
        box(iron, 0x462819, x, 0.65, side * 0.294, 0.169, 0.192, 0.013);
        const glowing = (window + index) % 3 === 0;
        box(glowing ? light : glass, glowing ? 0xffae69 : 0x60686b, x, 0.65, side * 0.303, 0.146, 0.17, 0.01);
        box(glass, 0x87959a, x, 0.717, side * 0.308, 0.146, 0.036, 0.005);
        box(iron, black, x, 0.699, side * 0.309, 0.148, 0.009, 0.008);
        if ((window + index) % 2 === 0) {
          box(enamel, 0x8d3821, x - 0.055, 0.629, side * 0.311, 0.035, 0.131, 0.006);
        }
        box(iron, 0x977343, x, 0.455, side * 0.289, 0.171, 0.107, 0.012);
        box(enamel, color, x, 0.455, side * 0.297, 0.159, 0.096, 0.006);
      }
      box(brass, gold, 0, 0.376, side * 0.283, 1.45, 0.009, 0.018);
      box(brass, gold, 0, 0.761, side * 0.289, 1.49, 0.01, 0.019);
      for (const x of [-0.536, 0.536]) {
        cylinder(iron, black, x, AXLE_HEIGHT, side * 0.221, 0.099, 0.088, 'z');
        cylinder(iron, steel, x, AXLE_HEIGHT, side * 0.268, 0.061, 0.013, 'z');
        cylinder(brass, gold, x, AXLE_HEIGHT, side * 0.277, 0.031, 0.014, 'z');
        box(iron, black, x, 0.222, side * 0.282, 0.257, 0.035, 0.026);
      }
    }
    assemble(coach);
  }
  const centers = cars.map((car) => car.position);

  const wheels = new THREE.Group();
  const radius = DRIVER_RADIUS;
  for (const x of drivers) {
    for (const side of [-1, 1]) {
      cylinder(iron, black, x, 0.093 + radius, side * 0.226, radius, 0.075, 'z');
      cylinder(iron, steel, x, 0.093 + radius, side * 0.267, radius * 0.94, 0.009, 'z');
      cylinder(iron, black, x, 0.093 + radius, side * 0.272, radius * 0.83, 0.01, 'z');
      cylinder(brass, gold, x, 0.093 + radius, side * 0.282, 0.041, 0.022, 'z');
    }
  }
  assemble(wheels);
  const spokes = new THREE.InstancedMesh(
    new THREE.BoxGeometry(0.241, 0.018, 0.012),
    new THREE.MeshStandardMaterial({ color: crimson, metalness: 0.32, roughness: 0.47 }),
    drivers.length * 12,
  );
  spokes.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
  spokes.frustumCulled = false;
  spokes.receiveShadow = true;
  wheels.add(spokes);
  engine.add(wheels);
  for (const side of [-1, 1]) {
    box(iron, steel, -0.022, 0, side * 0.301, 1.048, 0.035, 0.019);
    for (const x of drivers) cylinder(brass, gold, x, 0, side * 0.316, 0.025, 0.014, 'z');
  }
  const rods = new THREE.Group();
  assemble(rods);
  engine.add(rods);
  pin.dispose();
  cube.dispose();
  drum.dispose();
  cap.dispose();

  const steam = steamPlume();
  engine.add(steam.plume);

  // Opening the second station adds a five-second stop under the sign.
  // Measure dwell from the moment of the decision to avoid teleporting.
  let serviceSince: number | undefined;
  function update(seconds: number, service = false) {
    if (service) serviceSince ??= seconds;
    else serviceSince = undefined;
    let running = seconds;
    if (serviceSince !== undefined) {
      const arrival = (0.5 + (START_OFFSET + COACH_SPACING) / distance) * LAP_SECONDS;
      const first = serviceSince + THREE.MathUtils.euclideanModulo(arrival - serviceSince, LAP_SECONDS);
      if (seconds > first) {
        const phase = seconds - first;
        const cycle = LAP_SECONDS + 5;
        running = first + Math.floor(phase / cycle) * LAP_SECONDS + Math.max(0, (phase % cycle) - 5);
      }
    }
    const fraction = running / LAP_SECONDS - START_OFFSET / distance;
    for (let i = 0; i < cars.length; i++) route.pose(cars[i], fraction - (i * COACH_SPACING) / distance);
    const crank = (-fraction * distance) / radius;
    rods.position.set(0.065 * Math.cos(crank), 0.093 + radius + 0.065 * Math.sin(crank), 0);
    let i = 0;
    for (const x of drivers) {
      for (const side of [-1, 1]) {
        for (let j = 0; j < 6; j++) {
          frame.makeRotationZ(crank + (j * Math.PI) / 6).setPosition(x, 0.093 + radius, side * 0.281);
          spokes.setMatrixAt(i++, frame);
        }
      }
    }
    spokes.instanceMatrix.needsUpdate = true;
    steam.update(seconds);
  }

  update(0);
  return { group, update, engine, centers };
}

// One seeded, mipmapped turbulence field, sampled by all camera-facing billows.
function steamPlume() {
  const n = 128;
  const pixels = new Uint8Array(n * n * 4);
  let seed = 73;
  const grid = Float32Array.from({ length: n * n }, () => {
    seed = (Math.imul(1664525, seed) + 1013904223) | 0;
    return (seed >>> 0) / 4294967296;
  });
  function noise(x: number, y: number) {
    const u = Math.floor(x),
      v = Math.floor(y);
    const a = THREE.MathUtils.smoothstep(x - u, 0, 1);
    const b = THREE.MathUtils.smoothstep(y - v, 0, 1);
    const i = u + n * v;
    return (
      (1 - b) * ((1 - a) * grid[i] + a * grid[i + 1]) + b * ((1 - a) * grid[i + n] + a * grid[i + n + 1])
    );
  }
  for (let i = 0; i < n * n; i++) {
    const x = ((i % n) + 0.5) / n,
      y = (Math.floor(i / n) + 0.5) / n;
    const u = x + 0.24 * noise(x * 5, y * 5);
    const v = y + 0.24 * noise(x * 5 + 6, y * 5);
    let density = 0;
    for (let f = 4; f <= 64; f *= 2) density += (2 / f) * noise(u * f, v * f);
    const fade = 1 - THREE.MathUtils.smoothstep(Math.hypot(x - 0.5, y - 0.5), 0.06, 0.5);
    pixels.fill(140 + Math.floor(115 * density), i * 4, i * 4 + 3);
    pixels[i * 4 + 3] = 255 * fade * THREE.MathUtils.smoothstep(density, 0.23, 0.8);
  }
  const map = new THREE.DataTexture(pixels, n, n);
  map.generateMipmaps = true;
  map.magFilter = THREE.LinearFilter;
  map.minFilter = THREE.LinearMipmapLinearFilter;
  map.needsUpdate = true;
  const material = new THREE.ShaderMaterial({
    uniforms: { cloud: { value: map } },
    transparent: true,
    depthWrite: false,
    vertexShader: `
      varying vec2 tex; varying float opacity;
      void main() {
        tex = uv;
        vec4 p = modelViewMatrix * instanceMatrix[3];
        p.xy += mat2(instanceMatrix) * position.xy;
        opacity = instanceMatrix[2].z;
        gl_Position = projectionMatrix * p;
      }`,
    fragmentShader: `
      uniform sampler2D cloud;
      varying vec2 tex; varying float opacity;
      void main() {
        vec4 puff = texture2D(cloud, tex);
        gl_FragColor = vec4(puff.rgb * vec3(1., .96, .91), puff.a * opacity);
        #include <tonemapping_fragment>
        #include <colorspace_fragment>
      }`,
  });
  const plume = new THREE.InstancedMesh(new THREE.PlaneGeometry(), material, 24);
  plume.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
  plume.frustumCulled = false;
  plume.name = 'Steam';
  const transform = new THREE.Matrix4();
  function update(seconds: number) {
    for (let i = 0; i < plume.count; i++) {
      const age = (seconds / 1.72 + i / plume.count) % 1;
      const phase = i * 2.4;
      const size = 0.16 + age * (0.95 + 0.22 * Math.sin(phase));
      const opacity = 0.47 * (1 - age) ** 1.55 * Math.min(1, age * 32);
      const twist = phase + (i % 2 ? -1 : 1) * age * 2;
      const c = Math.cos(twist) * size,
        s = Math.sin(twist) * size;
      transform.set(c, -s, 0, 0, s, c, 0, 0, 0, 0, opacity, 0, 0, 0, 0, 1);
      transform.setPosition(
        0.514 - 1.65 * age ** 1.36,
        1.012 + age ** 0.78 * (1.12 + 0.11 * Math.sin(phase)),
        0.21 * Math.sin(phase + seconds) * age,
      );
      plume.setMatrixAt(i, transform);
    }
    plume.instanceMatrix.needsUpdate = true;
  }
  return { plume, update };
}
