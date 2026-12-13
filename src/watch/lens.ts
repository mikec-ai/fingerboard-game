import { instrument } from './world/instrument.ts';
import * as T from 'three';
import { bindContacts, type Pixel } from './camera/gestures.ts';
import {
  approach,
  copyPose,
  confine,
  grip,
  nearestTurn,
  orbitPosition,
  pixelRay,
  surfacePoint,
  type Pose,
} from './camera/orbit.ts';
import { streetView } from './camera/sight.ts';
import type { WorldPlan, Lookout, CameraPose } from './world/blueprint.ts';
import type { Stage } from './scene.ts';

const clamp = T.MathUtils.clamp;
const portrait = () => innerWidth < innerHeight * 0.91;
const reading = () => document.body.hasAttribute('data-reading');

export function lens(
  canvas: HTMLCanvasElement,
  scene: Stage,
  world: WorldPlan,
  onFollow: (id: number | null) => void,
  onVisit: (place?: Lookout) => void,
  signal: AbortSignal,
) {
  const { camera, train } = scene;
  const focus = document.getElementById('focus')!;
  const ray = new T.Raycaster(),
    point = new T.Vector3();
  let place: Lookout | undefined;
  let following: number | null = null,
    trainYaw = 0;
  let streets: ReturnType<typeof streetView> | undefined;
  let manual = false;
  let previous: Pose | undefined;
  let doorstep: { pose: Pose; place?: Lookout; following: number | null } | undefined;
  let baseTilt = 0;
  const overview = () =>
    20.1 /
    Math.min(innerHeight < 540 ? 0.96 : 1.066, camera.aspect * (portrait() ? 0.961 : 0.908)) /
    Math.tan((camera.fov * Math.PI) / 360);
  const home = (): Pose => ({
    center: new T.Vector3(0, portrait() ? -2.8 : -3.73, 0),
    yaw: 0.215,
    tilt: portrait() ? 0.88 : 0.58,
    distance: overview(),
  });
  const view = home(),
    goal = copyPose(view);
  function apply(pose: Pose, snap = false) {
    approach(goal, pose, 1);
    goal.yaw = nearestTurn(view.yaw, pose.yaw);
    if (snap) approach(view, goal, 1);
  }
  function compose(next: CameraPose, snap: boolean, inside = false) {
    const framing = inside
      ? 0.86
      : instrument((next as Lookout).id)
        ? 1.025
        : next === world.opening
          ? 1.14
          : 1.53;
    const aspect = inside || portrait() ? Math.min(1, camera.aspect * framing) : 1;
    const distance = reading()
      ? next.distance *
        (portrait() ? Math.max(1.75, 0.95 / camera.aspect) : Math.max(1, 1.42 / camera.aspect))
      : next.distance / aspect;
    apply({ center: new T.Vector3(...next.target), tilt: next.elevation, yaw: next.yaw, distance }, snap);
  }
  if (world.opening) compose(world.opening, true);
  // Only explicit navigation changes modes. Closing a room, a story or a
  // tracking shot returns to the outdoor pose from which it was opened.
  function saveOutside() {
    if (!previous) previous = copyPose(view);
  }
  function clearModes() {
    if (place) {
      place = undefined;
      onVisit();
    }
    if (following !== null) {
      following = null;
      focus.hidden = true;
      onFollow(null);
    }
  }
  function lookAtPlace(next?: Lookout, snap = false) {
    if (!next) {
      clearModes();
      return;
    }
    saveOutside();
    const swap = !!place?.room !== !!next.room;
    if (
      !doorstep &&
      !reading() &&
      ((next.room && !place?.room && (place || following !== null)) ||
        (instrument(next.id) && following !== null))
    ) {
      doorstep = { pose: copyPose(view), place, following };
    }
    if (following !== null) clearModes();
    place = next;
    manual = false;
    onVisit(next);
    compose(next, swap || snap || !!next.room, !!next.room);
  }
  function follow(id: number | null, snap = false) {
    if (id === null) {
      close();
      return;
    }
    saveOutside();
    const swap = !!place?.room;
    doorstep = undefined;
    if (place) clearModes();
    manual = false;
    following = id;
    focus.hidden = false;
    trainYaw = train.rotation.y;
    onFollow(id);
    const person = scene.actors[id];
    const sleeping = person?.activity === 'Sleeping';
    goal.distance = id < 0 ? (portrait() ? 10 : 7.9) : sleeping ? 6.3 : portrait() ? 1.91 : 1.38;
    baseTilt = id < 0 ? 0.36 : sleeping ? 0.67 : 0.206;
    goal.tilt = baseTilt;
    if (id < 0) goal.yaw = nearestTurn(view.yaw, trainYaw + 0.56);
    else if (!sleeping) {
      streets ??= streetView(scene.buildings, scene.actors);
      const subject = new T.Vector3(person.x, 0.23 + scene.buildings.position.y, person.z);
      goal.yaw = nearestTurn(view.yaw, streets.angle(subject, scene.facing(id), goal.distance));
    }
    track();
    if (swap || snap) approach(view, goal, 1);
  }
  function track() {
    if (following === null) return;
    if (following < 0) {
      goal.center.copy(train.position).setY(train.position.y + 0.52);
      goal.yaw += nearestTurn(trainYaw, train.rotation.y) - trainYaw;
      trainYaw = train.rotation.y;
      return;
    }
    const p = scene.actors[following];
    const home = p.activity === 'Sleeping' ? world.buildings.find((b) => b.id === p.home) : undefined;
    if (home) goal.center.set(home.pose[0], 1, home.pose[1]);
    else {
      goal.center.set(p.x, 0.23 + scene.buildings.position.y, p.z);
      if (!manual && streets)
        goal.tilt = clamp(
          Math.max(baseTilt, streets.clearance(goal.center, goal.yaw, goal.distance) + 0.07),
          baseTilt,
          1.39,
        );
    }
  }
  function reset() {
    const swap = !!place?.room;
    clearModes();
    previous = undefined;
    doorstep = undefined;
    manual = false;
    apply(home(), swap);
  }
  function close() {
    if (doorstep) {
      const ret = doorstep;
      doorstep = undefined;
      clearModes();
      if (ret.following !== null) follow(ret.following);
      else if (ret.place) {
        place = ret.place;
        onVisit(place);
      }
      apply(ret.pose, true);
      manual = true;
      return;
    }
    if (!previous) {
      reset();
      return;
    }
    const swap = !!place?.room;
    clearModes();
    manual = true;
    apply(previous, swap);
    previous = undefined;
  }
  function limits(): [number, number] {
    if (place?.room) return [2.9, (place.distance / Math.min(1, camera.aspect)) * 1.2];
    return [following !== null && following >= 0 ? 1.17 : 1.95, overview()];
  }
  function hitAt(pixel: Pixel) {
    pixelRay(ray, pixel, camera);
    if (place?.room && scene.roomRoot) return ray.intersectObject(scene.roomRoot, true)[0]?.point;
    if (reading() || following !== null) return;
    return ray.intersectObject(scene.buildings, true)[0]?.point;
  }
  function zoom(factor: number, x = innerWidth / 2, y = innerHeight / 2) {
    const [min, max] = limits(),
      start = goal.distance;
    goal.distance = clamp(start * factor, min, Math.max(max, start));
    if (following === null) {
      const anchor = place?.room
        ? (hitAt({ x, y }) ?? view.center)
        : surfacePoint(pixelRay(ray, { x, y }, camera), view, camera);
      goal.center.lerp(anchor, 1 - goal.distance / start);
      confine(goal, place?.room);
    }
    manual = true;
  }
  function project(x: number, y: number, z: number) {
    point.set(x, y, z).project(camera);
    return {
      x: ((point.x + 1) * innerWidth) / 2,
      y: ((1 - point.y) * innerHeight) / 2,
      visible: Math.abs(point.z) < 1,
    };
  }
  const tower = world.lookouts.find((p) => p.id === 'chime' && !p.pickRadius);
  const mounted = world.lookouts.filter((p) => p.pickRadius);
  function partAt(pixel: Pixel, hit?: T.Vector3) {
    // A tiny projected bell rises above a roof that also opens a room.
    // At overview scale give the bell a fingertip-sized target.
    if (tower && hit) {
      const [x, y, z] = tower.target;
      const p = project(x, y * 0.73, z);
      if (
        (hit.y > y * 0.46 && Math.hypot(hit.x - x, hit.z - z) < 1.3) ||
        (view.distance > 35 && p.visible && Math.hypot(pixel.x - p.x, pixel.y - p.y) < 14)
      )
        return tower;
    }
    for (const part of mounted) {
      const [x, y, z] = part.target;
      if (hit && Math.hypot(hit.x - x, hit.z - z) < part.pickRadius!) return part;
      if (hit) continue;
      // hitAt already projected this tap through the live camera.
      const at = ray.ray.intersectPlane(new T.Plane(new T.Vector3(0, 1, 0), -y), new T.Vector3());
      if (at && Math.hypot(at.x - x, at.z - z) < part.pickRadius!) return part;
    }
  }
  function tap(pixel: Pixel) {
    if (place?.room || reading()) return;
    const hit = hitAt(pixel);
    const ground = ray.ray.intersectPlane(new T.Plane(new T.Vector3(0, 1, 0), 0), new T.Vector3());
    const { x, y } = pixel;
    let best = Math.max(view.distance > 35 ? 5 : 13, (innerHeight / view.distance) * 0.125);
    let pick: number | null = null;
    function check(id: number, X: number, Y: number, Z: number) {
      const p = project(X, Y, Z),
        d = Math.hypot(x - p.x, y - p.y);
      if (p.visible && d < best) {
        pick = id;
        best = d;
      }
    }
    if (!hit || hit.y < 0.37)
      scene.actors.forEach((p, i) => {
        if (p.activity !== 'Sleeping') check(i, p.x, 0.215, p.z);
      });
    for (const car of scene.centers) check(-1, car.x, car.y + 0.46, car.z);
    if (pick !== null) {
      follow(pick);
      return;
    }
    if (following !== null) return;
    const part = partAt(pixel, hit);
    if (part) {
      if (place !== part) lookAtPlace(part);
      return;
    }
    if (hit && hit.y > 0.14) {
      const building = world.buildings.find(
        (b) => b.interior && Math.hypot(b.pose[0] - hit.x, b.pose[1] - hit.z) < 0.94 * b.scale,
      );
      const room = building && world.lookouts.find((l) => l.id === building.interior);
      if (room) {
        lookAtPlace(room);
        return;
      }
    }
    // Sky taps are common after a pinch. They have no navigation meaning.
    if (!hit && (!ground || ground.length() > 19.7)) return;
    if (place) {
      clearModes();
      previous = undefined;
    }
    manual = true;
    if (hit) goal.center.copy(hit).setY(Math.max(0.29, hit.y));
    else if (ground) goal.center.copy(ground).setY(ground.length() > 10 ? -0.4 : 0.54);
    goal.distance = Math.min(goal.distance, view.distance > 35 ? 21 : portrait() ? 12 : 9);
  }
  let anchor: ReturnType<typeof grip> | undefined;
  const contacts = bindContacts(
    canvas,
    {
      tap,
      orbit(dx, dy) {
        // Orbit what is actually on screen. A pending zoom or trip can
        // have a different target even after the player takes control.
        approach(goal, view, 1);
        manual = true;
        goal.yaw -= dx * 0.0065;
        goal.tilt = clamp(goal.tilt + dy * 0.005, 0.14, 1.47);
        if (place?.room) {
          goal.yaw = clamp(goal.yaw, nearestTurn(goal.yaw, 0) - 0.98, nearestTurn(goal.yaw, 0) + 1.26);
        }
        approach(view, goal, 1);
      },
      startPinch(p) {
        manual = true;
        approach(goal, view, 1);
        const hit = hitAt(p);
        const pivot = surfacePoint(ray.ray, view, camera, hit);
        anchor = grip(view, p, pivot, camera, innerHeight);
      },
      pinch(p) {
        anchor?.(goal, p, ...limits(), following !== null);
        if (following === null) confine(goal, place?.room);
        approach(view, goal, 1);
      },
    },
    signal,
  );
  canvas.addEventListener(
    'wheel',
    (e) => {
      e.preventDefault();
      zoom(Math.exp(clamp(e.deltaY, -200, 200) * 0.0022), e.clientX, e.clientY);
    },
    { signal, passive: false },
  );
  let vertical = portrait();
  window.addEventListener(
    'resize',
    () => {
      // Address bar movement is a resize too. Reframe only untouched,
      // authored views on an actual orientation change.
      const changed = vertical !== portrait();
      vertical = portrait();
      if (changed && !manual && following === null) {
        if (place) compose(place, true, !!place.room);
        else if (world.opening) compose(world.opening, true);
        else apply(home(), true);
      }
      contacts.rebase();
    },
    { signal },
  );
  function update(dt: number) {
    track();
    const blend = 1 - Math.exp(-dt * (following !== null ? 13 : 10));
    approach(view, goal, blend);
    orbitPosition(view, camera.position);
    camera.focus = view.distance - Math.min(1, view.distance * 0.011);
    camera.near = Math.max(0.04, view.distance * .018);
    camera.far = view.distance + 130;
    if (reading() || following !== null) {
      const tall = innerHeight >= innerWidth;
      const shift = tall ? 0 : -Math.min(innerWidth * (reading() ? 0.23 : 0.13), reading() ? 205 : 135);
      const top = tall ? innerHeight * (reading() ? 0.2 : -0.045) : 0;
      camera.setViewOffset(innerWidth, innerHeight, shift, top, innerWidth, innerHeight);
    } else if (camera.view?.enabled) camera.clearViewOffset();
    camera.updateProjectionMatrix();
    camera.lookAt(view.center);
    camera.updateMatrixWorld();
    if (following !== null) {
      const t = goal.center;
      const p = project(t.x, following < 0 ? train.position.y + 1.25 : t.y > 0.5 ? 2.4 : t.y + 0.27, t.z);
      focus.style.left = p.x + 'px';
      focus.style.top = p.y + 'px';
    }
  }
  function key(command: string) {
    switch (command) {
      case 'ArrowLeft':
        goal.yaw += 0.21;
        break;
      case 'ArrowRight':
        goal.yaw -= 0.21;
        break;
      case 'ArrowUp':
        goal.tilt = clamp(goal.tilt + 0.12, 0.14, 1.47);
        break;
      case 'ArrowDown':
        goal.tilt = clamp(goal.tilt - 0.12, 0.14, 1.47);
        break;
      case '+':
      case '=':
        zoom(0.68);
        break;
      case '-':
        zoom(1.45);
        break;
      case 'r':
        reset();
        return;
      case 'Escape':
        if (previous) close();
        return;
      default:
        return;
    }
    manual = true;
  }
  return {
    follow,
    update,
    reset,
    close,
    key,
    zoom,
    lookAtPlace,
    bookmark: () => copyPose(previous ?? view),
    restore: (pose: Pose) => {
      manual = true;
      apply(pose, true);
    },
  };
}
