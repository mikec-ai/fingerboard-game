import * as T from 'three';
import { alloy, lathe, plate as extrude, type Profile } from '../machining.ts';
import { metal } from '../../render/finishes.ts';

export const tau = Math.PI * 2;
export const brass = 0xebad51,
  gold = 0xffda89,
  bone = 0xffecc0,
  blue = 0x294269,
  steel = 0xacbcc3,
  edge = 0xf1f0df,
  shadow = 0x17111b,
  ink = 0x101b2a,
  bronze = 0x9a592d,
  rose = 0xd88b59;

export function parts() {
  const { add, finish, bar } = alloy(metal('gilt', 0xffffff, true));
  function ring(tint: number, profile: Profile, steps = 84, x = 0, z = 0) {
    add(tint, lathe(profile, steps), x, 0, z);
  }
  function band(tint: number, r: number, inset: number, y: number, steps = 84, x = 0, z = 0) {
    ring(
      tint,
      [
        [r, y],
        [inset, y],
      ],
      steps,
      x,
      z,
    );
  }
  function plug(tint: number, r: number, floor: number, roof: number, x = 0, z = 0, steps = 24) {
    add(tint, new T.CylinderGeometry(r, r, roof - floor, steps), x, (floor + roof) / 2, z);
  }
  function stroke(tint: number, x: number, z: number, y: number, w: number, d: number, h: number, angle = 0) {
    bar(tint, x, y, z, w, h, d, angle);
  }
  function plate(tint: number, points: Profile, base: number, h: number, bevel = 0.012) {
    const shape = new T.Shape(points.map(([x, z]) => new T.Vector2(x, -z)));
    shape.closePath();
    add(tint, extrude(shape, 0, h, bevel), 0, base);
  }
  function rivet(x: number, z: number, r: number, y: number, angle: number) {
    plug(shadow, r * 1.07, y, y + 0.014, x, z, 16);
    ring(
      gold,
      [
        [r, y + 0.013],
        [r * 0.84, y + 0.034],
        [r * 0.78, y + 0.034],
      ],
      16,
      x,
      z,
    );
    plug(blue, 0.795 * r, y + 0.016, y + 0.034, x, z, 16);
    stroke(ink, x, z, y + 0.035, 1.26 * r, 0.21 * r, 0.005, angle);
    stroke(
      steel,
      x + Math.sin(angle) * 0.1 * r,
      z + Math.cos(angle) * 0.1 * r,
      y + 0.036,
      1.22 * r,
      0.04 * r,
      0.005,
      angle,
    );
  }
  return { ring, band, plug, plate, stroke, rivet, add, finish };
}
