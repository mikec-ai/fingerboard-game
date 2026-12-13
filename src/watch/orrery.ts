import * as T from 'three';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

const tau = 2 * Math.PI;
const gold = 0xeab258,
  bright = 0xffdf94,
  bronze = 0xa55a2d,
  black = 0x182636;
const blue = 0x0e3550,
  red = 0xad3320,
  copper = 0xce7944;

// Engrave the same plate on every visit. The plate wraps in longitude.
function atlas() {
  if (typeof document === 'undefined') return null;
  const c = document.createElement('canvas');
  c.width = 1024;
  c.height = 512;
  const ctx = c.getContext('2d')!;
  let state = 4901;
  function rand() {
    state = (Math.imul(1664525, state) + 1013904223) >>> 0;
    return state / 4294967296;
  }
  const sky = ctx.createLinearGradient(0, 0, 0, c.height);
  sky.addColorStop(0, '#07142e');
  sky.addColorStop(0.45, '#123d70');
  sky.addColorStop(1, '#05132d');
  ctx.fillStyle = sky;
  ctx.fillRect(0, 0, 1024, 512);
  ctx.fillStyle = '#ffe6a8';
  for (let i = 0; i < 2000; i++) {
    ctx.globalAlpha = 0.18 + rand() * 0.74;
    ctx.fillRect(rand() * 1024, rand() * 512, 1 + rand() * 1.7, 1.5);
  }
  ctx.globalAlpha = 0.5;
  ctx.strokeStyle = '#ffd990';
  for (let i = 0; i < 24; i++) {
    const x = (i * 1024) / 24;
    ctx.lineWidth = i % 3 ? 0.8 : 1.6;
    ctx.beginPath();
    ctx.moveTo(x, 0);
    ctx.lineTo(x, 512);
    ctx.stroke();
    if (i < 12) {
      ctx.lineWidth = i === 6 ? 3 : 1;
      ctx.strokeRect(0, x, 1024, 0);
    }
  }
  ctx.globalAlpha = 1;
  ctx.font = 'italic 15px Georgia, serif';
  ctx.textAlign = 'center';
  const signs = [
    'Aries',
    'Taurus',
    'Gemini',
    'Cancer',
    'Leo',
    'Virgo',
    'Libra',
    'Scorpio',
    'Sagittarius',
    'Capricornus',
    'Aquarius',
    'Pisces',
  ];
  for (let i = 0; i < signs.length; i++) {
    const cx = (((i % 6) + 0.5) * 1024) / 6;
    const cy = (i < 6 ? 153 : 320) + (i % 2) * 22;
    ctx.fillText(signs[i], cx, cy + 49);
    ctx.beginPath();
    for (let j = 0; j < 6; j++) {
      const x = cx - 58 + j * 23;
      const y = cy + rand() * 67 - 36;
      const r = j % 3 ? 3 : 8;
      ctx.lineTo(x, y);
      ctx.fillRect(x - 1.6, y - r, 3.2, 2 * r);
      ctx.fillRect(x - r, y - 1.6, 2 * r, 3.2);
    }
    ctx.lineWidth = 1.5;
    ctx.stroke();
  }
  const map = new T.CanvasTexture(c);
  map.colorSpace = T.SRGBColorSpace;
  map.anisotropy = 4;
  return map;
}

// Machine a chamfered toothed annulus. An open centre leaves space for the
// wheel spokes and for sight lines through the mechanism from behind.
function wheel(teeth: number, pitch: number) {
  const p: number[] = [];
  const indices: number[] = [];
  const bore = pitch - 0.122;
  const profile = [
    [-0.33, -0.056],
    [-0.145, 0.042],
    [0.145, 0.042],
    [0.33, -0.056],
  ];
  for (let i = 0; i < teeth * 4; i++) {
    const [angle, height] = profile[i % 4];
    const a = ((Math.floor(i / 4) + angle) * tau) / teeth;
    const r = pitch + height;
    for (const [radius, z] of [
      [bore + 0.01, -0.064],
      [r - 0.009, -0.064],
      [r, -0.054],
      [r, 0.054],
      [r - 0.009, 0.064],
      [bore + 0.01, 0.064],
      [bore, 0.054],
      [bore, -0.054],
    ]) {
      p.push(Math.cos(a) * radius, Math.sin(a) * radius, z);
    }
    for (let j = 0; j < 8; j++) {
      const k = i * 8,
        l = ((i + 1) % (teeth * 4)) * 8,
        next = (j + 1) % 8;
      indices.push(k + j, l + j, k + next, l + j, l + next, k + next);
    }
  }
  const g = new T.BufferGeometry();
  g.setAttribute('position', new T.Float32BufferAttribute(p, 3));
  g.setIndex(indices);
  const flat = g.toNonIndexed();
  flat.computeVertexNormals();
  return flat;
}

export function orrery() {
  const group = new T.Group();
  group.name = 'The celestial engine';
  const brass = new T.MeshStandardMaterial({
    vertexColors: true,
    metalness: 0.78,
    roughness: 0.26,
    envMapIntensity: 1.8,
  });
  const lacquer = new T.MeshStandardMaterial({ vertexColors: true, metalness: 0.29, roughness: 0.24 });
  const map = atlas();
  const enamel = new T.MeshStandardMaterial({
    color: map ? 0xffffff : 0x123d70,
    map,
    metalness: 0.28,
    roughness: 0.28,
    emissive: 0x071a38,
    emissiveMap: map,
    emissiveIntensity: 0.75,
  });
  const sun = new T.MeshStandardMaterial({
    color: 0xffcb61,
    emissive: 0xff8d21,
    emissiveIntensity: 1.32,
    metalness: 0.54,
    roughness: 0.21,
  });
  const moon = new T.MeshStandardMaterial({
    color: 0xfff4d7,
    emissive: 0xaad4ff,
    emissiveIntensity: 0.48,
    metalness: 0.25,
    roughness: 0.19,
  });

  // Merge the rigid details within each moving assembly, keeping the pivots.
  const parts = new Map<T.Material, T.BufferGeometry[]>();
  const cube = new T.BoxGeometry();
  const sphere = new T.SphereGeometry(1, 12, 8);
  const axis = new T.Vector3(0, 1, 0);
  const frame = new T.Matrix4();
  function piece(
    g: T.BufferGeometry,
    tint: number,
    x = 0,
    y = 0,
    z = 0,
    material: T.Material = brass,
    scale = new T.Vector3(1, 1, 1),
    rotation = new T.Quaternion(),
  ) {
    const matrix = new T.Matrix4().compose(new T.Vector3(x, y, z), rotation, scale);
    const shape = g.index ? g.toNonIndexed() : g.clone();
    shape.applyMatrix4(matrix.premultiply(frame));
    if (material !== enamel) shape.deleteAttribute('uv');
    const colors = new Float32Array(shape.getAttribute('position').count * 3);
    const color = new T.Color(tint);
    for (let i = 0; i < colors.length; i += 3) color.toArray(colors, i);
    shape.setAttribute('color', new T.BufferAttribute(colors, 3));
    if (!parts.has(material)) parts.set(material, []);
    parts.get(material)!.push(shape);
  }
  function assemble(parent: T.Group) {
    for (const [material, geos] of parts) {
      const mesh = new T.Mesh(mergeGeometries(geos), material);
      mesh.castShadow = mesh.receiveShadow = true;
      parent.add(mesh);
    }
    frame.identity();
    parts.clear();
  }
  function pivot(parent: T.Group, name: string, x: number, y: number, z: number) {
    const part = new T.Group();
    part.position.set(x, y, z);
    part.name = name;
    parent.add(part);
    return part;
  }
  function turn(tint: number, points: number[][], count = 32, material = brass) {
    piece(
      new T.LatheGeometry(
        points.map(([r, y]) => new T.Vector2(r, y)),
        count,
      ),
      tint,
      0,
      0,
      0,
      material,
    );
  }
  function shaft(tint: number, from: number[], to: number[], radius: number, segments = 10) {
    const a = new T.Vector3(...from),
      b = new T.Vector3(...to);
    const mid = a.clone().lerp(b, 0.5);
    const rot = new T.Quaternion().setFromUnitVectors(axis, b.clone().sub(a).normalize());
    piece(
      new T.CylinderGeometry(radius, radius, a.distanceTo(b), segments),
      tint,
      mid.x,
      mid.y,
      mid.z,
      brass,
      undefined,
      rot,
    );
  }
  function belt(
    tint: number,
    radius: number,
    width: number,
    height: number,
    segments = 56,
    material = brass,
  ) {
    const inner = radius - width / 2,
      outer = radius + width / 2,
      y = height / 2;
    turn(
      tint,
      [
        [inner, -y],
        [outer, -y],
        [outer, y],
        [inner, y],
        [inner, -y],
      ],
      segments,
      material,
    );
  }
  function sphereAt(tint: number, radius: number, x: number, y: number, z: number, mat = brass) {
    piece(sphere, tint, x, y, z, mat, new T.Vector3(radius, radius, radius));
  }
  const centre = 3.18;
  // Turned ebonised foot with a fluted brass skirt.
  turn(
    black,
    [
      [0.62, 0],
      [0.632, 0.046],
      [0.61, 0.086],
      [0.551, 0.101],
      [0.51, 0.15],
      [0.51, 0.249],
      [0.46, 0.29],
      [0, 0.29],
    ],
    40,
    lacquer,
  );
  turn(
    gold,
    [
      [0.625, 0.041],
      [0.643, 0.058],
      [0.639, 0.084],
      [0.608, 0.098],
      [0.549, 0.111],
    ],
    40,
  );
  turn(
    gold,
    [
      [0.532, 0.205],
      [0.563, 0.222],
      [0.568, 0.258],
      [0.542, 0.275],
      [0.494, 0.282],
      [0.48, 0.311],
      [0, 0.311],
    ],
    40,
  );
  frame.makeTranslation(0, 0.31, 0);
  belt(blue, 0.393, 0.113, 0.009, 44, lacquer);
  belt(bright, 0.32, 0.012, 0.015, 44);
  for (let i = 0; i < 36; i++) {
    frame.makeRotationY((i * tau) / 36);
    piece(cube, bright, 0, 0.316, 0.393, brass, new T.Vector3(0.011, 0.005, i % 3 ? 0.041 : 0.09));
    piece(cube, i % 3 ? bronze : bright, 0, 0.171, 0.515, brass, new T.Vector3(0.038, 0.091, 0.042));
  }
  for (let i = 0; i < 8; i++) {
    frame.makeRotationY((i * tau) / 8);
    const petal = new T.TorusGeometry(1, 0.063, 4, 16);
    piece(
      petal,
      bronze,
      0,
      0.312,
      0.169,
      brass,
      new T.Vector3(0.069, 0.155, 0.069),
      new T.Quaternion().setFromAxisAngle(new T.Vector3(1, 0, 0), Math.PI / 2),
    );
  }
  frame.identity();
  const mainY = 0.955,
    pitch = 0.023,
    mainTeeth = 24;
  const train = [{ x: 0, y: mainY, teeth: mainTeeth, angle: 0 }];
  for (const side of [-1, 1]) {
    const teeth = side < 0 ? 15 : 13;
    const distance = (teeth + mainTeeth) * pitch;
    const x = side * 0.364;
    const dy = Math.sqrt(distance * distance - x * x);
    train.push({ x, y: mainY + dy, teeth, angle: Math.atan2(dy, x) });
    // Rear bearing standards. The open front exposes the working faces.
    frame.makeTranslation(x, 0, -0.182);
    turn(
      gold,
      [
        [0.11, 0.294],
        [0.11, 0.352],
        [0.086, 0.367],
        [0.069, 0.412],
        [0.061, 0.46],
        [0.05, 1.49],
        [0.082, 1.536],
        [0.082, 1.591],
        [0.065, 1.614],
        [0.065, 1.913],
      ],
      14,
    );
    turn(
      black,
      [
        [0.074, 0.405],
        [0.07, 0.468],
        [0.066, 0.489],
        [0.058, 1.432],
        [0.061, 1.462],
      ],
      14,
      lacquer,
    );
    frame.identity();
    shaft(gold, [x, 1.887, -0.182], [0, 2.098, -0.182], 0.071);
    shaft(bronze, [x, 0.363, -0.182], [0, mainY, -0.182], 0.039);
  }
  shaft(gold, [-0.39, mainY, -0.182], [0.39, mainY, -0.182], 0.072);
  shaft(gold, [0, 2.103, -0.223], [0, 2.103, 0.059], 0.048);
  turn(
    gold,
    [
      [0, 2.06],
      [0.083, 2.08],
      [0.123, 2.124],
      [0.125, 2.152],
      [0.112, 2.171],
      [0.073, 2.195],
      [0.045, 2.231],
      [0.045, centre + 1.128],
    ],
    22,
  );

  // The meridian and colure meet at the poles. A brass lip catches the light
  // along the inner and outer edges of the black enamel graduation.
  const ecliptic = pivot(group, 'Ecliptic', 0, centre, 0);
  ecliptic.rotation.set(0.135, 0, 0.327);
  for (const yaw of [0.14, 1.43]) {
    frame
      .makeRotationY(yaw)
      .multiply(new T.Matrix4().makeRotationX(Math.PI / 2))
      .setPosition(0, centre, 0);
    if (yaw < 1) {
      belt(gold, 1.054, 0.092, 0.063, 72);
      belt(black, 1.054, 0.053, 0.069, 72, lacquer);
      const plane = frame.clone();
      for (let i = 0; i < 72; i++) {
        frame.copy(plane).multiply(new T.Matrix4().makeRotationY((i * tau) / 72));
        piece(cube, bright, 0, 0, 1.054, brass, new T.Vector3(0.014, 0.075, i % 3 ? 0.021 : 0.046));
      }
    } else belt(gold, 0.972, 0.036, 0.05, 64);
    // Four radial ties lie on the lines where the tilted planes intersect.
    const normal = new T.Vector3(Math.sin(yaw), 0, Math.cos(yaw));
    const line = normal.cross(axis.clone().applyQuaternion(ecliptic.quaternion)).normalize();
    frame.makeTranslation(0, centre, 0);
    for (const sign of [-1, 1]) {
      const ray = (r: number) =>
        line
          .clone()
          .multiplyScalar(sign * r)
          .toArray();
      const r = yaw < 1 ? 1.054 : 0.972;
      shaft(bronze, ray(r), ray(1.246), 0.027);
      shaft(gold, ray(r), ray(r + 0.063), 0.049);
      shaft(gold, ray(1.17), ray(1.237), 0.044);
    }
  }
  frame.identity();
  turn(
    gold,
    [
      [0.057, 4.194],
      [0.078, 4.233],
      [0.079, 4.265],
      [0.04, 4.293],
      [0.058, 4.333],
      [0.046, 4.365],
      [0, 4.436],
    ],
    20,
  );
  assemble(group);

  const gears = train.map(({ x, y, teeth, angle }, index) => {
    const gear = pivot(group, teeth + '-tooth wheel', x, y, 0);
    const radius = teeth * pitch;
    piece(wheel(teeth, radius), index === 1 ? copper : gold);
    const spokes = index ? 5 : 7;
    for (let i = 0; i < spokes; i++) {
      frame.makeRotationZ((i * tau) / spokes);
      const length = radius - 0.097;
      piece(cube, index === 1 ? copper : gold, 0, length / 2, 0, brass, new T.Vector3(0.055, length, 0.086));
      piece(cube, bright, 0, length / 2, 0, brass, new T.Vector3(0.019, length, 0.098));
      if (!index) {
        for (const dir of [-1, 1]) shaft(gold, [0, 0.264, 0], [dir * 0.114, 0.422, 0], 0.016, 6);
      }
    }
    frame.makeRotationX(Math.PI / 2);
    belt(bright, radius - 0.085, 0.013, 0.136, teeth * 2);
    turn(
      gold,
      [
        [0.058, -0.128],
        [0.086, -0.092],
        [0.093, -0.062],
        [0.093, 0.069],
        [0.077, 0.097],
        [0.066, 0.102],
        [0.066, 0.121],
        [0.04, 0.132],
      ],
      18,
    );
    frame.identity();
    shaft(black, [0, 0, -0.267], [0, 0, 0.141], 0.046, 14);
    sphereAt(red, 0.038, 0, 0, 0.137, lacquer);
    assemble(gear);
    // Opposing wheels meet tooth-to-space at the pitch point.
    const phase = index ? angle + Math.PI + (mainTeeth * angle - Math.PI) / teeth : 0;
    return { gear, phase, ratio: index ? -mainTeeth / teeth : 1 };
  });

  const globe = pivot(group, 'Atlas of the heavens', 0, centre, 0);
  piece(new T.SphereGeometry(0.722, 48, 32), 0xffffff, 0, 0, 0, enamel);
  for (const side of [-1, 1]) {
    frame.makeTranslation(0, side * 0.342, 0);
    belt(bright, 0.637, 0.014, 0.012, 48);
    frame.makeTranslation(0, side * 0.725, 0);
    belt(gold, 0.122, 0.117, 0.088, 24);
  }
  frame.identity();
  belt(gold, 0.728, 0.014, 0.022, 60);
  assemble(globe);

  belt(gold, 1.261, 0.081, 0.096, 88);
  belt(blue, 1.28, 0.046, 0.052, 88, lacquer);
  belt(blue, 1.261, 0.05, 0.099, 88, lacquer);
  for (let i = 0; i < 72; i++) {
    frame.makeRotationY((i * tau) / 72);
    piece(cube, bright, 0, 0, 1.261, brass, new T.Vector3(0.015, 0.102, i % 3 ? 0.024 : 0.046));
    piece(cube, bright, 0, 0, 1.297, brass, new T.Vector3(0.014, i % 6 ? 0.027 : 0.062, 0.019));
    if (!(i % 6)) {
      shaft(gold, [0, -0.075, 1.259], [0, 0.075, 1.259], 0.04, 8);
    }
  }
  frame.identity();
  assemble(ecliptic);
  const orbit = pivot(ecliptic, 'Solar carriage', 0, 0, 0);
  const sol = pivot(orbit, 'Sunburst', 1.26, 0, 0);
  piece(new T.SphereGeometry(0.172, 24, 16), 0xffffff, 0, 0, 0, sun);
  frame.makeRotationX(Math.PI / 2);
  belt(bright, 0.186, 0.026, 0.055, 36);
  for (let i = 0; i < 20; i++) {
    frame.makeRotationZ((i * tau) / 20);
    const h = i % 2 ? 0.061 : 0.1;
    piece(new T.ConeGeometry(0.027, h, 5), bright, 0, 0.188 + h / 2, 0);
  }
  frame.identity();
  assemble(sol);
  piece(new T.SphereGeometry(0.154, 24, 14), 0xffffff, -1.26, 0, 0, moon);
  frame.makeTranslation(-1.26, 0, 0);
  belt(bright, 0.157, 0.013, 0.018, 30);
  frame.identity();
  assemble(orbit);

  function update(seconds: number) {
    const angle = (seconds * tau) / 15;
    for (const { gear, phase, ratio } of gears) gear.rotation.z = phase + angle * ratio;
    globe.rotation.y = -angle / 3;
    orbit.rotation.y = angle / 2;
    sol.rotation.z = angle;
  }
  update(0);
  return { group, update };
}
