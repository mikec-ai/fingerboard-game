import { STEP } from './contracts.ts';

// Only real time is scaled. Every physics tick still integrates the same STEP.
export class FixedStepClock {
  private remainder = 0;

  reset() {
    this.remainder = 0;
  }

  advance(seconds: number, playbackRate: number, tick: () => void): number {
    this.remainder += Math.min(0.08, Math.max(0, seconds)) * playbackRate;
    while (this.remainder + Number.EPSILON >= STEP) {
      this.remainder = Math.max(0, this.remainder - STEP);
      tick();
    }
    return this.remainder / STEP;
  }
}
