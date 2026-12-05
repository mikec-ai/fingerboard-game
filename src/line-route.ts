import { CURB, RAIL } from './contracts.ts';
import type { BoardSnapshot } from './contracts.ts';
import type { ResetPosition } from './simulation.ts';

export interface LinePoint {
  x: number;
  z: number;
}

export type ViewDirection = 'right' | 'left';
export const DEFAULT_LINE_PACE_SCALE = 0.74;

export interface LineRoute {
  id: string;
  name: string;
  start: LinePoint;
  finish: LinePoint;
  pace: number;
}

const curbCenter = (CURB.minZ + CURB.maxZ) / 2;

export const LINE_PRESETS: readonly LineRoute[] = [
  { id: 'tape', name: 'Tape Lane', start: { x: -0.34, z: 0 }, finish: { x: 0.48, z: 0 }, pace: 0.39 },
  { id: 'curb', name: 'Curb Cut', start: { x: -0.34, z: curbCenter }, finish: { x: 0.48, z: curbCenter }, pace: 0.46 },
  { id: 'rail', name: 'Rail Run', start: { x: -0.34, z: RAIL.z }, finish: { x: 0.48, z: RAIL.z }, pace: 0.44 },
];

export function lineSpawn(line: LineRoute): ResetPosition {
  const { start, finish } = line;
  return { ...start, yaw: Math.atan2(finish.z - start.z, finish.x - start.x), speed: 0 };
}

export function lineComplete(line: LineRoute, board: Pick<BoardSnapshot, 'x' | 'z' | 'phase'>) {
  const dx = line.finish.x - line.start.x;
  const dz = line.finish.z - line.start.z;
  const remaining = (line.finish.x - board.x) * dx + (line.finish.z - board.z) * dz;
  return remaining <= 0 && board.phase === 'rolling';
}

export function linePush(line: LineRoute, speed: number, paceScale = DEFAULT_LINE_PACE_SCALE) {
  // Match the board's rolling loss at cruising speed. The remaining term
  // lets the model accelerate after a landing costs momentum.
  return Math.max(0, Math.min(1, 0.12 + (line.pace * paceScale - speed) * 3.3));
}

export function lineSteer(line: LineRoute, board: BoardSnapshot, lean: number) {
  if (board.phase !== 'rolling') return lean;
  const { yaw } = lineSpawn(line);
  const offset = -(board.x - line.start.x) * Math.sin(yaw) + (board.z - line.start.z) * Math.cos(yaw);
  const correction = Math.max(-0.27, Math.min(0.27, -offset * 3.4));
  const error = yaw + correction - board.yaw;
  const headingError = Math.atan2(Math.sin(error), Math.cos(error));
  const assist = Math.max(-0.38, Math.min(0.38, headingError * 1.7));
  return Math.max(-1, Math.min(1, lean + (1 - Math.abs(lean)) * assist));
}
