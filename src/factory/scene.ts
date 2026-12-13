import * as T from 'three';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
import { makeWorktop } from './worktop.ts';
import { makeAmber, makeMarble } from './amber.ts';
import { makeRamp, makeBell } from './machine.ts';

export function workshop(canvas: HTMLCanvasElement) {
  const renderer = new T.WebGLRenderer({ canvas, antialias: true, powerPreference: 'high-performance' });
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = T.PCFShadowMap;
  renderer.toneMapping = T.ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.02;
  const scene = new T.Scene();
  const studio = new RoomEnvironment();
  const pmrem = new T.PMREMGenerator(renderer);
  scene.environment = pmrem.fromScene(studio, 0.02).texture;
  studio.dispose();
  pmrem.dispose();
  scene.environmentIntensity = 0.7;
  const sun = new T.DirectionalLight(0xffe5bb, 3.1);
  sun.position.set(-5, 8, -4);
  sun.castShadow = true;
  Object.assign(sun.shadow.camera, { left: -9, right: 9, top: 8, bottom: -8, near: 0.1, far: 25 });
  sun.shadow.mapSize.setScalar(1536);
  sun.shadow.normalBias = 0.009;
  sun.shadow.bias = -0.00015;
  sun.shadow.radius = 3;
  const rim = new T.DirectionalLight(0xfff8eb, 1.1);
  rim.position.set(3, 3, 5);
  const glow = new T.PointLight(0xff8a13, 0, 3.8);
  const amber = makeAmber();
  const source = makeMarble();
  const ball = makeMarble();
  const ramp = makeRamp();
  const bell = makeBell();
  ramp.position.set(-2.3, 0, -0.62);
  scene.add(sun, rim, glow, makeWorktop(), amber.group, source, ball, ramp, bell);
  const camera = new T.OrthographicCamera(-8, 8, 5, -5, 0.1, 80);
  const ray = new T.Raycaster();
  const plane = new T.Plane(new T.Vector3(0, 1, 0), 0);
  const point = new T.Vector3();

  function resize() {
    const aspect = innerWidth / innerHeight;
    const portrait = aspect < 0.92;
    const width = portrait ? Math.max(6.8, 22 * aspect) : Math.max(14.9, 7.65 * aspect);
    const height = width / aspect;
    camera.position.set(0, 14, 10);
    camera.up.set(portrait ? 1 : 0, portrait ? 0 : 1, 0);
    camera.lookAt(0, 0, 0);
    Object.assign(camera, { left: -width / 2, right: width / 2, top: height / 2, bottom: -height / 2 });
    camera.updateProjectionMatrix();
    camera.updateMatrixWorld();
    renderer.setPixelRatio(Math.min(devicePixelRatio, 2, 2100 / Math.max(innerWidth, innerHeight)));
    renderer.setSize(innerWidth, innerHeight, false);
  }
  resize();
  window.addEventListener('resize', resize);
  function project(x: number, y: number, z: number) {
    point.set(x, y, z).project(camera);
    return { x: ((1 + point.x) * innerWidth) / 2, y: ((1 - point.y) * innerHeight) / 2 };
  }
  function unproject(x: number, y: number) {
    ray.setFromCamera(new T.Vector2((2 * x) / innerWidth - 1, 1 - (2 * y) / innerHeight), camera);
    ray.ray.intersectPlane(plane, point);
    return { x: point.x, z: point.z };
  }

  // Etched brass survey rings with individual ticks at each 15 degree detent.
  function dial(radius: number) {
    const group = new T.Group();
    const brass = new T.MeshBasicMaterial({ color: 0xffd58b, transparent: true, opacity: 0.58 });
    const ring = new T.Mesh(new T.RingGeometry(radius - 0.009, radius + 0.009, 96), brass);
    ring.rotation.x = -Math.PI / 2;
    group.add(ring);
    const ticks = new T.InstancedMesh(new T.BoxGeometry(0.012, 0.004, 0.075), brass, 48);
    const marker = new T.Object3D();
    for (let i = 0; i < 48; i++) {
      const a = (i * Math.PI) / 24;
      marker.position.set(Math.sin(a) * (radius + 0.068), 0, Math.cos(a) * (radius + 0.068));
      marker.rotation.y = a;
      marker.scale.z = i % 6 === 0 ? 1.9 : i % 2 === 0 ? 1 : 0.45;
      marker.updateMatrix();
      ticks.setMatrixAt(i, marker.matrix);
    }
    group.add(ticks);
    scene.add(group);
    return group;
  }
  const targetDial = dial(1.04);
  const ballDial = dial(0.55);
  const guide = new T.Group();
  const dotMaterial = new T.MeshBasicMaterial({ color: 0xffdf90 });
  const dots = new T.InstancedMesh(new T.SphereGeometry(0.032, 8, 6), dotMaterial, 18);
  const matrix = new T.Matrix4();
  for (let i = 0; i < 18; i++) dots.setMatrixAt(i, matrix.makeTranslation(0.52 + i * 0.18, 0, 0));
  guide.add(dots);
  scene.add(guide);
  const dome = bell.getObjectByName('Dome')!;
  const plunger = bell.getObjectByName('Plunger')!;
  const plungerY = plunger.position.y;
  function render(time: number, charge: number, ringTime: number) {
    glow.position.copy(amber.group.position);
    glow.position.y += 0.55;
    glow.intensity = 0.24 + charge * 2.2;
    amber.update(time, charge);
    targetDial.position.copy(bell.position);
    targetDial.position.y = 0.012;
    ballDial.position.copy(ball.position);
    ballDial.position.y = 0.012;
    dome.rotation.z = 0.065 * Math.exp(-ringTime * 5) * Math.sin(ringTime * 63);
    plunger.position.y = plungerY - 0.075 * Math.sin(Math.min(1, ringTime * 6) * Math.PI);
    renderer.render(scene, camera);
  }
  return { source, ball, bell, block: amber.group, guide, ballDial, render, project, unproject };
}
