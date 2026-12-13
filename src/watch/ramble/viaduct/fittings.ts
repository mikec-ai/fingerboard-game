import * as T from 'three';
import { alloy } from '../../mechanism/machining.ts';
import { metal } from '../../render/finishes.ts';

export const gilt = 0xf1bd66,
  bronze = 0xb57841,
  teal = 0x234542,
  iron = 0x203139,
  ivory = 0xffdf9d;
const up = new T.Vector3(0, 1, 0);

export function fittings() {
  const frame = alloy(metal('brass', 0xffffff, true));
  const glass = new T.MeshStandardMaterial({ vertexColors: true, emissive: 0xffa12b });
  glass.name = 'light';
  const lights = alloy(glass);

  function lamp(at: T.Vector3, r: number) {
    lights.add(ivory, new T.IcosahedronGeometry(r, 1), at.x, at.y, at.z);
  }
  function rod(color: number, a: T.Vector3, b: T.Vector3, r: number, n = 8) {
    const axis = b.clone().sub(a);
    const tube = new T.CylinderGeometry(r, r, axis.length(), n);
    tube.applyQuaternion(new T.Quaternion().setFromUnitVectors(up, axis.normalize()));
    frame.add(color, tube, (a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2);
  }
  function boss(color: number, p: T.Vector3, y: number, r: number, h: number, n = 8) {
    frame.add(color, new T.CylinderGeometry(r * 0.93, r, h, n), p.x, p.y + y + h / 2, p.z);
  }
  function post(p: T.Vector3, lit: boolean) {
    boss(teal, p, -0.022, 0.039, 0.065);
    boss(gilt, p, 0.026, 0.042, 0.013);
    boss(bronze, p, 0.036, 0.016, 0.283);
    boss(teal, p, 0.09, 0.018, 0.178);
    boss(gilt, p, 0.076, 0.023, 0.021);
    boss(gilt, p, 0.273, 0.024, 0.038);
    boss(iron, p, 0.301, 0.032, 0.039);
    boss(gilt, p, 0.337, 0.035, 0.01);
    if (lit) lamp(p.clone().setY(p.y + 0.353), 0.024);
    else boss(bronze, p, 0.345, 0.018, 0.011);
  }
  function finish() {
    const group = new T.Group();
    group.name = 'Maintenance walk';
    const bulbs = lights.finish('Way lights');
    bulbs.castShadow = false;
    group.add(frame.finish('Pierced brass galleries'), bulbs);
    return group;
  }
  return { add: frame.add, bar: frame.bar, boss, rod, lamp, post, finish };
}
export type Kit = ReturnType<typeof fittings>;
