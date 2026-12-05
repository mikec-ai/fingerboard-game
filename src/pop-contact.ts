import { RIDE_HEIGHT, STEP } from './contracts.ts';
import type { BoardInput } from './contracts.ts';
import { AXLE_OFFSET, WHEEL_RADIUS } from './flatground-contact.ts';

// Side profile of the starter GLB, in meters. The single-axis solver treats
// the wheels as circles and the centerline of each kick as the strike surface.
const AXLE_Y = WHEEL_RADIUS - RIDE_HEIGHT;
const TIP_X = 0.0485;
const UNDERSIDE = 0.001125;
export const PITCH_INERTIA_PER_MASS = 0.00048;
const DECK_RESTITUTION = 0.60;
const FINGER_IMPULSE_PER_MASS = 10;
const PULSE_DECAY = 22;

type End = NonNullable<BoardInput['popEnd']>;

function lowestDeckPoint(pitch: number, end: End) {
  const kickStart = end === 'tail' ? 0.0305 : 0.0289;
  const kickHeight = end === 'tail' ? 0.006 : 0.0067;
  const sin = Math.sin(pitch);
  const cos = Math.cos(pitch);
  // The tangent gives the first possible point of contact, including at low
  // pitch angles where the middle of the kick is below its raised tip.
  const slope = Math.tan(pitch) * (TIP_X - kickStart) / (1.53 * kickHeight);
  const fraction = Math.min(1, Math.max(0, slope) ** (1 / 0.53));
  const x = -(kickStart + fraction * (TIP_X - kickStart));
  const y = kickHeight * fraction ** 1.53 - UNDERSIDE;
  return { x: x * cos - y * sin, y: x * sin + y * cos };
}

export function pivotHeight(pitch: number) {
  const angle = Math.abs(pitch);
  return WHEEL_RADIUS + AXLE_OFFSET * Math.sin(angle) - AXLE_Y * Math.cos(angle);
}

export function fingerLever(end: End, x: number) {
  const distance = (end === 'tail' ? -x : x) - AXLE_OFFSET;
  return Math.min(TIP_X - AXLE_OFFSET, Math.max(0, distance));
}

export function measureSnap(input: Readonly<BoardInput>, end: End) {
  // Estimate a downward fingertip impulse from the touchscreen input. Use
  // moments about the supporting axle while both sides of that axle touch.
  const contact = input.contact ?? { x: end === 'tail' ? -0.044 : 0.044, z: 0 };
  const lever = fingerLever(end, contact.x);
  const pivotInertia = PITCH_INERTIA_PER_MASS + AXLE_OFFSET ** 2 + AXLE_Y ** 2;
  const impulsePerMass = FINGER_IMPULSE_PER_MASS * Math.min(input.pop, 1);
  return { contact, lever, impulsePerMass, rate: impulsePerMass * lever / pivotInertia };
}

function gap(pitch: number, end: End) {
  return pivotHeight(pitch) + lowestDeckPoint(pitch, end).y;
}

export function popSupportHeight(pitch: number, end: End) {
  return Math.max(pivotHeight(pitch), -lowestDeckPoint(pitch, end).y);
}

export function advanceSnap(pitch: number, rate: number, end: End, continuousDecay: boolean) {
  const duration = continuousDecay ? -Math.expm1(-PULSE_DECAY * STEP) / PULSE_DECAY : STEP;
  const nextPitch = Math.min(Math.PI / 2, pitch + rate * duration);
  if (gap(nextPitch, end) > 0) {
    return { pitch: nextPitch, rate: rate * Math.exp(-PULSE_DECAY * STEP) };
  }

  let belowStrike = pitch;
  let aboveStrike = nextPitch;
  for (let iteration = 0; iteration < 16; iteration++) {
    const mid = (belowStrike + aboveStrike) / 2;
    if (gap(mid, end) > 0) belowStrike = mid;
    else aboveStrike = mid;
  }
  const strikePitch = aboveStrike;
  // With exponential rate decay, d(rate)/d(pitch) is -PULSE_DECAY. Evaluate
  // the speed at impact so crossing a tick boundary cannot skip decay.
  const strikeRate = continuousDecay ? rate - PULSE_DECAY * (strikePitch - pitch) : rate;
  const contact = lowestDeckPoint(strikePitch, end);
  const wheelX = -AXLE_OFFSET * Math.cos(strikePitch) - AXLE_Y * Math.sin(strikePitch);
  const verticalSpeed = -strikeRate * wheelX;
  const approachSpeed = -(verticalSpeed + strikeRate * contact.x);
  // J/m changes the center velocity. The same impulse times the deck's
  // moment arm changes pitch without requiring a prescribed launch velocity.
  const impulsePerMass = (1 + DECK_RESTITUTION) * approachSpeed
    / (1 + contact.x ** 2 / PITCH_INERTIA_PER_MASS);
  return {
    pitch: strikePitch,
    rate: strikeRate + contact.x * impulsePerMass / PITCH_INERTIA_PER_MASS,
    strike: { approachSpeed, impulsePerMass, verticalSpeed: verticalSpeed + impulsePerMass, momentArm: contact.x },
  };
}
