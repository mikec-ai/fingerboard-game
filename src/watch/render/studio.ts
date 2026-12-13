import * as T from 'three';

// A dark jeweller's bench. Long, asymmetric softboxes give each polished
// tooth a distinct reflection as the camera travels around the movement.
export function studio(renderer: T.WebGLRenderer) {
  const w = 512,
    h = 256,
    data = new Float32Array(w * h * 4);
  const panels = [
    // azimuth, height, width, height, radiance, tint
    [-1.17, 0.43, 0.34, 0.65, 8, 0xffda96],
    [0.84, 0.29, 0.13, 0.52, 19, 0xbce0ff],
    [1.53, 0.55, 0.23, 0.56, 5, 0xffbf68],
    [-2.4, 0.42, 0.32, 0.63, 14, 0xfff3dd],
    [2.83, 0.55, 0.11, 0.71, 2, 0xffd4a1],
    [-0.41, -0.58, 0.11, 0.48, 6, 0xffe5ac],
    [0.42, -0.32, 0.14, 0.65, 3, 0xbcdcff],
    [-1.89, -0.4, 0.43, 0.8, 3, 0xffa95c],
  ].map(([a, b, s, t, p, c]) => ({ a, b, s, t, p, color: new T.Color(c) }));
  for (let j = 0; j < h; j++) {
    const y = (j / h - 0.5) * Math.PI;
    for (let i = 0; i < w; i++) {
      const x = (i / w - 0.5) * Math.PI * 2;
      const idx = (j * w + i) * 4;
      const base = y > 0 ? 0.08 + 0.19 * y : 0.034;
      data[idx] = base * 0.57;
      data[idx + 1] = base * 0.79;
      data[idx + 2] = base;
      data[idx + 3] = 1;
      for (const { a, b, s, t, p, color } of panels) {
        const dist = ((x - a) / s) ** 4 + ((y - b) / t) ** 4;
        const light = p / (1 + dist * dist);
        data[idx] += light * color.r;
        data[idx + 1] += light * color.g;
        data[idx + 2] += light * color.b;
      }
    }
  }
  const texture = new T.DataTexture(data, w, h, T.RGBAFormat, T.FloatType);
  texture.mapping = T.EquirectangularReflectionMapping;
  texture.needsUpdate = true;
  const gen = new T.PMREMGenerator(renderer);
  const result = gen.fromEquirectangular(texture);
  gen.dispose();
  texture.dispose();
  return result.texture;
}
