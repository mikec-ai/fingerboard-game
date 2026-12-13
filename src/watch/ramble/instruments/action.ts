// A crown turns freely backwards. Keep less than one tooth of winding
// between clicks so trembling over a detent cannot repeatedly advance it.
const tau = Math.PI * 2;
const tooth = tau / 36;
const sector = tau / 3;
const epsilon = 1e-8;
export class Crown {
  private last?: number;
  private advance = 0;
  private pawl = 0;
  get fraction() {
    return this.advance / tau;
  }
  get clicks() {
    return Math.floor((this.advance + epsilon) / sector);
  }
  get done() {
    return this.clicks === 3;
  }
  sample(x: number, y: number, deadZone: number) {
    // Regrip on leaving the hub. A drag straight through the axle must
    // never count as half a revolution.
    if (Math.hypot(x, y) < deadZone) return this.release();
    const angle = Math.atan2(y, x);
    if (this.last !== undefined) {
      const delta = angle - this.last;
      this.rotate(Math.atan2(Math.sin(delta), Math.cos(delta)));
    }
    this.last = angle;
  }
  rotate(delta: number) {
    this.advance = Math.min(tau, Math.max(this.pawl, this.advance + delta));
    this.pawl = Math.floor((this.advance + epsilon) / tooth) * tooth;
  }
  release() {
    this.last = undefined;
  }
}

const initial = 18,
  ideal = 68,
  tolerance = 4;
export const beatRate = 1.625;
export class Regulator {
  setting = initial;
  restore() {
    this.setting = ideal;
    this.steady = 3;
  }
  private steady = 0;
  get deviation() {
    const delta = this.setting - ideal;
    if (Math.abs(delta) <= tolerance) return 0;
    return Math.sign(delta) * Math.min(1, (Math.abs(delta) - tolerance) / (ideal - initial - tolerance));
  }
  get beats() {
    return Math.floor(this.steady + epsilon);
  }
  get done() {
    return this.beats === 3;
  }
  set(value: number) {
    if (this.done) return;
    this.setting = Math.max(0, Math.min(100, value));
    if (this.deviation) this.steady = 0;
  }
  advance(dt: number) {
    // The adjustment has to stay in tune for three consecutive beats.
    if (!this.deviation) this.steady = Math.min(3, this.steady + Math.max(0, dt) * beatRate);
  }
}
