// Stereo PCM alignment fixture. At 8 kHz the right channel leads the
// left by one quarter-cycle of a 2 kHz calibration tone. A count is
// measured in samples, not bytes. Lane addresses are interleaved L,R.
export function stereoPlan(frames) {
  if (typeof frames !== 'bigint' && !Number.isSafeInteger(frames)) throw new TypeError('invalid frame count')
  const n = 2n * BigInt(frames)
  if (n < 1n) throw new RangeError('expected positive frame count')
  const target = [0, 8192, 8192, 0, 0, -8192, -8192, 0]
  const writes = [{ start: 0n, step: 1n, count: n, value: 0 }]
  // Preclear once. Three workers take every third four-frame packet
  // and deposit only its nonzero samples. Clip each final partial packet.
  const step = 24n
  for (let worker = 0; worker < 3; worker++) {
    for (let i = 0; i < target.length; i++) {
      const start = BigInt(8 * worker + i)
      if (!target[i] || start >= n) continue
      writes.push({ start, step, count: (n - 1n - start) / step + 1n, value: target[i] })
    }
  }
  return { n, writes, target }
}
