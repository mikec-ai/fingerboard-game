import type { BoardInput } from './contracts.ts';

interface InputOptions {
  travel?: HTMLElement;
  trick?: HTMLElement;
  onInteract: () => void;
  onReset: () => void;
  isAirborne?: () => boolean;
  isEnabled?: () => boolean;
}

interface PointerOrigin {
  id: number;
  x: number;
  y: number;
}

interface TrickGesture extends PointerOrigin {
  startedAt: number;
  deepestY: number;
  deepestAt: number;
  resolved: boolean;
}

const movementKeys = new Set(['ArrowUp', 'ArrowLeft', 'ArrowRight', 'KeyW', 'KeyA', 'KeyD']);
const actionKeys = new Set(['Space', 'KeyQ', 'KeyE', 'KeyR']);

const unit = (value: number) => Math.min(1, Math.max(0, value));
const signedUnit = (value: number) => Math.min(1, Math.max(-1, value));

export function createInput({
  travel, trick, onInteract, onReset,
  isAirborne = () => false,
  isEnabled = () => true,
}: InputOptions) {
  const keys = new Set<string>();
  let travelGesture: PointerOrigin | null = null;
  let trickGesture: TrickGesture | null = null;
  let touchPush = 0;
  let touchSteer = 0;
  let load = 0;
  let pop = 0;
  let flick = 0;
  let catchBoard = false;

  function capture(element: HTMLElement, event: PointerEvent) {
    element.setPointerCapture(event.pointerId);
    element.dataset.active = 'true';
    event.preventDefault();
    onInteract();
  }

  function deactivate(element: HTMLElement, id: number | undefined) {
    delete element.dataset.active;
    if (id !== undefined && element.hasPointerCapture(id)) element.releasePointerCapture(id);
  }

  function resetTravel() {
    const id = travelGesture?.id;
    travelGesture = null;
    touchPush = 0;
    touchSteer = 0;
    if (travel) deactivate(travel, id);
  }

  function resetTrick() {
    const id = trickGesture?.id;
    trickGesture = null;
    load = 0;
    if (trick) deactivate(trick, id);
  }

  function clear() {
    keys.clear();
    resetTravel();
    resetTrick();
    pop = 0;
    flick = 0;
    catchBoard = false;
  }

  function queuePop(strength: number, direction = 0) {
    pop = unit(strength);
    flick = signedUnit(direction);
  }

  travel?.addEventListener('pointerdown', (event) => {
    if (!isEnabled() || event.button !== 0 || travelGesture) return;
    travelGesture = { id: event.pointerId, x: event.clientX, y: event.clientY };
    if (travel) capture(travel, event);
  });

  travel?.addEventListener('pointermove', (event) => {
    if (!travelGesture || travelGesture.id !== event.pointerId) return;
    const dx = event.clientX - travelGesture.x;
    const upward = travelGesture.y - event.clientY;
    touchPush = unit((upward - 5) / 50);
    touchSteer = Math.sign(dx) * unit((Math.abs(dx) - 5) / 44);
  });

  function endTravel(event: PointerEvent) {
    if (travelGesture?.id === event.pointerId) resetTravel();
  }

  travel?.addEventListener('pointerup', endTravel);
  travel?.addEventListener('pointercancel', endTravel);
  travel?.addEventListener('lostpointercapture', endTravel);

  trick?.addEventListener('pointerdown', (event) => {
    if (!isEnabled() || event.button !== 0 || trickGesture) return;
    const airborne = isAirborne();
    trickGesture = {
      id: event.pointerId,
      x: event.clientX,
      y: event.clientY,
      startedAt: event.timeStamp,
      deepestY: event.clientY,
      deepestAt: event.timeStamp,
      resolved: airborne,
    };
    if (airborne) catchBoard = true;
    if (trick) capture(trick, event);
  });

  function updateTrick(event: PointerEvent, released: boolean) {
    const gesture = trickGesture;
    if (!gesture || gesture.id !== event.pointerId || gesture.resolved) return;

    if (event.clientY > gesture.deepestY) {
      gesture.deepestY = event.clientY;
      gesture.deepestAt = event.timeStamp;
    }

    const dx = event.clientX - gesture.x;
    const pull = gesture.deepestY - gesture.y;
    const upward = gesture.deepestY - event.clientY;
    const elapsed = event.timeStamp - gesture.startedAt;
    load = unit((event.clientY - gesture.y - 5) / 40);

    const upwardFlick = upward >= 22;
    const sidewaysFlick = released && pull < 18 && Math.abs(dx) >= 22;
    const tap = released && elapsed <= 350 && Math.hypot(dx, event.clientY - gesture.y) < 12 && pull < 12;
    if (!upwardFlick && !sidewaysFlick && !tap) return;

    const speed = upward / Math.max(12, event.timeStamp - gesture.deepestAt);
    const strength = tap ? 0.6 : 0.45 + pull / 140 + Math.min(speed * 0.24, 0.38);
    const direction = tap ? 0 : Math.sign(dx) * unit((Math.abs(dx) - 10) / 28);
    queuePop(strength, direction);
    gesture.resolved = true;
    load = 0;
  }

  trick?.addEventListener('pointermove', (event) => updateTrick(event, false));
  trick?.addEventListener('pointerup', (event) => {
    if (trickGesture?.id !== event.pointerId) return;
    updateTrick(event, true);
    resetTrick();
  });

  function cancelTrick(event: PointerEvent) {
    if (trickGesture?.id === event.pointerId) resetTrick();
  }

  trick?.addEventListener('pointercancel', cancelTrick);
  trick?.addEventListener('lostpointercapture', cancelTrick);

  window.addEventListener('keydown', (event) => {
    const { code, target } = event;
    if (!isEnabled()) return;
    if (!movementKeys.has(code) && !actionKeys.has(code)) return;
    if (event.altKey || event.ctrlKey || event.metaKey) return;
    if (target instanceof HTMLElement && target.closest('input, textarea, select, [contenteditable]')) return;
    if (code === 'Space' && target instanceof HTMLElement && target.closest('button, a[href]')) return;

    event.preventDefault();
    if (event.repeat) return;
    onInteract();

    if (movementKeys.has(code)) {
      keys.add(code);
    } else if (code === 'KeyR') {
      clear();
      onReset();
    } else if (code === 'Space' && isAirborne()) {
      catchBoard = true;
    } else {
      const direction = code === 'KeyQ' ? -0.9 : code === 'KeyE' ? 0.9 : 0;
      queuePop(0.67, direction);
    }
  });

  window.addEventListener('keyup', (event) => keys.delete(event.code));
  window.addEventListener('blur', clear);
  window.addEventListener('pagehide', clear);
  document.addEventListener('visibilitychange', clear);

  function sample(): BoardInput {
    const left = keys.has('ArrowLeft') || keys.has('KeyA');
    const right = keys.has('ArrowRight') || keys.has('KeyD');
    const forward = keys.has('ArrowUp') || keys.has('KeyW');
    const input = {
      push: forward ? 1 : touchPush,
      steer: signedUnit(touchSteer + Number(right) - Number(left)),
      load,
      pop,
      flick,
      catch: catchBoard,
    };
    pop = 0;
    flick = 0;
    catchBoard = false;
    return input;
  }

  return { sample, clear };
}
