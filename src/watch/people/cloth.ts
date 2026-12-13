import { MeshStandardMaterial } from 'three';

// Bind-space coordinates move with the cloth. Filter both scales of the
// weave under minification so a distant coat cannot shimmer against the town.
export function cloth() {
  const material = new MeshStandardMaterial({ vertexColors: true, roughness: 0.81 });
  material.onBeforeCompile = (shader) => {
    shader.vertexShader =
      'varying vec3 pattern;\n' +
      shader.vertexShader.replace(
        '#include <begin_vertex>',
        `
     #include <begin_vertex>
     pattern=position;
   `,
      );
    shader.fragmentShader =
      `
     varying vec3 pattern;
     float dye(vec3 p){
       vec3 q=fract(p*vec3(.1153,.1471,.1819));
       q+=dot(q,q.yzx+19.79);
       return fract((q.x+q.y)*q.z);
     }
   ` +
      shader.fragmentShader.replace(
        '#include <color_fragment>',
        `
     #include <color_fragment>
     vec3 panel=pattern*.67;
     float measure=length(fwidth(panel));
     float nap=1.-smoothstep(.35,1.8,measure);
     float hands=smoothstep(43.,48.,abs(pattern.x))*smoothstep(131.,136.,pattern.y)*(1.-smoothstep(170.,175.,pattern.y));
     float wool=(1.-smoothstep(312.,330.,pattern.y))*(1.-hands);
     float lint=dye(floor(panel));
     float thread=sin(panel.y*3.8+panel.z*.4)*sin((panel.x+panel.z)*2.6);
     float stripe=sin(pattern.y*1.95+sin(pattern.x*.35+pattern.z*.42)*.68);
     diffuseColor.rgb *= 1.+wool*nap*((lint-.5)*.29+thread*.08+stripe*.053);
   `,
      );
  };
  return material;
}
