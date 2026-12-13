import * as THREE from 'three';

/** Local +Z faces the train. Keep a clear aisle through the station waypoint at X=0. */
export function platform(): THREE.Group {
  const group = new THREE.Group();
  group.name = 'Hourvale station';
  const paint = (color: number, metalness = 0.08) =>
    new THREE.MeshStandardMaterial({ color, metalness, roughness: metalness > 0.3 ? 0.33 : 0.62 });
  const iron = paint(0x173538, 0.45);
  const roof = paint(0x244f4d, 0.34);
  const gold = paint(0xefbb67, 0.63);
  const ivory = paint(0xe2cfa6);
  const oak = paint(0x773e24);
  const stone = paint(0xb29c86);
  const sand = paint(0xd8c4a2);
  const red = paint(0x80231f);
  const cube = new THREE.BoxGeometry();
  const column = new THREE.CylinderGeometry(1, 1, 1, 8);
  const bead = new THREE.SphereGeometry(1, 8, 5);
  const scroll = new THREE.TorusGeometry(0.073, 0.011, 5, 14);
  function part(
    m: THREE.Material,
    x: number,
    y: number,
    z: number,
    w: number,
    h: number,
    d: number,
    geometry: THREE.BufferGeometry = cube,
  ) {
    const mesh = new THREE.Mesh(geometry, m);
    mesh.position.set(x, y, z);
    mesh.scale.set(w, h, d);
    mesh.castShadow = mesh.receiveShadow = true;
    group.add(mesh);
    return mesh;
  }

  part(stone, 0, -0.024, 0, 2.78, 0.06, 1.18);
  for (let i = -5; i <= 5; i++) {
    part(sand, i * 0.25, 0.01, -0.06, 0.247, 0.012, 1.03);
    part(ivory, i * 0.25, 0.012, 0.521, 0.246, 0.016, 0.121);
  }
  part(iron, 0, 0.017, 0.419, 2.75, 0.005, 0.021);

  // The waiting shelter has paired cast-iron brackets and a standing seam roof.
  const mid = -0.8;
  for (const x of [-1.25, -0.35]) {
    const direction = Math.sign(mid - x);
    for (const z of [-0.39, 0.31]) {
      part(iron, x, 0.51, z, 0.026, 1, 0.026, column);
      part(iron, x, 0.12, z, 0.055, 0.21, 0.055, column);
      for (const y of [0.05, 0.23, 0.76, 0.954]) {
        part(gold, x, y, z, 0.046, 0.033, 0.046, column);
      }
      part(iron, x + 0.092 * direction, 0.879, z, 1, 1, 1, scroll);
      part(iron, x + 0.155 * direction, 0.862, z, 0.024, 0.395, 0.022).rotation.z = -direction * 0.88;
    }
    part(iron, x, 0.984, -0.04, 0.07, 0.065, 0.904);
    part(gold, x, 1.28, -0.04, 0.036, 0.064, 0.036, bead);
  }
  for (const side of [-1, 1]) {
    const z = -0.04 + side * 0.232;
    part(iron, mid, 0.984, -0.04 + side * 0.35, 1.1, 0.063, 0.06);
    part(roof, mid, 1.123, z, 1.165, 0.062, 0.531).rotation.x = side * 0.4;
    for (let j = -4; j <= 4; j++) {
      part(j % 4 ? iron : gold, mid + j * 0.14, 1.154, z, 0.017, 0.017, 0.533).rotation.x = side * 0.4;
    }
    part(ivory, mid, 0.999, -0.04 + side * 0.476, 1.168, 0.063, 0.036);
    for (let j = -7; j <= 7; j++) {
      part(ivory, mid + j * 0.076, 0.964, -0.04 + side * 0.476, 0.034, 0.034, 0.034).rotation.z = Math.PI / 4;
    }
    // Slatted oak bench.
    const x = mid + side * 0.295;
    for (const leg of [-0.26, -0.125]) part(iron, x, 0.111, leg, 0.034, 0.202, 0.034);
    part(iron, x, 0.3, -0.285, 0.032, 0.24, 0.029);
    part(iron, x, 0.197, -0.19, 0.034, 0.029, 0.22);
  }
  // Pendant lanterns, copper drainpipes, and the cast fittings on the oak bench.
  const globe = new THREE.MeshStandardMaterial({ color: 0xffdab1, emissive: 0xffad50 });
  globe.name = 'light';
  for (const side of [-1, 1]) {
    const x = mid + side * 0.228;
    part(iron, x, 0.929, 0.101, 0.009, 0.18, 0.009, column);
    part(gold, x, 0.857, 0.101, 0.052, 0.022, 0.052, column);
    part(globe, x, 0.789, 0.101, 0.055, 0.077, 0.055, bead);
    part(gold, x, 0.724, 0.101, 0.029, 0.02, 0.029, column);
    part(iron, x, 0.716, 0.101, 0.014, 0.022, 0.014, bead);
    const pipe = mid + side * 0.516;
    part(roof, pipe, 0.508, -0.477, 0.022, 0.952, 0.022, column);
    for (const y of [0.09, 0.53, 0.923]) part(gold, pipe, y, -0.477, 0.026, 0.027, 0.026, column);
    for (let j = 0; j < 3; j++) {
      part(gold, mid + side * 0.295, 0.287 + j * 0.058, -0.242, 0.008, 0.008, 0.008, bead);
    }
    part(iron, mid + side * 0.354, 0.277, -0.115, 0.011, 0.115, 0.011, column);
    part(iron, mid + side * 0.354, 0.333, -0.169, 0.023, 0.018, 0.175);
  }
  part(gold, mid, 1.232, -0.04, 1.174, 0.054, 0.055);
  for (let i = 0; i < 3; i++) {
    part(oak, mid, 0.226, -0.258 + i * 0.067, 0.756, 0.031, 0.06);
    part(oak, mid, 0.287 + i * 0.058, -0.257, 0.756, 0.051, 0.027);
  }

  // Enamel station nameplate, tilted toward the overhead camera.
  for (const x of [0.394, 1.246]) {
    part(iron, x, 0.431, -0.321, 0.028, 0.84, 0.028, column);
    part(gold, x, 0.865, -0.321, 0.042, 0.052, 0.042, bead);
    part(iron, x, 0.079, -0.321, 0.061, 0.13, 0.061, column);
  }
  part(gold, 0.82, 0.704, -0.248, 1.103, 0.265, 0.046).rotation.x = -0.39;
  part(iron, 0.82, 0.715, -0.222, 1.075, 0.234, 0.021).rotation.x = -0.39;
  if (typeof document !== 'undefined') {
    const canvas = document.createElement('canvas');
    canvas.width = 512;
    canvas.height = 104;
    const ctx = canvas.getContext('2d');
    if (ctx) {
      ctx.fillStyle = '#173538';
      ctx.fillRect(0, 0, 512, 104);
      ctx.fillStyle = '#ffe1a5';
      ctx.font = 'bold 78px Georgia, serif';
      ctx.textAlign = 'center';
      ctx.fillText('HOURVALE', 256, 78, 480);
      const map = new THREE.CanvasTexture(canvas);
      map.colorSpace = THREE.SRGBColorSpace;
      const face = new THREE.MeshBasicMaterial({ map });
      part(face, 0.82, 0.721, -0.208, 1.043, 0.214, 1, new THREE.PlaneGeometry()).rotation.x = -0.39;
    }
  }

  function trunk(x: number, y: number, z: number, w: number, h: number, m: THREE.Material) {
    part(m, x, y + h / 2, z, w, h, 0.248);
    part(iron, x, y + h * 0.72, z, w + 0.004, 0.012, 0.255);
    for (const side of [-1, 1]) {
      part(gold, x + side * w * 0.34, y + h / 2, z, 0.021, h + 0.009, 0.261);
    }
    for (const side of [-1, 1]) {
      const edge = x + side * (w / 2 - 0.017);
      for (const level of [0.013, h - 0.013]) {
        part(gold, edge, y + level, z + 0.114, 0.038, 0.029, 0.029);
      }
      part(iron, x + side * 0.044, y + h + 0.015, z, 0.011, 0.03, 0.018);
    }
    part(ivory, x + w * 0.158, y + h * 0.42, z + 0.126, 0.05, 0.033, 0.005).rotation.z = 0.28;
    part(gold, x, y + h * 0.65, z + 0.131, 0.052, 0.039, 0.014);
    part(iron, x, y + h + 0.03, z, 0.096, 0.011, 0.018);
  }
  trunk(1.056, 0.022, -0.048, 0.48, 0.221, oak);
  trunk(1.096, 0.28, -0.044, 0.344, 0.15, red);
  trunk(0.601, 0.022, 0.058, 0.267, 0.334, roof);
  return group;
}
