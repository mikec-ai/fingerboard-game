import * as T from 'three';
import { lamps } from './vault/lamps.ts';
import { surround, rosette, contact } from './vault/bezel.ts';
import { metal } from '../render/finishes.ts';
import { age } from '../render/patina.ts';
import { driven } from '../mechanism/bridge.ts';
import { plate } from '../mechanism/machining.ts';
import { black, blued, bright, bronze, gold, steel, wine, mill, wheel, bridge, tau } from './vault/mill.ts';

// Recessed screws sit outside the keeper's standing area. The dial, ring
// gear and winding drums continue below the edge of the service platform.
function platform() {
  const stock = mill();
  stock.disc(black, 0, 0, -0.365, 1.626, 0.333, 96);

  stock.rim(bronze, 1.652, 1.344, -0.155, 0.15);
  stock.rim(blued, 1.592, 1.39, -0.057, 0.057);
  stock.rim(gold, 1.36, 1.348, -0.026, 0.027);
  stock.rim(gold, 1.308, 1.301, -0.026, 0.027);
  stock.rim(bronze, 1.168, 1.16, -0.026, 0.027);
  stock.rim(steel, 1.636, 1.59, -0.278, 0.055);
  stock.rim(bronze, 1.636, 1.59, -0.304, 0.028);
  stock.ring(gold, 0, -0.137, 0, 1.645, 0.019, 112);
  stock.ring(bright, 0, -0.009, 0, 1.605, 0.009, 112);
  stock.ring(gold, 0, -0.037, 0, 1.65, 0.008, 112);
  for (let i = 0; i < 144; i++) {
    const a = (tau * i) / 144,
      x = Math.cos(a),
      z = -Math.sin(a);
    if (i % 12 === 0) stock.cap(x * 1.492, z * 1.492, -0.008, 0.065, a + 0.53 * i);
    if (i % 12 > 1 && i % 12 < 11) {
      stock.bar(i % 3 ? bronze : bright, x * 1.491, 0.002, z * 1.491, i % 3 ? 0.062 : 0.12, 0.004, 0.01, a);
    }
    stock.bar(i % 3 ? blued : steel, x * 1.628, -0.19, z * 1.628, 0.017, 0.051, 0.026, a);
  }
  for (let i = 0; i < 10; i++) {
    const a = (i * tau) / 10,
      x = 1.334 * Math.cos(a),
      z = -1.334 * Math.sin(a);
    stock.disc(blued, x, z, -2.6, 0.165, 2.28, 24);
    for (const y of [-0.476, -0.61, -1.64]) {
      stock.disc(bronze, x, z, y, 0.217, 0.068, 24);
      stock.ring(gold, x, y + 0.05, z, 0.217, 0.01, 24);
    }
  }
  const floor = stock.finish('The keeper’s step');
  const enamel = metal('steel', 0x233549);
  enamel.roughness = 0.245;
  enamel.metalness = .94;
  const top = new T.Mesh(new T.CircleGeometry(1.366, 96).rotateX(-Math.PI / 2), enamel);
  top.receiveShadow = true;
  floor.add(top);
  floor.position.x = -0.125;
  return floor;
}

function pallet() {
  const stock = mill();
  // A pair of curved horns span the two lock faces, above a swinging fork.
  const fork = new T.Shape();
  fork.moveTo(-1.1, -0.99);
  fork.bezierCurveTo(-1.02, -0.49, -0.4, -0.1, -0.151, 0.054);
  fork.lineTo(-0.14, 0.76);
  fork.lineTo(-0.069, 0.772);
  fork.lineTo(-0.05, 0.465);
  fork.lineTo(0.05, 0.465);
  fork.lineTo(0.069, 0.772);
  fork.lineTo(0.14, 0.76);
  fork.lineTo(0.151, 0.054);
  fork.bezierCurveTo(0.4, -0.1, 1.02, -0.49, 1.1, -0.99);
  fork.lineTo(0.976, -1.062);
  fork.bezierCurveTo(0.69, -0.54, 0.4, -0.445, 0, -0.285);
  fork.bezierCurveTo(-0.4, -0.445, -0.69, -0.54, -0.976, -1.062);
  fork.closePath();
  stock.add(steel, plate(fork, -0.112, 0.109, 0.015));
  stock.add(gold, plate(fork, 0.009, 0.018, 0.006));
  stock.add(0x384754, plate(fork, 0.032, 0.006, 0.001).scale(0.974, 1, 0.974));
  stock.pivot(0.221, 0.04);
  for (const s of [-1, 1]) {
    stock.add(
      wine,
      plate(
        [
          [s * 0.993, -0.849],
          [s * 1.109, -0.931],
          [s * 0.977, -1.111],
          [s * 0.861, -1.022],
        ],
        -0.07,
        0.121,
        0.007,
      ),
    );
    stock.cap(s * 0.934, 0.749, 0.042, 0.053, s * 0.77);
  }
  return stock.finish('Two locking pallets');
}

function arch() {
  const stock = mill();
  stock.rim(black, 6.4, 3.75, -1.27, 1);
  stock.rim(blued, 3.854, 3.655, -0.458, 0.296);
  stock.rim(bronze, 3.661, 3.62, -0.458, 0.297);
  stock.rim(steel, 3.55, 3.483, -0.547, 0.36);
  stock.rim(black, 3.354, 2.842, -0.412, 0.411);
  stock.rim(blued, 3.324, 2.887, -0.023, 0.051);
  stock.rim(gold, 3.363, 3.332, -0.044, 0.085);
  stock.rim(bronze, 3.273, 3.24, 0.013, 0.028);
  stock.rim(steel, 2.88, 2.82, -0.4, 0.422);
  stock.rim(gold, 2.824, 2.785, -0.235, 0.224);
  stock.rim(black, 2.732, 2.431, -0.545, 0.208);
  stock.rim(bronze, 2.665, 2.604, -0.375, 0.147);
  stock.rim(blued, 2.44, 2.19, -1.21, 0.587);
  stock.rim(black, 2.33, 1.92, -1.498, 0.39);
  stock.disc(0x102536, 0, 0, -2.7, 6.4, 0.26, 96);
  for (let i = 0; i < 120; i++) {
    const a = (i * tau) / 120,
      x = Math.cos(a),
      z = -Math.sin(a);
    stock.bar(
      i % 5 ? bronze : gold,
      3.142 * x,
      0.033,
      3.142 * z,
      i % 5 ? 0.072 : 0.159,
      0.014,
      i % 5 ? 0.016 : 0.054,
      a,
    );
    if (i % 5 === 0) {
      stock.bar(blued, x * 3.644, -0.487, z * 3.644, 1.182, 0.557, 0.223, a);
      stock.cap(x * 3.746, z * 3.746, -0.14, 0.081, a);
      stock.disc(bronze, x * 2.986, z * 2.986, 0.03, 0.068, 0.032, 14);
    }
  }
  return stock.finish('Recessed chapter ring');
}

export function vault() {
  const group = new T.Group();
  group.name = 'The escapement vault';
  group.add(platform(), surround(), contact());
  const works = new T.Group();
  works.rotation.x = Math.PI / 2;
  group.add(works);
  function mount(mesh: T.Mesh, x: number, y: number, z: number) {
    mesh.position.set(x, z, -y);
    works.add(mesh);
    return mesh;
  }
  const archX = -0.52,
    archY = -0.34,
    archZ = -3.91;
  mount(arch(), archX, archY, archZ);
  const pulse = lamps(group, archX, archY, archZ);
  mount(rosette(), archX, archY, archZ - 0.912);
  const escape = mount(wheel(18, 1.246, 0xbf8644, 'escape'), 1.895, 0.096, -1.8);
  const lever = mount(pallet(), 1.895, 2.064, -1.8);
  const frame = mill();
  bridge(frame, 1.895, 0.096, 3.2, 0.256, -0.682);
  mount(frame.finish('Lower bearing bridge'), 0, 0, -1.8);
  const pivot = mill();
  bridge(pivot, -3.46, 0.27, 3.32, 0.27, 2.47);
  mount(pivot.finish('Upper bearing bridge'), 0, 0, -2.28);
  const train = mount(wheel(44, 1.76, 0xaa7c48, 'bridged'), -3.46, 0.27, -2.28);
  // Shared pitch module .08. Position each arbor one sum of pitch radii
  // from the train and resolve its phase against the common tangent.
  function engage(n: number, axis: number, color: number) {
    const distance = (44 + n) * 0.04;
    return mount(
      wheel(n, n * 0.04, color),
      -3.46 + distance * Math.cos(axis),
      0.27 + distance * Math.sin(axis),
      -2.28,
    );
  }
  const axis = -0.83,
    upper = 1.726;
  const pinion = engage(24, axis, gold);
  const rear = mount(wheel(58, 2.43, 0x725240), 2.88, -0.84, -3.06);
  const crown = engage(26, upper, steel);
  if (typeof document !== 'undefined') age(group);
  // The rear movement lies outside the work lamp. Keep it from
  // occupying shadow-map space needed by the hands and the jewel.
  works.traverse(o => {o.castShadow=false;});
  function update(turns: number, sinceRelease: number) {
    escape.rotation.y = ((-0.397 - turns) * tau) / 18;
    lever.rotation.y = -0.044 * Math.cos(turns * Math.PI);
    train.rotation.y = (turns * tau) / 44;
    pinion.rotation.y = driven(train.rotation.y, axis, 44, 24);
    rear.rotation.y = (-turns * tau) / 58;
    crown.rotation.y = driven(train.rotation.y, upper, 44, 26);
    pulse(sinceRelease);
  }
  update(0, -1);
  return { group, update };
}
