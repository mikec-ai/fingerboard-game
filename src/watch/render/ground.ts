import * as T from 'three';

interface Segment {
  x: number;
  z: number;
  dx: number;
  dz: number;
}

// Keep the low-frequency information on one small town map. Red carries
// paving, green carries ambient light under props and blue carries moss.
// All channels are linear so they filter correctly into the overview.
export function groundMap(radius: number, segments: readonly Segment[], rand: () => number) {
  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = 1024;
  const ctx = canvas.getContext('2d')!;
  const px = canvas.width / (radius * 2);
  ctx.scale(px, px);
  ctx.translate(radius, radius);
  ctx.fillStyle = '#00ffff';
  ctx.fillRect(-radius, -radius, radius * 2, radius * 2);
  const roads = new Path2D();
  for (const { x, z, dx, dz } of segments) {
    roads.moveTo(x, z);
    roads.lineTo(x + dx, z + dz);
  }
  ctx.lineCap = 'round';
  for (let i = 0; i <= 17; i++) {
    const t = i / 17;
    ctx.strokeStyle = ctx.fillStyle = 'rgb(' + Math.round(t * 255) + ',255,255)';
    ctx.lineWidth = 0.92 - 0.58 * t;
    ctx.stroke(roads);
    ctx.beginPath();
    ctx.arc(0.22, 0.75, 1.63 - t * 0.3, 0, Math.PI * 2);
    ctx.fill();
  }
  ctx.globalCompositeOperation = 'multiply';
  function shade(x: number, z: number, r: number, color: string) {
    const fade = ctx.createRadialGradient(x, z, 0, x, z, r);
    fade.addColorStop(0, color);
    fade.addColorStop(1, '#ffffff');
    ctx.fillStyle = fade;
    ctx.fillRect(x - r, z - r, 2 * r, 2 * r);
  }
  for (let i = 0; i < 550; i++) {
    shade(rand() * 17 - 8.5, rand() * 17 - 8.5, 0.18 + rand() * 1.04, rand() > 0.55 ? '#ffde68' : '#fff3b2');
  }
  return { canvas, shade };
}

function scan(image: HTMLImageElement) {
  const map = new T.Texture(image);
  map.wrapS = map.wrapT = T.RepeatWrapping;
  map.needsUpdate = true;
  map.anisotropy = 4;
  return map;
}

export function groundSurface(
  radius: number,
  canvas: HTMLCanvasElement,
  stone: HTMLImageElement,
  grass: HTMLImageElement,
) {
  const control = new T.CanvasTexture(canvas);
  control.anisotropy = 2;
  const material = new T.MeshStandardMaterial({ map: control, bumpMap: scan(stone), roughness: 0.85 });
  // Keep the texture discoverable by the world resource disposer.
  const turf = scan(grass);
  material.addEventListener('dispose', () => turf.dispose());
  material.name = 'Cobbles and grass';
  material.onBeforeCompile = (shader) => {
    shader.uniforms.turf = { value: turf };
    shader.uniforms.span = { value: radius * 2 };
    shader.fragmentShader =
      'uniform sampler2D turf;\nuniform float span;\n' +
      shader.fragmentShader
        .replace(
          '#include <map_fragment>',
          `
        vec3 path=texture2D(map,vMapUv).rgb;
        vec2 street=(vMapUv-.5)*span;
        vec2 bed=mat2(.970,-.243,.243,.970)*street;
        vec3 ground=texture2D(turf,bed*.61).rgb;
        vec2 pitch=street/1.01;
        // A shallow parallax correction pushes dirt below the stone tops.
        // Limit the grazing angle and fade under minification to keep the
        // edges of distant tiles stable as the camera turns.
        vec3 eye=normalize((vec4(vViewPosition,0.)*viewMatrix).xyz);
        float relief=1.-smoothstep(.34,.64,texture2D(bumpMap,pitch).r);
        relief*=1.-smoothstep(.003,.013,length(fwidth(pitch)));
        vec2 inset=vec2(-eye.x,eye.z)*(.0057*relief/max(.32,eye.y));
        vec3 paving=textureGrad(bumpMap,pitch+inset,dFdx(pitch),dFdy(pitch)).rgb;
        // A soft bed of silt. Gaps between individual cobbles fill first.
        float joint=smoothstep(.38,.66,paving.r);
        float border=path.r+.28*(joint-.55)+.51*(.44-ground.g);
        float stone=smoothstep(.39,.66,border);
        float trail=smoothstep(.045,.57,path.r);
        float leaf=clamp((ground.g-ground.r)*4.+.21,0.,1.);
        vec3 lawn=ground*mix(vec3(.78,.96,.71),vec3(.63,1.17,.84),leaf);
        lawn*=mix(vec3(.62,.91,.82),vec3(1.06,1.06,.93),path.b);
        vec3 worn=mix(lawn,ground*vec3(1.04,.87,.75),trail*.78);
        vec3 hue=mix(vec3(.89,.95,1.02),vec3(1.05,.97,.91),path.b);
        vec3 granite=(paving*1.09-.042)*hue*(1.-relief*.15);
        vec3 albedo=mix(worn,granite,stone);
        diffuseColor.rgb*=pow(max(albedo,vec3(.012)),vec3(2.18))*path.g;
        // Relief follows each scan. Taper below pixel size before taking
        // derivatives to prevent sparkling when the watch recedes.
        float height=mix(ground.g*.015,joint*.007+paving.g*.006,stone);
        vec2 scale=max(vec2(length(dFdx(street)), length(dFdy(street))),vec2(.006));
        vec2 grain=vec2(dFdx(height),dFdy(height))/scale;
      `,
        )
        .replace(
          '#include <roughnessmap_fragment>',
          `
        #include <roughnessmap_fragment>
        roughnessFactor=mix(.97,.63,stone*joint);
      `,
        )
        .replace(
          '#include <normal_fragment_maps>',
          `
        normal=perturbNormalArb(-vViewPosition,normal,grain*.47,faceDirection);
      `,
        );
  };
  return material;
}
