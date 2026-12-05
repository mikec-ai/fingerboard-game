import { BENCH, CURB, RAIL, RIDE_HEIGHT, STEP, WHEEL_SPIN_RADIUS } from './contracts.ts';
import type { BoardEvent, BoardInput, BoardSnapshot, DeckContact, DeckGuide, GroundContact, Stance, Wheel } from './contracts.ts';
import { AXLE_OFFSET, CONTACT_TOLERANCE, flatgroundSupport, flatgroundTouchdown, flatgroundWheelSupport, starterGripHeight, WHEEL_NAMES } from './flatground-contact.ts';
import { advanceSnap, fingerLever, measureSnap, PITCH_INERTIA_PER_MASS, pivotHeight, popSupportHeight } from './pop-contact.ts';
import { recognizeLanding } from './trick-recognition.ts';

export const TUNE_ID = 'bench-13';
export const TUNE_VERSIONS = ['bench-06', 'bench-07', 'bench-08', 'bench-09', 'bench-10', 'bench-11', 'bench-12', TUNE_ID] as const;
export type TuneId = typeof TUNE_VERSIONS[number];
const TWO_PI = Math.PI * 2;
const GRAVITY = 9.8;
const TRUCK_X = AXLE_OFFSET;
const WHEEL_Z = 0.0137;
const MAX_SPEED = 0.74;
const GUIDE_ACCELERATION = 7;
const ROLL_INERTIA_PER_MASS = 0.00014;
const MASS_CENTER_DEPTH = 0.006;
const REFERENCE_FLICK_ARM = MASS_CENTER_DEPTH + starterGripHeight({ x: 0.040, z: 0 });
const GRIP_RESISTANCE = 4.5;
const SCOOP_IMPULSE_PER_MASS = 0.374;
const YAW_INERTIA_PER_MASS = 0.00053;
// Approximate how much of the scoop's lateral impulse survives ground contact.
const SCOOP_FLIGHT_TRANSFER = 0.30;

// Axle positions are enough to sample floor and curb clearance for this
// prototype. The deck corners are checked separately during landing.
const WHEELS = [
  [-TRUCK_X, -WHEEL_Z], [-TRUCK_X, WHEEL_Z], [TRUCK_X, -WHEEL_Z], [TRUCK_X, WHEEL_Z],
] as const;
const DECK_CORNERS = [
  [-0.046, -0.011], [-0.046, 0.011], [0.046, -0.011], [0.046, 0.011],
] as const;

export interface ResetPosition {
  x: number;
  z: number;
  yaw: number;
  speed: number;
}

export interface BoardTune {
  // 0 is loose, 1 is tight. Setup-specific tuning is part of a recorded run.
  truckTightness: number;
}

export interface BoardSetup {
  surface: 'bench' | 'flatground';
  stance: Stance;
  switch: boolean;
}

interface PendingSnap {
  input: Readonly<BoardInput>;
  end: 'nose' | 'tail';
  rate: number;
  strikeSpeed?: number;
}

// Optional replay instrumentation. Length in meters, speed and impulse per
// mass in meters per second, and angular rates in radians per second.
export type PopDiagnostic = { tick: number; end: 'nose' | 'tail' } & (
  | { type: 'input'; point: DeckContact; lever: number; impulsePerMass: number; pitchRate: number; pivotStarted: boolean }
  | { type: 'pivot-stalled' }
  | { type: 'strike'; momentArm: number; approachSpeed: number; impulsePerMass: number; verticalSpeed: number; pitchRate: number }
  | { type: 'separation'; clearance: number; airborne: boolean }
);

export const DEFAULT_BOARD_TUNE: Readonly<BoardTune> = { truckTightness: 0.5 };
export const DEFAULT_BOARD_SETUP: Readonly<BoardSetup> = { surface: 'bench', stance: 'regular', switch: false };
export const SPAWN: Readonly<ResetPosition> = { x: -0.29, z: 0, yaw: 0, speed: 0 };

function clamp(value: number, min: number, max: number) {
  return Math.min(max, Math.max(min, value));
}

function wrap(angle: number) {
  return Math.atan2(Math.sin(angle), Math.cos(angle));
}

function onBench(x: number, z: number) {
  return x >= BENCH.minX && x <= BENCH.maxX && Math.abs(z) <= BENCH.halfWidth;
}

function surfaceHeight(x: number, z: number) {
  return x >= CURB.minX && x <= CURB.maxX && z >= CURB.minZ && z <= CURB.maxZ
    ? CURB.height : 0;
}

export class BoardSimulation {
  private state!: BoardSnapshot;
  private verticalSpeed = 0;
  private pitchRate = 0;
  private rollRate = 0;
  private yawRate = 0;
  private airVelocity?: { x: number; z: number };
  private snap?: PendingSnap;
  private flightTime = 0;
  private catchTime = 0;
  private rotation = 0;
  private airYaw = 0;
  private popEnd: BoardInput['popEnd'];
  private flipDirection = 0;
  private caught = false;
  private grindStarted = false;
  private fellOffBench = false;
  private events: BoardEvent[] = [];
  private readonly truckResponse: number;
  private readonly setup: Readonly<BoardSetup>;
  private readonly contactPop: boolean;
  private readonly fingerGuide: boolean;
  private readonly contactLanding: boolean;
  private readonly fingerFlick: boolean;
  private readonly contactCatch: boolean;
  private readonly contactScoop: boolean;
  private readonly continuousSnapDecay: boolean;

  constructor(
    position: Readonly<ResetPosition> = SPAWN,
    tune: Readonly<BoardTune> = DEFAULT_BOARD_TUNE,
    setup: Readonly<BoardSetup> = DEFAULT_BOARD_SETUP,
    version: TuneId = TUNE_ID,
  ) {
    this.truckResponse = 1.4 - 0.8 * clamp(tune.truckTightness, 0, 1);
    this.setup = setup;
    this.contactPop = setup.surface === 'flatground' && version !== 'bench-06';
    this.fingerGuide = this.contactPop && version !== 'bench-07';
    this.contactLanding = this.fingerGuide && version !== 'bench-08';
    this.fingerFlick = this.contactLanding && version !== 'bench-09';
    this.contactCatch = this.fingerFlick && version !== 'bench-10';
    this.contactScoop = this.contactCatch && (version === 'bench-12' || version === 'bench-13');
    this.continuousSnapDecay = this.contactPop && version === 'bench-13';
    this.reset(position);
  }

  reset(position: Readonly<ResetPosition> = SPAWN) {
    this.state = {
      x: position.x, y: RIDE_HEIGHT + this.heightAt(position.x, position.z), z: position.z,
      yaw: position.yaw, pitch: 0, roll: 0, wheelSpin: 0, speed: position.speed, tick: 0,
      phase: 'rolling',
    };
    this.verticalSpeed = 0;
    this.pitchRate = 0;
    this.rollRate = 0;
    this.yawRate = 0;
    this.airVelocity = undefined;
    this.snap = undefined;
    this.flightTime = 0;
    this.catchTime = 0;
    this.rotation = 0;
    this.airYaw = 0;
    this.popEnd = undefined;
    this.flipDirection = 0;
    this.caught = false;
    this.grindStarted = false;
    this.fellOffBench = false;
    this.events = [];
  }

  snapshot(): BoardSnapshot {
    return { ...this.state };
  }

  step(input: Readonly<BoardInput>, reportPop?: (reading: PopDiagnostic) => void): readonly BoardEvent[] {
    const board = this.state;
    board.tick++;
    this.events = [];
    switch (board.phase) {
      case 'rolling':
        this.ride(input, reportPop);
        break;
      case 'airborne':
        this.fly(input);
        break;
      case 'grinding':
        this.grind(input);
        break;
      case 'bailed':
        this.tumble();
        break;
    }
    return this.events;
  }

  private move(distance: number) {
    const board = this.state;
    board.x += Math.cos(board.yaw) * distance;
    board.z += Math.sin(board.yaw) * distance;
  }

  private onSurface(x: number, z: number) {
    return this.setup.surface === 'flatground' || onBench(x, z);
  }

  private heightAt(x: number, z: number) {
    return this.setup.surface === 'flatground' ? 0 : surfaceHeight(x, z);
  }

  private ride(input: Readonly<BoardInput>, reportPop?: (reading: PopDiagnostic) => void) {
    const board = this.state;
    const contactPop = this.contactPop;
    if (!contactPop && input.pop > 0) {
      this.pop(input);
      return;
    }

    board.speed = clamp(board.speed + (input.push * 1.85 - 0.22) * STEP, 0, MAX_SPEED);
    board.yaw = wrap(board.yaw + input.steer * Math.min(board.speed * 5.4, 3.25) * this.truckResponse * STEP);
    this.move(board.speed * STEP);
    board.wheelSpin += board.speed * STEP / WHEEL_SPIN_RADIUS;
    if (contactPop) {
      if (input.pop > 0 && !this.snap) {
        const end = input.popEnd ?? 'tail';
        const { contact, lever, impulsePerMass, rate } = measureSnap(input, end);
        const pivotStarted = rate > 1;
        reportPop?.({ type: 'input', tick: board.tick, end, point: contact, lever, impulsePerMass,
          pitchRate: end === 'tail' ? rate : -rate, pivotStarted });
        if (pivotStarted) this.snap = { input, end, rate };
      }
      if (this.snap) {
        this.advancePop(this.snap, input, reportPop);
        return;
      }
    }

    const leverage = contactPop && input.contact ? fingerLever('tail', input.contact.x) / 0.0205 : 1;
    board.pitch += (input.load * 0.16 * leverage - board.pitch) * 0.18;
    const leanSpeed = board.speed === 0 ? 0.18 : Math.min(board.speed, 0.5);
    board.roll += (-input.steer * leanSpeed * 0.27 * this.truckResponse - board.roll) * 0.12;
    if (!this.onSurface(board.x, board.z)) {
      this.bail('edge');
      return;
    }

    const floor = this.contactLanding ? flatgroundWheelSupport(board.pitch, board.roll) : this.wheelSupport();
    if (floor > board.y + 0.007) {
      this.bail('curb');
      return;
    }
    if (floor < board.y - 0.016) {
      board.phase = 'airborne';
      this.flightTime = 0;
      this.verticalSpeed = 0;
      this.caught = true;
      this.flipDirection = 0;
      this.rotation = 0;
      this.airYaw = 0;
      this.yawRate = 0;
      this.popEnd = undefined;
      return;
    }
    board.y = contactPop ? floor : board.y + (floor - board.y) * 0.25;
  }

  private advancePop(snap: PendingSnap, input: Readonly<BoardInput>, reportPop?: (reading: PopDiagnostic) => void) {
    const board = this.state;
    const sign = snap.end === 'tail' ? 1 : -1;
    if (input.flick) snap.input = { ...snap.input, flick: input.flick, flickContact: input.flickContact };
    if (snap.strikeSpeed !== undefined) {
      // Check for separation on the following tick, after the contact solver
      // has changed both the center velocity and pitch rate.
      const nextPitch = board.pitch + snap.rate * sign * STEP;
      const nextY = board.y + (snap.strikeSpeed - GRAVITY * STEP) * STEP;
      this.snap = undefined;
      const supportHeight = this.contactLanding ? flatgroundSupport(nextPitch, board.roll).height
        : popSupportHeight(nextPitch * sign, snap.end);
      const airborne = nextY > supportHeight;
      reportPop?.({ type: 'separation', tick: board.tick, end: snap.end, clearance: nextY - supportHeight, airborne });
      if (!airborne) return;
      this.pop(snap.input, { vertical: snap.strikeSpeed, pitch: snap.rate * sign });
      this.verticalSpeed -= GRAVITY * STEP;
      board.y = nextY;
      board.pitch = nextPitch;
      return;
    }

    const step = advanceSnap(Math.max(0, sign * board.pitch), snap.rate, snap.end, this.continuousSnapDecay);
    board.pitch = step.pitch * sign;
    board.y = pivotHeight(board.pitch);
    snap.rate = step.rate;
    if (step.strike) {
      snap.strikeSpeed = step.strike.verticalSpeed;
      this.events.push({
        type: 'deck-strike', tick: board.tick, end: snap.end,
        speed: step.strike.approachSpeed, impulsePerMass: step.strike.impulsePerMass,
      });
      reportPop?.({ type: 'strike', tick: board.tick, end: snap.end, ...step.strike,
        momentArm: step.strike.momentArm * sign, pitchRate: step.rate * sign });
    } else if (snap.rate <= 1) {
      this.snap = undefined;
      reportPop?.({ type: 'pivot-stalled', tick: board.tick, end: snap.end });
    }
  }

  private pop(input: Readonly<BoardInput>, strike?: { vertical: number; pitch: number }) {
    const board = this.state;
    board.phase = 'airborne';
    if (!strike) board.speed = Math.min(MAX_SPEED, board.speed + input.push * 0.08);
    const leverage = input.contact ? clamp(Math.abs(input.contact.x) / 0.045, 0, 1) : 1;
    const lift = input.pop * (0.58 + leverage * 0.42);
    this.verticalSpeed = strike?.vertical ?? 1.02 + lift * 0.64;
    this.popEnd = input.popEnd ?? 'tail';
    this.pitchRate = strike?.pitch
      ?? (this.popEnd === 'nose' ? -1 : 1) * (4.0 + lift * 4.5) * (0.44 + leverage * 0.56);
    this.flipDirection = 0;
    this.rollRate = 0;
    this.rotation = 0;
    this.airYaw = 0;
    this.flightTime = 0;
    this.events.push({ type: 'pop', tick: board.tick, ...(strike ? { fromStrike: true } : {}) });
    this.launchHorizontal(input);
    this.flick(input.flick, input.flickContact);
    if (input.contact) this.rollRate -= clamp(input.contact.z / 0.017, -1, 1) * lift * 2.2;
    this.catchTime = 0;
    this.caught = false;
  }

  private launchHorizontal(input: Readonly<BoardInput>) {
    const board = this.state;
    const popPoint = input.contact ?? { x: this.popEnd === 'nose' ? 0.044 : -0.044, z: 0 };
    const sweep = clamp(input.scoop ?? 0, -1, 1);
    if (!this.contactScoop) {
      this.yawRate = sweep * clamp(popPoint.x / 0.044, -1, 1) * 31;
      return;
    }

    const contact = input.scoopContact ?? popPoint;
    const lateralImpulsePerMass = sweep * SCOOP_IMPULSE_PER_MASS;
    const lateralLaunchSpeed = lateralImpulsePerMass * SCOOP_FLIGHT_TRANSFER;
    this.yawRate = lateralImpulsePerMass * contact.x / YAW_INERTIA_PER_MASS;
    const sin = Math.sin(board.yaw);
    const cos = Math.cos(board.yaw);
    this.airVelocity = {
      x: board.speed * cos - lateralLaunchSpeed * sin,
      z: board.speed * sin + lateralLaunchSpeed * cos,
    };
    if (sweep) {
      this.events.push({
        type: 'scoop', tick: board.tick, contact, lateralImpulsePerMass, lateralLaunchSpeed, yawRateDelta: this.yawRate,
      });
    }
  }

  private flick(direction: number, contact?: DeckContact) {
    if (Math.abs(direction) < 0.18) return;
    this.flipDirection = Math.sign(direction);
    // A sideways push above the board's mass center produces roll. The
    // raised kick and concave rail give the same swipe a longer moment arm.
    const leverage = this.fingerFlick && contact ? (MASS_CENTER_DEPTH + starterGripHeight(contact)) / REFERENCE_FLICK_ARM : 1;
    const rollRateDelta = direction * (37 + this.flightTime * 35) * leverage;
    this.rollRate += rollRateDelta;
    if (this.fingerFlick) {
      this.events.push({ type: 'flick', tick: this.state.tick, rollRateDelta, ...(contact ? { contact } : {}) });
    }
  }

  private guide(input: Readonly<DeckGuide>) {
    const board = this.state;
    const cosPitch = Math.cos(board.pitch);
    const cosRoll = Math.cos(board.roll);
    if (input.strength <= 0 || cosPitch * cosRoll <= 0) return;

    const impulsePerMass = GUIDE_ACCELERATION * Math.min(input.strength, 1) * STEP;
    // Differentiate the contacted point's height with respect to pitch
    // and roll to get the moment arms of a downward fingertip impulse.
    const pitchArm = input.x * cosPitch + input.z * Math.sin(board.roll) * Math.sin(board.pitch);
    const rollArm = -input.z * cosRoll * cosPitch;
    this.verticalSpeed -= impulsePerMass;
    this.pitchRate -= impulsePerMass * pitchArm / PITCH_INERTIA_PER_MASS;
    this.rollRate -= impulsePerMass * rollArm / ROLL_INERTIA_PER_MASS;
    this.events.push({ type: 'guide', tick: board.tick, contact: { x: input.x, z: input.z }, impulsePerMass });
  }

  private catchAt(contact: Readonly<DeckContact>) {
    const board = this.state;
    if (this.caught || Math.cos(board.pitch) * Math.cos(board.roll) <= 0.45) return;

    // Approximate the friction of a fingertip contact patch. The moment arm
    // about each axis changes how much spin the same press can take out.
    const depth = MASS_CENTER_DEPTH + starterGripHeight(contact);
    const rollArm = Math.hypot(contact.z, depth) / 0.017;
    const pitchArm = Math.hypot(contact.x, depth) / 0.0485;
    const yawArm = Math.hypot(contact.x, contact.z) / 0.0485;
    const remaining = (arm: number) => 1 / (1 + GRIP_RESISTANCE * (1 + arm ** 2));
    const rollRateDelta = this.rollRate * (remaining(rollArm) - 1);
    const pitchRateDelta = this.pitchRate * (remaining(pitchArm) - 1);
    const yawRateDelta = this.yawRate * (remaining(yawArm) - 1);
    this.rollRate += rollRateDelta;
    this.pitchRate += pitchRateDelta;
    this.yawRate += yawRateDelta;
    this.caught = true;
    this.events.push({ type: 'catch', tick: board.tick, contact, rollRateDelta, pitchRateDelta, yawRateDelta });
  }

  private fly(input: Readonly<BoardInput>) {
    const board = this.state;
    const previous = this.contactLanding ? { ...board } : undefined;
    const oldY = board.y;
    this.flightTime += STEP;
    if (!this.caught && this.flipDirection === 0 && this.flightTime <= 0.10) this.flick(input.flick, input.flickContact);
    if (input.catch) {
      if (this.contactCatch && input.catchContact) this.catchAt(input.catchContact);
      else this.catchTime = 0.17;
    }
    const beforeYaw = board.yaw;
    board.yaw = wrap(beforeYaw + (input.steer * 0.45 + this.yawRate) * STEP);
    const yawTurn = wrap(board.yaw - beforeYaw);
    this.airYaw += yawTurn;
    if (this.airVelocity) {
      board.x += this.airVelocity.x * STEP;
      board.z += this.airVelocity.z * STEP;
    } else {
      this.move(board.speed * STEP);
    }
    board.wheelSpin += board.speed * STEP / WHEEL_SPIN_RADIUS;

    if (this.fingerGuide && !this.caught && input.guide) this.guide(input.guide);
    this.verticalSpeed -= GRAVITY * STEP;
    board.y += this.verticalSpeed * STEP;
    const pitchSign = this.popEnd === 'nose' ? -1 : 1;
    const pitchTarget = pitchSign * (this.verticalSpeed > 0 && !this.caught ? 0.20 : -0.015);
    this.pitchRate += ((pitchTarget - board.pitch) * 145 - this.pitchRate * 15) * STEP;
    board.pitch += this.pitchRate * STEP;

    const roll = wrap(board.roll);
    const nearlyLevel = Math.abs(roll) < 1.3 && Math.abs(board.pitch) < 0.45;
    const flipReady = this.flipDirection === 0 || Math.abs(this.rotation) > TWO_PI - 0.82;
    if (!this.caught && this.catchTime > 0 && nearlyLevel && flipReady && this.flightTime > 0.065) {
      this.caught = true;
      this.rollRate *= 0.18;
      this.yawRate *= 0.18;
      this.events.push({ type: 'catch', tick: board.tick });
    }
    this.catchTime = Math.max(0, this.catchTime - STEP);
    this.yawRate *= Math.exp((this.caught ? -18 : -0.8) * STEP);

    if (this.caught) {
      this.rollRate += (-roll * 240 - this.rollRate * 18) * STEP;
    } else {
      this.rollRate *= Math.exp(-0.8 * STEP);
    }
    const turn = this.rollRate * STEP;
    this.rotation += turn;
    board.roll += turn;

    if (!this.onSurface(board.x, board.z)) {
      this.bail('edge');
      return;
    }
    if (this.setup.surface === 'bench' && this.verticalSpeed < 0 && this.tryRail(oldY)) return;

    if (previous) {
      const hit = flatgroundTouchdown(previous, board);
      if (!hit) return;
      const { fraction, height, deck, wheels } = hit;
      const unused = 1 - fraction;
      board.x = previous.x + (board.x - previous.x) * fraction;
      board.z = previous.z + (board.z - previous.z) * fraction;
      board.pitch = previous.pitch + (board.pitch - previous.pitch) * fraction;
      board.roll = previous.roll + turn * fraction;
      board.yaw = wrap(previous.yaw + yawTurn * fraction);
      board.wheelSpin = previous.wheelSpin + (board.wheelSpin - previous.wheelSpin) * fraction;
      this.rotation -= turn * unused;
      this.airYaw -= yawTurn * unused;
      this.flightTime -= STEP * unused;
      this.land(height, wheels, { fraction, deck, wheels });
      return;
    }

    const support = this.wheelSupport();
    const clearance = Math.max(support, this.deckSupport());
    if (board.y >= clearance || this.flightTime < 0.038) return;

    if (this.verticalSpeed > 0 || (board.y < support - 0.014 && support > RIDE_HEIGHT + 0.017)) {
      this.bail('curb');
      return;
    }

    const heights: number[] = [];
    this.support(WHEELS, -RIDE_HEIGHT, heights);
    const wheels = WHEEL_NAMES.filter((_, index) => clearance - heights[index] <= CONTACT_TOLERANCE);
    this.land(clearance, wheels);
  }

  private land(clearance: number, wheels: Wheel[], ground?: GroundContact) {
    const board = this.state;
    const impact = Math.max(0, -this.verticalSpeed);
    board.y = clearance;
    if (this.airVelocity) {
      // The wheels can continue rolling along their heading. The bench takes
      // the cross-wheel component at touchdown.
      const forward = this.airVelocity.x * Math.cos(board.yaw) + this.airVelocity.z * Math.sin(board.yaw);
      board.speed = clamp(forward, 0, MAX_SPEED);
      this.airVelocity = undefined;
    }
    if (Math.abs(wrap(board.roll)) > 0.64 || Math.abs(board.pitch) > 0.50) {
      this.bail('angle', ground);
      return;
    }

    const trick = wheels.length && !ground?.deck ? recognizeLanding({
      popEnd: this.popEnd, stance: this.setup.stance, switch: this.setup.switch, grinded: this.grindStarted,
      airSeconds: this.flightTime, roll: this.rotation, yaw: this.airYaw,
    }) : undefined;
    if (!this.caught) board.speed *= 0.9;
    board.phase = 'rolling';
    board.roll = wrap(board.roll);
    this.grindStarted = false;
    this.events.push({ type: 'land', tick: board.tick, impact, wheels, trick, ...(ground ? { ground } : {}) });
  }

  private tryRail(oldY: number) {
    const board = this.state;
    const railY = RAIL.height + 0.006;
    const front = board.x + Math.cos(board.yaw) * TRUCK_X;
    const rear = board.x - Math.cos(board.yaw) * TRUCK_X;
    const lateralSpread = Math.abs(Math.sin(board.yaw) * TRUCK_X);
    if (oldY < railY || board.y > railY || board.speed < 0.12
      || Math.abs(board.z - RAIL.z) + lateralSpread > 0.010
      || Math.min(front, rear) < RAIL.minX || Math.max(front, rear) > RAIL.maxX
      || Math.abs(board.pitch) > 0.23 || Math.abs(wrap(board.roll)) > 0.26) return false;

    board.phase = 'grinding';
    board.y = railY;
    board.z = RAIL.z;
    board.yaw = Math.cos(board.yaw) > 0 ? 0 : Math.PI;
    board.pitch = 0;
    board.roll = 0;
    this.grindStarted = true;
    this.events.push({ type: 'grind', tick: board.tick });
    return true;
  }

  private grind(input: Readonly<BoardInput>) {
    const board = this.state;
    if (input.pop > 0) {
      this.pop(input);
      return;
    }
    this.move(board.speed * STEP);
    board.speed = Math.max(0.08, board.speed - 0.18 * STEP);
    if (board.x < RAIL.minX + TRUCK_X || board.x > RAIL.maxX - TRUCK_X) {
      board.phase = 'airborne';
      this.verticalSpeed = 0;
      this.pitchRate = -1.2;
      this.rollRate = 0;
      this.rotation = 0;
      this.airYaw = 0;
      this.yawRate = 0;
      this.popEnd = undefined;
      this.flightTime = 0;
      this.flipDirection = 0;
      this.caught = true;
    }
  }

  private wheelSupport() {
    return this.support(WHEELS, -RIDE_HEIGHT);
  }

  private deckSupport() {
    return this.support(DECK_CORNERS, -0.002);
  }

  private support(points: readonly (readonly [number, number])[], localY: number, heights?: number[]) {
    const board = this.state;
    const cosRoll = Math.cos(board.roll);
    const sinRoll = Math.sin(board.roll);
    const cosPitch = Math.cos(board.pitch);
    const sinPitch = Math.sin(board.pitch);
    const cosYaw = Math.cos(board.yaw);
    const sinYaw = Math.sin(board.yaw);
    let floor = -Infinity;
    for (const [x, z] of points) {
      const rolledY = localY * cosRoll - z * sinRoll;
      const rolledZ = localY * sinRoll + z * cosRoll;
      const pitchedX = x * cosPitch - rolledY * sinPitch;
      const pitchedY = x * sinPitch + rolledY * cosPitch;
      const worldX = board.x + pitchedX * cosYaw - rolledZ * sinYaw;
      const worldZ = board.z + pitchedX * sinYaw + rolledZ * cosYaw;
      const height = this.onSurface(worldX, worldZ) ? this.heightAt(worldX, worldZ) - pitchedY : -Infinity;
      floor = Math.max(floor, height);
      heights?.push(height);
    }
    return floor;
  }

  private bail(reason: Extract<BoardEvent, { type: 'bail' }>['reason'], ground?: GroundContact) {
    const board = this.state;
    board.phase = 'bailed';
    this.fellOffBench = reason === 'edge';
    this.verticalSpeed = this.fellOffBench ? Math.min(this.verticalSpeed, 0.04) : 0.28;
    this.rollRate = Math.sign(this.rollRate || board.z || 1) * 8;
    this.pitchRate = 5;
    board.speed *= reason === 'edge' ? 0.85 : 0.4;
    this.events.push({ type: 'bail', tick: board.tick, reason, ...(ground ? { ground } : {}) });
  }

  private tumble() {
    const board = this.state;
    if (board.y < -0.23) return;
    board.speed *= this.fellOffBench ? 0.992 : 0.969;
    this.move(board.speed * STEP);
    this.verticalSpeed -= GRAVITY * STEP;
    board.y += this.verticalSpeed * STEP;
    board.pitch += this.pitchRate * STEP;
    board.roll += this.rollRate * STEP;

    if (!this.fellOffBench && !this.onSurface(board.x, board.z)) this.fellOffBench = true;
    if (this.fellOffBench) return;
    const floor = this.contactLanding ? flatgroundSupport(board.pitch, board.roll).height
      : Math.max(this.wheelSupport(), this.deckSupport());
    if (board.y < floor) {
      board.y = floor;
      this.verticalSpeed = Math.abs(this.verticalSpeed) > 0.2 ? -this.verticalSpeed * 0.18 : 0;
      this.pitchRate *= 0.73;
      this.rollRate *= 0.73;
    }
  }
}
