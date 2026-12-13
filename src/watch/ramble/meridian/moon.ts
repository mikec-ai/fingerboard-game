import * as T from 'three';
import { cos, sin, PI, tau } from './workshop.ts';

// NASA's Scientific Visualization Studio, CGI Moon Kit. Both passes are
// centered on the same prime meridian. See SOURCES.md for the texture data.
export function moon() {
  const loaded = { value: 0 };
  function atlas(url: URL) {
    if (typeof document === 'undefined') return new T.Texture();
    const texture = new T.TextureLoader().load(url.href, () => {
      loaded.value += 0.5;
    });
    texture.wrapS = T.RepeatWrapping;
    texture.anisotropy = 4;
    return texture;
  }
  const surface = atlas(new URL('./lroc.jpg', import.meta.url));
  const relief = atlas(new URL('./lola.webp', import.meta.url));
  const material = new T.ShaderMaterial({
    uniforms: {
      surface: { value: surface },
      relief: { value: relief },
      loaded,
      sun: { value: new T.Vector3() },
    },
    vertexShader: `varying vec2 coord; varying vec3 axis,eye;
      void main(){
        coord=uv;
        vec4 world=modelMatrix*vec4(position,1.);
        axis=normalize(mat3(modelMatrix)*normal);
        eye=cameraPosition-world.xyz;
        gl_Position=projectionMatrix*viewMatrix*world;
      }`,
    fragmentShader: `varying vec2 coord; varying vec3 axis,eye;
      uniform vec3 sun;
      uniform sampler2D surface,relief;
      uniform float loaded;
      void main(){
        vec2 px=vec2(1./1024.,0.);
        float height=texture2D(relief,coord).r;
        vec2 slope=vec2(texture2D(relief,coord+px).r,texture2D(relief,coord+2.*px.yx).r)-height;
        float mask=step(.99,loaded);
        vec3 N=normalize(axis);
        float view=clamp(dot(normalize(eye),N),0.,1.);
        vec3 east=normalize(vec3(N.z,0.,-N.x)+vec3(1.e-7,0.,0.));
        vec3 north=cross(N,east);
        vec3 normal=normalize(N-6.8*mask*smoothstep(.1,.51,view)*(east*slope.x+north*slope.y));
        float d=dot(normal,sun);
        float light=smoothstep(-.21,.18,d)*(.52+.78*max(0.,d));
        float edge=pow(1.-view,2.);
        float albedo=mix(.57,texture2D(surface,coord).r,mask);
        vec3 sea=vec3(.021,.073,.178);
        vec3 noon=mix(vec3(.21,.54,.86),vec3(1.11,1.34,1.57),albedo);
        vec3 glow=(.086+albedo*albedo*1.83)*(sea+light*noon);
        glow+=vec3(.18,.62,1.24)*edge*(.54+.28*light);
        gl_FragColor=vec4(glow,1.);
        #include <tonemapping_fragment>
        #include <colorspace_fragment>
      }`,
  });
  material.addEventListener('dispose', () => {
    surface.dispose();
    relief.dispose();
  });
  const globe = new T.Mesh(new T.SphereGeometry(0.752, 72, 42), material);
  globe.name = 'The moon of the thirteenth hour';
  return {
    globe,
    update(t: number) {
      globe.rotation.y = -PI / 2 + (t * tau) / 76;
      material.uniforms.sun.value.set(-cos(t * 0.12), 0.46, 0.73 + 0.44 * sin(t * 0.12)).normalize();
    },
  };
}
