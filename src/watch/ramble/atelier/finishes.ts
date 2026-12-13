import { seed } from '../../land.ts';
import * as T from 'three';
import { PI, sin } from './carving.ts';

type Brush = CanvasRenderingContext2D;
function paint(
  name: string,
  width: number,
  height: number,
  draw: (b: Brush) => void,
  amount: number,
  fallback: number,
) {
  const mat = new T.MeshBasicMaterial({ color: fallback, alphaTest: 0.1 });
  mat.name = name;
  if (typeof document === 'undefined') return mat;
  const tile = document.createElement('canvas');
  tile.width = width;
  tile.height = height;
  const b = tile.getContext('2d');
  if (!b) return mat;
  draw(b);
  mat.map = new T.CanvasTexture(tile);
  mat.map.colorSpace = T.SRGBColorSpace;
  mat.color.setScalar(amount);
  return mat;
}
function twilight(b: Brush, sun = true) {
  const rand = seed(sun ? 4643 : 1072);

  b.beginPath();
  b.arc(512, 512, 512, PI, 2 * PI);
  b.lineTo(1024, 1536);
  b.lineTo(0, 1536);
  b.closePath();
  b.clip();
  const sky = b.createLinearGradient(0, 0, 0, 1536);
  for (const [pos, color] of [
    [0, '#213555'],
    [0.28, '#825872'],
    [0.5, '#cb7353'],
    [0.72, '#ffb966'],
    [0.84, '#ffdd92'],
    [1, '#974740'],
  ] as const)
    sky.addColorStop(pos, color);
  b.fillStyle = sky;
  b.fillRect(0, 0, 1024, 1536);
  for (let i = 0; i < 100; i++) {
    b.fillStyle = 'rgba(255,227,182,' + (0.28 + rand() * 0.6) + ')';
    b.beginPath();
    b.arc(rand() * 1024, rand() * 660, rand() * 2.3, 0, PI * 2);
    b.fill();
  }
  for (let i = 0; i < 52; i++) {
    const x = rand() * 1140 - 90,
      y = rand() * 590 + 415;
    const length = rand() * 275 + 75;
    const shade = b.createLinearGradient(x - length, y, x + length, y);
    shade.addColorStop(0, '#fbb56700');
    shade.addColorStop(0.54, i % 3 ? '#ffd19d35' : '#56244438');
    shade.addColorStop(1, '#ffcd8b00');
    b.fillStyle = shade;
    b.beginPath();
    b.ellipse(x, y, length, rand() * 16 + 3, rand() * 0.085, 0, PI * 2);
    b.fill();
  }
  if (sun) {
    const glow = b.createRadialGradient(714, 996, 50, 714, 996, 420);
    glow.addColorStop(0, '#fff7b5');
    glow.addColorStop(0.28, '#ffb851ad');
    glow.addColorStop(1, '#ff7d3d00');
    b.fillStyle = glow;
    b.fillRect(0, 0, 1024, 1536);
    b.fillStyle = '#fffee2';
    b.beginPath();
    b.arc(714, 996, 83, 0, PI * 2);
    b.fill();
  }
  // Several rooflines behind the glass hint at the human city outside.
  for (let layer = 0; layer < 3; layer++) {
    const tone = ['#be6655', '#854449', '#4d2b38'][layer];
    let x = -80;
    while (x < 1024) {
      const w = 34 + rand() * 90,
        h = 1220 + layer * 134 - rand() * 94 + sin(x * 0.014) * 36;
      const spire = rand() < 0.16;
      b.fillStyle = tone;
      b.fillRect(x, h, w, 560);
      b.beginPath();
      b.moveTo(x - 3, h + 1);
      b.lineTo(x + w * 0.5, h - w * (spire ? 1.5 : 0.42));
      b.lineTo(x + w + 3, h + 1);
      b.fill();
      if (spire) b.fillRect(x + w * 0.5 - 2, h - w * 1.6, 4, 40);
      else b.fillRect(x + w * 0.78, h - w * 0.58, 8, w * 0.6);
      b.fillStyle = '#ffc174';
      for (let k = 0; k < 4; k++) if (rand() < 0.45) b.fillRect(x + 10 + (k * (w - 20)) / 4, h + 10, 5, 11);
      x += w - 4;
    }
  }
  const border = b.createRadialGradient(512, 920, 160, 512, 920, 740);
  border.addColorStop(0, '#41142b00');
  border.addColorStop(1, '#24163283');
  b.fillStyle = border;
  b.fillRect(0, 0, 1024, 1536);
}
function enamel(b: Brush) {
  b.translate(512, 512);
  const radial = b.createRadialGradient(-95, -107, 130, 0, 0, 521);
  radial.addColorStop(0, '#ffdc97');
  radial.addColorStop(0.8, '#db9f61');
  radial.addColorStop(1, '#74432c');
  b.fillStyle = radial;
  b.fillRect(-512, -512, 1024, 1024);
  function ring(radius: number, weight: number, color: string) {
    b.strokeStyle = color;
    b.lineWidth = weight;
    b.beginPath();
    b.arc(0, 0, radius, 0, 2 * PI);
    b.stroke();
  }
  for (const r of [312, 326, 439, 483, 490]) ring(r, r === 312 ? 7 : 3, '#5f331d');
  b.fillStyle = '#20273a';
  b.beginPath();
  b.arc(0, 0, 301, 0, 2 * PI);
  b.fill();
  for (let i = 0; i < 60; i++) {
    b.fillStyle = '#301a1e';
    b.fillRect(-2, -477, i % 5 ? 4 : 9, i % 5 ? 23 : 34);
    if (i % 5 === 0) {
      b.textAlign = 'center';
      b.font = 'bold 80px Georgia,serif';
      b.fillText(['XII', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI'][i / 5], 0, -349);
    }
    b.save();
    b.translate(0, -123);
    ring(162, 1.4, '#ebbb6a98');
    b.restore();
    b.rotate(PI / 30);
  }
  ring(236, 3, '#deb764');
  ring(295, 2, '#deb764');
  b.fillStyle = '#f4d080';
  for (let i = 0; i < 16; i++) {
    b.beginPath();
    b.moveTo(-20, 0);
    b.lineTo(0, i % 2 ? -133 : -190);
    b.lineTo(20, 0);
    b.fill();
    b.rotate(PI / 8);
  }
  for (let i = 0; i < 12; i++) {
    b.beginPath();
    b.arc(0, -263, i % 3 ? 5 : 10, 0, PI * 2);
    b.fill();
    b.rotate(PI / 6);
  }
}
function spines(b: Brush) {
  const r = seed(830);
  let x = 0;
  while (x < 1024) {
    const w = 17 + r() * 41,
      h = 128 + r() * 117;
    b.save();
    b.translate(x, 256 - h);
    const oxhide = b.createLinearGradient(0, 0, w, 0);
    oxhide.addColorStop(0, '#140f19');
    oxhide.addColorStop(
      0.21,
      ['#763b27', '#27313e', '#924631', '#3c2632', '#82471c', '#645642'][Math.floor(r() * 6)],
    );
    oxhide.addColorStop(1, '#170e14');
    b.fillStyle = oxhide;
    b.fillRect(0, 0, w - 1, h);
    b.fillStyle = '#edb77090';
    for (const y of [6, 11, 27, h - 17, h - 12]) b.fillRect(2, y, w - 4, 2);
    for (let j = 0; j < 5; j++) b.fillRect(w * 0.24, 36 + j * 6, w * (0.19 + r() * 0.38), 2);
    b.restore();
    x += w;
  }
}
function flare(b: Brush) {
  const lamp = b.createRadialGradient(64, 64, 0, 64, 64, 64);
  lamp.addColorStop(0, '#ffe499');
  lamp.addColorStop(0.22, '#fd903b70');
  lamp.addColorStop(0.6, '#f674311c');
  lamp.addColorStop(1, '#ff812100');
  b.fillStyle = lamp;
  b.fillRect(0, 0, 128, 128);
}
export function finishes() {
  const halo = paint('Light through opal glass', 128, 128, flare, 1.3, 0xff9d63);
  halo.alphaTest = 0;
  halo.blending = T.AdditiveBlending;
  halo.transparent = true;
  halo.depthWrite = false;
  const books = paint('Ledger spines', 1024, 256, spines, 0.8, 0x522323);
  if (books.map) books.map.wrapS = T.RepeatWrapping;
  const evening = paint(
    'East and west over the old city',
    512,
    768,
    (b) => {
      b.scale(0.5, 0.5);
      twilight(b, false);
    },
    0.89,
    0xb4725c,
  );
  evening.color.multiply(new T.Color(0xedceff));
  return {
    halo,
    books,
    twilight: evening,
    sunset: paint(
      'Dusk beyond the casement',
      768,
      1152,
      (b) => {
        b.scale(0.75, 0.75);
        twilight(b);
      },
      1.7,
      0xf09e51,
    ),
    dial: paint(
      'Astronomical dial',
      640,
      640,
      (b) => {
        b.scale(0.625, 0.625);
        enamel(b);
      },
      0.62,
      0xf7cf90,
    ),
  };
}
export type Finishes = ReturnType<typeof finishes>;
