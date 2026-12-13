import * as T from 'three';
import type { WorldPlan, Lookout, CameraPose } from './world/blueprint.ts';
import type { Stage } from './scene.ts';
import type { Village } from './sim.ts';

const clamp = T.MathUtils.clamp;
const homeAngle = 0.215;
export function lens(
  canvas: HTMLCanvasElement,
  scene: Stage,
  sim: Village,
  world: WorldPlan,
  onFollow: (id: number | null) => void,
  onVisit: (place?: Lookout) => void,
  signal: AbortSignal,
) {
  const { camera, train } = scene;
  let place: Lookout | undefined;
  let trainYaw = 0;
  function lookAtPlace(next?: Lookout, snap = false) {
    const swap = !!place?.room !== !!next?.room;
    place = next;
    onVisit(next);
    follow(null);
    if (next) compose(next, swap || snap || !!next.room, !!next.room);
  }
  function compose(next: CameraPose, snap: boolean, inside = false) {
    target.fromArray(next.target);
    targetTilt = next.elevation;
    targetYaw = next.yaw + Math.round((yaw - next.yaw) / (2 * Math.PI)) * Math.PI * 2;
    const framing = inside ? 1.02 : next === world.opening ? 1.14 : 1.53;
    const aspect = portrait() ? Math.min(1, camera.aspect * framing) : 1;
    targetDistance = next.distance / aspect;
    if (reading())
      targetDistance =
        next.distance *
        (portrait() ? Math.max(1.75, 0.95 / camera.aspect) : Math.max(1, 1.42 / camera.aspect));
    if (snap) {
      center.copy(target);
      tilt = targetTilt;
      yaw = targetYaw;
      distance = targetDistance;
    }
  }
  const reading = () => document.body.hasAttribute('data-reading');
  const focus = document.getElementById('focus')!;
  const portrait = () => innerWidth < innerHeight * 0.91;
  const elevation = () => (portrait() ? 0.88 : 0.58);
  const overview = () => {
    const extent = innerHeight < 540 ? 0.96 : 1.066;
    return (
      20.1 /
      Math.min(extent, camera.aspect * (portrait() ? 0.961 : 0.908)) /
      Math.tan((camera.fov * Math.PI) / 360)
    );
  };
  let yaw = homeAngle,
    tilt = elevation(),
    distance = overview();
  let targetYaw = yaw,
    targetTilt = tilt,
    targetDistance = distance;
  const center = new T.Vector3(0, portrait() ? -2.8 : -3.73, 0);
  const target = center.clone();
  if (world.opening) compose(world.opening, true);
  let following: number | null = null;
  const point = new T.Vector3();
  const ray = new T.Raycaster();
  const floor = new T.Plane(new T.Vector3(0, 1, 0), 0);
  const ground = (x: number, y: number) => {
    ray.setFromCamera(new T.Vector2((2 * x) / innerWidth - 1, 1 - (2 * y) / innerHeight), camera);
    return ray.ray.intersectPlane(floor, new T.Vector3());
  };
  function project(x: number, y: number, z: number) {
    point.set(x, y, z).project(camera);
    return { x: ((point.x + 1) * innerWidth) / 2, y: ((1 - point.y) * innerHeight) / 2 };
  }
  function follow(id: number | null) {
    following = id;
    focus.hidden = id === null;
    if (id !== null) {
      if (place) {
        place = undefined;
        onVisit();
      }
      trainYaw = train.rotation.y;

      targetDistance = portrait() ? 10 : 7.9;
      targetTilt = id < 0 ? 0.36 : 0.94;
      targetYaw = id < 0 ? trainYaw + 0.56 : yaw;
    }
    onFollow(id);
  }
  function reset() {
    lookAtPlace();
    target.set(0, portrait() ? -2.8 : -3.73, 0);
    targetYaw = homeAngle + Math.round((yaw - homeAngle) / (2 * Math.PI)) * Math.PI * 2;
    targetTilt = elevation();
    targetDistance = overview();
  }
  function zoom(factor: number, x = innerWidth / 2, y = innerHeight / 2) {
    const old = targetDistance;
    targetDistance = clamp(
      old * factor,
      portrait() ? 4.8 : 3.4,
      place?.room ? (place.distance / Math.min(1, camera.aspect)) * 1.2 : overview(),
    );
    if (following !== null || place?.room) return;
    const p = ground(x, y);
    if (p && factor < 1) {
      p.clampLength(0, 18.9);
      target.lerp(p, 1 - targetDistance / old);
      target.y = Math.max(target.y, 0.44);
    }
    if (factor > 1) {
      target.lerp(
        new T.Vector3(0, portrait() ? -2.8 : -3.73, 0),
        clamp((targetDistance - old) / (overview() - old || 1), 0, 1),
      );
    }
  }
  function update(dt: number) {
    const k = 1 - Math.exp(-dt * 9);
    if (following !== null) {
      if (following < 0) {
        target.copy(train.position).setY(train.position.y + 0.52);
        const delta = train.rotation.y - trainYaw;
        targetYaw += Math.atan2(Math.sin(delta), Math.cos(delta));
        trainYaw = train.rotation.y;
      } else {
        const p = sim.people[following];
        const home = p.activity === 'Sleeping' ? world.buildings.find((b) => b.id === p.home) : undefined;
        if (home) target.set(home.pose[0], 1, home.pose[1]);
        else target.set(p.x, 0.26, p.z);
      }
    }
    center.lerp(target, k);
    yaw += (targetYaw - yaw) * k;
    tilt += (targetTilt - tilt) * k;
    distance += (targetDistance - distance) * k;
    camera.position.setFromSphericalCoords(distance, Math.PI / 2 - tilt, yaw).add(center);
    camera.focus = distance - Math.min(1, distance * 0.015);
    // Keep the precision of the depth buffer at watch scale, even on a
    // narrow phone where the full movement is hundreds of units away.
    camera.near = Math.max(0.1, distance - 31);
    camera.far = distance + 56;
    if (reading()) {
      const portraitStory = innerHeight >= innerWidth;
      const shift = portraitStory ? 0 : -Math.min(innerWidth * 0.23, 205);
      camera.setViewOffset(
        innerWidth,
        innerHeight,
        shift,
        portraitStory ? innerHeight * 0.2 : 0,
        innerWidth,
        innerHeight,
      );
    } else if (camera.view?.enabled) camera.clearViewOffset();
    camera.updateProjectionMatrix();
    camera.lookAt(center);
    camera.updateMatrixWorld();
    if (following !== null) {
      const p = project(
        target.x,
        following < 0 ? train.position.y + 1.25 : target.y > 0.5 ? 2.4 : 0.52,
        target.z,
      );
      focus.style.left = p.x + 'px';
      focus.style.top = p.y + 'px';
    }
  }
  function tap(x: number, y: number) {
    if (place?.room || reading()) return;
    let best = Math.max(distance > 35 ? 6 : 15, (innerHeight / distance) * 0.39);
    const p = ground(x, y);
    const hit = ray.intersectObject(scene.buildings, true)[0]?.point;
    if (hit && hit.y > 0.16) {
      const house = world.buildings.find(
        (b) => Math.hypot(b.pose[0] - hit.x, b.pose[1] - hit.z) < 0.94 * b.scale,
      );
      const room = house?.interior && world.lookouts.find((l) => l.id === house.interior);
      if (room && distance < 34) {
        lookAtPlace(room);
        return;
      }
    }
    let pick: number | null = null;
    function check(id: number, X: number, Y: number, Z: number) {
      const p = project(X, Y, Z),
        d = Math.hypot(x - p.x, y - p.y);
      if (d < best) {
        pick = id;
        best = d;
      }
    }
    sim.people.forEach((p, i) => {
      if (p.activity !== 'Sleeping' && (!hit || hit.y < 0.4)) check(i, p.x, 0.215, p.z);
    });
    for (const car of scene.centers) check(-1, car.x, car.y + 0.46, car.z);
    if (pick !== null) {
      follow(pick);
      return;
    }
    if (!p || p.length() > 19.7) {
      reset();
      return;
    }
    lookAtPlace();
    if (hit) target.copy(hit).setY(Math.max(0.69, hit.y));
    else target.copy(p).setY(p.length() > 10 ? -0.4 : 0.81);
    targetDistance = Math.min(targetDistance, distance > 35 ? 21 : portrait() ? 14 : 11);
  }
  const pointers = new Map<number, T.Vector2>();
  let down = new T.Vector2(),
    moved = false;
  canvas.onpointerdown = (e) => {
    if (e.button !== 0) return;
    canvas.setPointerCapture(e.pointerId);
    down = new T.Vector2(e.clientX, e.clientY);
    pointers.set(e.pointerId, down.clone());
    moved = pointers.size > 1;
  };
  canvas.onpointermove = (e) => {
    const old = pointers.get(e.pointerId);
    if (!old) return;
    const now = new T.Vector2(e.clientX, e.clientY);
    if (now.distanceTo(down) > 5) moved = true;
    if (pointers.size === 2) {
      const other = [...pointers.values()].find((p) => p !== old)!;
      zoom(
        Math.max(old.distanceTo(other), 1) / Math.max(now.distanceTo(other), 1),
        (now.x + other.x) / 2,
        (now.y + other.y) / 2,
      );
    } else if (moved) {
      targetYaw -= (now.x - old.x) * 0.007;
      targetTilt = clamp(targetTilt + (now.y - old.y) * 0.005, 0.18, 1.44);
    }
    old.copy(now);
  };
  canvas.onpointerup = (e) => {
    if (pointers.delete(e.pointerId) && !moved) tap(e.clientX, e.clientY);
  };
  canvas.onlostpointercapture = (e) => pointers.delete(e.pointerId);
  canvas.onwheel = (e) => {
    e.preventDefault();
    zoom(Math.exp(clamp(e.deltaY, -200, 200) * 0.0022), e.clientX, e.clientY);
  };
  window.addEventListener(
    'resize',
    () => {
      if (place) lookAtPlace(place, true);
      else if (following === null) reset();
    },
    { signal },
  );
  function key(command: string) {
    switch (command) {
      case 'ArrowLeft':
        targetYaw += 0.21;
        break;
      case 'ArrowRight':
        targetYaw -= 0.21;
        break;
      case 'ArrowUp':
        targetTilt = clamp(targetTilt + 0.12, 0.18, 1.44);
        break;
      case 'ArrowDown':
        targetTilt = clamp(targetTilt - 0.12, 0.18, 1.44);
        break;
      case '+':
      case '=':
        zoom(0.68);
        break;
      case '-':
        zoom(1.45);
        break;
      case 'r':
      case 'Escape':
        reset();
        break;
    }
  }
  return { follow, update, reset, key, zoom, lookAtPlace };
}
