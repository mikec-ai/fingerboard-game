import { finishMetal } from './patina.ts';
import * as T from 'three';

const sunset = new T.Color(0xffb26f),
  noon = new T.Color(0xffeed7),
  moon = new T.Color(0x94bfff);
const duskSky = new T.Color(0x7697fa),
  daySky = new T.Color(0x92b7ff);
const skyRim = new T.Color(0xbbdaff),
  blue = new T.Color(0x608bff);

export function sunPosition(minutes: number) {
  const altitude = Math.cos((((minutes % 1440) / 60 - 12) * Math.PI) / 12);
  const daylight = T.MathUtils.smoothstep(altitude, -0.2, 0.58);
  return { altitude, daylight, warm: 1 - T.MathUtils.smoothstep(altitude, 0.1, 0.94) };
}

// Every set uses the same solar model and window response. Only the scale
// and the direction from which light can enter depend on the set.
export function illuminate(scene: T.Scene, space: 'village' | 'room') {
  const inside = space === 'room',
    radius = inside ? 5 : 21;
  const sky = new T.HemisphereLight(0xffefdc, 0x624846);
  const key = new T.DirectionalLight();
  key.castShadow = true;
  Object.assign(key.shadow.camera, {
    left: -radius,
    right: radius,
    bottom: -radius,
    top: radius,
    near: 0.2,
    far: radius * 4,
  });
  key.shadow.camera.updateProjectionMatrix();
  key.shadow.mapSize.setScalar(inside ? 1024 : innerWidth < 660 ? 1536 : 2048);
  key.shadow.bias = -0.00022;
  key.shadow.normalBias = 0.011;
  key.shadow.radius = 1.7;
  const rim = new T.DirectionalLight();
  rim.position.set(1, 2, 6);
  scene.add(sky, key, rim);
  const lights = new Set<T.MeshStandardMaterial>(),
    windows = new Set<T.MeshStandardMaterial>();
  scene.traverse((o) => {
    if (!(o instanceof T.Mesh)) return;
    finishMetal(o);
    if (o.material.name === 'light') lights.add(o.material);
    if (o.material.name === 'Sunlit panes') windows.add(o.material);
  });
  return ({ daylight, altitude, warm }: ReturnType<typeof sunPosition>, sequence?: number) => {
    sky.color.copy(duskSky).lerp(daySky, daylight);
    sky.intensity = 0.36 + daylight * 0.16;
    key.color
      .copy(noon)
      .lerp(sunset, warm)
      .lerp(moon, 1 - daylight);
    if (inside) key.position.set(6, 7 + 4 * Math.max(0, altitude), 2);
    else
      key.position.set(
        -23,
        6 + 16 * Math.max(0, altitude),
        sequence === undefined ? -10 : -10 + 12 * Math.sin(sequence * 0.79),
      );
    key.intensity = inside ? 0.85 + daylight * 2.25 : 1.18 + daylight * (6.4 - warm * 0.62);
    rim.color.copy(blue).lerp(skyRim, daylight);
    rim.intensity = inside ? 0.18 : 0.37 + daylight * 0.12;
    scene.environmentIntensity = (0.082 + daylight * 0.135) * (inside ? 1.09 : 1);
    lights.forEach((m) => (m.emissiveIntensity = 0.52 + (1 - daylight) * 3.5));
    windows.forEach((m) => {
      m.emissive.copy(key.color);
      m.emissiveIntensity = 0.17 + 1.66 * daylight;
      m.color.copy(key.color).multiplyScalar(0.28 + 0.65 * daylight);
    });
  };
}
