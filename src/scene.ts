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
  PerspectiveCamera,
  PlaneGeometry,
  Scene,
  SRGBColorSpace,
  Vector3,
  WebGLRenderer,
} from 'three';
import type { Material, Object3D } from 'three';
import { loadBoardModel } from './board-model.ts';
import { BENCH, CURB, RAIL, WHEEL_SPIN_RADIUS, type BoardPose } from './contracts.ts';
import type { LineRoute, ViewDirection } from './line-route.ts';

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

function concreteTexture(): CanvasTexture {
  return texture(256, 128, (context) => {
    const random = randomSequence(32);
    context.fillStyle = '#91908a';
    context.fillRect(0, 0, 256, 128);
    for (let i = 0; i < 2300; i++) {
      context.fillStyle = i % 3 === 0 ? '#ffffe944' : '#49474642';
      const radius = 0.45 + random() ** 3 * 2.2;
      context.beginPath();
      context.ellipse(random() * 256, random() * 128, radius, radius * 0.55, random() * 5, 0, 6.29);
      context.fill();
    }
    context.fillStyle = '#64626139';
    context.fillRect(0, 5, 256, 7);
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

function bench(scene: Scene): void {
  const top = new MeshStandardMaterial({ map: woodTexture(), roughness: 0.76 });
  const body = new MeshStandardMaterial({ color: 0x815836, roughness: 0.8 });
  const width = BENCH.maxX - BENCH.minX;
  const depth = BENCH.halfWidth * 2;
  const center = (BENCH.minX + BENCH.maxX) / 2;
  box(scene, [width, 0.033, depth], [center, -0.017, 0], body);
  horizontalPlane(scene, width, depth, center, 0, 0, top);

  const warmPly = new MeshStandardMaterial({ color: 0xb4814d });
  const darkPly = new MeshStandardMaterial({ color: 0x694830 });
  for (let row = 0; row < 5; row++) {
    const y = -0.004 - 0.005 * row;
    const ply = row % 2 === 0 ? warmPly : darkPly;
    box(scene, [width, 0.0016, 0.0007], [center, y, BENCH.halfWidth + 0.0004], ply);
    box(scene, [0.0007, 0.0016, depth], [BENCH.minX - 0.0004, y, 0], ply);
  }
  const legs = new MeshStandardMaterial({ color: 0x212827, roughness: 0.82 });
  for (const x of [-0.44, 0.5]) {
    for (const z of [-0.20, 0.20]) box(scene, [0.04, 0.55, 0.04], [x, -0.3, z], legs);
  }

  const room = new MeshStandardMaterial({ color: 0x263631, roughness: 1 });
  horizontalPlane(scene, 4, 4, 0, -0.57, 0, room);
  const wall = new MeshStandardMaterial({ color: 0x334841, roughness: 1 });
  box(scene, [3.2, 1.5, 0.03], [0.15, 0.11, -0.7], wall);
  const slat = new MeshStandardMaterial({ color: 0x263933, roughness: 0.97 });
  for (let row = 0; row < 5; row++) {
    box(scene, [3, 0.004, 0.004], [0.1, 0.06 + row * 0.075, -0.682], slat);
  }
}

function obstacleShadows(scene: Scene, map: CanvasTexture): void {
  const shadow = new MeshBasicMaterial({ map, transparent: true, depthWrite: false, opacity: 0.42 });
  horizontalPlane(scene, 0.21, 0.105, 0.168, 0.00013, 0.11, shadow);
  horizontalPlane(scene, 0.055, 0.06, 0.05, 0.00013, -0.08, shadow);
  horizontalPlane(scene, 0.055, 0.06, 0.212, 0.00013, -0.08, shadow);
  horizontalPlane(scene, 0.27, 0.07, 0.13, 0.00014, -0.073, shadow);
}

function obstacles(scene: Scene): void {
  const concrete = new MeshStandardMaterial({ map: concreteTexture(), roughness: 0.93 });
  const coping = hardware(0x514c44, 0.66);
  const curbWidth = CURB.maxX - CURB.minX;
  const curbDepth = CURB.maxZ - CURB.minZ;
  const curbX = (CURB.minX + CURB.maxX) / 2;
  const curbZ = (CURB.minZ + CURB.maxZ) / 2;
  const curbHeight = CURB.height - 0.0008;
  box(scene, [curbWidth, curbHeight, curbDepth], [curbX, curbHeight / 2, curbZ], concrete);
  box(scene, [curbWidth, 0.0008, 0.004], [curbX, CURB.height - 0.0004, CURB.minZ + 0.0013], coping);
  box(scene, [curbWidth, 0.0024, 0.0012], [curbX, CURB.height - 0.0015, CURB.minZ - 0.0004], coping);

  const rail = hardware(0xc3b4a2, 0.26);
  const brackets = hardware(0x5b6260);
  const railLength = RAIL.maxX - RAIL.minX;
  const railX = (RAIL.minX + RAIL.maxX) / 2;
  const railCenterY = RAIL.height - 0.00285;
  box(scene, [railLength, 0.0057, 0.0058], [railX, railCenterY, RAIL.z], rail);
  box(scene, [railLength - 0.002, 0.0006, 0.001], [railX, RAIL.height - 0.0005, RAIL.z - 0.003], hardware(0x8a7466, 0.5));
  for (const x of [RAIL.minX + 0.03, RAIL.maxX - 0.03]) {
    box(scene, [0.0047, RAIL.height - 0.006, 0.005], [x, railCenterY / 2, RAIL.z], rail);
    box(scene, [0.025, 0.0025, 0.039], [x, 0.00125, RAIL.z], brackets);
    for (const z of [RAIL.z - 0.013, RAIL.z + 0.013]) {
      const bolt = new Mesh(new CylinderGeometry(0.002, 0.002, 0.0008, 8), rail);
      bolt.position.set(x, 0.0029, z);
      scene.add(bolt);
    }
  }
}

function accessories(scene: Scene): void {
  const tape = texture(32, 256, (context) => {
    context.fillStyle = '#7fbc9c';
    context.fillRect(0, 0, 32, 256);
    context.fillStyle = '#daf1cd';
    for (let i = 0; i < 8; i++) context.fillRect(11, 6 + i * 36, 10, 19);
    context.fillStyle = '#43665a66';
    context.fillRect(0, 0, 2, 256);
    context.fillRect(30, 0, 2, 256);
  });
  const tapeFace = new MeshStandardMaterial({ map: tape, roughness: 0.96 });
  horizontalPlane(scene, 0.012, 0.20, -0.147, 0.0002, 0.012, tapeFace);
  const tapeMat = new MeshStandardMaterial({ color: 0x689881, roughness: 0.96 });
  for (const x of [0.05, 0.21]) {
    horizontalPlane(scene, 0.031, 0.052, x, 0.0002, -0.085, tapeMat);
  }

  const ruler = new Group();
  scene.add(ruler);
  ruler.position.set(-0.165, 0.0002, -0.193);
  ruler.rotation.y = 0.055;
  box(ruler, [0.29, 0.0018, 0.025], [0, 0.0009, 0], hardware(0xc3bcac, 0.62));
  const rulerFace = texture(1024, 96, (context) => {
    const tint = context.createLinearGradient(0, 0, 0, 96);
    tint.addColorStop(0, '#a4a7a1');
    tint.addColorStop(0.5, '#e0d6bd');
    tint.addColorStop(1, '#b8b5ac');
    context.fillStyle = tint;
    context.fillRect(0, 0, 1024, 96);
    context.fillStyle = '#36423c';
    context.font = '16px monospace';
    for (let tick = 0; tick <= 280; tick++) {
      const x = 20 + tick * 3.5;
      const length = tick % 10 === 0 ? 31 : tick % 5 === 0 ? 20 : 13;
      context.fillRect(x, 0, tick % 10 === 0 ? 2 : 1, length);
      if (tick % 10 === 0) context.fillText(String(tick / 10), x - 4, 54);
    }
    context.font = 'bold 19px sans-serif';
    context.fillText('METRIC / 300', 24, 82);
  });
  horizontalPlane(ruler, 0.29, 0.025, 0, 0.0019, 0, new MeshStandardMaterial({ map: rulerFace, roughness: 0.48 }));

  const clamp = new Group();
  clamp.position.set(-0.49, 0, -0.22);
  clamp.rotation.y = -0.15;
  scene.add(clamp);
  const orange = new MeshStandardMaterial({ color: 0xbe4628, roughness: 0.52 });
  const rubber = new MeshStandardMaterial({ color: 0x262a28, roughness: 0.87 });
  box(clamp, [0.020, 0.066, 0.020], [0, -0.02, -0.019], orange);
  box(clamp, [0.034, 0.015, 0.038], [0, 0.012, -0.001], orange);
  box(clamp, [0.033, 0.004, 0.031], [0, 0.0025, 0.003], rubber);
  box(clamp, [0.019, 0.012, 0.035], [0, -0.049, -0.001], orange);

  const tapeRoll = new Group();
  tapeRoll.position.set(0.39, 0, -0.19);
  scene.add(tapeRoll);
  const tapePaper = new MeshStandardMaterial({ color: 0xceb48c, roughness: 0.94 });
  const core = new MeshStandardMaterial({ color: 0x8c6541, roughness: 0.96 });
  const loop = new Mesh(new CylinderGeometry(0.047, 0.047, 0.018, 40, 1, true), tapeMat);
  loop.position.y = 0.009;
  tapeRoll.add(loop);
  const inner = new Mesh(new CylinderGeometry(0.034, 0.034, 0.018, 40, 1, true), core);
  inner.position.y = 0.009;
  inner.scale.x = -1;
  tapeRoll.add(inner);
  const ring = new BufferGeometry();
  const positions: number[] = [];
  for (let segment = 0; segment < 40; segment++) {
    const start = segment / 40 * Math.PI * 2;
    const end = (segment + 1) / 40 * Math.PI * 2;
    const point = (angle: number, radius: number) => [Math.cos(angle) * radius, 0.018, Math.sin(angle) * radius];
    positions.push(...point(start, 0.034), ...point(end, 0.047), ...point(start, 0.047));
    positions.push(...point(start, 0.034), ...point(end, 0.034), ...point(end, 0.047));
  }
  ring.setAttribute('position', new BufferAttribute(new Float32Array(positions), 3));
  ring.computeVertexNormals();
  tapeRoll.add(new Mesh(ring, tapePaper));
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
  renderer.toneMappingExposure = 1.12;
  renderer.outputColorSpace = SRGBColorSpace;

  const scene = new Scene();
  scene.background = new Color(0x273932);
  scene.fog = new Fog(0x293b34, 0.53, 1.44);
  scene.add(new HemisphereLight(0xffecd2, 0x617575, 2.0));
  const windowLight = new DirectionalLight(0xffd8ae, 3.05);
  windowLight.position.set(-0.35, 0.75, 0.30);
  scene.add(windowLight);
  const fill = new DirectionalLight(0xc3ece1, 0.95);
  fill.position.set(0.1, 0.36, -0.58);
  scene.add(fill);

  bench(scene);
  const shadowMap = shadowTexture();
  obstacleShadows(scene, shadowMap);
  accessories(scene);
  obstacles(scene);

  const boardShadowMaterial = new MeshBasicMaterial({ map: shadowMap, transparent: true, depthWrite: false });
  const boardShadow = horizontalPlane(scene, 0.14, 0.065, 0, 0.0003, 0, boardShadowMaterial);
  boardShadow.rotation.order = 'YXZ';
  const initialBoard = makeBoard(scene);
  let board = initialBoard.board;
  let wheels: Object3D[] = initialBoard.wheels;
  let wheelSpinScale = 1;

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
    wheels = nextWheels;
    wheelSpinScale = WHEEL_SPIN_RADIUS / wheelRadius;
  }

  const camera = new PerspectiveCamera(41, 1, 0.013, 3.4);
  const cameraTarget = new Vector3();
  const projectedTail = new Vector3();
  const projectedNose = new Vector3();
  const routeGuide = new Group();
  const routeMaterial = new MeshBasicMaterial({
    color: 0xe6d5a3, transparent: true, opacity: 0.63, depthWrite: false,
  });
  const path = horizontalPlane(routeGuide, 1, 0.003, 0, 0.00045, 0, routeMaterial);
  const startMark = horizontalPlane(routeGuide, 0.009, 0.055, 0, 0.00047, 0, routeMaterial);
  const finishMark = horizontalPlane(routeGuide, 0.009, 0.055, 0, 0.00047, 0, routeMaterial);
  scene.add(routeGuide);
  let cameraX: number | undefined;
  let cameraZ = 0;
  let routeYaw: number | undefined;
  let cameraSide = 1;
  let view = canvas.getBoundingClientRect();

  function setLine(route?: LineRoute, direction: ViewDirection = 'right') {
    routeGuide.visible = Boolean(route);
    cameraX = undefined;
    routeYaw = undefined;
    if (!route) {
      updateLens();
      return;
    }
    const dx = route.finish.x - route.start.x;
    const dz = route.finish.z - route.start.z;
    const length = Math.hypot(dx, dz);
    routeYaw = Math.atan2(dz, dx);
    cameraSide = direction === 'right' ? 1 : -1;
    updateLens();
    routeGuide.rotation.y = -routeYaw;
    routeGuide.position.set((route.start.x + route.finish.x) / 2, 0, (route.start.z + route.finish.z) / 2);
    path.scale.x = length;
    startMark.position.x = -length / 2;
    finishMark.position.x = length / 2;
  }

  function boardTargets() {
    board.localToWorld(projectedTail.set(-0.034, 0.002, 0)).project(camera);
    board.localToWorld(projectedNose.set(0.034, 0.002, 0)).project(camera);
    const fromProjection = (point: Vector3) => ({
      x: view.left + (point.x + 1) * view.width / 2,
      y: view.top + (1 - point.y) * view.height / 2,
    });
    const tail = fromProjection(projectedTail);
    const nose = fromProjection(projectedNose);
    const separation = Math.hypot(nose.x - tail.x, nose.y - tail.y);
    return { tail, nose, radius: Math.max(21, Math.min(39, separation * 0.29)) };
  }

  function updateLens() {
    camera.fov = routeYaw === undefined
      ? (camera.aspect < 1.25 ? 54 : 41)
      : (camera.aspect < 1.25 ? 43 : 33);
    camera.updateProjectionMatrix();
  }

  function resize(): void {
    view = canvas.getBoundingClientRect();
    const width = Math.max(1, canvas.clientWidth);
    const height = Math.max(1, canvas.clientHeight);
    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.7));
    renderer.setSize(width, height, false);
    camera.aspect = width / height;
    updateLens();
  }

  function render(pose: BoardPose, deltaSeconds: number): void {
    board.position.set(pose.x, pose.y, pose.z);
    board.rotation.set(pose.roll, -pose.yaw, pose.pitch);
    for (const wheel of wheels) wheel.rotation.z = -pose.wheelSpin * wheelSpinScale;

    const aboveCurb = pose.x >= CURB.minX && pose.x <= CURB.maxX &&
      pose.z >= CURB.minZ && pose.z <= CURB.maxZ && pose.y > CURB.height;
    const shadowLevel = aboveCurb ? CURB.height : 0;
    const boardHeight = Math.max(0, pose.y - 0.013 - shadowLevel);
    boardShadow.position.set(pose.x + boardHeight * 0.30, shadowLevel + 0.00032, pose.z - boardHeight * 0.17);
    boardShadow.visible = pose.x >= BENCH.minX && pose.x <= BENCH.maxX && Math.abs(pose.z) <= BENCH.halfWidth;
    boardShadow.rotation.y = -pose.yaw;
    boardShadow.scale.setScalar(1 + boardHeight * 4);
    boardShadowMaterial.opacity = Math.max(0.12, 0.75 - boardHeight * 4.3);

    const smoothing = 1 - Math.exp(-Math.max(0, deltaSeconds) * 8);
    if (routeYaw !== undefined) {
      const dx = Math.cos(routeYaw);
      const dz = Math.sin(routeYaw);
      const ahead = 0.075;
      const side = 0.17 * cameraSide;
      const inset = 0.016 * cameraSide;
      camera.position.set(pose.x + dx * 0.01 - dz * side, 0.365, pose.z + dz * 0.01 + dx * side);
      cameraTarget.set(pose.x + dx * ahead + dz * inset, 0.007, pose.z + dz * ahead - dx * inset);
      camera.lookAt(cameraTarget);
      renderer.render(scene, camera);
      return;
    }
    const followX = Math.max(-0.33, Math.min(0.46, pose.x));
    cameraX = cameraX === undefined || Math.abs(cameraX - followX) > 0.28
      ? followX
      : cameraX + (followX - cameraX) * smoothing;
    cameraZ += (pose.z * 0.46 - cameraZ) * smoothing;
    const portrait = camera.aspect < 1.25;
    const ahead = portrait ? 0.052 : 0.123;
    camera.position.set(cameraX + ahead - 0.073, portrait ? 0.223 : 0.225, cameraZ + 0.285);
    cameraTarget.set(cameraX + ahead, 0.006, cameraZ - 0.018);
    camera.lookAt(cameraTarget);
    renderer.render(scene, camera);
  }

  resize();
  return { render, resize, setBoardModel, setLine, boardTargets };
}
