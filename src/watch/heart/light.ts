import * as T from 'three';

// Put the warm work lamp and a cold strip of window light in opposition.
// The point near the setting follows the jewel as the keeper releases it.
export function light(scene: T.Scene, environment: T.Texture) {
  scene.environment = environment;
  scene.environmentIntensity = 0.34;
  scene.background = new T.Color(0x080f16);
  scene.fog = new T.FogExp2(0x07101c, 0.039);
  const key = new T.DirectionalLight(0xffe3c0, 3.62);
  key.position.set(-3, 5, 3);
  key.castShadow = true;
  key.shadow.mapSize.setScalar(innerWidth < 620 ? 1024 : 1536);
  Object.assign(key.shadow.camera, { left: -2.8, right: 2.8, bottom: -2.6, top: 3.1, near: 0.2, far: 13 });
  key.shadow.camera.updateProjectionMatrix();
  key.shadow.bias = -0.00016;
  key.shadow.normalBias = 0.002;
  key.shadow.radius = 1.7;
  const rim = new T.DirectionalLight(0x92ceff, 5);
  rim.position.set(3.8, 2.5, -4);
  const spark = new T.PointLight(0xff5d29, 0.27, 3.25, 2);
  spark.position.set(0.38, 1.09, 0.14);
  scene.add(key, rim, spark, new T.HemisphereLight(0xc5defd, 0x662e18, 0.35));
  return (impulse: number) => {
    spark.intensity = 0.27 + impulse * 2.6;
  };
}
