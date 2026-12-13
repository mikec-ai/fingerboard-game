// Seconds of screen time. The release drives the animation, reserve and
// sound from one contact event regardless of frame rate or village speed.
export const score = { dive: 4.9, reach: 8.35, town: 11.65, end: 15 } as const;
const strike = 0.66,
  cycle = 1.68;
export function ease(t: number, a: number, b: number) {
  const x = Math.max(0, Math.min(1, (t - a) / (b - a)));
  return x * x * (3 - 2 * x);
}

export function stroke(age: number) {
  const t = age - strike;
  return {
    press: ease(age, 0, strike) * (1 - ease(t, 0.14, 0.94)),
    turn:
      ease(t, 0, 0.32) +
      0.041 *
        Math.sin(Math.max(t, 0) * 33) *
        Math.exp(-Math.abs(t - 0.32) * 8) *
        ease(t, 0.28, 0.35) *
        (1 - ease(t, 0.55, 0.94)),
    impulse: t < 0 ? 0 : Math.exp(-Math.max(0, t - 0.09) * 3.3),
    busy: age >= 0 && age < cycle,
  };
}

export class Performance {
  time = 0;
  // In the hands-on view only the keeper's own clock runs.
  playing = true;
  private start = score.reach as number;
  private ticks = 0;
  private fired = false;
  private clock = 0;

  constructor(at = 0, manual = false) {
    this.time = this.clock = Math.min(score.end, Math.max(0, at));
    if (manual) this.work();
    this.fired = this.clock >= this.start + strike;
  }
  get chamber() {
    return !this.playing || (this.time >= score.dive && this.time < score.town);
  }
  get finished() {
    return this.playing && this.time >= score.end;
  }
  get canFollow() {
    return !this.playing && this.fired && !this.state.busy;
  }
  get state() {
    const { turn, ...pose } = stroke(this.clock - this.start);
    return {
      ...pose,
      seconds: this.clock,
      sinceRelease: this.fired ? this.clock - this.start - strike : -1,
      turns: this.ticks + turn,
    };
  }
  work() {
    this.playing = false;
    if (this.clock < this.start) this.start = Infinity;
  }
  touch() {
    if (!this.chamber) return;
    this.work();
    if (this.state.busy) return;
    if (this.fired) this.ticks++;
    this.start = this.clock;
    this.fired = false;
  }
  advance(dt: number) {
    this.clock += dt;
    if (this.playing) this.time = Math.min(score.end, this.time + dt);
    if (this.clock < this.start + strike || this.fired) return false;
    this.fired = true;
    return true;
  }
}
