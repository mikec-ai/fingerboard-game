import * as T from 'three';
import { ease } from './score.ts';

// Carry the flash out of the shaft into the nearest street lamp. Other
// lamps respond in distance order, even if a town plan moves the street.
export function relay(scene: T.Scene, source: T.Vector3, lamps: T.Sprite[], halo: T.Texture) {
  const nearest = lamps.reduce((a, b) =>
    source.distanceToSquared(a.position) < source.distanceToSquared(b.position) ? a : b,
  );
  const target = nearest.position;
  const spill = lamps.map((lamp) => ({ lamp, delay: 1 + 0.132 * lamp.position.distanceTo(target) }));
  const light = new T.SpriteMaterial({
    map: halo,
    blending: T.AdditiveBlending,
    depthWrite: false,
    color: 0xff7022,
    toneMapped: false,
  });
  const embers = Array.from({ length: 6 }, () => {
    const ember = new T.Sprite(light);
    ember.visible = false;
    scene.add(ember);
    return ember;
  });
  let glowing = false;
  return (time?: number) => {
    if (time === undefined && !glowing) return;
    glowing = time !== undefined;
    embers.forEach((ember, i) => {
      const t = (time ?? 2) - i * 0.021;
      ember.visible = t >= 0 && t < 1.1;
      if (!ember.visible) return;
      const k = ease(t, 0.27, 1);
      ember.position.lerpVectors(source, target, k);
      ember.position.y += 0.89 * Math.sin(k * Math.PI);
      ember.scale.setScalar((i === 0 ? 1.86 : 0.83 - i * 0.12) * (1 - ease(t, 1, 1.1)));
    });
    for (const { lamp, delay } of spill) {
      const age = (time ?? 0) - delay;
      lamp.scale.setScalar(!glowing ? 1.67 : age <= 0 ? 0.1 : 2.1 + 3.8 * Math.exp(-age * 3));
    }
  };
}
