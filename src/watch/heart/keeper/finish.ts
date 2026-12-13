import * as T from 'three';

// Local, repeating maps follow each articulated piece. Red records relief
// for the raised threads, green records roughness for the polish.
export function finish(metal: boolean) {
  const n = 256;
  const pixels = new Uint8Array(n * n * 4);
  let state = 41899;
  const rand = () => (state = (Math.imul(1664525, state) + 1013904223) >>> 0) / 4294967296;
  const limit = (n: number) => Math.round(Math.min(255, Math.max(0, n)));
  for (let j = 0; j < n; j++) {
    const toolMark = rand() - 0.5;
    const latitude = (j * Math.PI * 2) / n;
    for (let i = 0; i < n; i++) {
      const longitude = (i * Math.PI * 2) / n;
      const trace = Math.sin(longitude * 5 + latitude * 4) * Math.cos(latitude * 9);
      const cross = Math.sin(latitude * 53 + longitude * 2) * Math.cos(longitude * 49);
      const fuzz = rand() - 0.5;
      const rough = metal ? 163 + toolMark * 79 + fuzz * 66 + trace * 16 : 206 + cross * 15 + fuzz * 36;
      const relief = metal ? 128 + toolMark * 6 + fuzz * 12 : 128 + cross * 76 + fuzz * 58 + trace * 16;
      const k = (i + j * n) * 4;
      pixels[k] = limit(relief);
      pixels[k + 1] = limit(rough);
      pixels[k + 2] = 0;
      pixels[k + 3] = 255;
    }
  }
  const detail = new T.DataTexture(pixels, n, n);
  detail.minFilter = T.LinearMipmapLinearFilter;
  detail.magFilter = T.LinearFilter;
  detail.generateMipmaps = true;
  detail.wrapS = detail.wrapT = T.RepeatWrapping;
  detail.needsUpdate = true;
  const result = new T.MeshStandardMaterial({
    vertexColors: true,
    metalness: metal ? 0.77 : 0.045,
    roughness: metal ? 0.5 : 0.93,
    roughnessMap: detail,
    bumpMap: detail,
    bumpScale: metal ? 0.00022 : 0.00044,
  });
  result.name = metal ? 'Brushed brass and steel' : 'Woven cloth and hide';
  return result;
}
