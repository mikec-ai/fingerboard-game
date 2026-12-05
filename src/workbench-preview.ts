import {
  ACESFilmicToneMapping,
  Box3,
  DirectionalLight,
  HemisphereLight,
  PerspectiveCamera,
  PMREMGenerator,
  Scene,
  Spherical,
  Vector3,
  WebGLRenderer,
} from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
import { loadBoardModel } from './board-model.ts';

const UNDERSIDE = new Vector3(0.72, -0.68, 1.2).normalize();
const TOPSIDE = new Vector3(0.55, 0.95, 1.18).normalize();

export async function createWorkbenchPreview(
  canvas: HTMLCanvasElement,
  modelUrl: string,
  onAvailability: (available: boolean) => void,
) {
  const board = await loadBoardModel(modelUrl);
  const fullBounds = new Box3().setFromObject(board);
  if (fullBounds.isEmpty()) throw new Error('The board preview has no mesh.');

  const renderer = new WebGLRenderer({ canvas, alpha: true, antialias: true });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.6));
  renderer.toneMapping = ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.22;

  const scene = new Scene();
  const pmrem = new PMREMGenerator(renderer);
  const room = new RoomEnvironment();
  scene.environment = pmrem.fromScene(room, 0.04).texture;
  scene.environmentIntensity = 0.88;
  room.dispose();
  pmrem.dispose();
  scene.add(board, new HemisphereLight(0xffe9d0, 0xa7b9c4, 1.2));

  const key = new DirectionalLight(0xffe8d0, 2.7);
  key.position.set(0.4, -1, 0.65);
  const rim = new DirectionalLight(0xc7e6ff, 1.6);
  rim.position.set(-0.65, 0.4, -0.35);
  scene.add(key, rim);

  const camera = new PerspectiveCamera(34, 1, 0.0015, 2);
  const controls = new OrbitControls(camera, canvas);
  controls.enablePan = false;
  controls.zoomSpeed = 0.75;
  controls.rotateSpeed = 0.7;
  controls.minDistance = 0.04;
  controls.maxDistance = 0.36;
  controls.minPolarAngle = 0.12;
  controls.maxPolarAngle = Math.PI - 0.12;

  let available = true;

  function render() {
    if (available && canvas.clientWidth > 0 && canvas.clientHeight > 0) renderer.render(scene, camera);
  }

  function resize() {
    const { clientWidth: width, clientHeight: height } = canvas;
    if (!width || !height) return;
    renderer.setSize(width, height, false);
    camera.aspect = width / height;
    camera.updateProjectionMatrix();
    render();
  }

  function focus(group?: string) {
    const part = group ? board.getObjectByName(group) : undefined;
    const selection = part ? new Box3().setFromObject(part) : fullBounds;
    const bounds = selection.isEmpty() ? fullBounds : selection;
    const diameter = bounds.getSize(new Vector3()).length();
    const fullDiameter = fullBounds.getSize(new Vector3()).length();
    const zoomed = Boolean(part);
    const fit = Math.max(diameter, fullDiameter * 0.68);
    const initialFraming = camera.aspect > 1.16 ? 1.6 : 1.78;
    const distance = fit * (zoomed ? 1.48 : initialFraming);
    const look = group === 'Grip' ? TOPSIDE : UNDERSIDE;
    bounds.getCenter(controls.target);
    camera.position.copy(look).multiplyScalar(distance).add(controls.target);
    controls.update();
    render();
  }

  function adjustView(event: KeyboardEvent) {
    if (event.key === 'Home') {
      event.preventDefault();
      focus();
      return;
    }
    const view = new Spherical().setFromVector3(camera.position.clone().sub(controls.target));
    switch (event.key) {
      case 'ArrowLeft': view.theta -= 0.15; break;
      case 'ArrowRight': view.theta += 0.15; break;
      case 'ArrowUp': view.phi -= 0.15; break;
      case 'ArrowDown': view.phi += 0.15; break;
      case '+':
      case '=': view.radius *= 0.88; break;
      case '-': view.radius *= 1.12; break;
      default: return;
    }
    event.preventDefault();
    event.stopPropagation();
    view.makeSafe();
    camera.position.setFromSpherical(view).add(controls.target);
    controls.update();
  }

  canvas.addEventListener('keydown', adjustView);
  canvas.addEventListener('webglcontextlost', (event) => {
    event.preventDefault();
    available = false;
    onAvailability(false);
  });
  canvas.addEventListener('webglcontextrestored', () => {
    available = true;
    onAvailability(true);
    resize();
  });
  controls.addEventListener('change', render);
  const observer = new ResizeObserver(resize);
  observer.observe(canvas);
  resize();
  focus();
  return { focus, resize };
}
