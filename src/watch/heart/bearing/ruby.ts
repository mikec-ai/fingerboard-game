import * as T from 'three';

// A shallow, faceted cabochon. The small planar table is the contact
// surface at local Y = 0.19. Staggered rings break the crown into kites.
function roseCut() {
  const faceCount = 14;
  const rings = [
    [0.024, -0.146, 0.5],
    [0.233, -0.076, 0],
    [0.285, -0.012, 0.5],
    [0.29, 0.002, 0.5],
    [0.288, 0.025, 0.5],
    [0.26, 0.099, 0],
    [0.199, 0.151, 0.5],
    [0.137, 0.179, 0],
    [0.086, 0.19, 0.5],
  ].map(([radius, y, phase]) =>
    Array.from({ length: faceCount }, (_, i) => {
      const a = ((i + phase) * 2 * Math.PI) / faceCount;
      return [radius * Math.sin(a), y, radius * Math.cos(a)];
    }),
  );
  const positions: number[] = [];
  for (let j = 0; j < faceCount; j++) {
    const next = (j + 1) % faceCount;
    for (let k = 1; k < rings.length; k++) {
      const bottom = rings[k - 1],
        top = rings[k];
      if (k % 2 === 0)
        positions.push(...bottom[j], ...bottom[next], ...top[j], ...top[j], ...bottom[next], ...top[next]);
      else positions.push(...bottom[j], ...bottom[next], ...top[next], ...bottom[j], ...top[next], ...top[j]);
    }
    const table = rings.at(-1)!;
    positions.push(...table[j], ...table[next], 0, 0.19, 0, ...rings[0][next], ...rings[0][j], 0, -0.15, 0);
  }
  const shape = new T.BufferGeometry();
  shape.setAttribute('position', new T.Float32BufferAttribute(positions, 3));
  shape.computeVertexNormals();
  return shape;
}

// Analytic studio cards keep the facets legible even on hardware without
// floating point framebuffer support. All the ray calculations below live
// inside the stone. This adds no render target, scene copy or transmission pass.
export function ruby() {
  const clock = { value: 0 },
    flash = { value: 0 },
    pressure = { value: 0 };
  const gem = new T.Mesh(
    roseCut(),
    new T.ShaderMaterial({
      name: 'ruby',
      uniforms: { clock, flash, pressure },
      vertexShader: `
   varying vec3 point,normalStone,eye;
   void main(){
      vec4 world=modelMatrix*vec4(position,1.);
      eye=(cameraPosition-world.xyz)*mat3(modelMatrix);
      point=position;
      normalStone=normal;
      gl_Position=projectionMatrix*viewMatrix*world;
   }`,
      fragmentShader: `
   uniform float clock,flash,pressure;
   uniform mat4 modelMatrix;
   varying vec3 point,normalStone,eye;
   float panel(vec3 ray,vec3 dir,float sharp){
     return pow(max(0.,dot(ray,normalize(dir))),sharp);
   }
   // Rays incident on the pavilion see an alternating fan of steep and
   // shallow facets. Reflections change with the observer and with the cut.
   vec3 fold(vec3 ray,vec3 hit,float cuts,float offset){
     float sector=floor(atan(hit.x,hit.z)*cuts/6.2831853+offset);
     float az=(sector+.5-offset)*6.2831853/cuts;
     float tilt=mix(-.91,-.57,mod(sector,2.));
     tilt=mix(tilt,.23,smoothstep(.06,.16,hit.y));
     return reflect(ray,normalize(vec3(sin(az),tilt,cos(az))));
   }
   vec3 returnLight(vec3 ray){
     vec3 d=mat3(modelMatrix)*ray;
     float left=panel(d,vec3(-.73,.54,.5),10.);
     float overhead=panel(d,vec3(.29,.92,-.22),16.);
     float side=panel(d,vec3(.78,.15,-.62),18.);
     return (.084+.16*d.y)*vec3(1.,.008,.023)+
      left*vec3(7.4,.083,.077)+overhead*vec3(4.6,.072,.19)+side*vec3(7.5,.41,.14);
   }
   // The gold of the collet appears as a series of broken, reflected
   // bands inside the stone. Split edges suggest dispersion at high angles.
   vec3 glint(vec3 ray,vec3 hit){
     float h=hit.y*3.7+.72*ray.y+.53*ray.x+.43*hit.x;
     float band=smoothstep(.19,.22,h)*(1.-smoothstep(.31,.33,h));
     float lip=1.-smoothstep(.006,.021,abs(h-.34));
     float mask=pow(max(0.,dot(ray,normalize(vec3(-.46,.35,.84)))),.55);
     return mask*(band*vec3(1.33,.053,.03)+lip*vec3(2.6,.24,.1));
   }
   void main(){
     vec3 V=normalize(eye);
     vec3 radial=normalize(point*vec3(1.,1.8,1.));
     vec3 N=normalize(mix(normalStone,radial,.21));
     vec3 ray=refract(-V,N,.568);
     // Intersect the pavilion's bounding sphere, then reflect toward an
     // opposite facet. The moving exit point gives the stone its parallax.
     float b=dot(point,ray);
     float depth=-b+sqrt(max(0.,b*b+.0838-dot(point,point)));
     vec3 exitPoint=point+depth*ray;
     vec3 once=fold(ray,exitPoint,28.,.5);
     vec3 twice=fold(once,exitPoint-2.*dot(exitPoint,once)*once,14.,.25);
     vec3 body=max(vec3(.011,.0006,.001),returnLight(once)+returnLight(twice)*.7);
     body+=glint(once,exitPoint)+.57*glint(twice,exitPoint);
     body*=exp(-vec3(2.6,4.35,1.57)*depth);
     float cosine=clamp(dot(V,N),0.,1.);
     float fresnel=.074+.926*pow(1.-cosine,5.);
     vec3 reflected=mat3(modelMatrix)*reflect(-V,N);
     vec3 fill=vec3(.19,.085,.13)*(.52+.45*reflected.y);
     vec3 cards=vec3(1.,.91,.8)*(23.*panel(reflected,vec3(-.68,.72,.1),95.)+
       4.3*panel(reflected,vec3(-.35,.67,-.66),110.)+
       1.8*panel(reflected,vec3(.13,.33,-.94),135.));
     cards+=vec3(.68,.81,1.)*(9.*panel(reflected,vec3(.69,.57,-.65),63.)+
       1.1*panel(reflected,vec3(.78,.08,.62),24.));
     // Two narrow studio strips. Facet edges catch different sections
     // of the lights as the stone advances in the collet.
     float key=dot(reflected,normalize(vec3(-.84,.50,.12)));
     float rail=dot(reflected,normalize(vec3(.73,.65,-.22)));
     cards+=vec3(18.,16.,11.)*smoothstep(.969,.978,key)+
       vec3(7.,11.,15.)*smoothstep(.983,.99,rail);
     float rim=pow(1.-cosine,3.3);
     float hot=exp(-24.*length(point.xz));
     vec3 red=vec3(.035,.0007,.002)*(.89+cosine*.24);
     vec3 spark=vec3(1.54,.119,.032)*flash*(.085+hot*1.33+body.r*.95)+
       vec3(.18,.01,.003)*hot*pressure;
     vec3 color=red+body*(.69+.04*sin(clock*2.8))+fresnel*(fill+cards)+
       vec3(.24,.015,.008)*rim+spark;
     gl_FragColor=vec4(color,1.);
     #include <tonemapping_fragment>
     #include <colorspace_fragment>
   }`,
    }),
  );
  gem.name = 'Rose-cut ruby';
  gem.castShadow = true;
  gem.position.y = 0.75;
  return {
    gem,
    update(seconds: number, press: number, impulse: number) {
      clock.value = seconds;
      flash.value = impulse;
      pressure.value = press;
    },
  };
}
