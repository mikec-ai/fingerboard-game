import * as T from 'three';
import { alloy } from '../../mechanism/machining.ts';
import { tau } from './mill.ts';

// The minute lights sit in physical sockets. A single depth-tested additive
// layer makes their glow visible at an angle without a light per socket.
export function lamps(group: T.Group, x: number, y: number, z: number) {
  const bulbs = alloy(new T.MeshBasicMaterial({ vertexColors: true }));
  const coords: number[] = [],
    uv: number[] = [],
    params: number[] = [],
    indices: number[] = [];
  function glow(x: number, y: number, z: number, size: number, delay: number) {
    const i = coords.length / 3;
    for (const [u, v] of [
      [-1, -1],
      [1, -1],
      [1, 1],
      [-1, 1],
    ]) {
      coords.push(x, y, z);
      uv.push(u, v);
      params.push(size, delay);
    }
    indices.push(i, i + 1, i + 2, i, i + 2, i + 3);
  }
  for (let i = 0; i < 24; i++) {
    const a = (i * tau) / 24,
      dx = Math.cos(a),
      dy = Math.sin(a);
    const u = x + 2.986 * dx,
      v = y + 2.986 * dy;
    bulbs.add(0xffc36f, new T.IcosahedronGeometry(0.035, 1), u, v, z + 0.062);
    glow(u, v, z + 0.102, 0.37, 0.4 * (1 + dx));
    for (let j = 0; j < 4; j++) {
      const angle = a + (tau * j) / 96;
      glow(
        x + 2.126 * Math.cos(angle),
        y + 2.126 * Math.sin(angle),
        z - 0.783,
        0.127,
        0.4 * (1 + Math.cos(angle)),
      );
    }
  }
  // Soft, cold spill between the inner lips of the recessed bearing.
  glow(x, y + 0.85, z - 1.54, 4.7, -1);
  for (const side of [-1, 1]) {
    glow(x + side * 4.2, y + 1.44, z + 0.8, 2.71, -1);
    for (let i = 0; i < 13; i++) glow(4.52 * side, -2.1 + i * 0.426, -1.61, 0.29, i * 0.05);
  }
  const filaments = bulbs.finish('Pilot lamps');
  filaments.castShadow = filaments.receiveShadow = false;
  group.add(filaments);
  const plane = new T.BufferGeometry();
  plane.setIndex(indices);
  plane.setAttribute('position', new T.Float32BufferAttribute(coords, 3));
  plane.setAttribute('uv', new T.Float32BufferAttribute(uv, 2));
  plane.setAttribute('lamp', new T.Float32BufferAttribute(params, 2));
  const time = { value: 2 };
  const material = new T.ShaderMaterial({
    uniforms: { time },
    vertexShader: `
      attribute vec2 lamp;
      varying vec2 coord;
      varying float delay;
      void main(){
        coord=uv; delay=lamp.y;
        vec4 p=modelViewMatrix*vec4(position,1.);
        p.xy+=uv*lamp.x;
        gl_Position=projectionMatrix*p;
      }`,
    fragmentShader: `
      uniform float time;
      varying vec2 coord;
      varying float delay;
      void main(){
        float r=length(coord);
        float wave=exp(-65.*pow(abs(time-delay),2.));
        float halo=pow(max(0.,1.-r),3.);
        vec3 warmth=vec3(1.,.56,.20);
        vec3 glow=warmth*((.3+.7*wave)*halo+(.54+wave)*exp(-125.*r*r));
        if(delay<0.)glow=vec3(.019,.079,.145)*halo;
        gl_FragColor=vec4(glow,1.);
      }`,
    transparent: true,
    blending: T.AdditiveBlending,
    depthWrite: false,
    toneMapped: false,
  });
  const light = new T.Mesh(plane, material);
  light.name = 'Escapement light wave';
  light.frustumCulled = false;
  group.add(light);
  return (sinceRelease: number) => {
    time.value = sinceRelease;
  };
}
