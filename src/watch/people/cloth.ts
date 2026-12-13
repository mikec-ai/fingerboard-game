import {
  DataTexture,
  LinearFilter,
  LinearMipmapLinearFilter,
  MeshStandardMaterial,
  RepeatWrapping,
} from 'three';
import { surface } from './surface.ts';

// A single mip chain stores the weave of herringbone wool, plain linen,
// irregular grain and brushed metal. The geometry needs no UV seams.
function loom() {
  const n = 128;
  const data = new Uint8Array(n * n * 4);
  let seed = 347;
  const fluff = () => {
    seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
    return seed / 4294967296 - 0.5;
  };
  const yarn = Array.from({ length: n }, fluff);
  const wave = (t: number) => Math.sin(t * Math.PI * 0.5);
  for (let y = 0; y < n; y++)
    for (let x = 0; x < n; x++) {
      const i = (y * n + x) * 4;
      const nap = fluff();
      const warp = wave(x + yarn[x] * 0.6);
      const weft = wave(y + yarn[y] * 0.5);
      const slope = x % 32 < 16 ? 1 : -1;
      const twill = wave(y * 0.5 + Math.abs((x % 32) - 16) * 0.5 + yarn[x] * 0.3);
      data[i] = 128 + nap * 57 + 27 * twill + 22 * slope + 30 * warp + 13 * yarn[x];
      data[i + 1] = 128 + nap * 47 + 24 * (warp + weft) + 27 * warp * weft + 28 * yarn[y] + 18 * yarn[x];
      data[i + 2] = 128 + nap * 140 + fluff() * 85;
      data[i + 3] = 128 + yarn[x] * 126 + nap * 36 + wave(x * 0.5 + wave(y / 16) * 0.64) * 29;
    }
  const map = new DataTexture(data, n, n);
  map.wrapS = map.wrapT = RepeatWrapping;
  map.magFilter = LinearFilter;
  map.minFilter = LinearMipmapLinearFilter;
  map.generateMipmaps = true;
  map.needsUpdate = true;
  return map;
}
let swatch: DataTexture | undefined;

const varying = `
  centroid varying vec3 restPoint;
  centroid varying vec3 restNormal;
  flat varying float region;
`;

const opticalResponse = `
  #include <lights_physical_pars_fragment>

  // Preserve the wool edge under the same light and shadows as the metal.
  void actorDirect(const in IncidentLight source, const in vec3 pos,
      const in vec3 N, const in vec3 V, const in vec3 coatNormal,
      const in PhysicalMaterial mat, inout ReflectedLight light) {
    RE_Direct_Physical(source,pos,N,V,coatNormal,mat,light);
    float cosine=dot(N,source.direction);
    float edge=1.-saturate(dot(N,V));
    if (region<=${surface.linen}.) {
      float fuzz=pow2(edge)*saturate(cosine+.24);
      vec3 fibre=mix(vec3(.028),sqrt(max(mat.diffuseColor,vec3(0.))),.68);
      light.directSpecular+=RECIPROCAL_PI*source.color*fibre*fuzz*.24;
    }
  }
  #undef RE_Direct
  #define RE_Direct actorDirect
`;

// Project in bind space. The nap moves with a bending sleeve and minifies
// into its mean dye colour in the overhead shot.
const weave = `
  vec3 weights=pow2(restNormal);
  weights*=weights;
  weights/=max(.0001,dot(weights,vec3(1.)));
  vec3 uvw=restPoint/47.;
  vec4 yarn=texture2D(swatch,uvw.zy)*weights.x
    +texture2D(swatch,uvw.xz)*weights.y
    +texture2D(swatch,uvw.xy)*weights.z-.502;
  float roughnessFactor=.81;
  float relief=0.;
  if(region==${surface.wool}.) {
    diffuseColor.rgb*=1.+.66*yarn.r;
    relief=yarn.r*.12;
    roughnessFactor=.88+.11*yarn.r;
  } else if(region==${surface.linen}.) {
    diffuseColor.rgb*=1.+.84*yarn.g;
    relief=yarn.g*.22;
    roughnessFactor=.82+.12*yarn.g;
  } else if(region==${surface.leather}.) {
    diffuseColor.rgb*=1.+.55*yarn.b;
    relief=yarn.b*.1;
    roughnessFactor=.49+.28*yarn.b;
  } else if(region==${surface.brass}.) {
    diffuseColor.rgb*=1.+.15*yarn.a;
    relief=.035*yarn.a;
    roughnessFactor=.29+.09*yarn.a;
  } else if(region==${surface.enamel}.) {
    roughnessFactor=.24+.045*yarn.b;
  } else {
    // Reflection sits over the inner lens. Its fine reticle is a light
    // source, so the keeper stays legible at dusk without a point light.
    roughnessFactor=.13;
    float pulse=.92+.08*cos(2.4*actorTime);
    totalEmissiveRadiance+=diffuseColor.rgb*(region==${surface.reticle}. ? 2.8*pulse : .2);
  }
`;

const bump = `
  // Approximate the tangent frame from screen-space derivatives of the
  // animated surface. Limit lateral deflection on edges at grazing angles.
  vec3 dx=dFdx(-vViewPosition);
  vec3 dy=dFdy(-vViewPosition);
  vec3 tx=cross(dy,normal), ty=cross(normal,dx);
  float det=dot(dx,tx);
  vec3 tangent=tx*inversesqrt(max(1e-15,dot(tx,tx)));
  vec3 bitangent=ty*inversesqrt(max(1e-15,dot(ty,ty)));
  normal=normalize(normal-sign(det)*(tangent*dFdx(relief)+bitangent*dFdy(relief)));
`;

export function cloth() {
  // Clone the handle so disposing a departed town cannot affect another
  // cast. Shared source data lets Three reuse the GPU texture.
  const material = Object.assign(new MeshStandardMaterial({ vertexColors: true }), {
    swatch: (swatch ??= loom()).clone(),
    clock: { value: 0 },
  });
  material.onBeforeCompile = (shader) => {
    shader.uniforms.actorTime = material.clock;
    shader.uniforms.swatch = { value: material.swatch };
    shader.vertexShader =
      varying +
      `
      attribute float surface;
    ` +
      shader.vertexShader.replace(
        '#include <begin_vertex>',
        `
        #include <begin_vertex>
        restPoint=position;
        restNormal=normal;
        region=surface;
      `,
      );
    shader.fragmentShader =
      varying +
      'uniform float actorTime;\nuniform sampler2D swatch;\n' +
      shader.fragmentShader
        .replace('#include <roughnessmap_fragment>', weave)
        .replace(
          '#include <metalnessmap_fragment>',
          `float metalnessFactor=region==${surface.brass}.0 ? .86 : 0.;`,
        )
        .replace('#include <normal_fragment_maps>', bump)
        .replace('#include <lights_physical_pars_fragment>', opticalResponse);
  };
  return material;
}
