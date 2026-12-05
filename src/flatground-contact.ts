import type { BoardPose, DeckContact, Wheel } from './contracts.ts';

export const AXLE_OFFSET = 0.028;
export const WHEEL_RADIUS = 0.0042;
export const WHEEL_NAMES = ['tail-left', 'tail-right', 'nose-left', 'nose-right'] as const satisfies readonly Wheel[];
export const CONTACT_TOLERANCE = 0.00025;
const AXLE_HEIGHT = -0.0098;
const WHEEL_LATERAL_OFFSET = 0.0143;
const DECK_HALF_LENGTH = 0.0485;
const GRIP_TOP = 0.001685;

const AXLES = [
  [-AXLE_OFFSET, -WHEEL_LATERAL_OFFSET], [-AXLE_OFFSET, WHEEL_LATERAL_OFFSET],
  [AXLE_OFFSET, -WHEEL_LATERAL_OFFSET], [AXLE_OFFSET, WHEEL_LATERAL_OFFSET],
] as const;

// Axial offset and radius of the rounded tyre, in meters. The outer face of
// each wheel mirrors the other side. See the starter board Blender source.
const TYRE = [
  [-0.00225, 0.00268], [-0.00212, 0.00321], [-0.00189, 0.00369], [-0.00164, 0.00401],
  [-0.00131, 0.00415], [-0.001, WHEEL_RADIUS], [0.001, WHEEL_RADIUS], [0.00139, 0.00413],
  [0.00176, 0.00394], [0.00202, 0.00361], [0.00219, 0.00325], [0.00223, 0.00272],
] as const;

function deckCrossSection(x: number) {
  const start = x > 0 ? 0.0289 : 0.0305;
  const kick = Math.min(1, Math.max(0, (Math.abs(x) - start) / (DECK_HALF_LENGTH - start)));
  return {
    height: (x > 0 ? 0.0067 : 0.006) * kick ** 1.53,
    concavity: 0.00122 / 0.017 ** 2 * (1 - 0.31 * kick),
  };
}

export function starterGripHeight(contact: Readonly<DeckContact>) {
  const { height, concavity } = deckCrossSection(contact.x);
  return GRIP_TOP + height + concavity * Math.min(Math.abs(contact.z), 0.017) ** 2;
}

function deckSections(halfLength: number, halfWidth: number, heightOffset: number) {
  const sections = [];
  // Sample more closely at both kicks, where the rounded deck changes fastest.
  for (let section = 0; section <= 62; section++) {
    const x = -Math.cos(Math.PI * section / 62) * halfLength;
    const { height, concavity } = deckCrossSection(x);
    const radius = x > 0 ? 0.0158 : 0.0152;
    const outline = Math.max(0, (Math.abs(x) - (halfLength - radius)) / radius);
    const width = halfWidth * Math.sqrt(Math.max(0.00028, 1 - outline ** 2));
    sections.push({ x, width, height: heightOffset + height, concavity });
  }
  return sections;
}

const UNDERSIDE = deckSections(DECK_HALF_LENGTH, 0.017, -0.001125);
const TOPSIDE = [
  ...deckSections(DECK_HALF_LENGTH, 0.017, 0.001125),
  ...deckSections(0.04784, 0.01638, GRIP_TOP),
];

function localUp(pitch: number, roll: number) {
  const cosPitch = Math.cos(pitch);
  return { x: Math.sin(pitch), y: Math.cos(roll) * cosPitch, z: -Math.sin(roll) * cosPitch };
}

function wheelHeights(up: ReturnType<typeof localUp>) {
  const radial = Math.hypot(up.x, up.y);
  let left = 0;
  let right = 0;
  for (const [axial, radius] of TYRE) {
    left = Math.max(left, radius * radial + axial * up.z);
    right = Math.max(right, radius * radial - axial * up.z);
  }
  const axleHeight = -AXLE_HEIGHT * up.y;
  return AXLES.map(([x, z]) => axleHeight - x * up.x - z * up.z + (z < 0 ? left : right));
}

export function flatgroundWheelSupport(pitch: number, roll: number) {
  return Math.max(...wheelHeights(localUp(pitch, roll)));
}

export function flatgroundSupport(pitch: number, roll: number) {
  const up = localUp(pitch, roll);
  let deckHeight = -Infinity;
  for (const section of up.y > 0 ? UNDERSIDE : TOPSIDE) {
    // Minimize vertical projection across the concave width of this section.
    const edge = up.z > 0 ? -section.width : section.width;
    const z = up.y > 0
      ? Math.max(-section.width, Math.min(section.width, -up.z / (2 * section.concavity * up.y)))
      : edge;
    const y = section.height + section.concavity * z ** 2;
    deckHeight = Math.max(deckHeight, -(section.x * up.x + y * up.y + z * up.z));
  }
  const wheels = wheelHeights(up);
  return { height: Math.max(deckHeight, ...wheels), deckHeight, wheels };
}

type VerticalPose = Pick<BoardPose, 'pitch' | 'roll' | 'y'>;

export function flatgroundTouchdown(start: VerticalPose, end: VerticalPose) {
  const finish = flatgroundSupport(end.pitch, end.roll);
  if (end.y > finish.height) return undefined;

  // Find the first plane crossing between the two integrated poses. The
  // regular simulation tick still bounds the accuracy of the interpolation.
  let lower = 0;
  let upper = 1;
  let contact = finish;
  if (start.y >= flatgroundSupport(start.pitch, start.roll).height) {
    for (let iteration = 0; iteration < 10; iteration++) {
      const fraction = (lower + upper) / 2;
      const pitch = start.pitch + (end.pitch - start.pitch) * fraction;
      const roll = start.roll + (end.roll - start.roll) * fraction;
      const y = start.y + (end.y - start.y) * fraction;
      const support = flatgroundSupport(pitch, roll);
      if (y > support.height) lower = fraction;
      else {
        upper = fraction;
        contact = support;
      }
    }
  }
  return {
    fraction: upper,
    height: contact.height,
    deck: contact.height - contact.deckHeight <= CONTACT_TOLERANCE,
    wheels: WHEEL_NAMES.filter((_, index) => contact.height - contact.wheels[index] <= CONTACT_TOLERANCE),
  };
}
