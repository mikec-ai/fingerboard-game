import * as T from 'three';

const { sin, cos, PI } = Math;
const V = T.Vector3;
const up = new V(0, 1, 0);
const radial = (a: number) => new V(cos(a), 0, sin(a));

function seeded(seed: number) {
  return () => (seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0) / 4294967296;
}

// Draw individual twiglets, needles and autumn leaves once, in a four-spray atlas.
// The stem runs from the bottom center to the tip at the top of each tile.
let atlas: T.DataTexture | undefined;
function sprays() {
  if (atlas) return atlas.clone();
  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = 768;
  const ctx = canvas.getContext('2d', { willReadFrequently: true })!;
  const rand = seeded(19327);
  const grey = (v: number) => `rgb(${v},${v},${v})`;
  function twig(x: number, y: number, a: number, l: number, w: number, tint: number) {
    ctx.strokeStyle = grey(tint);
    ctx.lineWidth = w;
    ctx.beginPath();
    ctx.moveTo(x, y);
    ctx.lineTo(x + sin(a) * l, y - cos(a) * l);
    ctx.stroke();
  }
  for (let tile = 0; tile < 4; tile++) {
    ctx.save();
    ctx.translate((tile % 2) * 384 + 192, Math.floor(tile / 2) * 384 + 380);
    ctx.beginPath();
    ctx.rect(-189, -377, 378, 377);
    ctx.clip();
    twig(0, 0, 0, 352, 4, 128);
    const broad = tile > 1;
    const levels = broad ? 6 : 11;
    for (let i = 0; i < levels; i++) {
      for (const sign of [-1, 1]) {
        const t = (i + rand() * 0.69) / levels;
        const a = sign * (0.66 + rand() * 0.59 - t * 0.34);
        const len = (broad ? 174 * Math.sqrt(1 - t * t) : 173 * (1 - t) ** 0.61) * (0.69 + rand() * 0.3);
        const y = -t * 340 - 5;
        twig(0, y, a, len, 2.5, 140);
        const buds = broad ? 6 : 8;
        for (let j = 0; j < buds; j++) {
          const d = j / buds;
          const x = sin(a) * len * d;
          const z = y - cos(a) * len * d;
          const b = a + (j % 2 ? 1 : -1) * (0.28 + rand() * 0.57);
          const L = (broad ? 70 : 46) * (0.49 + rand() * 0.55) * (1 - 0.4 * t);
          twig(x, z, b, L, 2, 156);
          for (let k = 0; k < (broad ? 6 : 10); k++) {
            const s = k / (broad ? 6 : 10);
            const u = x + sin(b) * L * s,
              v = z - cos(b) * L * s;
            const phi = b + (k % 2 ? 1 : -1) * (0.42 + rand());
            const light = 99 + s * 66 + rand() * 92;
            if (broad) {
              const r = 5 + rand() * 8;
              ctx.fillStyle = grey(light);
              ctx.beginPath();
              ctx.ellipse(
                u + sin(phi) * r * 0.66,
                v - cos(phi) * r * 0.66,
                r * (0.32 + rand() * 0.4),
                r,
                phi,
                0,
                2 * PI,
              );
              ctx.fill();
            } else {
              twig(u, v, phi, 7 + rand() * 12, 1.35 + rand() * 2.7, light);
            }
          }
        }
      }
    }
    ctx.restore();
  }
  // Neutral transparent texels prevent black fringes in distant mip levels.
  const pixels = ctx.getImageData(0, 0, 768, 768).data;
  for (let i = 0; i < pixels.length; i += 4) {
    if (!pixels[i + 3]) pixels[i] = pixels[i + 1] = pixels[i + 2] = 195;
  }
  const map = new T.DataTexture(new Uint8Array(pixels.buffer), 768, 768);
  map.generateMipmaps = true;
  map.minFilter = T.LinearMipmapLinearFilter;
  map.magFilter = T.LinearFilter;
  map.anisotropy = 2;
  map.needsUpdate = true;
  atlas = map;
  return map.clone();
}

// Append directly to two indexed meshes, one for bark and one for foliage.
class Batch {
  positions: number[] = [];
  colors: number[] = [];
  normals: number[] = [];
  uv: number[] = [];
  indices: number[] = [];

  vertex(p: T.Vector3, normal: T.Vector3, c: T.Color, brightness: number, u = 0, v = 0) {
    this.positions.push(p.x, p.y, p.z);
    this.normals.push(normal.x, normal.y, normal.z);
    this.colors.push(c.r * brightness, c.g * brightness, c.b * brightness);
    this.uv.push(u, v);
  }

  add(group: T.Group, material: T.Material, name: string) {
    if (!this.indices.length) return;
    const geo = new T.BufferGeometry();
    geo.setAttribute('position', new T.Float32BufferAttribute(this.positions, 3));
    geo.setAttribute('normal', new T.Float32BufferAttribute(this.normals, 3));
    geo.setAttribute('color', new T.Float32BufferAttribute(this.colors, 3));
    geo.setAttribute('uv', new T.Float32BufferAttribute(this.uv, 2));
    geo.setIndex(this.indices);
    const mesh = new T.Mesh(geo, material);
    mesh.name = name;
    mesh.castShadow = mesh.receiveShadow = true;
    group.add(mesh);
  }
}

export function forest(group: T.Group, trees: number[][]): void {
  const wood = new Batch(),
    leaves = new Batch();
  for (const [x, z, h, g] of trees) {
    const rand = seeded(Math.round(x * 18361 + z * 9773));
    const root = new V(x, 0, z);
    const bark = new T.Color(g ? 0x684633 : 0x593a27);
    const green = new T.Color(g ? 0xb66513 : 0x1a493a);
    const tip = new T.Color(g ? 0xffb529 : 0x72a35c);
    if (rand() < 0.41) {
      green.set(g ? 0x936320 : 0x153c39);
      tip.set(g ? 0xf7cf46 : 0x64987b);
    }

    function limb(a: T.Vector3, b: T.Vector3, r: number, end: number, sides = 5) {
      const axis = b.clone().sub(a).normalize();
      const u = axis
        .clone()
        .cross(new V(1, 0, 0))
        .normalize();
      const v = axis.clone().cross(u);
      const start = wood.positions.length / 3;
      for (let i = 0; i < sides; i++) {
        const angle = (i * 2 * PI) / sides;
        const n = u.clone().multiplyScalar(cos(angle)).addScaledVector(v, sin(angle));
        const value = 0.46 + rand() * 0.62;
        wood.vertex(a.clone().addScaledVector(n, h * r), n, bark, value);
        wood.vertex(b.clone().addScaledVector(n, h * end), n, bark, value * 0.82);
        const p = start + 2 * i,
          q = start + 2 * ((i + 1) % sides);
        wood.indices.push(p, q, p + 1, q, q + 1, p + 1);
      }
    }

    // A curved spray with a central vein. Normals follow the canopy rather
    // than the individual strips so that lighting is continuous when orbiting.
    function bough(
      base: T.Vector3,
      forward: T.Vector3,
      width: number,
      tilt: number,
      bend: number,
      color: T.Color,
      light: number,
    ) {
      const dir = forward.clone().normalize();
      const side = dir.clone().cross(up).normalize().applyAxisAngle(dir, tilt);
      const tile = (g ? 2 : 0) + Number(rand() < 0.5);
      const start = leaves.positions.length / 3;
      for (let j = 0; j < 3; j++) {
        const t = j * 0.5;
        const p = base
          .clone()
          .addScaledVector(forward, t)
          .addScaledVector(up, h * bend * sin(t * PI));
        for (let k = 0; k < 3; k++) {
          const point = p.clone().addScaledVector(side, h * width * (k - 1));
          if (k !== 1) point.y -= h * width * 0.27;
          const n = point.clone().sub(root);
          n.y = h * (0.08 + 0.15 * t);
          n.addScaledVector(side, h * 0.1 * (k - 1)).normalize();
          leaves.vertex(
            point,
            n,
            color,
            light * (0.36 + 0.64 * t),
            ((tile % 2) + k * 0.5) * 0.5,
            (Math.floor(tile / 2) + 1 - t) * 0.5,
          );
          if (k && j) {
            const i = start + j * 3 + k;
            leaves.indices.push(i - 4, i - 3, i, i - 4, i, i - 1);
          }
        }
      }
    }

    const lean = radial(rand() * 6.28).multiplyScalar(h * (g ? 0.066 : 0.024));
    const trunk = (t: number) =>
      root
        .clone()
        .addScaledVector(lean, t)
        .addScaledVector(up, h * t);
    limb(root, trunk(0.16), 0.024, 0.016, 9);
    for (let i = 0; i < 5; i++) {
      const foot = root.clone().addScaledVector(radial(i * 1.26 + x), h * (0.03 + 0.019 * rand()));
      limb(foot, trunk(0.018 + 0.022 * rand()), 0.003, 0.018, 4);
    }
    limb(trunk(0.16), trunk(g ? 0.78 : 0.98), 0.016, 0.002, 9);
    if (g) {
      // Forks divide into smaller fans of leaves at varying heights.
      for (let i = 0; i < 17; i++) {
        const t = i / 17;
        const a = i * 2.4 + rand() * 0.66;
        const joint = trunk(0.165 + t * 0.56 + rand() * 0.06);
        const fork = joint
          .clone()
          .addScaledVector(radial(a), h * (0.12 - 0.071 * t))
          .addScaledVector(up, h * 0.14);
        limb(joint, fork, 0.012, 0.006);
        for (let j = -1; j <= 1; j++) {
          const dir = radial(a + 0.6 * j);
          const end = fork
            .clone()
            .addScaledVector(dir, h * (0.06 + 0.025 * rand()))
            .addScaledVector(up, h * (0.03 + 0.09 * rand()));
          limb(fork, end, 0.006, 0.002);
          for (let k = 0; k < 4; k++) {
            const plume = radial(a + k * 1.67 + rand() * 0.4).multiplyScalar(
              h * (0.08 + 0.106 * rand()) * (1 - 0.42 * t),
            );
            plume.y = h * (0.045 + 0.146 * rand());
            const tint = green.clone().lerp(tip, 0.64 * t + 0.34 * rand());
            bough(
              end,
              plume,
              0.091 + rand() * 0.042,
              rand() * PI - 0.5 * PI,
              0.024,
              tint,
              0.61 + rand() * 0.82,
            );
          }
        }
      }
    } else {
      // Stagger the whorls and lift the new growth at the crown. Older
      // branches sag under their needles and split into lateral sprays.
      const span = 0.211 + 0.055 * rand();
      const sag = 0.036 + rand() * 0.055;
      for (let i = 0; i < 90; i++) {
        const t = i / 90;
        const a = i * 2.4 + rand() * 0.63;
        const start = trunk(0.234 + 0.706 * t + rand() * 0.046);
        const length = span * (0.8 + 0.27 * rand()) * (1 - t) ** 0.72;
        const shoot = radial(a).multiplyScalar(length * h);
        shoot.y = h * ((-sag + rand() * 0.062) * (1 - t) + 0.05 * t);
        const tint = green.clone().lerp(tip, t * t * 0.72 + rand() * 0.24);
        if (i < 59) limb(start, start.clone().addScaledVector(shoot, 0.64), 0.003, 0.001, 3);
        bough(
          start,
          shoot,
          length * 0.43 + 0.014,
          rand() * 1.12 - 0.56,
          -0.014 * (1 - t),
          tint,
          0.66 + rand() * 0.6,
        );
        const spur = start.clone().addScaledVector(shoot, 0.37);
        const lateral = radial(a + 0.76 * (i % 2 ? 1 : -1)).multiplyScalar(0.56 * length * h);
        lateral.y = h * ((rand() * 0.102 - 0.055) * (1 - t) + t * 0.072);
        bough(spur, lateral, length * 0.27 + 0.012, rand() * 2.7 - 1.35, 0, tint, 0.67 + rand() * 0.63);
        if (i % 3 === 0) {
          const fall = shoot.clone().multiplyScalar(0.31);
          fall.y -= h * (0.022 + 0.055 * (1 - t));
          bough(
            start.clone().addScaledVector(shoot, 0.56),
            fall,
            length * 0.19 + 0.013,
            rand() * PI,
            0,
            tint,
            0.74 + rand() * 0.37,
          );
        }
      }
    }
  }
  const foliage = new T.MeshStandardMaterial({
    vertexColors: true,
    map: sprays(),
    alphaTest: 0.38,
    side: T.DoubleSide,
    roughness: 0.88,
  });
  // Both sides of a spray share its outward canopy normal.
  foliage.onBeforeCompile = (shader) => {
    shader.fragmentShader = shader.fragmentShader.replace(
      '#include <normal_fragment_begin>',
      T.ShaderChunk.normal_fragment_begin.replace('normal *= faceDirection;', ''),
    );
  };
  wood.add(group, new T.MeshStandardMaterial({ vertexColors: true, roughness: 0.96 }), 'Bark');
  leaves.add(group, foliage, 'Foliage');
}
