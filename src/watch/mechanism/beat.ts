// Both towers and the sound bank follow this phase. A strike begins when
// the phase wraps, including the first frame after a skipped minute.
export function bellBeat(minutes: number) {
  const minute = Math.floor(minutes);
  const quarter = minute % 15 === 0;
  const time = (minutes - minute) * (quarter ? 3 : 1);
  const index = Math.floor(time);
  return { minute, quarter, index, phase: time - index };
}
