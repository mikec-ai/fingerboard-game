// Meters and radians. Y is up, +X is forward at neutral yaw, +Z is
// toward the camera. Pitch lifts the nose; roll rotates about the deck.
export const TICK_RATE = 120;
export const STEP = 1 / TICK_RATE;
export const MAX_TRACE_TICKS = 60 * TICK_RATE;
export const RIDE_HEIGHT = 0.014;
export const WHEEL_SPIN_RADIUS = 0.006;

export const BENCH = { minX: -0.52, maxX: 0.58, halfWidth: 0.27 };
export const CURB = { minX: 0.085, maxX: 0.235, minZ: 0.0725, maxZ: 0.1375, height: 0.025 };
export const RAIL = { minX: 0.02, maxX: 0.24, z: -0.085, height: 0.036 };

export interface BoardInput {
  push: number;
  steer: number;
  load: number;
  pop: number;
  popEnd?: 'nose' | 'tail';
  contact?: DeckContact;
  // Signed rear-finger sweep along the board's local +Z axis.
  scoop?: number;
  scoopContact?: DeckContact;
  guide?: DeckGuide;
  flick: number;
  flickContact?: DeckContact;
  catch: boolean;
  catchContact?: DeckContact;
}

export interface DeckContact { x: number; z: number }
export interface DeckGuide extends DeckContact { strength: number }

export const NEUTRAL_INPUT: Readonly<BoardInput> = {
  push: 0, steer: 0, load: 0, pop: 0, flick: 0, catch: false,
};

export type BoardPhase = 'rolling' | 'airborne' | 'grinding' | 'bailed';

export interface BoardPose {
  x: number;
  y: number;
  z: number;
  yaw: number;
  pitch: number;
  roll: number;
  wheelSpin: number;
}

export interface BoardSnapshot extends BoardPose {
  tick: number;
  phase: BoardPhase;
  speed: number;
}

export type Stance = 'regular' | 'goofy';
export type Trick = 'Ollie' | 'Nollie' | 'Kickflip' | 'Heelflip' | '360 Flip' | 'Switch 360 Flip' | '50–50'
  | 'Switch Ollie' | 'Switch Nollie' | 'Switch Kickflip' | 'Switch Heelflip';

export type Wheel = 'tail-left' | 'tail-right' | 'nose-left' | 'nose-right';
export interface GroundContact { fraction: number; deck: boolean; wheels: Wheel[] }

export type BoardEvent =
  | { type: 'deck-strike'; tick: number; end: 'tail' | 'nose'; speed: number; impulsePerMass: number }
  | { type: 'pop'; tick: number; fromStrike?: true }
  | { type: 'scoop'; tick: number; contact: DeckContact; lateralImpulsePerMass: number; lateralLaunchSpeed: number; yawRateDelta: number }
  | { type: 'guide'; tick: number; contact: DeckContact; impulsePerMass: number }
  | { type: 'flick'; tick: number; contact?: DeckContact; rollRateDelta: number }
  | { type: 'catch'; tick: number; contact?: DeckContact; rollRateDelta?: number; yawRateDelta?: number; pitchRateDelta?: number }
  | { type: 'grind'; tick: number }
  | { type: 'land'; tick: number; impact: number; wheels?: Wheel[]; trick?: Trick; ground?: GroundContact }
  | { type: 'bail'; tick: number; reason: 'edge' | 'curb' | 'angle'; ground?: GroundContact };
