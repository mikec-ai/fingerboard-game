import * as T from 'three';

type Theme = 'stars' | 'tide' | 'bloom';
const TAU = Math.PI * 2;
const LEVEL = 0;
const palette = {
  tide: [0x05344b, 0x10949a, 0x5ad7bc],
  stars: [0x02091e, 0x102564, 0x3175af],
  bloom: [0x052f38, 0x17806d, 0x8abf74],
};

function random(seed: number) {
  return () => {
    seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
    return seed / 4294967296;
  };
}

// A seamless height field, its two slopes, and sparse points of starlight.
// Shared by all residents. Mips filter out ripples below the camera resolution.
function makeSurface() {
  const size = 256;
  const rand = random(7153);
  const values = Float32Array.from({ length: size * size }, rand);
  const heights = new Float32Array(values.length);
  const pixels = new Uint8ClampedArray(values.length * 4);
  function sample(x: number, y: number, cells: number) {
    const u = (x * cells) / size,
      v = (y * cells) / size;
    const i = Math.floor(u),
      j = Math.floor(v);
    const dx = T.MathUtils.smoothstep(u - i, 0, 1);
    const dy = T.MathUtils.smoothstep(v - j, 0, 1);
    const a = j * size,
      b = ((j + 1) % cells) * size,
      k = (i + 1) % cells;
    return (
      (1 - dy) * ((1 - dx) * values[a + i] + dx * values[a + k]) +
      dy * ((1 - dx) * values[b + i] + dx * values[b + k])
    );
  }
  for (let i = 0; i < heights.length; i++) {
    const x = i % size,
      y = Math.floor(i / size);
    heights[i] =
      sample(x, y, 5) * 0.37 +
      sample(x, y, 13) * 0.27 +
      sample(x, y, 27) * 0.19 +
      sample(x, y, 58) * 0.12 +
      sample(x, y, 104) * 0.05;
  }
  for (let i = 0; i < heights.length; i++) {
    const x = i % size,
      y = i - x;
    pixels[i * 4] = 128 + 1260 * (heights[y + ((x + 1) % size)] - heights[y + ((x + size - 1) % size)]);
    pixels[i * 4 + 1] =
      128 +
      1260 * (heights[(i + size) % heights.length] - heights[(i + heights.length - size) % heights.length]);
    pixels[i * 4 + 2] = heights[i] * 255;
    pixels[i * 4 + 3] = rand() < 0.003 ? 50 + rand() ** 3 * 205 : 0;
  }
  const map = new T.DataTexture(new Uint8Array(pixels.buffer), size, size);
  map.wrapS = map.wrapT = T.RepeatWrapping;
  map.magFilter = T.LinearFilter;
  map.minFilter = T.LinearMipmapLinearFilter;
  map.generateMipmaps = true;
  map.needsUpdate = true;
  return map;
}
let surface: T.DataTexture | undefined;

export function sea(theme: Theme, seed: number) {
  const group = new T.Group();
  group.name = 'Island waters';
  const rand = random(seed);
  const time = { value: 0 },
    light = { value: 1 };
  const [deep, lagoon, reef] = palette[theme].map((hex) => new T.Color(hex));
  const offset = new T.Vector2(rand(), rand());
  const waves = (surface ??= makeSurface());
  const water = new T.MeshStandardMaterial({
    roughness: 0.206,
    metalness: 0.065,
    envMapIntensity: 1.04,
  });
  water.customProgramCacheKey = () => 'island-water-' + theme;
  water.onBeforeCompile = (shader) => {
    Object.assign(shader.uniforms, {
      seaClock: time,
      sunlight: light,
      swells: { value: waves },
      phase: { value: offset },
      deep: { value: deep },
      lagoon: { value: lagoon },
      reef: { value: reef },
    });
    shader.vertexShader =
      'varying vec3 lakePoint;\n' +
      shader.vertexShader.replace(
        '#include <begin_vertex>',
        '#include <begin_vertex>\n lakePoint = (modelMatrix * vec4(position, 1.)).xyz;',
      );
    shader.fragmentShader =
      `
      varying vec3 lakePoint;
      uniform sampler2D swells;
      uniform vec3 deep, lagoon, reef;
      uniform vec2 phase;
      uniform float seaClock, sunlight;
    ` +
      shader.fragmentShader
        .replace(
          '#include <color_fragment>',
          `
      #include <color_fragment>
      vec2 p = lakePoint.xz;
      float t = seaClock;
      mat2 turn = mat2(.8, .6, -.6, .8);
      vec4 floorMap = texture2D(swells, p*.066 + phase);
      vec4 wind = texture2D(swells, p*vec2(.087,.24) + phase + t*vec2(.011,.033));
      vec4 chop = texture2D(swells, turn*p*vec2(.192,.46) - t*vec2(.012,.039) + wind.rg*.013);
      vec4 fine = texture2D(swells, p*turn*vec2(.31,.92) + t*vec2(.021,.062));
      vec2 slope = (wind.rg-.5)*vec2(.095,.24) + (chop.rg-.5)*turn*.116 + (fine.rg-.5)*.062;
      // Long swell carries a shorter, asymmetrical train of capillary waves.
      float swell = p.y*13. + p.x*2.5 + wind.b*12. + t*1.7;
      float wrinkle = p.y*36. - p.x*6.3 + chop.b*7. + t*3.4 + sin(swell)*1.8;
      float undulation = sin(swell)*.068 + sin(wrinkle)*.045;
      slope += vec2(.16*undulation,undulation);
      float bank = .75*floorMap.b + .17*wind.b + .08*chop.b;
      vec3 base = mix(deep, lagoon, smoothstep(.27,.78,bank));
      base = mix(base, reef, .42*smoothstep(.54,.81,bank));
      float ridges = wind.b*.62 + chop.b*.38;
      float crest = smoothstep(.61,.79,ridges) * smoothstep(.46,.68,fine.b);
      float rimLine = smoothstep(.75,1.,cos(wrinkle)) * smoothstep(.46,.78,ridges) * smoothstep(.35,.64,fine.b);
      diffuseColor.rgb = base * (.31 + .35*chop.b + .17*fine.b + undulation*1.37);
    `,
        )
        .replace(
          '#include <normal_fragment_maps>',
          `
      #include <normal_fragment_maps>
      vec3 surfaceNormal = normalize(vec3(slope.x, 1., slope.y));
      normal = mat3(viewMatrix) * surfaceNormal;
    `,
        )
        .replace(
          '#include <opaque_fragment>',
          `
      vec3 eye = normalize(cameraPosition-lakePoint);
      vec3 skyRay = reflect(-eye,surfaceNormal);
      float grazing = pow(1.-clamp(dot(eye,surfaceNormal),0.,1.),4.);
      float haze = .14 + .86*sunlight;
      vec3 sky = mix(vec3(.085,.19,.38),vec3(.48,.77,1.),1.-clamp(skyRay.y,0.,1.));
      outgoingLight += sky * (.052 + grazing*.72) * haze;
      outgoingLight += vec3(.67,.9,1.) * crest * haze * .48;
      float flash = smoothstep(.084,.223,slope.y) * smoothstep(.40,.69, fine.b) * smoothstep(.46,.66,wind.b);
      outgoingLight += vec3(.7,.92,1.) * (rimLine*.46 + flash*2.25) * haze;
      #ifdef CELESTIAL_SEA
        // A reflected arc of dusty, densely populated sky. The ripples stretch
        // the bright cores without making the whole star field swim.
        vec2 skyUV = turn * (p*.055 + skyRay.xz*.066 + slope*.022) + phase;
        vec4 dust = texture2D(swells, skyUV);
        vec4 flecks = texture2D(swells, skyUV*1.97+.35);
        float axis = p.y*.18 - p.x*.106 + (dust.b-.5)*.69 + .12*sin(p.x*.6);
        float band = exp(-axis*axis*4.);
        vec3 nebula = mix(vec3(.12,.065,.39),vec3(.15,.49,.85),flecks.b);
        float twinkle = .78+.22*sin(2.*t+floorMap.b*57.);
        float stars = (dust.a*4.3 + flecks.a*2.) * (.39+band*1.6) * twinkle;
        outgoingLight += nebula * band * pow(dust.b,3.) * (.4+flecks.b*2.);
        outgoingLight += mix(vec3(.55,.76,1.),vec3(1.,.76,.42),wind.b) * stars;
      #endif
      #include <opaque_fragment>
    `,
        );
    if (theme === 'stars') shader.fragmentShader = '#define CELESTIAL_SEA\n' + shader.fragmentShader;
  };

  const disk = new T.Mesh(new T.CircleGeometry(8.55, 192).rotateX(-Math.PI / 2), water);
  disk.position.y = LEVEL;
  disk.receiveShadow = true;
  group.add(disk);
  if (theme === 'bloom') group.add(lilies(rand));

  function update(seconds: number, daylight: number) {
    time.value = seconds;
    light.value = daylight;
  }
  return { group, update };
}

// Bake the floating rosettes into one draw. Narrow radial gaps, folded tips
// and a dark wet rim keep individual pads readable from overhead.
function lilies(rand: () => number) {
  const xyz: number[] = [],
    colors: number[] = [],
    triangles: number[] = [];
  const green = new T.Color(0x51813b),
    lime = new T.Color(0xaac85d);
  const rose = new T.Color(0xe95682),
    blush = new T.Color(0xffd1d3);
  const white = new T.Color(0xfff5d4),
    pollen = new T.Color(0xffac24);
  function point(x: number, y: number, z: number, color: T.Color, strength = 1) {
    xyz.push(x, y + LEVEL, z);
    colors.push(color.r * strength, color.g * strength, color.b * strength);
    return xyz.length / 3 - 1;
  }
  function flower(x: number, z: number, size: number, y: number) {
    const pink = rand() < 0.61;
    for (let i = 0; i < 13; i++) {
      const a = i * 2.4,
        dx = size * Math.cos(a),
        dz = size * Math.sin(a);
      const spread = i < 8 ? 1 : 0.57,
        h = i < 8 ? 0.52 : 0.87;
      const base = point(x, y, z, rose);
      point(
        x + dx * spread * 0.54 - dz * 0.24,
        y + size * 0.24,
        z + dz * spread * 0.54 + dx * 0.24,
        pink ? blush : white,
      );
      point(x + dx * spread, y + size * h, z + dz * spread, pink ? blush : white, 1.44);
      point(
        x + dx * spread * 0.54 + dz * 0.24,
        y + size * 0.24,
        z + dz * spread * 0.54 - dx * 0.24,
        pink ? rose : white,
      );
      triangles.push(base, base + 1, base + 2, base, base + 2, base + 3);
    }
    const center = point(x, y + size * 0.77, z, pollen, 1.6);
    for (let i = 0; i <= 7; i++) {
      const a = (i * TAU) / 7;
      const k = point(x + size * 0.26 * Math.cos(a), y + size * 0.38, z + size * 0.26 * Math.sin(a), pollen);
      if (i) triangles.push(center, k, k - 1);
    }
  }
  for (let i = 0; i < 29; i++) {
    const a = ((i + rand()) * TAU) / 29;
    const r = 3.2 + rand() * 4.31;
    const scale = 0.65 + rand() * 0.36;
    const count = 5 + Math.floor(rand() * 7);
    for (let j = 0; j < count; j++) {
      const theta = j * 2.4 + a;
      const x = r * Math.cos(a) + 0.227 * scale * Math.sqrt(j) * Math.cos(theta);
      const z = r * Math.sin(a) + 0.175 * scale * Math.sqrt(j) * Math.sin(theta);
      const radius = (j ? 0.07 + rand() * 0.11 : 0.18) * scale;
      const tint = green.clone().lerp(lime, rand() * 0.83);
      const y = 0.006 + rand() * 0.018;
      const start = rand() * TAU;
      const center = point(x, y, z, tint, 0.45);
      for (let k = 0; k <= 15; k++) {
        const t = start + (k * (TAU - 0.43)) / 15;
        const dx = radius * Math.cos(t),
          dz = radius * Math.sin(t);
        const h = y + rand() * 0.011;
        const edge = point(x + dx, h, z + dz, tint, k % 2 ? 1.12 : 0.87);
        point(x + dx * 1.02, y - 0.005, z + dz * 1.02, green, 0.25);
        if (k) triangles.push(center, edge, edge - 2, edge, edge + 1, edge - 1, edge, edge - 1, edge - 2);
      }
      if (!j || (radius > 0.12 && rand() < 0.13)) flower(x, z, radius * 0.65, y + 0.009);
    }
  }
  const geometry = new T.BufferGeometry();
  geometry.setAttribute('position', new T.Float32BufferAttribute(xyz, 3));
  geometry.setAttribute('color', new T.Float32BufferAttribute(colors, 3));
  geometry.setIndex(triangles);
  geometry.computeVertexNormals();
  const pads = new T.Mesh(
    geometry,
    new T.MeshStandardMaterial({ vertexColors: true, roughness: 0.52, side: T.DoubleSide }),
  );
  pads.name = 'Water lilies';
  pads.receiveShadow = true;
  return pads;
}
