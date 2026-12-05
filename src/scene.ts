import {
  ACESFilmicToneMapping,
  BoxGeometry,
  BufferAttribute,
  BufferGeometry,
  CanvasTexture,
  Color,
  CylinderGeometry,
  DirectionalLight,
  Fog,
  Group,
  HemisphereLight,
  Mesh,
  MeshBasicMaterial,
  MeshStandardMaterial,
  PlaneGeometry,
  Scene,
  SRGBColorSpace,
  WebGLRenderer,
} from 'three';
import type { Material, Object3D } from 'three';
import { addBenchLight, applyBenchFinish } from './bench-finish.ts';
import { loadBoardModel } from './board-model.ts';
import { BENCH, WHEEL_SPIN_RADIUS, type BoardPose } from './contracts.ts';
import { createSkateCamera } from './skate-camera.ts';

const DECK_LENGTH = 0.097;
const DECK_WIDTH = 0.033;
const WHEEL_RADIUS = 0.0057;

function randomSequence(seed: number): () => number {
  return () => {
    seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
    return seed / 4294967296;
  };
}

function texture(
  width: number,
  height: number,
  paint: (context: CanvasRenderingContext2D) => void,
): CanvasTexture {
  const canvas = document.createElement('canvas');
  canvas.width = width;
  canvas.height = height;
  const context = canvas.getContext('2d');
  if (!context) throw new Error('The workshop textures could not be generated.');
  paint(context);
  const map = new CanvasTexture(canvas);
  map.colorSpace = SRGBColorSpace;
  map.anisotropy = 4;
  return map;
}

function woodTexture(): CanvasTexture {
  return texture(1024, 512, (context) => {
    const random = randomSequence(194);
    const wash = context.createLinearGradient(0, 0, 0, 512);
    wash.addColorStop(0, '#b88c61');
    wash.addColorStop(0.45, '#c79c6f');
    wash.addColorStop(1, '#b28a60');
    context.fillStyle = wash;
    context.fillRect(0, 0, 1024, 512);

    for (let row = 0; row < 1000; row++) {
      const x = random() * 1180 - 140;
      const y = random() * 512;
      const length = 8 + random() ** 2 * 360;
      const wave = 1 + random() * 7;
      const alpha = 0.015 + random() ** 2 * 0.18;
      context.strokeStyle = row % 3 === 0
        ? `rgba(255,217,158,${alpha})`
        : `rgba(83,50,28,${alpha})`;
      context.lineWidth = 0.4 + random() ** 3 * 1.3;
      context.beginPath();
      context.moveTo(x, y);
      context.bezierCurveTo(x + length * 0.3, y + wave, x + length * 0.7, y - wave, x + length, y);
      context.stroke();
    }

    for (let i = 0; i < 65; i++) {
      const x = random() * 1024;
      const y = random() * 512;
      context.strokeStyle = i % 2 ? '#593d2b24' : '#f4cf9e42';
      context.lineWidth = 0.6 + random();
      context.beginPath();
      context.moveTo(x, y);
      context.lineTo(x + 5 + random() * 75, y + random() * 7 - 3.5);
      context.stroke();
    }

    const stain = context.createRadialGradient(840, 85, 10, 840, 85, 130);
    stain.addColorStop(0, '#70513855');
    stain.addColorStop(1, '#70513800');
    context.fillStyle = stain;
    context.fillRect(675, 0, 330, 240);
  });
}

function deckTexture(grip: boolean): CanvasTexture {
  return texture(512, 192, (context) => {
    const random = randomSequence(grip ? 278 : 45);
    context.fillStyle = grip ? '#222a2a' : '#d4472c';
    context.fillRect(0, 0, 512, 192);
    for (let i = 0; i < (grip ? 5900 : 1200); i++) {
      context.fillStyle = i % 2 === 0 ? '#ffffff25' : '#0000004a';
      const size = random() > 0.92 ? 2 : 1;
      context.fillRect(random() * 512, random() * 192, size, size);
    }

    if (!grip) {
      context.fillStyle = '#ef7447';
      context.beginPath();
      context.moveTo(325, 192);
      context.lineTo(512, 36);
      context.lineTo(512, 192);
      context.fill();
    }

    context.fillStyle = grip ? '#d8f3e3' : '#f9e9cb';
    context.font = 'bold 46px sans-serif';
    context.textAlign = 'center';
    context.textBaseline = 'middle';
    context.fillText('OFFCUT', 256, 95);
    context.fillStyle = grip ? '#a1cdb7' : '#f9e9cb';
    context.fillRect(193, 125, 126, 3);
    context.fillStyle = grip ? '#ef7c54' : '#202a29';
    context.fillRect(390, 45, 6, 102);
  });
}

function hardware(color: number, roughness = 0.44): MeshStandardMaterial {
  return new MeshStandardMaterial({ color, metalness: 0.35, roughness });
}

function box(
  parent: Object3D,
  size: [number, number, number],
  position: [number, number, number],
  material: Material,
): Mesh {
  const shape = new Mesh(new BoxGeometry(...size), material);
  shape.position.set(...position);
  parent.add(shape);
  return shape;
}

function horizontalPlane(
  parent: Object3D,
  width: number,
  depth: number,
  x: number,
  y: number,
  z: number,
  material: Material,
): Mesh {
  const plane = new Mesh(new PlaneGeometry(width, depth), material);
  plane.rotation.x = -Math.PI / 2;
  plane.position.set(x, y, z);
  parent.add(plane);
  return plane;
}

function axle(
  parent: Object3D,
  radius: number,
  length: number,
  x: number,
  y: number,
  z: number,
  material: Material,
): Mesh {
  const wheel = new Mesh(new CylinderGeometry(radius, radius, length, 16), material);
  wheel.rotation.x = Math.PI / 2;
  wheel.position.set(x, y, z);
  parent.add(wheel);
  return wheel;
}

function shadowTexture(): CanvasTexture {
  return texture(64, 64, (context) => {
    const gradient = context.createRadialGradient(32, 32, 2, 32, 32, 32);
    gradient.addColorStop(0, '#251a14d5');
    gradient.addColorStop(0.5, '#251a14ab');
    gradient.addColorStop(1, '#251a1400');
    context.fillStyle = gradient;
    context.fillRect(0, 0, 64, 64);
  });
}

function wheelShadowTexture(): CanvasTexture {
  return texture(128, 64, (context) => {
    for (const x of [31, 97]) {
      for (const y of [13, 51]) {
        const spot = context.createRadialGradient(x, y, 1, x, y, 9);
        spot.addColorStop(0, '#18110cf2');
        spot.addColorStop(0.36, '#18110ca4');
        spot.addColorStop(1, '#18110c00');
        context.fillStyle = spot;
        context.fillRect(x - 9, y - 9, 18, 18);
      }
    }
  });
}

function bench(scene: Scene, renderer: WebGLRenderer) {
  const top = new MeshStandardMaterial({ map: woodTexture(), roughness: 0.87 });
  const textureWidth = BENCH.maxX - BENCH.minX;
  const textureDepth = BENCH.halfWidth * 2;
  applyBenchFinish(top, renderer, 2 / textureWidth, 2 / textureDepth);
  const ground = horizontalPlane(scene, 2, 2, 0, 0, 0, top);

  return function placeGround(x: number, z: number) {
    ground.position.set(x, 0, z);
    for (const map of [top.map, top.normalMap, top.roughnessMap]) {
      map?.offset.set((x / textureWidth) % 1, (-z / textureDepth) % 1);
    }
  };
}

function deckPoint(u: number, across: number): [number, number, number] {
  const longitudinal = u * 2 - 1;
  const roundedEnd = Math.max(0, (Math.abs(longitudinal) - 0.64) / 0.36);
  const widthScale = Math.sqrt(Math.max(0.001, 1 - roundedEnd * roundedEnd));
  const kick = Math.max(0, (Math.abs(longitudinal) - 0.56) / 0.44);
  const y = 0.0067 * kick * kick + across ** 2 * 0.0011 * widthScale;
  return [longitudinal * DECK_LENGTH / 2, y, across * DECK_WIDTH * widthScale / 2];
}

function deckSkin(isTop: boolean): BufferGeometry {
  const positions: number[] = [];
  const uvs: number[] = [];
  const index: number[] = [];
  const columns = 7;
  const rows = 33;
  for (let row = 0; row < rows; row++) {
    for (let column = 0; column < columns; column++) {
      const u = row / (rows - 1);
      const w = column / (columns - 1);
      const [x, y, z] = deckPoint(u, w * 2 - 1);
      positions.push(x, y + (isTop ? 0.0012 : -0.0012), z);
      uvs.push(u, isTop ? 1 - w : w);
      if (row === rows - 1 || column === columns - 1) continue;
      const a = row * columns + column;
      const b = a + 1;
      const c = a + columns;
      const d = c + 1;
      if (isTop) index.push(a, b, c, b, d, c);
      else index.push(a, c, b, b, c, d);
    }
  }
  const result = new BufferGeometry();
  result.setAttribute('position', new BufferAttribute(new Float32Array(positions), 3));
  result.setAttribute('uv', new BufferAttribute(new Float32Array(uvs), 2));
  result.setIndex(index);
  result.computeVertexNormals();
  return result;
}

function deckPly(offset: number, color: number): Mesh {
  const points: [number, number, number][] = [];
  for (let index = 0; index <= 32; index++) points.push(deckPoint(index / 32, -1));
  for (let index = 32; index >= 0; index--) points.push(deckPoint(index / 32, 1));
  const positions: number[] = [];
  for (let index = 0; index < points.length; index++) {
    const [x, y, z] = points[index];
    const [nx, ny, nz] = points[(index + 1) % points.length];
    positions.push(
      x, y + offset, z,
      nx, ny + offset, nz,
      x, y + offset - 0.0006, z,
      nx, ny + offset, nz,
      nx, ny + offset - 0.0006, nz,
      x, y + offset - 0.0006, z,
    );
  }
  const result = new BufferGeometry();
  result.setAttribute('position', new BufferAttribute(new Float32Array(positions), 3));
  result.computeVertexNormals();
  return new Mesh(result, new MeshStandardMaterial({ color, roughness: 0.71 }));
}

function makeBoard(scene: Scene): { board: Group; wheels: Group[] } {
  const board = new Group();
  // The yaw turns the deck's long axis in the XZ plane. Pitch and roll stay local.
  board.rotation.order = 'YZX';
  scene.add(board);
  const grip = new MeshStandardMaterial({ map: deckTexture(true), roughness: 0.98 });
  const art = new MeshStandardMaterial({ map: deckTexture(false), roughness: 0.44 });
  board.add(new Mesh(deckSkin(true), grip));
  board.add(new Mesh(deckSkin(false), art));
  for (const [index, color] of [0xd5935e, 0x714630, 0xe4a96e, 0xa76545].entries()) {
    board.add(deckPly(0.0012 - index * 0.0006, color));
  }

  const steel = hardware(0xc4cbd1, 0.32);
  const dark = hardware(0x303a3e, 0.46);
  const urethane = new MeshStandardMaterial({ color: 0xf3dfb7, roughness: 0.64 });
  const bearing = hardware(0x828e8d, 0.42);
  const wheels: Group[] = [];

  for (const x of [-0.027, 0.027]) {
    box(board, [0.012, 0.0026, 0.011], [x, -0.0026, 0], steel);
    axle(board, 0.00235, 0.027, x, -0.0074, 0, steel);
    for (const side of [-1, 1]) {
      const wheelGroup = new Group();
      wheelGroup.position.set(x, -0.0074, side * 0.0142);
      axle(wheelGroup, WHEEL_RADIUS, 0.0048, 0, 0, 0, urethane);
      axle(wheelGroup, 0.0026, 0.0007, 0, 0, side * 0.00245, bearing);
      axle(wheelGroup, 0.00135, 0.00085, 0, 0, side * 0.00275, dark);
      axle(wheelGroup, 0.00055, 0.00033, 0, 0.00395, side * 0.00245, dark);
      board.add(wheelGroup);
      wheels.push(wheelGroup);
    }

    for (const dx of [-0.0038, 0.0038]) {
      for (const z of [-0.0044, 0.0044]) {
        const screw = new Mesh(new CylinderGeometry(0.00085, 0.00085, 0.00053, 8), steel);
        screw.position.set(x + dx, 0.0016, z);
        board.add(screw);
      }
    }
  }
  return { board, wheels };
}

export function createScene(canvas: HTMLCanvasElement) {
  const renderer = new WebGLRenderer({ canvas, antialias: true, powerPreference: 'high-performance' });
  renderer.toneMapping = ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.03;
  renderer.outputColorSpace = SRGBColorSpace;

  const scene = new Scene();
  scene.background = new Color(0x273932);
  scene.fog = new Fog(0x293b34, 0.53, 1.44);
  scene.add(new HemisphereLight(0xf3ece4, 0x697d76, 1.65));
  const windowLight = new DirectionalLight(0xffe3c8, 2.15);
  windowLight.position.set(-0.35, 0.75, 0.30);
  scene.add(windowLight);
  const fill = new DirectionalLight(0xc3ece1, 0.62);
  fill.position.set(0.1, 0.36, -0.58);
  scene.add(fill);

  const placeGround = bench(scene, renderer);
  addBenchLight(scene);
  const shadowMap = shadowTexture();

  const boardShadowMaterial = new MeshBasicMaterial({ map: shadowMap, transparent: true, depthWrite: false });
  const boardShadow = horizontalPlane(scene, 0.14, 0.065, 0, 0.0003, 0, boardShadowMaterial);
  boardShadow.rotation.order = 'YXZ';
  const wheelShade = new MeshBasicMaterial({
    map: wheelShadowTexture(), transparent: true, depthWrite: false, opacity: 0,
  });
  const contacts = horizontalPlane(scene, 0.108, 0.048, 0, 0.00053, 0, wheelShade);
  contacts.rotation.order = 'YXZ';
  const initialBoard = makeBoard(scene);
  let board = initialBoard.board;
  let wheels: Object3D[] = initialBoard.wheels;
  let wheelSpinScale = 1;
  let deck = [initialBoard.board.children[0], initialBoard.board.children[1]];

  async function setBoardModel(url: string, wheelRadius: number) {
    const model = await loadBoardModel(url);
    const nextBoard = new Group();
    nextBoard.rotation.order = 'YZX';
    nextBoard.add(model);
    const wheelNames = ['Wheel_FL', 'Wheel_FR', 'Wheel_RL', 'Wheel_RR'];
    const nextWheels = wheelNames.flatMap(name => {
      const wheel = model.getObjectByName(name);
      return wheel ? [wheel] : [];
    });
    scene.remove(board);
    if (board === initialBoard.board) board.traverse(node => {
      if (!(node instanceof Mesh)) return;
      node.geometry.dispose();
      const materials: Material[] = Array.isArray(node.material) ? node.material : [node.material];
      for (const material of materials) {
        if (material instanceof MeshStandardMaterial) material.map?.dispose();
        material.dispose();
      }
    });
    scene.add(nextBoard);
    board = nextBoard;
    deck = ['Deck', 'Grip'].flatMap(name => {
      const part = model.getObjectByName(name);
      return part ? [part] : [];
    });
    wheels = nextWheels;
    wheelSpinScale = WHEEL_SPIN_RADIUS / wheelRadius;
  }

  const camera = createSkateCamera(canvas);
  function resize(): void {
    const width = Math.max(1, canvas.clientWidth);
    const height = Math.max(1, canvas.clientHeight);
    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.7));
    renderer.setSize(width, height, false);
    camera.resize(width, height);
  }

  function render(pose: BoardPose): void {
    board.position.set(pose.x, pose.y, pose.z);
    board.rotation.set(pose.roll, -pose.yaw, pose.pitch);
    for (const wheel of wheels) wheel.rotation.z = -pose.wheelSpin * wheelSpinScale;

    placeGround(pose.x, pose.z);
    const boardHeight = Math.max(0, pose.y - 0.013);
    boardShadow.position.set(pose.x + boardHeight * 0.30, 0.00032, pose.z - boardHeight * 0.17);
    boardShadow.rotation.y = -pose.yaw;
    boardShadow.scale.setScalar(1 + boardHeight * 4);
    boardShadowMaterial.opacity = Math.max(0.10, 0.60 - boardHeight * 3.8);
    contacts.position.set(pose.x, 0.00053, pose.z);
    contacts.rotation.y = -pose.yaw;
    contacts.visible = boardHeight < 0.021;
    wheelShade.opacity = Math.max(0, 0.84 - boardHeight * 38);

    camera.update(pose);
    renderer.render(scene, camera.camera);
  }

  resize();
  return {
    render, resize, setBoardModel, setDirection: camera.setDirection,
    boardTargets: () => camera.boardTargets(board),
    deckContact: (x: number, y: number) => camera.deckContact(x, y, board, deck),
  };
}
