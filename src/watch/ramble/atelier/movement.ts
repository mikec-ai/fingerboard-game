import * as T from 'three';
import { Carving, PI, radius, iron, brass, gilt } from './carving.ts';

const centre = 18.25;

// Each moving part is one rigid batch with its pivot on the arbor. Keep
// the brass bob behind the chapter ring even at the end of its swing.
function pivot(g: T.Group, p: Carving, name: string, z: number) {
  const body = p.finish();
  body.name = name;
  body.position.set(0, centre, z);
  for (const child of body.children) child.position.set(0, -centre, radius - z);
  g.add(body);
  return body;
}
function hand(g: T.Group, name: string, length: number, z: number) {
  const p = new Carving();
  p.box(iron, 0, centre + length * 0.36, z, 0.63, length * 1.28, 0.17);
  p.plane(gilt, 0, centre + length * 0.38, z + 0.11, 0.19, length * 1.24);
  p.ring(iron, 0, centre + length * 0.62, z, 0.58, 0.17);
  p.disc(brass, 0, centre - length * 0.25, z + 0.12, 0.51, 16);
  return pivot(g, p, name, z);
}
function pendulum(g: T.Group) {
  const p = new Carving();
  const y = 1.32;
  p.box(gilt, 0, centre * 0.5, 6.74, 0.34, centre, 0.34);
  p.disc(brass, 0, y, 6.87, 2.66);
  p.ring(gilt, 0, y, 6.92, 2.45, 0.23);
  p.disc(0xd28c40, 0, y, 7, 2.12);
  p.ring(brass, 0, y, 7.12, 1.52, 0.11);
  p.disc(gilt, 0, y, 7.28, 0.56, 24);
  return pivot(g, p, 'Pendulum', 6.74);
}
export function clock(bay: number, r: number) {
  const group = new T.Group();
  group.name = 'Workshop regulator';
  group.rotation.y = (bay * PI) / 4;
  group.translateZ(-radius);
  const hour = hand(group, 'Hour hand', r * 0.58, 8.18);
  const minute = hand(group, 'Minute hand', r * 0.88, 8.51);
  const bob = pendulum(group);
  function update(seconds: number, minutes: number) {
    hour.rotation.z = (-minutes * PI) / 360;
    minute.rotation.z = (-minutes * PI) / 30;
    bob.rotation.z = 0.112 * Math.sin(seconds * PI + bay * 0.42);
  }
  return { group, update };
}
export { centre };
