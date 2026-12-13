import * as T from 'three';

// A small-aperture close-up lens. Resolve linear light before display mapping.
// Circle of confusion depends on object distance, so the effect tracks the
// person being followed as well as the miniature viewed from above.
export function optics(renderer: T.WebGLRenderer, camera: T.PerspectiveCamera) {
  const gl = renderer.getContext() as WebGL2RenderingContext;
  if (!renderer.extensions.has('EXT_color_buffer_float')) {
    return {
      economy(_limited: boolean) {},
      resize() {},
      draw(scene: T.Scene) {
        renderer.render(scene, camera);
      },
    };
  }
  const target = new T.WebGLRenderTarget(1, 1, {
    type: T.HalfFloatType,
    depthTexture: new T.DepthTexture(1, 1, T.UnsignedIntType),
    samples: Math.min(4, gl.getParameter(gl.MAX_SAMPLES)),
  });
  const post = new T.Scene(),
    ortho = new T.OrthographicCamera(-1, 1, 1, -1, 0, 1);
  const shader = new T.ShaderMaterial({
    uniforms: {
      image: { value: target.texture },
      depthMap: { value: target.depthTexture },
      pixel: { value: new T.Vector2() },
      nearFar: { value: new T.Vector2(camera.near, camera.far) },
      focusDistance: { value: 30 },
      macro: { value: 0 },
      aperture: { value: 1 },
      economy: { value: false },
    },
    depthTest: false,
    depthWrite: false,
    vertexShader: `varying vec2 vUv;
 void main(){vUv=uv;gl_Position=vec4(position.xy,0.,1.);}`,
    fragmentShader: `
 varying vec2 vUv;
 uniform sampler2D image,depthMap;
 uniform vec2 nearFar,pixel;
 uniform float focusDistance,macro,aperture;
 uniform bool economy;
 float at(vec2 coord){
   float d=texture2D(depthMap,coord).x;
   return nearFar.x*nearFar.y/(nearFar.y-d*(nearFar.y-nearFar.x));
 }
 float occlusion(float z,float a,float b,float radius){
   vec2 delta=vec2(z-a,z-b)/radius;
   // Pair opposing samples to reject slopes on unobstructed flat surfaces.
   return max(0.,dot(clamp(delta*1.7-.072,-1.,1.)/(1.+delta*delta*.26),vec2(1.)));
 }
 void main(){
   // Bound the energy of individual highlights before weighting the
   // bokeh samples. Otherwise one hot reflection paints a trail of white
   // pixels on the bakery floor. Retain headroom for the ACES shoulder.
   vec4 center=min(texture2D(image,vUv),vec4(5.));
   vec4 color=center;
   float z=at(vUv);
   if(z<nearFar.y-1.){
    float rad=clamp(mix(.22,.072,macro)/(.574*z*pixel.y),2.5,24.);
    float angle=fract(dot(floor(gl_FragCoord.xy),vec2(.75488,.56984)))*6.283;
    vec2 dir=vec2(cos(angle),sin(angle));
    mat2 turn=mat2(-.73737,.67549,-.67549,-.73737);
    float occ=0.;
    // Under sustained load preserve the same radius, brightness and
    // tone curve with a shorter spiral through the colour and depth maps.
    int pairs=economy ? 3 : 7;
    for(int i=1;i<=pairs;++i){
      float f=float(i)/float(pairs);
      vec2 v=dir*pixel*(1.+rad*f);
      occ+=occlusion(z,at(vUv+v),at(vUv-v),(.04+f*.22)*mix(1.,.33,macro));
      dir=turn*dir;
    }
    float blur=smoothstep(.044,.445,abs(1.-focusDistance/z));
    float coc=aperture*blur*min(mix(.003,.007,macro)/pixel.y,6.);
    vec3 glare=vec3(0.);
    float total=1.;
    int taps=economy ? 5 : 14;
    for(int i=1;i<=taps;i++){
      float f=sqrt(float(i)/float(taps));
      dir=turn*dir;
      vec2 offset=dir*f*pixel;
      vec4 src=min(texture2D(image,vUv+offset*coc),vec4(5.));
      float weight=1.+min(4.,dot(src.rgb,vec3(.26,.66,.08))*.34);
      color+=src*weight;
      total+=weight;
      vec3 shine=texture2D(image,vUv+offset*(1.+f*.019/pixel.y)).rgb;
      glare+=max(vec3(0.),min(shine,vec3(6.))-.83);
    }
    color/=total;
    color.rgb*=1.-min(.72,occ*(.651/float(pairs)));
    color.rgb+=glare*(.154/float(taps));
    // Keep the rear plates in shade. The focus plane and the stone
    // retain the full range of the studio reflections.
    color.rgb*=1.-macro*.56*smoothstep(.85,2.45,z-focusDistance);
    float haze=smoothstep(1.,23.,z-focusDistance);
    color.rgb=mix(color.rgb,vec3(.19,.27,.31)*color.a,haze*.085*(1.-macro));
    float v=length((vUv-.5)*vec2(1.,.87));
    color.rgb*=1.-smoothstep(.2,.72,v)*.49;
    float y=dot(color.rgb,vec3(.2126,.7152,.0722));
    color.rgb=mix(vec3(y),color.rgb,.94);
   }
   gl_FragColor=color;
   #include <tonemapping_fragment>
   #include <colorspace_fragment>
   if(color.a>.98){
    float grain=fract(52.982*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715))));
    gl_FragColor.rgb+=(grain-.5)*.023;
   }
 }`,
  });
  post.add(new T.Mesh(new T.PlaneGeometry(2, 2), shader));
  return {
    economy(limited: boolean) {
      shader.uniforms.economy.value = limited;
    },
    resize() {
      const size = renderer.getDrawingBufferSize(new T.Vector2());
      target.setSize(size.x, size.y);
      shader.uniforms.pixel.value.set(1 / size.x, 1 / size.y);
    },
    draw(scene: T.Scene, macro = false) {
      shader.uniforms.macro.value = Number(macro);
      // Street level needs depth of field all the way to the next corner.
      shader.uniforms.aperture.value = camera.fov >= 55 ? 0.23 : 1;
      shader.uniforms.nearFar.value.set(camera.near, camera.far);
      shader.uniforms.focusDistance.value = camera.focus;
      renderer.setRenderTarget(target);
      renderer.render(scene, camera);
      renderer.setRenderTarget(null);
      renderer.render(post, ortho);
    },
  };
}
