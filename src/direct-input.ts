import type { BoardInput, DeckContact } from './contracts.ts';

const TAP_SNAP = 0.67;
const TAP_LIMIT_MS = 300;
const TAP_TRAVEL_MM = 3.5;
// The camera targets are 80 mm apart along the deck.
const TARGET_SPAN_MM = 80;

interface Point {
  x: number;
  y: number;
}

interface BoardTargets {
  tail: Point;
  nose: Point;
}

interface DirectInputOptions {
  surface: HTMLElement;
  targets: () => BoardTargets;
  locate: (x: number, y: number) => DeckContact | undefined;
  onInteract: () => void;
  isAirborne: () => boolean;
  isEnabled: () => boolean;
}

interface BoardContact extends Point {
  id: number;
  startedAt: number;
  catchOnly: boolean;
  deckContact: DeckContact;
  mmPerPixel: number;
}

interface TailContact extends BoardContact {
  along: Point;
  lastDeckContact: DeckContact;
  deepestPull: number;
  maxTravel: number;
  sweepOrigin?: number;
  scoop: number;
}

interface NoseContact extends BoardContact {
  across: Point;
  position: Point;
  guideOrigin: Point;
  lastDeckContact: DeckContact;
  offset: number;
  flickOrigin: number;
  flicked: boolean;
  maxTravel: number;
}

type DirectIntent = Omit<BoardInput, 'push'>;
type SwipeImpulse = { strength: number; contact: DeckContact };

const LOAD_THRESHOLD = 0.13;
const unit = (value: number) => Math.min(1, Math.max(0, value));

function displacement(event: PointerEvent, origin: Point): Point {
  return { x: event.clientX - origin.x, y: event.clientY - origin.y };
}

function quickTap(event: PointerEvent, contact: BoardContact, travel: number) {
  return event.timeStamp - contact.startedAt <= TAP_LIMIT_MS && travel < TAP_TRAVEL_MM;
}

export function createDirectInput({ surface, targets, locate, onInteract, isAirborne, isEnabled }: DirectInputOptions) {
  let tail: TailContact | null = null;
  let nose: NoseContact | null = null;
  let load = 0;
  let pop = 0;
  let popEnd: BoardInput['popEnd'];
  let popContact: DeckContact | undefined;
  let scoop: SwipeImpulse | undefined;
  let flick: SwipeImpulse | undefined;
  let stagedFlick: SwipeImpulse | undefined;
  let catchTouch: { id: number; point: DeckContact } | undefined;

  function release(id: number | undefined) {
    if (id !== undefined && surface.hasPointerCapture(id)) surface.releasePointerCapture(id);
  }

  function clear() {
    const tailId = tail?.id;
    const noseId = nose?.id;
    tail = null;
    nose = null;
    load = 0;
    pop = 0;
    popEnd = undefined;
    popContact = undefined;
    scoop = undefined;
    flick = undefined;
    stagedFlick = undefined;
    catchTouch = undefined;
    release(tailId);
    release(noseId);
  }

  function updateTail(event: PointerEvent, contact: TailContact) {
    if (contact.catchOnly) return;

    const point = locate(event.clientX, event.clientY);
    if (point) contact.lastDeckContact = point;
    const delta = displacement(event, contact);
    const back = -(delta.x * contact.along.x + delta.y * contact.along.y);
    const across = -delta.x * contact.along.y + delta.y * contact.along.x;
    load = unit((back * contact.mmPerPixel - 2) / 12);
    contact.deepestPull = Math.max(contact.deepestPull, load);
    contact.maxTravel = Math.max(contact.maxTravel, Math.hypot(delta.x, delta.y) * contact.mmPerPixel);

    // Pull outward before measuring the separate sideways scoop.
    if (back >= 17 && contact.sweepOrigin === undefined) contact.sweepOrigin = across;
    if (contact.sweepOrigin !== undefined) {
      const swept = across - contact.sweepOrigin;
      contact.scoop = Math.sign(swept) * unit((Math.abs(swept) - 5) / 31);
    }
  }

  function updateNose(event: PointerEvent, contact: NoseContact) {
    if (contact.catchOnly) return;

    const delta = displacement(event, contact);
    contact.maxTravel = Math.max(contact.maxTravel, Math.hypot(delta.x, delta.y) * contact.mmPerPixel);
    contact.offset = delta.x * contact.across.x + delta.y * contact.across.y;
    contact.position = { x: event.clientX, y: event.clientY };
    const airborne = isAirborne();
    const point = locate(event.clientX, event.clientY);
    if (point) contact.lastDeckContact = point;
    if (!airborne) contact.guideOrigin = contact.position;
    if (!airborne && pop === 0 && load < LOAD_THRESHOLD) {
      // Measuring the next flick from the current lean keeps steering from
      // turning into a flip when the tail finger begins its load.
      contact.flickOrigin = contact.offset;
      return;
    }
    if (contact.flicked) return;
    // Follow the same strip of grip when the rising nose moves under the
    // finger. Its screen displacement alone can look like a sideways flick.
    if (airborne && point && Math.abs(point.z - contact.deckContact.z) < 0.006) return;

    const across = contact.offset - contact.flickOrigin;
    if (Math.abs(across) < 14) return;

    const strength = Math.sign(across) * (0.72 + 0.28 * unit((Math.abs(across) - 14) / 19));
    const impulse = { strength, contact: contact.lastDeckContact };
    if (airborne || pop > 0) {
      flick = impulse;
    } else {
      stagedFlick = impulse;
    }
    contact.flicked = true;
  }

  surface.addEventListener('pointerdown', (event) => {
    if (!isEnabled() || event.button !== 0) return;

    const deckContact = locate(event.clientX, event.clientY);
    if (!deckContact) return;

    const airborne = isAirborne();
    const onTail = deckContact.x <= 0;
    const takeTail = !tail && (onTail || (airborne && nose !== null));
    const takeNose = !nose && (!onTail || (airborne && tail !== null));
    if (!takeTail && !takeNose) return;

    const current = targets();
    const axis = { x: current.nose.x - current.tail.x, y: current.nose.y - current.tail.y };
    const length = Math.hypot(axis.x, axis.y);
    const along = length >= 1 ? { x: axis.x / length, y: axis.y / length } : { x: 1, y: 0 };

    const contact = {
      id: event.pointerId,
      x: event.clientX,
      y: event.clientY,
      startedAt: event.timeStamp,
      catchOnly: airborne,
      deckContact,
      mmPerPixel: TARGET_SPAN_MM / Math.max(length, 1),
    };
    if (takeTail) {
      tail = { ...contact, along, lastDeckContact: deckContact, deepestPull: 0, maxTravel: 0, scoop: 0 };
    } else {
      const across = { x: -along.y, y: along.x };
      nose = {
        ...contact, across, position: contact, guideOrigin: contact, lastDeckContact: deckContact,
        offset: 0, flickOrigin: 0, flicked: false, maxTravel: 0,
      };
    }
    if (airborne) catchTouch = { id: event.pointerId, point: deckContact };

    surface.setPointerCapture(event.pointerId);
    event.preventDefault();
    onInteract();
  });

  surface.addEventListener('pointermove', (event) => {
    if (tail?.id === event.pointerId) updateTail(event, tail);
    if (nose?.id === event.pointerId) updateNose(event, nose);
  });

  function endContact(event: PointerEvent, cancelled: boolean) {
    if (cancelled && catchTouch?.id === event.pointerId
      && (tail?.id === event.pointerId || nose?.id === event.pointerId)) catchTouch = undefined;
    if (tail?.id === event.pointerId) {
      if (!cancelled && !tail.catchOnly && !isAirborne()) {
        updateTail(event, tail);
        const pulled = tail.deepestPull >= LOAD_THRESHOLD;
        if (pulled || quickTap(event, tail, tail.maxTravel)) {
          pop = pulled
            ? TAP_SNAP + (1 - TAP_SNAP) * (tail.deepestPull - LOAD_THRESHOLD) / (1 - LOAD_THRESHOLD)
            : TAP_SNAP;
          popEnd = 'tail';
          popContact = tail.deckContact;
          scoop = tail.scoop ? { strength: tail.scoop, contact: tail.lastDeckContact } : undefined;
          flick = stagedFlick;
        }
      }
      tail = null;
      load = 0;
      stagedFlick = undefined;
    } else if (nose?.id === event.pointerId) {
      if (cancelled) {
        if (nose.flicked) stagedFlick = undefined;
      } else {
        updateNose(event, nose);
        if (!nose.catchOnly && !isAirborne() && !tail && pop === 0
            && quickTap(event, nose, nose.maxTravel)) {
          pop = TAP_SNAP;
          popEnd = 'nose';
          popContact = nose.deckContact;
        }
      }
      nose = null;
    }
  }

  surface.addEventListener('pointerup', (event) => endContact(event, false));
  surface.addEventListener('pointercancel', (event) => endContact(event, true));
  surface.addEventListener('lostpointercapture', (event) => endContact(event, true));
  window.addEventListener('blur', clear);
  window.addEventListener('pagehide', clear);
  document.addEventListener('visibilitychange', clear);

  function sampleGuide(contact: NoseContact) {
    if (contact.catchOnly || contact.flicked) return undefined;
    const { position, guideOrigin } = contact;
    if (Math.hypot(position.x - guideOrigin.x, position.y - guideOrigin.y) < 3) return undefined;
    const point = locate(position.x, position.y);
    if (!point) return undefined;
    const strength = unit((point.x - contact.deckContact.x - 0.002) / 0.012);
    if (strength > 0) return { ...point, strength };
  }

  function sample(): DirectIntent {
    if (!isEnabled()) clear();

    const airborne = isAirborne();
    const lean = nose && !nose.catchOnly && !airborne && pop === 0 && load < LOAD_THRESHOLD
      ? nose.offset : 0;
    const guide = nose && airborne ? sampleGuide(nose) : undefined;
    const steer = Math.sign(lean) * unit((Math.abs(lean) - 5) / 26);
    const input = {
      steer, load, pop, flick: flick?.strength ?? 0, catch: catchTouch !== undefined,
      ...(popEnd ? { popEnd } : {}),
      ...(popContact || tail?.deckContact ? { contact: popContact ?? tail?.deckContact } : {}),
      ...(scoop ? { scoop: scoop.strength, scoopContact: scoop.contact } : {}),
      ...(guide ? { guide } : {}),
      ...(flick?.contact ? { flickContact: flick.contact } : {}),
      ...(catchTouch ? { catchContact: catchTouch.point } : {}),
    };
    pop = 0;
    popEnd = undefined;
    popContact = undefined;
    scoop = undefined;
    flick = undefined;
    catchTouch = undefined;
    return input;
  }

  return {
    sample, clear,
    contact: () => ({ tail: tail !== null, nose: nose !== null, tailLoaded: (tail?.deepestPull ?? 0) >= LOAD_THRESHOLD }),
  };
}
