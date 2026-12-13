import * as T from 'three';

const sunset = new T.Color(0xffac55),
  noon = new T.Color(0xffedca),
  moon = new T.Color(0x94bfff);
const duskSky = new T.Color(0x7697fa),
  daySky = new T.Color(0x7799ff);
const fire = new T.Color(0xffae50),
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
  const sky = new T.HemisphereLight(0xffefdc, 0x9a7282);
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
  key.shadow.normalBias = 0.016;
  key.shadow.radius = 2;
  const rim = new T.DirectionalLight();
  rim.position.set(1, 2, 6);
  scene.add(sky, key, rim);
  const lights = new Set<T.MeshStandardMaterial>(),
    windows = new Set<T.MeshStandardMaterial>();
  scene.traverse((o) => {
    if (!(o instanceof T.Mesh)) return;
    if (o.material.name === 'light') lights.add(o.material);
    if (o.material.name === 'Sunlit panes') windows.add(o.material);
  });
  return ({ daylight, altitude, warm }: ReturnType<typeof sunPosition>) => {
    sky.color.copy(duskSky).lerp(daySky, daylight);
    sky.intensity = 0.48 + daylight * 0.4;
    key.color
      .copy(noon)
      .lerp(sunset, warm)
      .lerp(moon, 1 - daylight);
    if (inside) key.position.set(6, 7 + 4 * Math.max(0, altitude), 2);
    else key.position.set(-23, 11 + 18 * Math.max(0, altitude), -13);
    key.intensity = inside ? 0.85 + daylight * 2.25 : 1.38 + daylight * (5.35 - warm * 0.9);
    rim.color.copy(blue).lerp(fire, daylight);
    rim.intensity = inside ? 0.18 : 0.47 + daylight * 0.16;
    scene.environmentIntensity = (0.085 + daylight * 0.16) * (inside ? 1.09 : 1);
    lights.forEach((m) => (m.emissiveIntensity = 0.84 + (1 - daylight) * 3.2));
    windows.forEach((m) => {
      m.emissive.copy(key.color);
      m.emissiveIntensity = 0.17 + 1.66 * daylight;
      m.color.copy(key.color).multiplyScalar(0.28 + 0.65 * daylight);
    });
  };
}
