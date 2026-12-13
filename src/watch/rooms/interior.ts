import { dress, alignPrints, grounding } from './dressing.ts';
import { windowLight } from './window.ts';
import * as T from 'three';
import { illuminate, type sunPosition } from '../render/daylight.ts';
import { batch } from '../render/batch.ts';
import type { RoomPlan } from '../world/blueprint.ts';
import { furniture } from './furniture.ts';
import { shell, enclosure } from './shell.ts';
import { weather } from '../render/patina.ts';

export function interior(room: RoomPlan, plaster: HTMLImageElement) {
  const scene = new T.Scene();
  const root = shell(room.width, room.depth);
  const flames: T.PointLight[] = [];
  for (const [kind, x, z, heading = 0, height = 0] of room.contents) {
    const piece = furniture(kind);
    piece.position.set(x, height, z);
    piece.rotation.y = heading;
    root.add(piece);
    if (kind === 'oven') {
      const flame = new T.PointLight(0xff8032, 3, 3.8);
      flame.position
        .set(0.0, 1.08, 0.96)
        .applyAxisAngle(new T.Vector3(0, 1, 0), heading)
        .add(piece.position);
      flames.push(flame);
      scene.add(flame);
    }
  }
  dress(root, room);
  const { out, animate } = batch(root);
  alignPrints(out);
  weather(out, plaster);
  const bounce = new T.PointLight(0xffcc77, 7.5, 5);
  bounce.position.set(0, 1.73, -room.depth / 2 + 0.64);
  scene.add(out, bounce, grounding(root, room));
  const lighting = illuminate(scene, 'room');
  const rays = windowLight(scene, room.width, room.depth);
  let walls: T.Group | undefined;
  return {
    scene,
    enclose(value: boolean) {
      if (value && !walls) {
        walls = batch(enclosure(room.width, room.depth)).out;
        weather(walls, plaster);
        scene.add(walls);
      }
      if (walls) walls.visible = value;
    },
    update: (t: number, minutes: number, sun: ReturnType<typeof sunPosition>) => {
      lighting(sun);
      rays(t, sun);
      animate(minutes, t);
      bounce.intensity = 1.6 + 5.9 * sun.daylight;
      bounce.color.setHex(sun.daylight < 0.1 ? 0x8eb7ff : 0xffcc77);
      for (const light of flames) light.intensity = 3.8 + 0.55 * Math.sin(t * 17) + 0.4 * Math.cos(t * 8);
    },
  };
}
