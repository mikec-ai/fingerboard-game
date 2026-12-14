// Hill-climb the gap  opt - max(relax, capacity)  (how weak is the best bound?)
import { solve } from './solver.mjs'
import { rng } from './lib.mjs'
import { boundWithRuns as relaxBound } from './relax.mjs'
import { capacityBound } from '../../review/explore/span.mjs'
for (const n of (process.argv[2] ?? '16,24,32,40').split(',').map(Number)) {
  const R = rng(1000 + n), f = w => { const o = solve(w, { cap: 2e5 }).turns, b = Math.max(relaxBound(w), capacityBound(w)); return [o - b, o, b] }
  let best = [-1]
  for (let rs = 0; rs < 5; rs++) { let w = Array.from({ length: n }, () => 'MV?'[(R() * 3) | 0]), v
    try { v = f(w.join('')) } catch { continue }
    for (let it = 0; it < 300; it++) { const u = [...w]; u[(R() * n) | 0] = 'MV?'[(R() * 3) | 0]; if (R() < .3) u[(R() * n) | 0] = 'MV?'[(R() * 3) | 0]
      let x; try { x = f(u.join('')) } catch { continue } if (x[0] >= v[0]) { w = u; v = x } }
    if (v[0] > best[0]) best = [...v, w.join('')] }
  console.log(`n=${n} best gap found ${best[0]} (opt ${best[1]}, bound ${best[2]}) ${best[3]}`)
}
