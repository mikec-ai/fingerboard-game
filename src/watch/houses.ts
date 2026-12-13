import * as THREE from 'three';

import { paint as material, metal } from './render/finishes.ts';
const lime = material(0xdecba8);
const ochre = material(0xc59963);
const sage = material(0x92a497);
const rose = material(0xba8971);
const stone = material(0x827a70);
const timber = material(0x543c30);
const oak = material(0x896443);
const shadow = material(0x261f1d);
const red = material(0x8e3f33);
const brass = metal('brass', 0xe3a449);
const foliage = material(0x485333);
const blossom = material(0xb23c36);
const clay = [0x90452e, 0xa75237, 0x9d5136, 0x8d4735, 0x814132, 0xab5e40, 0x785044].map((c) => material(c));
const slate = [0x3d4b51, 0x526069, 0x4b5d61, 0x49575e, 0x394a51, 0x485456, 0x545d5a].map((c) => material(c));
const masonry = [0x736c61, 0x8f8372, 0x96897c, 0x817465, 0x756b62].map((c) => material(c));
const brick = [0x804332, 0x95543b, 0x693e2d, 0x935039, 0x9f5c45].map((c) => material(c));
const glass = new THREE.MeshStandardMaterial({ color: 0x716250, emissive: 0xa15c27, roughness: 0.23 });
const shaded = new THREE.MeshStandardMaterial({ color: 0x465151, emissive: 0x733f19, roughness: 0.21 });
shaded.name = 'light';
const unlit = material(0x3b494b, 0.18);
glass.name = 'light';

const materialGutter = material(0x48534c, 0.46);
const pipeTube = new THREE.CylinderGeometry(1, 1, 1, 7);
const block = new THREE.BoxGeometry();
// Rounded noses and a thin exposed lip. Neighbouring courses cover the
// remaining edges, so each shingle costs only ten triangles.
function shingle() {
  const tile = new THREE.BufferGeometry();
  tile.setAttribute(
    'position',
    new THREE.Float32BufferAttribute(
      [
        -0.5, 0, -0.5, -0.5, 0, 0.5, 0.405, 0.97, 0.5, 0.5, 1, 0.33, 0.5, 1, -0.33, 0.405, 0.97, -0.5, 0.405,
        -0.36, 0.5, 0.5, -0.36, 0.33, 0.5, -0.36, -0.33, 0.405, -0.36, -0.5,
      ],
      3,
    ),
  );
  tile.setIndex([0, 1, 2, 0, 2, 3, 0, 3, 4, 0, 4, 5, 2, 6, 7, 2, 7, 3, 3, 7, 8, 3, 8, 4, 4, 8, 9, 4, 9, 5]);
  const faces = tile.toNonIndexed();
  faces.computeVertexNormals();
  return faces;
}
const tile = shingle();
const cap = new THREE.CylinderGeometry(0.054, 0.063, 1, 6, 1, true, Math.PI / 2, Math.PI);
const pot = new THREE.CylinderGeometry(0.043, 0.057, 1, 9);
const lip = new THREE.CylinderGeometry(0.054, 0.055, 1, 9);
const soot = new THREE.CircleGeometry(0.04, 9);
const bud = new THREE.IcosahedronGeometry(1, 0);
const loaf = new THREE.SphereGeometry(1, 6, 4);
const gable = new THREE.Shape();
gable.moveTo(-0.5, 0);
gable.lineTo(0, 1);
gable.lineTo(0.5, 0);
gable.closePath();
const roofSpace = new THREE.ExtrudeGeometry(gable, { depth: 1, bevelEnabled: false });
roofSpace.translate(0, 0, -0.5);

const styles = [
  { plaster: lime, roof: clay, shutter: sage, width: 1.29, eave: 1.22, rise: 0.6 },
  { plaster: sage, roof: clay, shutter: red, width: 1.19, eave: 1.34, rise: 0.7 },
  { plaster: ochre, roof: slate, shutter: oak, width: 1.29, eave: 1.18, rise: 0.6 },
  { plaster: lime, roof: slate, shutter: red, width: 1.16, eave: 1.38, rise: 0.69 },
  { plaster: rose, roof: clay, shutter: slate[0], width: 1.26, eave: 1.2, rise: 0.72 },
  { plaster: lime, roof: clay, shutter: sage, width: 1.24, eave: 1.24, rise: 0.62 },
  { plaster: sage, roof: slate, shutter: ochre, width: 1.18, eave: 1.32, rise: 0.64 },
];

export function doorOffset(style: number) {
  return (styles[style] ?? styles[0]).width * 0.26 * (style % 3 === 1 ? 1 : -1);
}

export function house(style: number): THREE.Group {
  const group = new THREE.Group();
  const variant = styles[style] ?? styles[0];
  const { plaster, roof, shutter, width, eave, rise } = variant;
  const half = width / 2;
  const depth = 1.04;
  const front = depth / 2;
  const attic = eave + rise;
  const bakery = style === 0;

  // Keep the kiln variation stable when the town is rebuilt.
  let seed = 61231 + style * 1723;
  function random() {
    seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
    return seed / 4294967296;
  }
  function pick(palette: THREE.MeshStandardMaterial[]) {
    return palette[Math.floor(random() * palette.length)];
  }

  function part(
    geometry: THREE.BufferGeometry,
    finish: THREE.MeshStandardMaterial,
    x: number,
    y: number,
    z: number,
    w: number,
    h: number,
    d: number,
  ) {
    const mesh = new THREE.Mesh(geometry, finish);
    mesh.position.set(x, y, z);
    mesh.scale.set(w, h, d);
    mesh.castShadow = true;
    mesh.receiveShadow = true;
    group.add(mesh);
    return mesh;
  }

  function box(
    finish: THREE.MeshStandardMaterial,
    x: number,
    y: number,
    z: number,
    w: number,
    h: number,
    d: number,
  ) {
    return part(block, finish, x, y, z, w, h, d);
  }

  box(stone, 0, 0.067, 0, width + 0.039, 0.134, depth + 0.039);
  for (const end of [-1, 1]) {
    // Rough-cut foundation and the dressed sill immediately above it.
    for (let i = 0; i < 6; i++) {
      const height = 0.12 + 0.018 * random();
      box(
        pick(masonry),
        ((i - 2.5) * width) / 6,
        height / 2,
        end * (front + 0.01),
        width / 6 - 0.009,
        height,
        0.048 + 0.012 * random(),
      );
      if (i < 5)
        box(
          pick(masonry),
          end * (half + 0.01),
          height / 2,
          ((i - 2) * depth) / 5,
          0.045 + 0.014 * random(),
          height,
          depth / 5 - 0.008,
        );
    }
  }
  box(masonry[1], 0, 0.137, 0, width + 0.071, 0.026, depth + 0.075);
  box(plaster, 0, (eave + 0.1) / 2, 0, width, eave - 0.1, depth);
  part(roofSpace, plaster, 0, eave, 0, width, rise, depth);

  // A wrapping belt course and timber corner posts join the two floors.
  const belt = eave * 0.554;
  for (const y of [belt, eave]) box(timber, 0, y, 0, width + 0.048, 0.047, depth + 0.05);
  for (const side of [-1, 1]) {
    for (const end of [-1, 1])
      box(timber, side * half, eave / 2 + 0.05, end * front, 0.052, eave - 0.1, 0.052);
    box(timber, side * half, eave / 2 + 0.05, 0, 0.03, eave - 0.1, 0.05);
    const braceZ = side * (style % 2 ? -1 : 1);
    // Knee braces leave the casement bays clear.
    for (const level of [0, 1]) {
      const top = level ? eave : belt;
      const dir = level ? -braceZ : braceZ;
      box(timber, side * (half + 0.009), top - 0.23, dir * 0.26, 0.035, 0.665, 0.043).rotation.x = dir * 0.81;
    }
    for (const z of [-0.25, 0.25]) {
      const y = z * braceZ < 0 ? belt * 0.58 : (belt + eave) / 2;
      box(timber, side * (half + 0.008), y, z, 0.037, 0.345, 0.25);
      box(random() < 0.25 ? unlit : glass, side * (half + 0.029), y, z, 0.012, 0.282, 0.198);
      box(timber, side * (half + 0.038), y, z, 0.012, 0.29, 0.018);
      box(timber, side * (half + 0.039), y, z, 0.013, 0.018, 0.2);
      box(oak, side * (half + 0.03), y - 0.166, z, 0.085, 0.037, 0.285);
    }
    if (style % 2 === 0) {
      box(timber, side * 0.16, belt + 0.125, front + 0.015, 0.038, 0.3, 0.035).rotation.z = side * 0.56;
    }
  }
  for (const end of [-1, 1]) {
    box(timber, 0, (belt + attic) / 2, end * (front + 0.008), 0.045, attic - belt, 0.036);
    box(timber, 0, eave + rise * 0.37, end * (front + 0.012), width * 0.62, 0.039, 0.037);
    for (const side of [-1, 1]) {
      box(
        timber,
        side * width * 0.185,
        eave + rise * 0.184,
        end * (front + 0.01),
        0.035,
        rise * 0.368,
        0.032,
      );
    }
  }

  function casement(x: number, y: number, w: number, h: number, shutters: boolean, end = 1) {
    box(timber, x, y, end * (front + 0.022), w + 0.049, h + 0.048, 0.045);
    const panes = end < 0 && random() < 0.56 ? unlit : x > 0 || h < 0.2 ? shaded : glass;
    box(panes, x, y, end * (front + 0.049), w, h, 0.012);
    box(timber, x, y, end * (front + 0.059), 0.018, h, 0.016);
    for (const dy of h > 0.24 ? [-h / 6, h / 6] : [0]) {
      box(timber, x, y + dy, end * (front + 0.059), w, 0.012, 0.016);
    }
    box(oak, x, y - h / 2 - 0.025, end * (front + 0.037), w + 0.094, 0.036, 0.092);
    if (!shutters) return;
    for (const side of [-1, 1]) {
      const sx = x + side * (w / 2 + 0.078);
      box(shutter, sx, y, end * (front + 0.023), 0.084, h + 0.036, 0.038);
      for (const dy of [-0.29, 0.29]) box(timber, sx, y + dy * h, end * (front + 0.046), 0.08, 0.014, 0.01);
    }
  }

  function flowers(x: number, y: number) {
    box(oak, x, y, front + 0.087, 0.355, 0.073, 0.108);
    box(foliage, x, y + 0.039, front + 0.086, 0.32, 0.054, 0.093);
    for (let i = 0; i < 4; i++) {
      part(
        bud,
        i === 1 ? brass : blossom,
        x - 0.12 + i * 0.078,
        y + 0.079 - (i % 2) * 0.024,
        front + 0.108,
        0.033,
        0.03,
        0.036,
      );
    }
  }

  for (const side of [-1, 1]) {
    const x = side * width * 0.25;
    const y = (belt + eave) / 2;
    casement(x, y, 0.197, 0.252, true);
    if (style !== 2 && (side > 0 || style === 5)) flowers(x, y - 0.164);
  }
  casement(0, eave + rise * 0.185, 0.115, 0.134, false);

  // Rear courtyard elevation, with a single glazed loft and service window.
  const upper = (belt + eave) / 2;
  for (const side of [-1, 1]) {
    casement(side * width * 0.25, upper, 0.185, 0.25, side === (style % 2 ? 1 : -1), -1);
    box(timber, side * width * 0.335, belt - 0.253, -front - 0.009, 0.039, 0.634, 0.033).rotation.z =
      side * 0.68;
  }
  casement(0, eave + rise * 0.185, 0.115, 0.134, false, -1);
  casement(0, 0.394, 0.278, 0.231, false, -1);

  const door = doorOffset(style);
  const doorHeight = belt - 0.16;
  box(shadow, door, 0.081 + doorHeight / 2, front + 0.02, 0.322, doorHeight + 0.06, 0.054);
  box(shutter, door, 0.081 + doorHeight / 2, front + 0.054, 0.26, doorHeight, 0.026);
  for (const side of [-1, 1]) {
    box(oak, door + side * 0.052, 0.211, front + 0.076, 0.087, 0.162, 0.018);
  }
  box(timber, door, 0.331, front + 0.071, 0.251, 0.025, 0.016);
  box(oak, door, belt - 0.046, front + 0.044, 0.357, 0.028, 0.082);
  box(glass, door, belt - 0.205, front + 0.072, 0.163, 0.138, 0.015);
  box(timber, door, belt - 0.205, front + 0.083, 0.016, 0.14, 0.014);
  part(bud, brass, door + 0.092, 0.3, front + 0.097, 0.024, 0.024, 0.024);
  box(stone, door, 0.042, front + 0.07, 0.415, 0.084, 0.155);

  if (bakery) {
    casement(0.225, 0.362, 0.54, 0.332, false);
    box(oak, 0.23, 0.187, 0.62, 0.607, 0.06, 0.14);
    for (let i = 0; i < 4; i++) {
      const x = 0.017 + i * 0.14;
      part(loaf, i % 2 ? ochre : brass, x, 0.256, 0.617, 0.062, 0.047, 0.074);
      box(lime, x, 0.299, 0.62, 0.057, 0.008, 0.013).rotation.y = 0.48;
    }
    for (let i = 0; i < 11; i++) {
      const x = (i - 5) * 0.113;
      const cloth = i % 2 ? lime : red;
      box(cloth, x, belt - 0.01, 0.602, 0.1135, 0.024, 0.183).rotation.x = 0.36;
      box(cloth, x, belt - 0.083, 0.683, 0.1135, 0.083, 0.022);
    }
  } else {
    casement(-door, 0.39, 0.268, 0.264, true);
    if (style === 2 || style === 4) flowers(-door, 0.19);
  }

  // The overlap between courses exposes a thin lip along each tile.
  const angle = Math.atan2(rise, half);
  const run = (half + 0.045) / Math.cos(angle);
  const courses = 7;
  const step = run / courses;
  const tileWidth = 1.26 / 9;
  for (const side of [-1, 1]) {
    const slope = -side * angle;
    const middleX = (side * run * Math.cos(angle)) / 2;
    const middleY = attic - (run * Math.sin(angle)) / 2;
    box(timber, middleX, middleY, 0, run + 0.04, 0.065, 1.235).rotation.z = slope;
    for (let course = 0; course < courses; course++) {
      const stagger = course % 2;
      for (let i = 0; i < 9 + stagger; i++) {
        const edge = stagger && (i === 0 || i === 9);
        const z = (i - 4 - stagger * 0.5) * tileWidth;
        const centre = edge ? z - (Math.sign(z) * tileWidth) / 4 : z;
        const offset = (course + 0.5) * step + 0.01 * (random() - 0.5);
        const lift = 0.034 + 0.009 * random() - 0.006 * Math.cos(centre * 5);
        const x = side * (offset * Math.cos(angle) + lift * Math.sin(angle));
        const y = attic - offset * Math.sin(angle) + lift * Math.cos(angle);
        const finish = random() < 0.34 ? roof[(style + 2) % 4] : pick(roof);
        const piece = part(
          tile,
          finish,
          x,
          y,
          centre,
          step + 0.023,
          0.021,
          tileWidth * (edge ? 0.5 : 1) - 0.002,
        );
        piece.rotation.order = 'ZYX';
        piece.rotation.set((random() - 0.5) * 0.046, side === 1 ? 0 : Math.PI, slope);
      }
    }
    for (const end of [-1, 1]) {
      box(oak, middleX, middleY, end * 0.627, run + 0.052, 0.069, 0.026).rotation.z = slope;
    }
    box(timber, side * (half + 0.045), middleY * 2 - attic - 0.021, 0, 0.047, 0.061, 1.25);
  }
  box(roof[0], 0, attic + 0.043, 0, 0.099, 0.076, 1.289);
  for (let i = 0; i < 10; i++) {
    const ridge = part(
      cap,
      pick(roof),
      0,
      attic + 0.066 - 0.007 * Math.sin(i / 3),
      (i - 4.5) * 0.13,
      1,
      0.144,
      1,
    );
    ridge.rotation.x = Math.PI / 2;
  }

  // Iron rainwater pipes run down opposite corners.
  for (const side of [-1, 1]) {
    const x = side * (half + 0.046);
    const z = side * 0.438;
    part(pipeTube, materialGutter, x, eave / 2, z, 0.019, eave - 0.131, 0.019);
    part(pipeTube, materialGutter, side * (half + 0.063), eave - 0.078, 0, 0.026, 1.27, 0.026).rotation.x =
      Math.PI / 2;
    for (const y of [0.182, belt, eave - 0.132]) {
      box(materialGutter, side * (half + 0.028), y, z, 0.083, 0.018, 0.052);
    }
  }

  const stackSide = style % 2 ? -1 : 1;
  if (style === 2 || style === 5) {
    // Small gabled dormer on the slope opposite the hearth.
    const side = -stackSide;
    const sill = attic - 0.4;
    const face = side * 0.53;
    box(plaster, side * 0.346, sill + 0.127, 0.07, 0.372, 0.254, 0.337);
    part(roofSpace, timber, side * 0.346, sill + 0.254, 0.07, 0.337, 0.123, 0.372).rotation.y = Math.PI / 2;
    for (const end of [-1, 1]) {
      box(roof[1], side * 0.334, sill + 0.329, 0.07 + end * 0.101, 0.536, 0.041, 0.253).rotation.x =
        end * 0.628;
      for (let i = 0; i < 4; i++) {
        for (let row = 0; row < 2; row++) {
          const offset = (row + 0.5) * 0.125;
          const sheet = part(
            tile,
            pick(roof),
            side * 0.334 + (i - 1.5) * 0.134,
            sill + 0.426 - offset * 0.588,
            0.07 + end * (offset * 0.809 + 0.015),
            0.14,
            0.014,
            0.132,
          );
          sheet.rotation.order = 'YXZ';
          sheet.rotation.set(0, (-end * Math.PI) / 2, -0.628);
        }
      }
      box(timber, face, sill + 0.126, 0.07 + end * 0.15, 0.039, 0.253, 0.041);
    }
    box(timber, face, sill + 0.132, 0.07, 0.055, 0.218, 0.228);
    box(glass, face + side * 0.032, sill + 0.132, 0.07, 0.013, 0.172, 0.18);
    box(timber, face + side * 0.044, sill + 0.132, 0.07, 0.016, 0.184, 0.017);
    box(timber, face + side * 0.044, sill + 0.132, 0.07, 0.016, 0.016, 0.182);
    box(oak, face + side * 0.021, sill + 0.025, 0.07, 0.078, 0.036, 0.288);
  }

  const flueX = stackSide * (0.265 + random() * 0.11);
  const flueZ = style % 3 === 2 ? 0.211 : -0.225;
  const top = attic + 0.125;
  box(stone, flueX, top - 0.292, flueZ, 0.157, 0.572, 0.168);
  for (let i = 0; i < 7; i++) {
    for (const halfBrick of [-1, 1]) {
      const seam = halfBrick * 0.044;
      box(
        pick(brick),
        flueX + (i % 2 ? seam : 0),
        top - 0.06 - i * 0.056,
        flueZ + (i % 2 ? 0 : seam),
        i % 2 ? 0.083 : 0.172,
        0.05,
        i % 2 ? 0.175 : 0.084,
      );
    }
  }
  box(brick[2], flueX, top - 0.053, flueZ, 0.191, 0.032, 0.201);
  box(masonry[1], flueX, top - 0.021, flueZ, 0.217, 0.039, 0.223);
  const height = 0.077 + 0.055 * random();
  part(pot, brick[1], flueX, top + height / 2 - 0.003, flueZ, 1, height, 1);
  part(lip, brick[0], flueX, top + height, flueZ, 1, 0.029, 1);
  part(soot, shadow, flueX, top + height + 0.015, flueZ, 1, 1, 1).rotation.x = -Math.PI / 2;
  const smoke = new THREE.Object3D();
  smoke.name = 'smoke';
  smoke.position.set(flueX, top + height + 0.017, flueZ);
  group.add(smoke);
  return group;
}
