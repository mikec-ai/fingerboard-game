import { PerspectiveCamera, Raycaster, Vector2, Vector3 } from 'three';
import type { Object3D } from 'three';
import { RIDE_HEIGHT } from './contracts.ts';
import type { BoardPose } from './contracts.ts';
import type { ViewDirection } from './line-route.ts';

const FRAMING = { landscapeFov: 23, portraitFov: 37, height: 0.32, side: 0.054 };

export function createSkateCamera(canvas: HTMLCanvasElement) {
  const camera = new PerspectiveCamera(FRAMING.landscapeFov, 1, 0.013, 3.4);
  const raycaster = new Raycaster();
  const pointer = new Vector2();
  const tailProjection = new Vector3();
  const noseProjection = new Vector3();
  let bounds = canvas.getBoundingClientRect();
  let direction = 1;

  function resize(width: number, height: number) {
    bounds = canvas.getBoundingClientRect();
    camera.aspect = width / height;
    camera.fov = camera.aspect < 1.25 ? FRAMING.portraitFov : FRAMING.landscapeFov;
    camera.updateProjectionMatrix();
  }

  function update(pose: BoardPose) {
    const lift = Math.max(0, pose.y - RIDE_HEIGHT);
    camera.position.set(pose.x, FRAMING.height + lift, pose.z + FRAMING.side * direction);
    camera.lookAt(pose.x, 0.009 + lift, pose.z);
    camera.updateMatrixWorld();
  }

  function toClient(point: Vector3) {
    return {
      x: bounds.left + (point.x + 1) * bounds.width / 2,
      y: bounds.top + (1 - point.y) * bounds.height / 2,
    };
  }

  function boardTargets(board: Object3D) {
    const tail = toClient(board.localToWorld(tailProjection.set(-0.040, 0.004, 0)).project(camera));
    const nose = toClient(board.localToWorld(noseProjection.set(0.040, 0.004, 0)).project(camera));
    return { tail, nose };
  }

  function deckContact(x: number, y: number, board: Object3D, deck: Object3D[]) {
    if (bounds.width === 0 || bounds.height === 0) return undefined;
    pointer.set((x - bounds.left) / bounds.width * 2 - 1, 1 - (y - bounds.top) / bounds.height * 2);
    raycaster.setFromCamera(pointer, camera);
    const hit = raycaster.intersectObjects(deck, true)[0];
    if (!hit) return undefined;
    const local = board.worldToLocal(hit.point);
    return { x: local.x, z: local.z };
  }

  return {
    camera, resize, update, boardTargets, deckContact,
    setDirection(next: ViewDirection) { direction = next === 'right' ? 1 : -1; },
  };
}
