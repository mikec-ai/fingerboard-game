import * as T from 'three';
import { alloy, lathe, type Profile } from '../../mechanism/machining.ts';

export const tau = Math.PI * 2;
export const hours = 13;
export const step = tau / hours;
export const gild = 0xf7ce7c,
  brass = 0xd79743,
  copper = 0xa95026,
  smoke = 0x19243f,
  lapis = 0x25416e;
export const night = 0x080f22,
  ruby = 0xa32132,
  pearl = 0xfff2c4;
export const { sin, cos, PI } = Math;

// Keep the metalwork on each independent axle in a single draw. Material
// ownership stays with this scene so all pieces can be released together.
export function workshop() {
  const bronze = new T.MeshStandardMaterial({ vertexColors: true, metalness: 0.835, roughness: 0.248 });
  const enamel = new T.MeshPhysicalMaterial({
    vertexColors: true,
    metalness: 0.06,
    specularIntensity: 0.19,
    roughness: 0.47,
  });
  const wick = new T.MeshBasicMaterial({ vertexColors: true, color: new T.Color(4.6, 3.45, 2.7) });
  return (surface: 'metal' | 'enamel' | 'light' = 'metal') => {
    const stock = alloy(surface === 'metal' ? bronze : surface === 'enamel' ? enamel : wick);
    function turn(color: number, profile: Profile, n = 64, x = 0, z = 0) {
      stock.add(color, lathe(profile, n), x, 0, z);
    }
    function band(color: number, r: number, inner: number, y: number, depth: number, n = 64) {
      turn(
        color,
        [
          [inner, y],
          [r, y],
          [r, y + depth],
          [inner, y + depth],
          [inner, y],
        ],
        n,
      );
    }
    function stars(color: number, x: number, y: number, z: number, radius: number, n = 8) {
      for (let i = 0; i < n; i++) {
        const a = (PI * i) / n;
        stock.add(
          color,
          new T.OctahedronGeometry(radius).scale(0.095, i % 2 ? 0.54 : 1, 0.065).rotateZ(a),
          x,
          y,
          z,
        );
      }
    }
    return { ...stock, turn, band, stars };
  };
}
export type Foundry = ReturnType<typeof workshop>;
export type Cast = ReturnType<Foundry>;

export function copies(template: T.Mesh, count = hours) {
  const m = new T.InstancedMesh(template.geometry, template.material, count);
  m.name = template.name;
  // Dynamic assemblies can rotate to the other side of the room at any time.
  m.frustumCulled = false;
  return m;
}
