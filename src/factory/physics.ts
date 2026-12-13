interface Point {
  x: number;
  z: number;
}

interface Level {
  ball: Point;
  bell: Point;
}

export const levels: Level[] = [
  { ball: { x: 1.1, z: 1.4 }, bell: { x: 5, z: -1.3 } },
  { ball: { x: 0.65, z: -1 }, bell: { x: 5, z: 1.9 } },
  { ball: { x: 1.55, z: 2.15 }, bell: { x: 3.1, z: -2.05 } },
];

const START_X = -5.75;
const START_Y = 1.48;
const END_X = -2.3;
const MARBLE_RADIUS = 0.30;
const BELL_RADIUS = 0.82;
const DROP = START_Y - MARBLE_RADIUS;
const LENGTH = Math.hypot(END_X - START_X, DROP);
// Four centimeters per scene unit, shown at one third real time. A solid
// sphere rolling without slip accelerates at 5/7 of g along the incline.
const GRAVITY = 9.81 / 0.04 / 9;
const ACCELERATION = (5 / 7) * GRAVITY * DROP / LENGTH;
const DURATION = Math.sqrt(2 * LENGTH / ACCELERATION);

export function descent(seconds: number) {
  const time = Math.max(0, Math.min(seconds, DURATION));
  const fraction = (time / DURATION) ** 2;
  return {
    x: START_X + (END_X - START_X) * fraction,
    y: START_Y - DROP * fraction,
    speed: ACCELERATION * time,
    done: time === DURATION,
  };
}

// One impact, one release. Rotating or carrying Amber preserves the stored
// speed. The receiving marble has the same mass as the incoming one.
export class AmberCharge {
  private stored = 0;

  get speed() {
    return this.stored;
  }

  capture(speed: number) {
    if (this.stored === 0 && Number.isFinite(speed) && speed > 0) this.stored = speed;
  }

  release() {
    const speed = this.stored;
    this.stored = 0;
    return speed;
  }
}

function distanceToEdge(position: number, direction: number, limit: number) {
  if (direction === 0) return Infinity;
  return (Math.sign(direction) * limit - position) / direction;
}

export function shoot({ ball, bell }: Level, angle: number, speed: number, seconds: number) {
  if (speed <= 0 || !Number.isFinite(speed)) return { ...ball, hit: false, done: true };

  const dx = Math.cos(angle);
  const dz = Math.sin(angle);
  const toBellX = bell.x - ball.x;
  const toBellZ = bell.z - ball.z;
  // Intersect the entire path with the bell expanded by the marble radius.
  // Absolute elapsed time gives the same first contact even across a slow frame.
  const along = dx * toBellX + dz * toBellZ;
  const across = dx * toBellZ - dz * toBellX;
  const halfChordSquared = (BELL_RADIUS + MARBLE_RADIUS) ** 2 - across ** 2;
  const contact = along >= 0 && halfChordSquared >= 0
    ? Math.max(0, along - Math.sqrt(halfChordSquared))
    : Infinity;
  const edge = Math.min(distanceToEdge(ball.x, dx, 8), distanceToEdge(ball.z, dz, 5.5));
  const distance = Math.min(speed * Math.max(0, seconds), contact, edge);
  return {
    x: ball.x + dx * distance,
    z: ball.z + dz * distance,
    hit: distance === contact,
    done: distance === contact || distance === edge,
  };
}
