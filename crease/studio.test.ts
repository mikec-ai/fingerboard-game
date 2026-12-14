import test from 'node:test'
import assert from 'node:assert/strict'
import { twoEnds } from './strip/two-ends.ts'
import { verify } from './strip/verify.ts'
import { sample } from './studio/diagram.ts'

test('sampled poses preserve unit lengths and converge to each verified endpoint', () => {
  for (const s of ['MMMMVVM','MMVVMVMM','MMVVVMMVVVMMMVV']) {
    const trace = verify(s, twoEnds(s))
    trace.moves.forEach((move,i) => {
      for (const t of [0,0.2,0.5,0.9,1-1e-8]) {
        const {point, x} = sample(trace, i+t)
        const [u,v] = point(move.at)
        assert.equal(u, move.at)
        assert.equal(v, 0)
        const coords = x.map(point)
        coords.forEach(([x,y],j) => {
          if (j > 0) {
            const [a,b] = coords[j-1]
            assert.ok(Math.abs(Math.hypot(x-a,y-b)-1) < 1e-9)
          }
          if (t > 0.99) assert.ok(Math.abs(x-trace.frames[i+1].x[j])+Math.abs(y) < 1e-9)
        })
      }
    })
  }
})
