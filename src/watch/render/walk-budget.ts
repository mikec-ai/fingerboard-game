// Keep the DOM and input in CSS pixels. On dense displays, reduce just the
// 3D drawing buffer after sustained missed frames. A single shader compile,
// app switch or resize should never change quality. Avoid reallocating at
// every doorway by keeping the decision for the rest of this walk.
export function walkBudget() {
  let slow = 0,
    limited = false;
  return {
    get limited() {
      return limited;
    },
    sample(dt?: number) {
      if (dt === undefined) {
        const previous = limited;
        slow = 0;
        limited = false;
        return previous;
      }
      if (limited || dt <= 0 || !Number.isFinite(dt)) return false;
      slow = Math.max(0, slow + (dt > 1 / 25 ? 1 : -2));
      if (slow < 22) return false;
      limited = true;
      return true;
    },
    ratio(width: number, height: number, density: number) {
      return Math.min(density, limited ? 1.4 : 2, Math.sqrt(2300000 / (width * height)));
    },
  };
}
