import * as T from 'three';
import { cos, sin, tau } from './workshop.ts';
import { seed } from '../../land.ts';

// The vault opens onto a second sky. A tile of value noise supplies
// dust at several different scales without a panorama or remote assets.
export function heavens(scene: T.Scene) {
  const random = seed(57157);
  const noise = new T.DataTexture(
    Uint8Array.from({ length: 256 * 256 }, () => 255 * random()),
    256,
    256,
    T.RedFormat,
  );
  noise.wrapS = noise.wrapT = T.RepeatWrapping;
  noise.magFilter = noise.minFilter = T.LinearFilter;
  noise.needsUpdate = true;
  const sky = new T.Mesh(
    new T.SphereGeometry(19, 40, 22),
    new T.ShaderMaterial({
      side: T.BackSide,
      uniforms: { cloud: { value: noise }, aurora: { value: 0 } },
      vertexShader: `varying vec3 sky;
    void main(){sky=position;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}`,
      fragmentShader: `uniform sampler2D cloud;
      uniform float aurora;
      varying vec3 sky;
      void main(){
        vec3 v=normalize(sky);
        vec3 p=v*.125+.31;
        vec3 w=v*v;
        float f=.0;
        for(int i=0;i<5;++i){
          f+=dot(w,vec3(texture2D(cloud,p.yz).r,texture2D(cloud,p.zx).r,texture2D(cloud,p.xy).r))*pow(.48,float(i));
          p=p*2.16+vec3(.37,.22,.13);
        }
        float a=v.y-v.x*.32+v.z*.12-.25;
        float milky=exp(-8.*a*a)*pow(max(.13,f),2.5);
        vec3 color=mix(vec3(.0009,.0015,.012),vec3(.006,.017,.046),f*.6);
        color+=mix(vec3(.032,.009,.054),vec3(.004,.078,.117),smoothstep(-.6,.56,v.x+v.z))*milky;
        float curtain=pow(.5+.5*sin(21.*v.x+7.*v.z+f*3.),2.)*exp(-9.*(v.y-.46)*(v.y-.46));
        color+=aurora*curtain*vec3(.012,.137,.138)*f;
        gl_FragColor=vec4(color,1.);
        #include <tonemapping_fragment>
        #include <colorspace_fragment>
      }`,
    }),
  );
  sky.name = 'The night beyond the escapement';
  sky.material.addEventListener('dispose', () => noise.dispose());
  scene.add(sky);
  // A single field of subpixel stars with sparse diffraction spikes. Near
  // stars shift against the distant ones when the visitor walks around.
  const xyz: number[] = [],
    shade: number[] = [],
    radius: number[] = [];
  for (let i = 0; i < 4500; i++) {
    const a = random() * tau,
      h = random() * 1.26 - 0.26;
    const r = 11 + random() * 6.7,
      d = r * Math.sqrt(1 - h * h);
    xyz.push(d * sin(a), r * h, d * cos(a));
    const c = new T.Color(random() < 0.22 ? 0xffcd83 : random() < 0.5 ? 0x8ad5ff : 0xe9efff);
    shade.push(c.r, c.g, c.b);
    radius.push(0.11 + random() ** 8 * 1.14);
  }
  const geometry = new T.BufferGeometry();
  geometry.setAttribute('position', new T.Float32BufferAttribute(xyz, 3));
  geometry.setAttribute('tint', new T.Float32BufferAttribute(shade, 3));
  geometry.setAttribute('radius', new T.Float32BufferAttribute(radius, 1));
  const clock = { value: 0 };
  const stars = new T.Points(
    geometry,
    new T.ShaderMaterial({
      uniforms: { clock },
      transparent: true,
      depthWrite: false,
      blending: T.AdditiveBlending,
      vertexShader: `attribute vec3 tint; attribute float radius; varying vec3 shine; uniform float clock;
    void main(){
      vec4 view=modelViewMatrix*vec4(position,1.);
      gl_Position=projectionMatrix*view;
      gl_PointSize=clamp(radius*105./max(1.,-view.z),1.4,13.);
      shine=tint*(.6+radius)*(.79+.21*cos(clock*2.+position.y*37.));
    }`,
      fragmentShader: `varying vec3 shine;
    void main(){
      vec2 d=2.*gl_PointCoord-1.;
      float a=dot(d,d);
      float b=exp(-13.*a)+.36*exp(-400.*d.x*d.x*d.y*d.y-3.*a);
      gl_FragColor=vec4(shine*4.,b);
    }`,
    }),
  );
  scene.add(stars);
  return (t: number, complete: number) => {
    clock.value = t;
    sky.material.uniforms.aurora.value = complete;
    stars.rotation.y = t * 0.008;
    sky.rotation.y = t * 0.008;
  };
}

export function radiance() {
  const size = 96;
  const data = new Uint8Array(size * size * 4);
  for (let i = 0; i < size * size; i++) {
    const x = (((i % size) + 0.5) * 2) / size - 1,
      y = ((Math.floor(i / size) + 0.5) * 2) / size - 1;
    const d = Math.hypot(x, y);
    data.set([255, 255, 255, 255 * Math.max(0, 1 - d) ** 2.7], 4 * i);
  }
  const texture = new T.DataTexture(data, size, size);
  texture.minFilter = texture.magFilter = T.LinearFilter;
  texture.needsUpdate = true;
  return texture;
}
