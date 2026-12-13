import * as THREE from 'three';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';
import { seed } from './land.ts';

// Local north is -Z. All elevations are relative to the village lawn.
export function pond() {
  const rand = seed(394);
  const garden = new THREE.Group();
  garden.name = 'Kingfisher Pool';
  const matte = new THREE.MeshStandardMaterial({ vertexColors: true, roughness: 0.79 });
  const time = { value: 0 };
  const water = new THREE.MeshStandardMaterial({
    color: 0x154959,
    roughness: 0.09,
    transparent: true,
    opacity: 0.58,
    depthWrite: false,
    metalness: 0.14,
    envMapIntensity: 3.25,
  });
  // Perturb reflected studio light in surface space. The radial wave train
  // advances one wavelength per paddle, with much smaller crosswind ripples.
  water.onBeforeCompile = (shader) => {
    shader.uniforms.poolTime = time;
    shader.vertexShader =
      'varying vec2 poolXZ;\n' +
      shader.vertexShader.replace(
        '#include <begin_vertex>',
        '#include <begin_vertex>\n poolXZ = position.xz;',
      );
    shader.fragmentShader =
      'varying vec2 poolXZ; uniform float poolTime;\n' +
      shader.fragmentShader
        .replace(
          '#include <normal_fragment_maps>',
          `
      #include <normal_fragment_maps>
      vec2 p = poolXZ;
      float r = length((p - vec2(-.115,-.12))*vec2(1.,.92));
      float wave = sin(r*28. - poolTime*13.6) * exp(-r*2.2);
      float fine = sin(42.*p.y + 14.*p.x + poolTime*2.7) +
        .55*sin(59.*p.y - 31.*p.x - poolTime*3.1 + sin(p.x*24.));
      float height = .008*wave + .00115*fine;
      vec3 sx = dFdx(-vViewPosition), sy = dFdy(-vViewPosition);
      vec3 tx = cross(sy,normal), ty = cross(normal,sx);
      float det = dot(sx,tx);
      normal = normalize(abs(det)*normal - sign(det)*(dFdx(height)*tx + dFdy(height)*ty));
      `,
        )
        .replace(
          '#include <opaque_fragment>',
          `
      float glint = max(0., .5 + .5*sin(r*28. - poolTime*13.6 + .32*fine));
      float sparkle = pow(glint,18.) * exp(-r*3.6) * smoothstep(-.65,.9,fine);
      outgoingLight += vec3(.44,.73,.85) * sparkle;
      #include <opaque_fragment>
      `,
        );
  };
  const gilt = new THREE.MeshStandardMaterial({ vertexColors: true, roughness: 0.25, metalness: 0.78 });
  const tau = Math.PI * 2;
  const { sin, cos } = Math;

  function part(
    geo: THREE.BufferGeometry,
    color: number | null,
    x: number,
    y: number,
    z: number,
    finish = matte,
  ) {
    if (color !== null) {
      const tint = new THREE.Color(color);
      const colors = new Float32Array(3 * geo.attributes.position.count);
      for (let i = 0; i < colors.length; i += 3) tint.toArray(colors, i);
      geo.setAttribute('color', new THREE.BufferAttribute(colors, 3));
    }
    const mesh = new THREE.Mesh(geo, finish);
    mesh.position.set(x, y, z);
    mesh.castShadow = finish === matte;
    mesh.receiveShadow = true;
    garden.add(mesh);
    return mesh;
  }

  function pebble(x: number, y: number, z: number, w: number, h: number, d: number, color: number) {
    const mesh = part(new THREE.IcosahedronGeometry(1), color, x, y, z);
    mesh.scale.set(w, h, d);
    return mesh;
  }

  function shore(a: number) {
    const radius = 0.94 + 0.049 * cos(3 * a + 0.42) + 0.024 * sin(5 * a) + 0.016 * cos(8 * a);
    return [1.4 * radius * cos(a), 1.17 * radius * sin(a)];
  }

  // The shallow lip and speckled riverbed show through the moving water.
  const points = [0, 0.018, 0],
    colors = new THREE.Color(0x081f26).toArray();
  const indices: number[] = [];
  const steps = 64;
  for (const [scale, tint] of [
    [0.65, 0x07333a],
    [0.88, 0x27525a],
    [0.975, 0x656843],
    [1, 0x3f5028],
  ]) {
    const base = points.length / 3;
    const color = new THREE.Color(tint);
    for (let i = 0; i < steps; i++) {
      const [x, z] = shore((tau * i) / steps);
      points.push(x * scale, 0.018, z * scale);
      colors.push(color.r, color.g, color.b);
      const a = base + i,
        b = base + ((i + 1) % steps);
      if (base === 1) indices.push(0, b, a);
      else indices.push(a - steps, b, a, a - steps, b - steps, b);
    }
  }
  const pool = new THREE.BufferGeometry();
  pool.setAttribute('position', new THREE.Float32BufferAttribute(points, 3));
  pool.setAttribute('color', new THREE.Float32BufferAttribute(colors, 3));
  pool.setAttribute('uv', new THREE.Float32BufferAttribute(new Float32Array((2 * points.length) / 3), 2));
  pool.setIndex(indices);
  pool.computeVertexNormals();
  part(pool, null, 0, 0, 0);
  const surface = new THREE.Mesh(pool.clone(), water);
  surface.position.y = 0.029;
  surface.receiveShadow = true;
  for (let i = 0; i < 180; i++) {
    const [x, z] = shore(rand() * tau);
    const d = 1 - rand() ** 2 * 0.47,
      r = 0.011 + rand() * 0.041;
    pebble(x * d, 0.016, z * d, r, r * 0.44, r * 0.7, [0x2f443b, 0x786f57, 0x57432f, 0x415454][i % 4]);
  }
  for (const [x, z, size, turn, bloom] of [
    [0.19, 0.715, 0.178, 1.35, 1],
    [0.425, 0.604, 0.111, 0.2, 0],
    [-0.04, 0.77, 0.092, 3, 0],
    [0.82, -0.24, 0.177, 2.8, 1],
    [0.96, 0.026, 0.126, 4, 0],
    [0.58, -0.37, 0.093, 0.5, 0],
  ]) {
    const pad = new THREE.CircleGeometry(size, 16, turn, tau - 0.52).rotateX(-Math.PI / 2);
    part(pad, bloom ? 0x39773c : 0x799640, x, 0.052, z);
    if (!bloom) continue;
    for (let i = 0; i < 7; i++) {
      const a = (tau * i) / 7;
      const petal = pebble(
        x + cos(a) * 0.052,
        0.083,
        z + sin(a) * 0.052,
        0.067,
        0.028,
        0.035,
        i % 2 ? 0xff8eaa : 0xffdece,
      );
      petal.rotation.set(0, -a, 0.42, 'YXZ');
    }
    pebble(x, 0.108, z, 0.056, 0.048, 0.056, 0xffbd21);
  }

  // Irregular stones interrupted by clumps of rushes.
  for (const a of [0.08, 0.52, 1.21, 1.93, 2.59, 3.36, 3.97, 5.38, 5.87]) {
    for (let i = -1; i <= 1; i++) {
      const [x, z] = shore(a + i * 0.142);
      const s = i === 0 ? 0.164 : 0.103;
      const rock = pebble(x, 0.034, z, s, s * 0.83, s * 0.96, [0x84796c, 0xb8b197, 0x978f7e][i + 1]);
      rock.rotation.set(0.28, 4 * a + i, -0.17);
      const rgb = rock.geometry.getAttribute('color'),
        pos = rock.geometry.getAttribute('position');
      for (let j = 0; j < pos.count; j++) {
        const light = 0.73 + 0.32 * pos.getY(j) + 0.17 * rand();
        rgb.setXYZ(j, rgb.getX(j) * light, rgb.getY(j) * light, rgb.getZ(j) * light);
      }
    }
    const [x, z] = shore(a + 0.225);
    for (let i = -2; i <= 2; i++) {
      const h = 0.18 + 0.085 * cos(i * 3 + a);
      const blade = part(
        new THREE.ConeGeometry(0.019, h * 1.27, 5),
        i % 2 ? 0x397435 : 0x839f38,
        x + 0.037 * i,
        h / 2,
        z + 0.027 * sin(i * 4),
      );
      blade.rotation.z = -0.31 * i;
    }
    if (a !== 3.36 && a !== 5.38 && a !== 0.52) continue;
    for (let i = -1; i <= 1; i++) {
      const h = 0.34 + 0.058 * sin(3 * a + i * 2);
      const px = x + 0.078 * i,
        pz = z + 0.035 * i;
      part(new THREE.CylinderGeometry(0.009, 0.013, h, 5), 0x688333, px, h / 2, pz);
      part(new THREE.CylinderGeometry(0.025, 0.029, 0.125, 6), 0x864320, px, h, pz);
    }
  }

  // Bake each moving assembly in its own axle coordinates. One draw per
  // finish per axle, independent of tooth, rivet, stone and leaf counts.
  function bake(name: string) {
    const group = new THREE.Group();
    group.name = name;
    for (const material of [matte, gilt]) {
      const pieces: THREE.BufferGeometry[] = [];
      for (const mesh of garden.children) {
        if (!(mesh instanceof THREE.Mesh) || mesh.material !== material) continue;
        mesh.updateMatrix();
        const geo = mesh.geometry.index ? mesh.geometry.toNonIndexed() : mesh.geometry;
        geo.deleteAttribute('uv');
        pieces.push(geo.applyMatrix4(mesh.matrix));
      }
      if (!pieces.length) continue;
      const mesh = new THREE.Mesh(mergeGeometries(pieces), material);
      mesh.castShadow = mesh.receiveShadow = true;
      group.add(mesh);
    }
    garden.clear();
    return group;
  }

  const gold = 0xffc565,
    copper = 0xcc6636,
    bronze = 0x854424,
    steel = 0x354447;
  const cx = -0.53,
    cy = 0.58,
    cz = -0.12;
  function box(
    w: number,
    h: number,
    d: number,
    x: number,
    y: number,
    z: number,
    tint: number,
    finish = gilt,
  ) {
    return part(new THREE.BoxGeometry(w, h, d), tint, x, y, z, finish);
  }
  function pin(r: number, d: number, x: number, y: number, z: number, tint: number, sides = 16) {
    part(new THREE.CylinderGeometry(r, r, d, sides).rotateX(Math.PI / 2), tint, x, y, z, gilt);
  }
  function band(r: number, thickness: number, z: number, tint: number) {
    part(new THREE.TorusGeometry(r, thickness, 7, 48), tint, 0, 0, z, gilt);
  }
  // Stepped masonry foundations and a burnished bearing plate.
  for (const front of [true, false]) {
    const x = front ? cx - 0.324 : cx,
      z = front ? 0.177 : -0.427;
    const w = front ? 0.975 : 0.39;
    for (let row = 0; row < 4; row++) {
      const n = (front ? 3 : 1) + (row % 2);
      const span = (w - 0.04 * row) / n;
      for (let i = 0; i < n; i++) {
        box(
          span - 0.006,
          0.109,
          0.26 - 0.019 * row,
          x + span * (i - (n - 1) / 2),
          0.058 + row * 0.112,
          z,
          [0x94836b, 0x796658, 0xb09f84, 0x726856][(row + i) % 4],
          matte,
        );
      }
    }
    box(w, 0.056, 0.25, x, 0.471, z, 0xc0ad91, matte);
    box(w - 0.08, 0.047, 0.15, x, 0.52, z, bronze);
    for (const offset of front ? [0, 0.38, 0.646] : [0]) {
      pin(0.084, 0.148, cx - offset, cy, z, steel);
      pin(0.048, front ? 0.26 : 0.3, cx - offset, cy, z, gold);
    }
  }
  pin(0.055, 0.88, cx, cy, cz, bronze);
  const group = bake('Kingfisher Pool');
  group.add(surface);

  // The front pair of pinions share a .038 module with the great wheel.
  function gear(teeth: number, tint: number) {
    const pitch = teeth * 0.019;
    const outer = pitch - 0.018;
    const ring = new THREE.Shape();
    ring.moveTo(outer * cos(-Math.PI / teeth), outer * sin(-Math.PI / teeth));
    for (let i = 0; i < teeth; i++) {
      for (const [fraction, r] of [
        [-0.5, outer],
        [-0.29, outer],
        [-0.17, pitch + 0.016],
        [0.17, pitch + 0.016],
        [0.29, outer],
      ]) {
        const a = ((i + fraction) * tau) / teeth;
        ring.lineTo(r * cos(a), r * sin(a));
      }
    }
    const hole = new THREE.Path();
    hole.absarc(0, 0, outer - 0.021, 0, tau, true);
    ring.holes.push(hole);
    const rim = new THREE.ExtrudeGeometry(ring, {
      depth: 0.033,
      bevelSegments: 1,
      bevelThickness: 0.003,
      bevelSize: 0.002,
    });
    part(rim, tint, 0, 0, -0.0165, gilt);
    for (let i = 0; i < 6; i++) {
      const a = (i * tau) / 6;
      box(outer - 0.01, 0.018, 0.023, outer * 0.5 * cos(a), outer * 0.5 * sin(a), 0, tint).rotation.z = a;
    }
    pin(0.05, 0.048, 0, 0, 0, tint);
    pin(0.035, 0.021, 0, 0, 0.032, steel);
    pin(0.021, 0.013, 0, 0, 0.046, gold, 6);
  }
  gear(24, gold);
  const axle = bake('Great wheel');
  axle.position.set(cx, cy, 0.312);
  group.add(axle);
  gear(16, copper);
  const middle = bake('Copper idler');
  middle.position.set(cx - 0.38, cy, 0.312);
  group.add(middle);
  gear(12, gold);
  const driver = bake('Brass pinion');
  driver.position.set(cx - 0.646, cy, 0.312);
  group.add(driver);

  // Paired copper hoops, brass rolled rims and sixteen individual scoops.
  for (const side of [-1, 1]) {
    const z = side * 0.158;
    band(0.568, 0.039, z, copper);
    band(0.598, 0.012, z + side * 0.024, gold);
    band(0.536, 0.009, z + side * 0.024, gold);
    band(0.164, 0.02, z, bronze);
    pin(0.126, 0.072, 0, 0, z, copper);
    pin(0.086, 0.092, 0, 0, z, gold);
    for (let i = 0; i < 8; i++) {
      const a = (i * tau) / 8;
      box(0.475, 0.062, 0.047, 0.322 * cos(a), 0.322 * sin(a), z, bronze).rotation.z = a;
      box(0.426, 0.021, 0.012, 0.323 * cos(a), 0.323 * sin(a), z + side * 0.025, gold).rotation.z = a;
      pin(0.022, 0.019, 0.566 * cos(a), 0.566 * sin(a), z + side * 0.043, gold, 8);
    }
  }
  for (let i = 0; i < 16; i++) {
    const a = (i * tau) / 16;
    box(0.14, 0.022, 0.287, 0.594 * cos(a), 0.594 * sin(a), 0, copper).rotation.z = a - 0.18;
    box(0.042, 0.04, 0.365, 0.655 * cos(a), 0.655 * sin(a), 0, gold).rotation.z = a - 0.18;
    for (const side of [-1, 1]) {
      box(0.107, 0.053, 0.032, 0.619 * cos(a), 0.619 * sin(a), side * 0.16, copper).rotation.z = a;
    }
  }
  const wheel = bake('Copper paddles');
  wheel.position.set(cx, cy, cz);
  group.add(wheel);

  const spray = new THREE.InstancedMesh(
    new THREE.IcosahedronGeometry(1),
    new THREE.MeshStandardMaterial({
      color: 0xb2dede,
      roughness: 0.11,
      metalness: 0.23,
      emissive: 0x5b92ab,
      emissiveIntensity: 0.38,
    }),
    34,
  );
  const drop = new THREE.Object3D();
  group.add(spray);
  function update(seconds: number) {
    time.value = seconds;
    const angle = seconds * 0.85;
    wheel.rotation.z = axle.rotation.z = angle;
    middle.rotation.z = Math.PI / 16 - angle * 1.5;
    driver.rotation.z = angle * 2;
    for (let i = 0; i < spray.count; i++) {
      const t = ((angle * 16) / tau + i * 0.618) % 1;
      const r = (0.011 + 0.007 * sin(i * 3.2)) * (1 - t * t);
      drop.position.set(
        -0.115 + t * (0.19 + 0.12 * sin(i * 3)),
        0.047 + (0.32 + 0.29 * cos(i)) * t * (1 - t),
        cz + 0.195 * sin(i * 1.9),
      );
      drop.scale.set(r, r * (1 + 2 * Math.abs(2 * t - 1)), r);
      drop.rotation.z = 0.44 * (2 * t - 1);
      drop.updateMatrix();
      spray.setMatrixAt(i, drop.matrix);
    }
    spray.instanceMatrix.needsUpdate = true;
  }
  update(0);
  return { group, update };
}
