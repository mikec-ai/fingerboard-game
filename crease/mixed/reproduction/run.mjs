// Node 24 core needs no npm installation, browser, Lean, Git or repository history.
import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { readdirSync, readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { parseArgs } from 'node:util'

const { values } = parseArgs({ options: {
  lean: { type: 'boolean' }, ui: { type: 'boolean' },
}})
const cwd = fileURLToPath(new URL('../../../', import.meta.url))
const mixed = 'crease/mixed'
const tests = readdirSync(cwd + mixed).filter(f => /\.test\.(mjs|ts)$/.test(f)).sort()
assert.ok(tests.length, 'Missing test sources')

function run(command, ...args) {
  console.log('Running', ...args)
  execFileSync(command, args, { cwd, stdio:'inherit' })
}
run(process.execPath, '--test', ...tests.map(f => mixed + '/' + f))
run(process.execPath, mixed + '/census.mjs')
run(process.execPath, mixed + '/longest.mjs')
run(process.execPath, mixed + '/reproduction/stress.mjs')

// Compare the archived and fresh runs on deterministic fields. Verify timing
// summaries against each run's own raw samples. Never compare speed for equality.
function audit({ sha256, unit, rows }) {
  assert.equal(sha256, '76387369eedda7c650bd59a2f4c66df80d941085bc007d6ed379f4714f8f5500')
  assert.equal(unit, 'ms per call')
  assert.equal(rows.length, 15)
  return rows.map(({family, n, repeats, foldable, moves, direct, indexed}, i) => {
    const size = 512 * 2**(i % 5)
    assert.equal(family, ['blocked','center','uniform'][Math.floor(i/5)])
    assert.equal(n, family === 'center' ? size-1 : size)
    assert.equal(repeats, family === 'uniform' ? 32 : Math.max(1,4096/size))
    assert.equal(foldable, family !== 'blocked')
    assert.equal(moves, family === 'blocked' ? 0 : family === 'center' ? size/2 : n)
    assert.equal(direct.trials, indexed.trials)
    assert.ok(indexed.trials <= 2*n && indexed.comparisons <= 4*n)
    if (family === 'blocked') assert.equal(direct.comparisons, n/2 * (n/2+1))
    if (family === 'uniform') assert.equal(direct.comparisons, indexed.comparisons)
    for (const {raw, min, median, max} of [direct, indexed]) {
      assert.equal(raw.length,9)
      assert.ok(raw.every(t => Number.isFinite(t) && t >= 0))
      const sorted = raw.toSorted((a,b) => a-b)
      assert.deepEqual([min,median,max], [sorted[0],sorted[4],sorted[8]])
    }
    return {family, n, repeats, foldable, moves, trials: direct.trials,
      direct: direct.comparisons, indexed: indexed.comparisons}
  })
}

console.log('Rebuilding all benchmark inputs and auditing the archived measurements')
const archive = readFileSync(new URL('../timings.json', import.meta.url), 'utf8').replaceAll('\r\n','\n')
assert.equal(createHash('sha256').update(archive).digest('hex'),
  '00fdf13415cfa7750df99423fa300262a90cb61862327749fe6a36387b12c67a', 'Study 007 archive changed')
const archived = JSON.parse(archive)
const fresh = JSON.parse(execFileSync(process.execPath, [mixed + '/bench.mjs'], { cwd,encoding:'utf8' }))
const counts = audit(fresh)
assert.deepEqual(counts, audit(archived))
console.table(counts)
console.log('Matched all 15 benchmark rows. Host timings vary.', fresh.node, fresh.cpu)

if (values.lean) {
  run('npm','run','test:crease:mixed:lean')
  run('npm','run','test:crease:decision')
}
if (values.ui) run('npm','run','test:crease:mixed:ui')
console.log('Reproduction passed.', values.lean ? 'Lean checked.' : 'Lean omitted.',
  values.ui ? 'Chromium checked.' : 'Chromium omitted.')
