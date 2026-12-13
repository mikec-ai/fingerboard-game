import * as T from 'three';

// Model the fine engraved work on the dial as a mipmapped relief. The lines
// disappear together as the eye moves away, without a moiré of tiny meshes.
export function enamel() {
  const material = new T.MeshStandardMaterial({ color: 0xfff1d3, roughness: 0.39, metalness: 0.09 });
  if (typeof document === 'undefined') return material;
  const size = 1024;
  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = size;
  const ctx = canvas.getContext('2d')!;
  ctx.translate(size / 2, size / 2);
  ctx.scale(size / 4.08, size / 4.08);
  const pi = Math.PI,
    tau = 2 * pi;
  function ring(r: number, width: number, ink: string) {
    ctx.beginPath();
    ctx.arc(0, 0, r, 0, tau);
    ctx.strokeStyle = ink;
    ctx.lineWidth = width;
    ctx.stroke();
  }
  const shade = ctx.createRadialGradient(0, 0, 0.3, 0, 0, 2.04);
  shade.addColorStop(0, '#b49c74');
  shade.addColorStop(0.54, '#eed8aa');
  shade.addColorStop(0.6, '#eed2a3');
  shade.addColorStop(0.62, '#fff2d9');
  shade.addColorStop(0.925, '#ffefd4');
  shade.addColorStop(0.985, '#d9b987');
  shade.addColorStop(1, '#785939');
  ctx.fillStyle = shade;
  ctx.fillRect(-2.04, -2.04, 4.08, 4.08);
  ctx.save();
  ctx.beginPath();
  ctx.arc(0, 0, 1.215, 0, tau);
  ctx.clip();
  // Two opposed passes of a rose engine. Each lobe is slightly out of
  // phase with the next, weaving a basket of fine overlapping scallops.
  for (let side = 0; side < 2; side++) {
    const cut = new Path2D();
    for (let j = 0; j < 39; j++) {
      const base = 0.164 + 0.03 * j;
      for (let k = 0; k <= 400; k++) {
        const a = (k * tau) / 400;
        const r = base + 0.06 * Math.sin(a * 18 + j * 0.33 * (side ? 1 : -1));
        const x = r * Math.sin(a),
          y = r * Math.cos(a);
        if (k === 0) cut.moveTo(x, y);
        else cut.lineTo(x, y);
      }
      cut.closePath();
    }
    ctx.save();
    ctx.translate(0.004, 0.005);
    ctx.lineWidth = 0.009;
    ctx.strokeStyle = side ? '#65472095' : '#634920b3';
    ctx.stroke(cut);
    ctx.restore();
    ctx.lineWidth = 0.005;
    ctx.strokeStyle = '#fffffae1';
    ctx.stroke(cut);
  }
  ctx.restore();
  ring(1.184, 0.008, '#553822');
  ring(1.162, 0.006, '#fff7e0');
  ring(1.266, 0.006, '#6c4f2e');
  ring(1.817, 0.007, '#80552a');
  ring(1.849, 0.013, '#2a2521');
  ring(1.963, 0.013, '#2a2521');
  for (let i = 0; i < 300; i++) {
    ctx.rotate(tau / 300);
    ctx.fillStyle = i % 25 === 0 ? '#94292b' : '#252425';
    const width = i % 25 === 0 ? 0.041 : i % 5 === 0 ? 0.017 : 0.006;
    const len = i % 5 ? 0.046 : 0.115;
    ctx.fillRect(-width / 2, -1.963, width, len);
  }
  // A fired-steel star on a plain reserve beneath the pivot.
  ctx.translate(0, 0.77);
  ctx.fillStyle = '#ffebc8';
  ctx.beginPath();
  ctx.arc(0, 0, 0.249, 0, tau);
  ctx.fill();
  ring(0.249, 0.007, '#745026');
  ring(0.225, 0.006, '#a37940');
  for (let i = 0; i < 8; i++) {
    const tip = i % 2 ? 0.124 : 0.201;
    ctx.beginPath();
    ctx.moveTo(0, -tip);
    ctx.lineTo(0.048, -0.047);
    ctx.lineTo(0, 0);
    ctx.fillStyle = '#112b40';
    ctx.fill();
    ctx.beginPath();
    ctx.moveTo(0, -tip);
    ctx.lineTo(-0.048, -0.047);
    ctx.lineTo(0, 0);
    ctx.fillStyle = '#b48938';
    ctx.fill();
    ctx.rotate(pi / 4);
  }
  const texture = new T.CanvasTexture(canvas);
  texture.colorSpace = T.SRGBColorSpace;
  texture.anisotropy = 4;
  material.color.set(0xffffff);
  material.map = material.bumpMap = texture;
  material.bumpScale = 0.0025;
  return material;
}
