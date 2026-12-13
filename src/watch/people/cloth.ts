import {
  DataTexture,
  LinearFilter,
  LinearMipmapLinearFilter,
  MeshStandardMaterial,
  RepeatWrapping,
} from 'three';
import { surface } from './surface.ts';

// A single mip chain stores the weave of herringbone wool, plain linen,
// irregular grain and longitudinal fibres. The geometry needs no UV seams.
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

  // Extend the standard lighting function after shadows have attenuated
  // the incident light. Keep the skin terminator warm and the far rim
  // translucent. This is a local approximation of subsurface scattering.
  void actorDirect(const in IncidentLight source, const in vec3 pos,
      const in vec3 N, const in vec3 V, const in vec3 coatNormal,
      const in PhysicalMaterial mat, inout ReflectedLight light) {
    RE_Direct_Physical(source,pos,N,V,coatNormal,mat,light);
    float cosine=dot(N,source.direction);
    float edge=1.-saturate(dot(N,V));
    if (region==${surface.skin}.) {
      float wrap=pow2(saturate(1.-1.35*abs(cosine)));
      float through=pow2(saturate(-dot(V,source.direction)))*edge;
      vec3 tint=vec3(.21,.098,.056)*wrap+vec3(.19,.057,.029)*through;
      light.directDiffuse+=RECIPROCAL_PI*source.color*mat.diffuseColor*tint;
    } else if(region<=${surface.linen}. || region==${surface.hair}.) {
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
    roughnessFactor=.29+.13*yarn.b;
  } else if(region==${surface.skin}.) {
    diffuseColor.rgb*=1.+.18*yarn.b;
    roughnessFactor=.61+.12*yarn.b;
  } else if(region==${surface.hair}.) {
    diffuseColor.rgb*=1.+1.05*yarn.a;
    relief=yarn.a*.18;
    roughnessFactor=.52+.16*yarn.a;
  } else {
    roughnessFactor=.33;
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
      attribute vec2 blink;
      uniform float actorTime;
    ` +
      shader.vertexShader.replace(
        '#include <begin_vertex>',
        `
        #include <begin_vertex>
        restPoint=position;
        restNormal=normal;
        region=surface;
        // The eyelids and iris share the same head joint. One local morph
        // closes both lids. Vary each person's rhythm in simulation time.
        if (blink.x != 0. || blink.y != 0.) {
          float phase=fract((skinIndex.x-2.)*.17291);
          float period=4.98+phase*2.9;
          float beat=mod(actorTime+period-(1.11+phase*3.31),period);
          float closeLid=smoothstep(0.,.075,beat)*(1.-smoothstep(.101,.225,beat));
          transformed.yz+=blink*closeLid;
        }
      `,
      );
    shader.fragmentShader =
      varying +
      'uniform sampler2D swatch;\n' +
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
