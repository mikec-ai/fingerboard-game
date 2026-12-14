import { execFileSync } from 'node:child_process'
import assert from 'node:assert/strict'
import { fileURLToPath } from 'node:url'
import { firstCosts } from '../oracle.mjs'
import { search } from '../strip/search.ts'

const cwd = fileURLToPath(new URL('.', import.meta.url))
const lines = execFileSync(process.env.LEAN ?? 'lean', ['--run', 'Strip.lean'],
  { cwd, encoding: 'utf8' }).trim().split('\n')
const masks = lines.filter(line => line.startsWith('mask '))
const axioms = lines.filter(line => !line.startsWith('mask '))
assert.equal(axioms.length, 5)
for (const line of axioms) {
  assert.match(line, /depends on axioms: \[propext, Quot.sound\]$/)
  console.log(line)
}
assert.equal(masks.length, 8190)
for (const [i, line] of masks.entries()) {
  const s = (i+2).toString(2).slice(1).replaceAll('0','M').replaceAll('1','V')
  const openings = new Set(search(s).openings.map(c => c.at))
  const costs = firstCosts(s)
  const mask = Number(line.slice(5))
  for (let h = 1; h <= s.length; h++) {
    const left = 2*h <= s.length+1
    const fits = Boolean(mask & (1 << (h-1)))
    assert.equal(fits, left && openings.has(h), s)
    assert.equal(fits, left && Number.isFinite(costs[h-1]), s)
  }
}
console.log('Lean, interval search and vertex search agree on all 8,190 left-opening masks.')
