import * as THREE from 'three';

type Person = { x: number; z: number; walking: boolean; job: string; activity?: string };

// Enamel coats, contrast neckwear and wool trousers or skirts.
const outfits = [
  [0x264974, 0xf6bd4a, 0x39334a],
  [0xb43a3b, 0xffe3ab, 0x513351],
  [0x24655d, 0xf69b47, 0x303648],
  [0xe5ad48, 0x9d3142, 0x354b6c],
  [0x80436c, 0xffd784, 0x4f334d],
  [0x507996, 0xcf363a, 0x283345],
  [0x9d492c, 0x96cabb, 0x452b31],
  [0x54826b, 0xffebbd, 0x244853],
];
const complexions = [0xf7c099, 0xd58b59, 0x985337, 0xffcda5, 0xbe7952];
const hairColors = [0x48261c, 0x9a4620, 0x362427, 0xd5a259, 0xa59a86];
const ink = 0x252133,
  brass = 0xf5b44d,
  linen = 0xffedca,
  leather = 0x653424;

export function villagers(count: number) {
  const group = new THREE.Group();
  group.name = 'Clockwork townsfolk';
  const paint = new THREE.MeshStandardMaterial({ roughness: 0.72, flatShading: true });
  function batch(geometry: THREE.BufferGeometry, capacity: number) {
    const mesh = new THREE.InstancedMesh(geometry, paint, count * capacity);
    mesh.count = 0;
    mesh.castShadow = mesh.receiveShadow = true;
    mesh.frustumCulled = false; // Instance bounds change whenever the villagers move.
    mesh.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
    group.add(mesh);
    return mesh;
  }
  const block = batch(new THREE.BoxGeometry(), 20);
  const bead = batch(new THREE.SphereGeometry(0.5, 7, 4), 8);
  const drum = batch(new THREE.CylinderGeometry(0.5, 0.5, 1, 8), 7);
  const flare = batch(new THREE.CylinderGeometry(0.29, 0.5, 1, 8), 2);
  const batches = [block, bead, drum, flare];
  const root = new THREE.Object3D(),
    part = new THREE.Object3D();
  const transform = new THREE.Matrix4(),
    tint = new THREE.Color();
  // Local dimensions in thousandths of a scene unit. Forward is +Z.
  function place(
    mesh: THREE.InstancedMesh,
    color: number,
    x: number,
    y: number,
    z: number,
    width: number,
    height: number,
    depth: number,
    pitch = 0,
    roll = 0,
  ) {
    part.position.set(x, y, z);
    part.rotation.set(pitch, 0, roll);
    part.scale.set(width, height, depth);
    part.updateMatrix();
    transform.multiplyMatrices(root.matrix, part.matrix);
    mesh.setMatrixAt(mesh.count, transform);
    mesh.setColorAt(mesh.count++, tint.setHex(color));
  }

  const poses = Array.from({ length: count }, (_, i) => ({
    x: NaN,
    z: NaN,
    yaw: Math.sin(i * 2.4) * 1.4,
  }));
  let lastTime = 0;
  function update(people: Person[], seconds: number) {
    const turn = 1 - Math.exp(-20 * Math.max(0, seconds - lastTime));
    lastTime = seconds;
    for (const mesh of batches) mesh.count = 0;
    for (let i = 0; i < Math.min(count, people.length); i++) {
      const { x, z, walking, job } = people[i];
      if (people[i].activity === 'Sleeping') continue;
      const pose = poses[i];
      const dx = x - pose.x,
        dz = z - pose.z;
      if (walking && dx * dx + dz * dz > 1e-12) {
        const delta = Math.atan2(dx, dz) - pose.yaw;
        pose.yaw += Math.atan2(Math.sin(delta), Math.cos(delta)) * turn;
      }
      pose.x = x;
      pose.z = z;
      const scale = 0.95 + 0.023 * (i % 4);
      root.scale.setScalar(scale * 0.001);
      root.position.set(x, 0, z);
      root.rotation.y = pose.yaw;
      root.updateMatrix();
      const [coat, accent, cloth] = outfits[i % outfits.length];
      const skin = complexions[i % complexions.length];
      const hair = hairColors[(i * 3 + Math.floor(i / 5)) % hairColors.length];
      const style = i % 3; // Top hat, ribboned straw bonnet, or baker boy cap.
      const harvest = /farmer|gardener|herbalist|florist|beekeeper/i.test(job);
      const hat = harvest ? 0xeabd71 : /baker|miller/i.test(job) ? linen : [ink, 0xeabd71, cloth][style];
      const phase = seconds * 11 + i * 2.7;
      const stride = walking ? Math.sin(phase) : 0;
      const lift = walking ? 6 * (1 - stride * stride) : Math.sin(seconds * 2 + i) * 1.4;
      const apron = /baker|miller|potter|carpenter|joiner|painter|maker|innkeeper/i.test(job);
      for (const side of [-1, 1]) {
        const step = stride * side;
        const foot = walking ? Math.max(0, side * Math.cos(phase)) * 19 : 0;
        place(block, cloth, side * 25, 78 + foot / 2, step * 22, 36, 116, 38, -step * 0.38);
        place(block, ink, side * 25, 15 + foot, 9 + step * 44, 41, 30, 62);
        place(block, coat, side * 60, 207 + lift, -step * 22, 32, 96, 41, step * 0.5, side * 0.09);
        place(bead, skin, side * 65, 158 + lift + step * step * 10, -step * 46, 34, 40, 35);
      }
      place(
        flare,
        style === 1 ? cloth : coat,
        0,
        (style === 1 ? 121 : 151) + lift,
        0,
        style === 1 ? 151 : 112,
        style === 1 ? 112 : 55,
        style === 1 ? 135 : 94,
      );
      place(drum, coat, 0, 211 + lift, 0, 106, 115, 85);
      place(drum, accent, 0, 266 + lift, 0, 103, 23, 93);
      place(block, accent, 20, 236 + lift, 44, 23, 53, 13, 0, 0.24);
      if (apron) {
        place(block, linen, 0, 176 + lift, 52, 74, 121, 11, -0.17);
        place(block, leather, 0, 163 + lift, 61, 42, 21, 6);
      } else {
        place(block, leather, 0, 206 + lift, 44, 12, 133, 9, 0, -0.65);
        place(block, leather, -40, 148 + lift, 46, 52, 45, 28);
        place(block, brass, -40, 151 + lift, 62, 12, 11, 6);
      }
      if (harvest) {
        place(drum, 0xb57238, 0, 204 + lift, -67, 93, 86, 78);
        place(drum, 0xf7c164, 0, 244 + lift, -67, 101, 13, 86);
        for (const side of [-1, 1]) {
          place(block, 0x51743b, side * 22, 256 + lift, -73, 20, 51, 17, 0, -side * 0.38);
          place(bead, side === 1 ? 0xffb82f : 0xde3933, side * 30, 279 + lift, -73, 35, 40, 33);
        }
      } else if (/porter|postwoman|bookseller|student/i.test(job)) {
        place(block, leather, 0, 212 + lift, -59, 95, 96, 46);
        place(block, 0xaa5935, 0, 238 + lift, -83, 99, 40, 10);
        place(block, brass, 0, 217 + lift, -91, 18, 18, 10);
      }
      place(bead, skin, 0, 322 + lift, 5, 133, 124, 128);
      place(bead, hair, 0, 334 + lift, -17, 145, 123, 128);
      for (const side of [-1, 1]) {
        place(block, ink, side * 23, 323 + lift, 61, 9, 14, 9);
      }
      place(block, skin, 0, 310 + lift, 68, 15, 15, 13);
      if (style === 0) place(block, hair, 0, 298 + lift, 61, 46, 9, 11);
      const brim = style === 1 ? 201 : style === 0 ? 166 : 127;
      place(drum, hat, 0, 362 + lift, style === 2 ? 31 : 0, brim, 13, brim);
      if (style === 2) {
        place(bead, hat, 0, 368 + lift, 6, 163, 64, 160);
        place(drum, brass, 0, 400 + lift, 6, 20, 9, 20);
      } else {
        const height = style === 0 ? 76 : 46;
        place(drum, hat, 0, 367 + height / 2 + lift, 0, 123, height, 123);
        place(drum, accent, 0, 379 + lift, 0, 128, 18, 128);
        if (style === 1) place(bead, accent, 62, 383 + lift, 15, 40, 38, 40);
      }
    }
    for (const mesh of batches) {
      mesh.instanceMatrix.needsUpdate = true;
      if (mesh.instanceColor) mesh.instanceColor.needsUpdate = true;
    }
  }
  return { group, update };
}
