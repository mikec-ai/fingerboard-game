import type { Stance, Trick } from './contracts.ts';

export interface LandingMotion {
  popEnd?: 'nose' | 'tail';
  stance: Stance;
  switch: boolean;
  grinded: boolean;
  airSeconds: number;
  roll: number;
  yaw: number;
}

const FULL_TURN = Math.PI * 2;

export function recognizeLanding(motion: Readonly<LandingMotion>): Trick | undefined {
  if (motion.grinded) return '50–50';
  if (!motion.popEnd || motion.airSeconds <= 0.17) return undefined;

  const roll = Math.abs(motion.roll);
  const yaw = Math.abs(motion.yaw);
  const oneFlip = Math.abs(roll - FULL_TURN) <= 0.82;
  const fullScoop = Math.abs(yaw - FULL_TURN) <= 0.70;

  // Roll and yaw are signed in board/world coordinates. The camera direction
  // never changes what a completed motion is called.
  const stanceSign = (motion.stance === 'goofy' ? -1 : 1) * (motion.switch ? -1 : 1);
  const signedRoll = motion.roll * stanceSign;
  const signedYaw = motion.yaw * stanceSign;
  if (motion.popEnd === 'tail' && oneFlip && fullScoop && signedRoll > 0 && signedYaw < 0) {
    return motion.switch ? 'Switch 360 Flip' : '360 Flip';
  }
  if (yaw > 0.55) return undefined;
  if (oneFlip && motion.popEnd === 'tail') {
    if (signedRoll > 0) return motion.switch ? 'Switch Kickflip' : 'Kickflip';
    return motion.switch ? 'Switch Heelflip' : 'Heelflip';
  }
  if (roll <= 0.35) {
    if (motion.popEnd === 'nose') return motion.switch ? 'Switch Nollie' : 'Nollie';
    return motion.switch ? 'Switch Ollie' : 'Ollie';
  }
  return undefined;
}
