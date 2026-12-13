import * as T from 'three';

const tau = Math.PI * 2;
export const florets = ['daisy', 'marigold', 'lupin', 'oats', 'wild-carrot', 'daisy', 'oats'] as const;
export type Wildflower = (typeof florets)[number];

// Pressed silhouettes for grasses, wild carrot, marigolds and alpine lupins.
// The blades are painted once and bent in three dimensions by the meadow mesh.
let atlas: T.CanvasTexture | undefined;
export function herbarium() {
  if (atlas) return atlas.clone();
  let n = 409;
  const rand = () => (n = (Math.imul(n, 1664525) + 1013904223) >>> 0) / 4294967296;
  const sheet = document.createElement('canvas');
  sheet.width = sheet.height = 768;
  const ctx = sheet.getContext('2d')!;
  const leaf = ['#77893c', '#788543', '#627731', '#8a8c39', '#496628', '#ada459', '#9ca942', '#577035'];
  const ellipse = (x: number, y: number, w: number, h: number, angle: number, fill: string) => {
    ctx.fillStyle = fill;
    ctx.beginPath();
    ctx.ellipse(x, y, w, h, angle, 0, tau);
    ctx.fill();
  };
  function blade(u: number, v: number, k: number, width: number, tip: string) {
    const x = u * 0.32 + (rand() - 0.5) * 41;
    const dx = x + (u - x) * (0.25 + 0.32 * rand());
    const dy = v * 0.69 - k * rand() * 34;
    const gradient = ctx.createLinearGradient(0, 0, 0, v);
    gradient.addColorStop(0, '#313b17');
    gradient.addColorStop(0.56, tip);
    gradient.addColorStop(1, rand() > 0.42 ? '#a6a352' : '#8ba05d');
    ctx.fillStyle = gradient;
    ctx.beginPath();
    ctx.moveTo(x - width * 0.27, 1);
    ctx.quadraticCurveTo(dx - width, dy, u, v);
    ctx.quadraticCurveTo(dx + width, dy, x + width * 0.36, 1);
    ctx.fill();
    ctx.strokeStyle = 'rgba(236,244,174,.41)';
    ctx.lineWidth = 0.72;
    ctx.beginPath();
    ctx.moveTo(x, 0);
    ctx.quadraticCurveTo(dx, dy, u, v);
    ctx.stroke();
  }
  function daisy(x: number, y: number, r: number, gold: boolean) {
    const petal = gold ? ['#ec761a', '#ffbf36', '#f7a82a'] : ['#e3dbbd', '#ffecc9', '#ffffdf'];
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate((rand() - 0.5) * 1.45);
    ctx.scale(1, 0.42 + 0.58 * rand());
    const rays = 9 + Math.floor(rand() * 5);
    for (let j = 0; j < rays; j++) {
      const a = (tau * j) / rays;
      ellipse(
        0.62 * r * Math.cos(a),
        0.62 * r * Math.sin(a),
        (0.43 + 0.12 * rand()) * r,
        0.17 * r,
        a,
        petal[j % 3],
      );
    }
    ellipse(0, 0, r * 0.37, r * 0.35, 0, '#9b4918');
    ellipse(0, -r * 0.1, r * 0.3, r * 0.26, 0, '#ffc62a');
    for (let j = 0; j < 4; j++)
      ellipse((rand() - 0.5) * r * 0.4, -rand() * r * 0.25, r * 0.056, r * 0.056, 0, '#ffe59b');
    ctx.restore();
  }
  function flower(x: number, y: number, kind: Wildflower) {
    const lean = (rand() - 0.5) * 0.32;
    ctx.save();
    ctx.translate(x, 0);
    ctx.rotate(lean);
    ctx.strokeStyle = '#789243';
    ctx.lineWidth = 1.9;
    ctx.beginPath();
    ctx.moveTo(0, 1);
    ctx.quadraticCurveTo(-4, y * 0.7, 0, y);
    ctx.stroke();
    for (let j = 0; j < 7; j++) {
      const side = j % 2 ? 1 : -1;
      ellipse(4 * side - 2, (0.25 + j * 0.06) * y, 2.35, 9, 0.56 * side, j % 3 ? '#93a954' : '#60782d');
    }
    if (kind === 'lupin' || kind === 'oats') {
      for (let j = 0; j < 20; j++) {
        const side = j % 2 ? 1 : -1;
        const sz = (1 - j / 24) * (2.8 + rand() * 2.5);
        const c =
          kind === 'lupin'
            ? ['#ba94ca', '#9e74ba', '#b288c7', '#d9b5e1']
            : ['#ebdba8', '#d4b062', '#bba965', '#f1cb79'];
        const dy = y * (0.66 + j * 0.017);
        ellipse(sz * 1.28 * side, dy, sz * 0.82, sz * 1.43, 0.97 * side, c[j % 4]);
        ellipse(
          sz * side,
          dy - sz * 0.22,
          sz * 0.44,
          sz * 0.91,
          0.79 * side,
          kind === 'lupin' ? '#dab6cb' : '#ebdba8',
        );
      }
    } else if (kind === 'wild-carrot') {
      for (let j = 0; j < 42; j++) {
        const a = j * 2.4,
          r = Math.sqrt(rand()) * 15;
        ellipse(
          r * Math.sin(a),
          y + r * 0.54 * Math.cos(a),
          1.3 + rand(),
          1 + rand(),
          a,
          j % 3 ? '#f3e9c0' : '#ffffff',
        );
      }
    } else daisy(0, y, 8 + rand() * 7, kind === 'marigold');
    ctx.restore();
  }
  for (let tile = 0; tile < 15; tile++) {
    ctx.save();
    ctx.translate((tile % 4) * 192 + 96, Math.floor(tile / 4) * 192 + 189);
    ctx.beginPath();
    ctx.rect(-93, -186, 186, 186);
    ctx.clip();
    const blooms = tile >= 8;
    const kind = florets[tile - 8];
    const h = blooms ? 0.61 : 0.97;
    for (let j = 0; j < 34; j++) {
      const x = (rand() - 0.5) * 175;
      const y = -(0.56 + 0.44 * rand()) * (181 - 1.2 * Math.abs(x)) * h;
      const tip = tile === 1 || tile === 6 ? '#b0a45d' : leaf[Math.floor(rand() * leaf.length)];
      blade(x, y, h, 1.1 + rand() * (tile % 3 === 0 ? 6 : 3.5), tip);
    }
    if (blooms) {
      const count = kind === 'lupin' ? 3 : 5;
      for (let j = 0; j < count; j++)
        flower((j / (count - 1) - 0.5) * 83 + rand() * 11, -124 - rand() * 42, kind);
    }
    for (let j = 0; j < 12; j++) {
      const x = (rand() - 0.5) * 162;
      blade(x, -28 - rand() * 54, 1, 2.6, leaf[j % leaf.length]);
    }
    ctx.restore();
  }
  // A curled copper beech leaf for the footpaths. Keep the veins in the
  // same atlas so litter never needs another draw.
  ctx.translate(672, 686);
  ctx.lineWidth = 3;
  ctx.strokeStyle = '#613615';
  ctx.beginPath();
  ctx.moveTo(0, 77);
  ctx.lineTo(12, 15);
  ctx.stroke();
  for (const side of [-1, 1]) {
    ctx.beginPath();
    ctx.moveTo(0, 53);
    ctx.bezierCurveTo(59 * side, 41, 72 * side, -3, 8, -94);
    ctx.quadraticCurveTo(12, -18, 0, 53);
    ctx.fillStyle = side === 1 ? '#c96a24' : '#f8af37';
    ctx.fill();
    ctx.strokeStyle = side === 1 ? '#ed913b' : '#cc8526';
    ctx.lineWidth = 2;
    for (let j = 0; j < 6; j++) {
      const y = 42 - j * 18;
      ctx.beginPath();
      ctx.moveTo(6, y);
      ctx.lineTo(6 + side * (36 - j * 2), y - 29);
      ctx.stroke();
    }
  }
  atlas = new T.CanvasTexture(sheet);
  atlas.colorSpace = T.SRGBColorSpace;
  atlas.anisotropy = 2;
  return atlas;
}
