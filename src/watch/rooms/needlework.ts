import * as T from 'three';
import type { RoomPlan } from '../world/blueprint.ts';

// Coordinates are on a 100-unit embroidery hoop. A small vocabulary of
// stitches lets new trades share the hem, weave, pleats and mounting.
const designs = {
  stitch: ['#b21b29', '#ffdd83', 'M-34 32L20-27Q38-42 32-27L-34 32M25-26C-28-49-48-10-14 3S39 15 15 36'],
  wheat: [
    '#f0dca6',
    '#ae3f23',
    'M0 44V-30M0-16Q-12-31 0-44Q12-31 0-16M0-4Q-25-7-22-29Q-5-21 0-4M0 12Q-26 7-27-12Q-7-5 0 12M0 29Q-24 26-24 6Q-5 11 0 29M0-4Q25-7 22-29Q5-21 0-4M0 12Q26 7 27-12Q7-5 0 12M0 29Q24 26 24 6Q5 11 0 29',
  ],
  song: [
    '#733356',
    '#f2cd90',
    'M-25 24V-22L26-34V13M-25-13L26-25M-25 18C-51 7-50 44-30 31Q-23 27-25 18M26 7C0-4 1 33 21 20Q28 16 26 7',
  ],
  ship: ['#174763', '#e6dac0', 'M-41 15H41L25 31H-21ZM0 15V-38L-34 5H-1M9-24L34 5H9Z'],
  dial: ['#142c51', '#ffd588', 'M0-37A37 37 0 1 1 0 37A37 37 0 1 1 0-37M0-27V0L20 13M-26 0h3M23 0h3M0 23v3'],
  bell: [
    '#793747',
    '#f9c875',
    'M-34 21H34Q21 8 21-8C21-38-21-38-21-8Q-21 8-34 21M-9 23Q0 47 9 23M0-32v-7M-24 10H24',
  ],
  compass: [
    '#2b4c6c',
    '#f2d7a1',
    'M0-44L8-9L42 0L8 9L0 44L-8 9L-42 0L-8-9ZM-24-24L-16-16M24 24L16 16M24-24L16-16M-24 24L-16 16',
  ],
  blossom: [
    '#244c44',
    '#a4d6ff',
    'M0-10C-29-56 29-56 0-10M10 0C56-29 56 29 10 0M0 10C29 56-29 56 0 10M-10 0C-56 29-56-29-10 0M-15-15L-24-24M15 15L24 24M15-15L24-24M-15 15L-24 24',
  ],
  honey: [
    '#97391e',
    '#ffe8a3',
    'M0 0V-21L-18-31L-36-21V0L-18 10ZM0 0L18 10L36 0V-21L18-31L0-21M18 10V30L0 40L-18 30V10',
  ],
  sheaf: [
    '#236154',
    '#f9d486',
    'M0 42V-38M0-6Q-30-9-30-32Q-9-29 0-6M0-6Q30-9 30-32Q9-29 0-6M0 22Q-31 19-31-3Q-11-1 0 22M0 22Q31 19 31-3Q11-1 0 22',
  ],
  ledger: [
    '#2d5258',
    '#f9e0af',
    'M0-18Q-16-34-38-30V21Q-16 16 0 32Q16 16 38 21V-30Q16-34 0-18V32M-28-13L-12-9M28-13L12-9M-28 0L-12 4M28 0L12 4',
  ],
  sun: [
    '#744632',
    '#ffda7b',
    'M0-18A18 18 0 1 1 0 18A18 18 0 1 1 0-18M0-42V-27M0 27V42M-42 0H-27M27 0H42M19 19L30 30M-19 19L-30 30M19-19L30-30M-19-19L-30-30',
  ],
  garden: [
    '#5a6e42',
    '#ffe3bc',
    'M0 40V-6Q-30-8-22-36L-10-22L0-37L10-22L22-36Q30-8 0-6M0 28Q-24 24-30 0Q-6 6 0 28M0 28Q24 24 30 0Q6 6 0 28',
  ],
};
type Motif = keyof typeof designs;
function motif(room: RoomPlan): Motif {
  const items = room.contents.map(([kind]) => kind);
  if (room.feature === 'reunion') return 'wheat';
  if (items.includes('sewing')) return items.includes('oven') ? 'garden' : 'stitch';
  if (items.includes('violin')) return 'song';
  if (items.includes('mechanism')) return items.includes('wheat') ? 'sheaf' : 'dial';
  if (items.includes('bell')) return items.includes('books') ? 'ledger' : 'bell';
  if (items.includes('papers'))
    return items.includes('bread') ? 'ship' : items.includes('wheat') ? 'compass' : 'sun';
  if (items.includes('bouquet')) return 'blossom';
  return 'honey';
}

function embroidery(id: Motif) {
  const [ground, thread, emblem] = designs[id];
  const canvas = document.createElement('canvas');
  canvas.width = 256;
  canvas.height = 512;
  const c = canvas.getContext('2d')!;
  c.fillStyle = ground;
  c.fillRect(0, 0, 256, 488);
  c.lineJoin = c.lineCap = 'round';
  function stitch(d: string, width: number, tone = thread) {
    c.strokeStyle = tone;
    c.lineWidth = width;
    c.stroke(new Path2D(d));
  }
  for (const side of [-1, 1]) {
    c.save();
    c.translate(128, 0);
    c.scale(side, 1);
    for (const [x, width] of [
      [120, 3],
      [108, 2],
      [83, 4],
    ])
      stitch(`M${x} 0V488`, width);
    for (let y = 9; y < 480; y += 22) stitch(`M95 ${y - 8}l7 8 -7 8 -7 -8Z`, 2.7);
    c.restore();
  }
  for (const y of [53, 246, 454]) {
    stitch(`M46 ${y}H210`, 3);
    c.setLineDash([4, 6]);
    stitch(`M46 ${y + 9}H210`, 2);
    c.setLineDash([]);
  }
  for (const y of [150, 352]) {
    c.save();
    c.translate(128, y);
    stitch('M0-79L72 0 0 79 -72 0Z', 3);
    c.setLineDash([3, 5]);
    stitch('M0-71L65 0 0 71 -65 0Z', 2);
    c.setLineDash([]);
    for (const side of [-1, 1]) {
      c.save();
      c.scale(side, 1);
      stitch(
        'M27-70Q65-68 69-28M43-65Q48-79 57-72L43-65M59-50Q73-58 72-65L59-50M27 70Q65 68 69 28M43 65Q48 79 57 72L43 65M59 50Q73 58 72 65L59 50',
        2.7,
      );
      c.restore();
    }
    stitch(emblem, 6);
    stitch(emblem, 1.6, '#fff4ce');
    c.restore();
  }
  // Exposed warp at the hem, then a much finer alternating twill.
  for (let i = 0; i < 63; i++) {
    c.fillStyle = i % 5 === 0 ? thread : ground;
    c.fillRect(i * 4 + 2, 487, 2.9, 17 + 5 * Math.cos(i * 3.4));
  }
  for (let x = 0; x < 256; x += 3) {
    c.fillStyle = '#ffffff1c';
    c.fillRect(x, 0, 1, 488);
  }
  for (let y = 0; y < 488; y += 3) {
    c.fillStyle = '#15070b35';
    c.fillRect(0, y, 256, 1);
  }
  const map = new T.CanvasTexture(canvas);
  map.colorSpace = T.SRGBColorSpace;
  map.anisotropy = 4;
  const material = new T.MeshStandardMaterial({
    map,
    bumpMap: map,
    bumpScale: 0.0018,
    roughness: 0.91,
    emissiveMap: map,
    emissive: 0xffffff,
    emissiveIntensity: 0.13,
    transparent: true,
    alphaTest: 0.38,
    side: T.DoubleSide,
  });
  material.forceSinglePass = true;
  material.name = 'Embroidered linen';
  return material;
}

// One warp runs from the tabletop around the eased edge and down into
// loose folds. The window sample uses the same pattern hung from its rod.
export function workLinen(root: T.Group, room: RoomPlan) {
  const tables = root.children.filter((o) => o.name === 'table');
  if (!tables.length) return;
  const id = motif(room);
  const fabric = embroidery(id);
  function hang(parent: T.Object3D, window: boolean, x: number, end = false) {
    const sheet = new T.PlaneGeometry(1, 1, 22, 42);
    const pos = sheet.getAttribute('position');
    for (let i = 0; i < pos.count; i++) {
      const u = pos.getX(i),
        v = 0.5 - pos.getY(i);
      const fold = Math.cos(18 * u + 0.65 * v) + 0.45 * Math.sin(33 * u - 1.7 * v);
      if (window) {
        pos.setXYZ(
          i,
          u * 0.5,
          2.53 - v * (1.085 + 0.012 * fold) - 0.126 * v ** 4 * (1 - 2 * Math.abs(u)),
          -room.depth / 2 + 0.341 + 0.025 * fold,
        );
      } else {
        const drop = Math.max(0, v - 0.5);
        const ease = 1 - Math.exp(-drop * 20);
        pos.setXYZ(
          i,
          u * 0.52,
          0.824 - drop * 0.94 + 0.002 * fold - 0.012 * ease,
          0.451 + Math.min(0, v - 0.5) * 1.38 + ease * (0.029 + 0.014 * fold),
        );
      }
    }
    sheet.computeVertexNormals();
    const cloth = new T.Mesh(sheet, fabric);
    if (end) {
      cloth.rotation.y = -Math.PI / 2;
      cloth.position.x = -0.5;
    } else cloth.position.x = x;
    parent.add(cloth);
  }
  // End cloths face the aisle on freestanding tables. Those against
  // the window hang over the long side so the motif faces the room.
  const desk = id === 'stitch' && tables[1] ? tables[1] : tables[0];
  const end = desk.position.z > 0 && Math.abs(desk.rotation.y) < 0.5 && id !== 'stitch';
  hang(desk, false, id === 'stitch' ? -0.45 : -0.29, end);
  if (id === 'stitch') hang(root, true, -0.26);
}
