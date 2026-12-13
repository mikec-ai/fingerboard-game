// The pitch circumference, not the outside radius, controls tooth speed.
// Locations are clockwise degrees from the six o'clock position.
export interface MovementPlan {
  teeth: number;
  pitchRadius: number;
  secondsPerTurn: number;
  balanceAngle: number;
  wheels: readonly [degrees: number, teeth: number, spokes: number][];
}
export const movement: MovementPlan = {
  teeth: 40,
  pitchRadius: 10.4,
  secondsPerTurn: 160,
  balanceAngle: -13,
  wheels: [
    [22, 12, 6],
    [52, 9, 5],
    [85, 12, 5],
    [122, 11, 6],
    [153, 9, 4],
    [184, 12, 7],
    [215, 9, 4],
    [246, 12, 6],
    [281, 10, 5],
    [311, 12, 5],
  ],
};
export function engagement(plan: MovementPlan, degrees: number, teeth: number) {
  const angle = (degrees * Math.PI) / 180;
  const ratio = plan.teeth / teeth;
  const radius = plan.pitchRadius / ratio;
  const offset = plan.pitchRadius + radius + 0.065;
  return {
    radius,
    angle,
    x: offset * Math.sin(angle),
    z: offset * Math.cos(angle),
    rotation: (driver: number) => angle + Math.PI + Math.PI / teeth + (angle - driver) * ratio,
  };
}
