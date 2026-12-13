import * as T from 'three';
import { metal, paint } from '../render/finishes.ts';
import type { Theme } from './path.ts';

// Each shore has a strip outside the houses and clear of the central
// causeway. Keep all the small fittings in the island's static batches.
export function shoreline(root: T.Group, theme: Theme, random: () => number) {
  const brass = metal('gilt'),
    lapis = paint(0x172e54),
    enamel = paint(0x77c7ca);
  const stem = paint(0x41552a),
    leaf = paint(0x7e9031);
  const palette =
    theme === 'tide' ? [0xc4ceed, 0x8577bd, 0xfff3ba] : [0xd84160, 0xf3b639, 0xfae299, 0xff939e, 0xf7dedc];
  const petals = palette.map((c) => paint(c));
  const bud = new T.IcosahedronGeometry(1);
  const blade = new T.ConeGeometry(1, 1, 4);
  const tick = new T.BoxGeometry();
  const circlet = new T.TorusGeometry(1, 0.009, 5, 72);
  function add(
    shape: T.BufferGeometry,
    m: T.Material,
    x: number,
    y: number,
    z: number,
    w: number,
    h = w,
    d = w,
  ) {
    const mesh = new T.Mesh(shape, m);
    mesh.position.set(x, y, z);
    mesh.scale.set(w, h, d);
    root.add(mesh);
    return mesh;
  }
  return (x: number, z: number, angle: number) => {
    if (theme === 'stars') {
      // Every astronomer lives on a graduated azimuth dial.
      add(new T.CylinderGeometry(1, 1, 0.04, 72), lapis, x, -0.01, z, 1.38, 1, 1.38);
      for (const r of [1.11, 1.346]) add(circlet, brass, x, 0.011, z, r).rotation.x = Math.PI / 2;
      for (let i = 0; i < 60; i++) {
        const a = (i * Math.PI) / 30 + angle;
        const major = i % 5 === 0;
        const r = major ? 1.234 : 1.288;
        add(
          tick,
          brass,
          x + r * Math.sin(a),
          0.016,
          z + r * Math.cos(a),
          major ? 0.026 : 0.014,
          0.012,
          major ? 0.18 : 0.06,
        ).rotation.y = a;
        if (major)
          add(bud, enamel, x + 1.06 * Math.sin(a), 0.012, z + 1.06 * Math.cos(a), 0.047).rotation.y = a;
      }
      return;
    }
    const garden = theme === 'bloom';
    for (let i = 0; i < (garden ? 20 : 11); i++) {
      const a = angle + 0.43 + random() * (Math.PI * 2 - 0.86);
      const r = 1.06 + random() * 0.26;
      const bx = x - r * Math.sin(a),
        bz = z - r * Math.cos(a);
      const flower = petals[Math.floor(random() * petals.length)];
      for (let j = 0; j < 9; j++) {
        const f = j * 2.4,
          px = bx + 0.124 * Math.sin(f),
          pz = bz + 0.124 * Math.cos(f);
        const h = 0.098 + random() * (garden ? 0.26 : 0.155);
        const grass = add(blade, j % 2 ? stem : leaf, px, 0.4 * h, pz, 0.047, h, 0.039);
        grass.rotation.set(0.58 * Math.cos(f), 0, -0.58 * Math.sin(f));
        if (j % 2 === 0) {
          const b = add(
            bud,
            flower,
            px + 0.21 * h * Math.sin(f),
            0.8 * h,
            pz + 0.21 * h * Math.cos(f),
            0.051,
            garden ? 0.047 : 0.085,
            0.051,
          );
          b.rotation.copy(grass.rotation);
        }
      }
    }
  };
}
