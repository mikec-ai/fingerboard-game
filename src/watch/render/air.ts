import * as T from 'three';
import { relay } from '../heart/relay.ts';
import { seed } from '../land.ts';

// Radial falloffs for tiny pools of lamplight and translucent chimney wisps.
function falloff(steep = false) {
  const c = document.createElement('canvas');
  c.width = c.height = 96;
  const ctx = c.getContext('2d')!;
  const grad = ctx.createRadialGradient(48, 48, 0, 48, 48, 48);
  grad.addColorStop(0, 'white');
  grad.addColorStop(0.23, steep ? '#ffffff55' : '#ffffffbf');
  grad.addColorStop(0.66, steep ? '#ffffff12' : '#ffffff38');
  grad.addColorStop(1, '#ffffff00');
  ctx.fillStyle = grad;
  ctx.fillRect(0, 0, 96, 96);
  return new T.CanvasTexture(c);
}
export function air(scene: T.Scene, lamps: T.Vector3[], stacks: T.Vector3[], source?: T.Vector3) {
  const soft = falloff(),
    halo = falloff(true);
  const flame = new T.SpriteMaterial({
    map: halo,
    blending: T.AdditiveBlending,
    color: 0xffad3e,
    depthWrite: false,
    transparent: true,
    toneMapped: false,
  });
  const spill = new T.MeshBasicMaterial({
    map: soft,
    blending: T.AdditiveBlending,
    color: 0xff912d,
    depthWrite: false,
    transparent: true,
    toneMapped: false,
  });
  const pools = new T.InstancedMesh(new T.PlaneGeometry(2.8, 2.8), spill, lamps.length);
  const bulbs: T.Sprite[] = [];
  for (const [i, p] of lamps.entries()) {
    const sprite = new T.Sprite(flame);
    sprite.scale.setScalar(1.67);
    sprite.position.copy(p);
    bulbs.push(sprite);
    scene.add(sprite);
    pools.setMatrixAt(i, new T.Matrix4().makeRotationX(-Math.PI / 2).setPosition(p.x, 0.025, p.z));
  }
  scene.add(pools);
  const pulse = source && bulbs.length ? relay(scene, source, bulbs, halo) : undefined;
  const cloud = new T.SpriteMaterial({
    map: soft,
    depthWrite: false,
    transparent: true,
    color: 0xf8e9da,
    opacity: 0.245,
  });
  const puffs = stacks
    .filter((_, i) => i % 3 === 0)
    .map((p) => {
      const sprites = Array.from({ length: 9 }, () => {
        const sprite = new T.Sprite(cloud);
        scene.add(sprite);
        return sprite;
      });
      return { p, sprites };
    });
  const random = seed(781);
  const motes = new T.BufferGeometry();
  const positions = new Float32Array(240 * 3);
  for (let i = 0; i < positions.length; i += 3) {
    positions[i] = random() * 38 - 19;
    positions[i + 1] = random() * 18 - 9;
    positions[i + 2] = random() * 24 - 12;
  }
  motes.setAttribute('position', new T.BufferAttribute(positions, 3));
  const specks = new T.Points(
    motes,
    new T.PointsMaterial({
      map: halo,
      color: 0xffd991,
      transparent: true,
      size: 0.17,
      opacity: 0.83,
      depthWrite: false,
      blending: T.AdditiveBlending,
    }),
  );
  scene.add(specks);
  return (t: number, day: number, echo?: number) => {
    pulse?.(echo);
    flame.opacity = 0.17 + 0.81 * (1 - day);
    spill.opacity = 0.035 + (1 - day) * 0.63;
    if (echo !== undefined) spill.opacity *= T.MathUtils.smoothstep(echo, 1, 2.4);
    specks.rotation.y = t * 0.009;
    specks.position.y = 0.95 * Math.sin(t * 0.128);
    cloud.opacity = 0.13 + 0.17 * day;
    puffs.forEach(({ sprites, p }, i) =>
      sprites.forEach((s, j) => {
        const f = (t * 0.27 + j / 9 + i * 0.34) % 1;
        s.position.set(
          p.x + f * (0.9 + Math.sin(t * 1.4 + i + f * 6) * 0.12),
          p.y + 1.65 * f,
          p.z + 0.07 * Math.sin(f * 10 + i),
        );
        s.scale.setScalar((0.21 + 0.72 * f) * Math.min(1, (1 - f) * 3));
      }),
    );
  };
}
