// Standalone audit. No production planner, interval transition or sign transfer.
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { spanBound, capacityBound, singletonBound } from './span.mjs'

// Shortest path on the physical vertex chain for a complete labeling.
// Reflecting the opposite side gives its mirror with future senses reversed.
function vertexMinimum(gaps, word) {
  const start = [0]
  for (const g of gaps) start.push(start.at(-1) + g)
  const queue = [[start, 0]], seen = new Set()
  for (const [x, steps] of queue) {
    const hinges = new Map()
    for (let i = 1; i < x.length - 1; i++) {
      const a = x[i-1], h = x[i], b = x[i+1]
      if ((a < h) === (b < h)) continue
      const sense = (a < h) === (word[i-1] === 'M')
      if (!hinges.has(h)) hinges.set(h, sense)
      else if (hinges.get(h) !== sense) hinges.set(h, null)
    }
    if (hinges.size === 0) return steps
    next: for (const [h, sense] of hinges) {
      if (sense === null) continue
      for (let j = 1; j < x.length; j++)
        if ((x[j-1]-h) * (x[j]-h) < 0) continue next
      const child = x.map(v => Math.abs(v-h))
      const id = child.join(',')
      if (seen.has(id)) continue
      seen.add(id)
      queue.push([child, steps+1])
    }
  }
  return Infinity
}

function directSpan(word) {
  let sum = 0
  for (const start of [0, 1]) {
    const walk = [0]
    for (let i = start; i < word.length; i += 2)
      walk.push(walk.at(-1) + (word[i] === 'M' ? 1 : -1))
    sum += Math.max(...walk) - Math.min(...walk)
  }
  return sum
}

function census(unit) {
  const hash = createHash('sha256')
  const stats = {inputs:0, feasible:0, width:0, span:0, capacity:0, singleton:0}
  for (let n = 0; n <= (unit ? 10 : 4); n++) {
    const width = Math.ceil(Math.log2(n+1))
    for (let code = 0; code < (unit ? 1 : 3**(n+1)); code++) {
      const gaps = [...code.toString(3).padStart(n+1, '0')].map(d => Number(d)+1)
      const cache = new Map()
      // Compute the two minima independently. Their best words may differ.
      function exhaustive(s) {
        if (cache.has(s)) return cache.get(s)
        if (!s.includes('?')) {
          const cost = vertexMinimum(gaps, s)
          cache.set(s, [cost, directSpan(s)])
        } else {
          const [a,b] = exhaustive(s.replace('?', 'M'))
          const [c,d] = exhaustive(s.replace('?', 'V'))
          cache.set(s, [Math.min(a,c), Math.min(b,d)])
        }
        return cache.get(s)
      }
      for (let i = 0; i < 3**n; i++) {
        const s = n ? [...i.toString(3).padStart(n,'0')].map(d => 'MV?'[d]).join('') : ''
        const [cost, span] = exhaustive(s)
        const a = spanBound(s), b = capacityBound(s), c = singletonBound(s)
        const base = Math.max(width,a)
        if (a !== span || base > b || b > c || c > cost)
          throw Error(JSON.stringify({gaps,s,cost,span,a,b,c}))
        stats.inputs++
        if (Number.isFinite(cost)) stats.feasible++
        if (width === cost) stats.width++
        if (base === cost) stats.span++
        if (b === cost) stats.capacity++
        if (c === cost) stats.singleton++
        hash.update(Uint8Array.of(n, ...gaps, ...[...s].map(x => 'MV?'.indexOf(x)),
          a, b, c, Number.isFinite(cost) ? cost : 255))
      }
    }
  }
  return { ...stats, sha256:hash.digest('hex') }
}

const unit = census(true), mixed = census(false)
console.log({unit,mixed})
for (const fn of [spanBound,capacityBound,singletonBound]) {
  assert.equal(fn(''), 0)
  assert.throws(() => fn('MX?'), TypeError)
  assert.throws(() => fn(null), TypeError)
}
assert.equal(spanBound('M???V??'), 3)
assert.equal(capacityBound('M???V??'), 4)
assert.equal(capacityBound('?M???M?'), 3)
assert.equal(singletonBound('?M???M?'), 4)
// An only pivot of its parity can still retire the other arm if no
// earlier pivot occurred. Projecting MV here would incorrectly add one.
assert.equal(vertexMinimum([1,1,1,1], 'MMV'), 2)
assert.equal(vertexMinimum([1,1,1], 'MV'), 2)
assert.equal(singletonBound('MMV'), 2)
assert.deepEqual(unit, {
  inputs:88573, feasible:88573, width:56801, span:75729, capacity:76329, singleton:77725,
  sha256:'d32ab85de858f18a7d51726da23491a8ffa40175114dc58827c106634c3a2fce',
})
assert.deepEqual(mixed, {
  inputs:22143, feasible:10305, width:7277, span:7897, capacity:7897, singleton:7897,
  sha256:'4c02a363c0055089afc118c8b90a4176e36ee09b324681bd7f1abfdc7e0dd85c',
})

// The bound need not be exact. Either choice at this one hole costs >=6.
assert.equal(singletonBound('MMMM?MV'), 5)
assert.equal(Math.min(...['M','V'].map(c =>
  vertexMinimum(Array(8).fill(1), 'MMMM' + c + 'MV'))), 6)

// Simulate prescribed hinges directly on original unit vertices.
// All panels remain unit length and no integer hinge can split one.
function scriptAllowed(n, pins, hinges) {
  const x = Array.from({length:n+1}, (_,i) => i)
  let bends = 0
  for (const h of hinges) {
    const senses = new Set()
    let fresh = 0
    for (let i = 1; i < n; i++) {
      if (x[i] !== h || x[i-1] === x[i+1]) continue
      fresh++
      if (pins[i-1] !== '?') senses.add((pins[i-1] === 'M') === (x[i-1] < h))
    }
    if (senses.size > 1 || !fresh) return false
    bends += fresh
    for (let i = 0; i <= n; i++) if (x[i] < h) x[i] = 2*h - x[i]
  }
  return bends === n-1
}

let separated = 0
for (let k = 3; k <= 12; k++) {
  const n = 2**k
  const halves = Array.from({length:k}, (_,i) => n - n/2**(i+1))
  for (let a = 2; 3*a < n; a *= 2) {
    const pins = Array(n-1).fill('?')
    pins[a-1] = pins[3*a-1] = 'M'
    assert.equal(capacityBound(pins.join('')), k)
    assert.equal(singletonBound(pins.join('')), k+1)
    assert.equal(scriptAllowed(n, pins, halves), false)
    assert.equal(scriptAllowed(n, pins, [a, ...halves]), true)
    pins[3*a-1] = 'V'
    assert.equal(singletonBound(pins.join('')), k)
    assert.equal(scriptAllowed(n, pins, halves), true)
    separated++
  }
}
assert.equal(separated, 55)
console.log({separated})
