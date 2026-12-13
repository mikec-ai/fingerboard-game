import * as T from 'three';
import {
  Parts,
  PI,
  cos,
  sin,
  tau,
  gold,
  brass,
  bronze,
  shadow,
  steel,
  blued,
  enamel,
  leather,
  teal,
  thread,
  type materials,
  type V,
} from './joinery.ts';

// The camera sees the left temple. Offset the long glass to that side,
// leaving the second eyepiece clear from the front.
export function mask(mat: ReturnType<typeof materials>) {
  const p = new Parts(mat);
  p.loft(
    brass,
    [
      [-0.145, 0.01, 0.018, 0.04],
      [-0.135, 0.043, 0.06, 0.034],
      [-0.097, 0.073, 0.087, 0.02],
      [-0.045, 0.101, 0.108, 0.001],
      [0.007, 0.114, 0.12, -0.005],
      [0.072, 0.117, 0.125, -0.012],
      [0.113, 0.101, 0.112, -0.016],
      [0.143, 0.056, 0.072, -0.016],
      [0.152, 0.001, 0.001],
    ],
    28,
  );
  p.loft(
    blued,
    [
      [-0.113, 0.059, 0.055, 0.056],
      [-0.079, 0.081, 0.06, 0.067],
      [-0.012, 0.102, 0.067, 0.059],
      [0.03, 0.112, 0.07, 0.054],
      [0.064, 0.099, 0.061, 0.05],
    ],
    24,
  );
  // Hinged cheek guards, engraved sound grille and temple bearings.
  for (const s of [-1, 1]) {
    p.oval(bronze, [s * 0.065, -0.061, 0.082], [0.039, 0.047, 0.026], 12, [0, s * 0.45, 0]);
    const curve: V[] = [
      [s * 0.017, -0.131, 0.075],
      [s * 0.054, -0.101, 0.088],
      [s * 0.09, -0.063, 0.058],
      [s * 0.109, -0.012, 0.008],
    ];
    p.trace(gold, curve, 0.004);
    p.rod(blued, [s * 0.087, 0.001, -0.008], [s * 0.133, 0.001, -0.008], 0.056, 0.049, 20);
    p.hoop(gold, [s * 0.133, 0.001, -0.008], 0.043, 0.005, [0, PI / 2, 0], 20);
    p.rod(brass, [s * 0.132, 0.001, -0.008], [s * 0.147, 0.001, -0.008], 0.027, 0.019, 14);
    for (let i = 0; i < 8; i++) {
      const a = (tau * i) / 8;
      p.rod(
        brass,
        [s * 0.135, 0.001 + 0.022 * cos(a), -0.008 + 0.022 * sin(a)],
        [s * 0.135, 0.001 + 0.039 * cos(a), -0.008 + 0.039 * sin(a)],
        0.0034,
        0.003,
        5,
      );
    }
    p.oval(steel, [s * 0.147, 0.001, -0.008], [0.006, 0.011, 0.011], 8);
    p.oval(gold, [s * 0.086, -0.063, 0.073], [0.007, 0.007, 0.007], 8);
    p.trace(
      bronze,
      [
        [s * 0.13, -0.018, -0.036],
        [s * 0.14, -0.073, -0.042],
        [s * 0.092, -0.097, -0.067],
        [s * 0.055, -0.058, -0.061],
      ],
      0.007,
    );
  }
  for (let j = 0; j < 5; j++) {
    const y = -0.1 + 0.009 * j,
      w = 0.022 + 0.004 * j,
      z = 0.12 + 0.002 * j;
    p.rod(shadow, [-w, y, z], [w, y, z], 0.004, 0.004, 5);
    p.rod(brass, [-w, y + 0.004, z + 0.0015], [w, y + 0.004, z + 0.0015], 0.002, 0.002, 5);
  }
  p.oval(gold, [0, -0.116, 0.102], [0.019, 0.007, 0.009], 9);
  // Low domed cap with stitched headband and a winding button.
  p.loft(
    teal,
    [
      [0.057, 0.107, 0.127, -0.01],
      [0.065, 0.123, 0.137, -0.012],
      [0.11, 0.111, 0.126, -0.012],
      [0.148, 0.084, 0.094, -0.012],
      [0.164, 0.036, 0.044, -0.012],
      [0.165, 0.001, 0.001, -0.012],
    ],
    28,
  );
  p.loft(
    leather,
    [
      [0.038, 0.114, 0.121, -0.012],
      [0.041, 0.124, 0.138, -0.012],
      [0.072, 0.122, 0.138, -0.012],
      [0.075, 0.117, 0.132, -0.012],
    ],
    28,
  );
  for (const y of [0.043, 0.072])
    p.add(gold, new T.TorusGeometry(1, 0.024, 5, 36).rotateX(PI / 2).scale(0.124, 0.125, 0.138), [
      0,
      y,
      -0.012,
    ]);
  for (let i = 0; i < 32; i++) {
    const t = (i * tau) / 32;
    p.rod(
      thread,
      [0.124 * sin(t), 0.054, 0.138 * cos(t) - 0.012],
      [0.124 * sin(t + 0.08), 0.06, 0.138 * cos(t + 0.08) - 0.012],
      0.0015,
      0.0015,
      4,
    );
  }
  for (let i = 0; i < 8; i++) {
    const t = (i * tau) / 8;
    p.trace(
      i % 2 ? bronze : brass,
      [
        [0.123 * sin(t), 0.073, 0.138 * cos(t) - 0.012],
        [0.111 * sin(t), 0.111, 0.126 * cos(t) - 0.012],
        [0.085 * sin(t), 0.149, 0.095 * cos(t) - 0.012],
        [0.015 * sin(t), 0.166, 0.02 * cos(t) - 0.012],
      ],
      0.0026,
      7,
    );
    p.oval(gold, [0.123 * sin(t), 0.058, 0.138 * cos(t) - 0.012], [0.005, 0.005, 0.005], 7);
  }
  p.rod(brass, [0, 0.158, -0.012], [0, 0.174, -0.012], 0.03, 0.024, 20);
  p.oval(blued, [0, 0.172, -0.012], [0.019, 0.009, 0.019]);
  p.trace(
    brass,
    [
      [-0.036, 0.024, 0.141],
      [0, 0.032, 0.145],
      [0.042, 0.021, 0.14],
    ],
    0.009,
  );
  const glass = new T.MeshPhysicalMaterial({
    color: 0x124c54,
    metalness: 0.27,
    roughness: 0.13,
    clearcoat: 1,
    emissive: 0x005754,
    emissiveIntensity: 0.7,
  });
  const glow = new T.MeshBasicMaterial({ color: new T.Color(1.6, 3.8, 2.6) });
  glass.name = 'Setter loupe';
  glow.name = 'Loupe reticle';
  const lenses = new Parts({ metal: glass, fabric: glow });
  for (const side of [-1, 1]) {
    const near = side === -1,
      x = side * 0.06,
      y = -0.002,
      r = near ? 0.066 : 0.046;
    const z = near ? 0.19 : 0.149;
    p.rod(shadow, [x, y, 0.075], [x, y, 0.116], r * 0.88, r * 1.03, 24);
    p.rod(brass, [x, y, 0.106], [x, y, z], r * 0.95, r, 32);
    p.rod(enamel, [x, y, 0.125], [x, y, z - 0.007], r * 1.005, r * 1.005, 28);
    for (const t of [0.111, 0.126, z - 0.011, z])
      p.hoop(t === z ? gold : brass, [x, y, t], r, 0.004, [0, 0, 0], 28);
    if (near)
      for (let i = 0; i < 28; i++) {
        const a = (i * tau) / 28,
          u = x + r * cos(a),
          v = y + r * sin(a);
        p.rod(
          i % 7 === 0 ? gold : bronze,
          [u, v, 0.132],
          [u, v, i % 7 === 0 ? 0.158 : 0.147],
          0.002,
          0.002,
          5,
        );
      }
    p.rod(blued, [x, y, z], [x, y, z + 0.006], r * 0.93, r * 0.87, 24);
    p.hoop(gold, [x, y, z + 0.006], r * 0.8, 0.002, [0, 0, 0], 24);
    lenses.oval(brass, [x, y, z + 0.006], [r * 0.76, r * 0.76, 0.014], 20);
    lenses.hoop(teal, [x, y, z + 0.018], r * 0.38, near ? 0.0032 : 0.002, [0, 0, 0], 24);
    lenses.oval(teal, [x - r * 0.21, y + r * 0.29, z + 0.021], [0.005, 0.004, 0.003], 7);
    lenses.oval(teal, [x, y, z + 0.021], [0.005, 0.005, 0.002], 8);
    p.trace(
      brass,
      [
        [x - r * 0.9, y + r * 0.52, 0.123],
        [x - r * 0.2, y + r * 1.06, 0.121],
        [x + r * 0.68, y + r * 0.76, 0.12],
      ],
      0.005,
      8,
    );
  }
  const group = p.build('Keeper · articulated mask');
  group.add(lenses.build('Keeper · optical glass'));
  return { group, glass, glow };
}
