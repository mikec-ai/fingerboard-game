import test from 'node:test'
import assert from 'node:assert/strict'
import { spawnSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'
import { falsify } from './falsify.mjs'
import { quadratic } from './quadratic.mjs'
import { search } from '../strip/search.ts'
import { leftmostLargest } from '../strip/policies.ts'

test('default sparse audit covers the small oracle and larger trials', () => {
  assert.deepEqual(falsify(), {ok:true, checked:510+96, seed:817223})
})

test('seed selects a reproducible corpus and raw move arrays are accepted', () => {
  function collect(seed) {
    const words = []
    const result = falsify(word => {
      words.push(word)
      return quadratic(word)
    }, {small:0, trials:12, max:128, seed})
    assert.deepEqual(result, {ok:true, checked:12, seed})
    assert.equal(words[0].length, 128)
    return words
  }
  assert.deepEqual(collect(0), collect(0))
  assert.notDeepEqual(collect(0), collect(1))
})

const greedy = word => search(word, leftmostLargest).program()

test('first greedy trap is valid but one fold too long', () => {
  const result = falsify(greedy)
  assert.equal(result.ok, false)
  assert.equal(result.checked, 133)
  assert.equal(result.original, 'MMMMVVM')
  assert.equal(result.pattern, result.original)
  assert.equal(result.kind, 'cost')
  assert.equal(result.expected, 4)
  assert.equal(result.actual, 5)
})

test('deletions preserve failure class and stop at a single-deletion minimum', () => {
  const broken = word => word.length < 7 ? [] : greedy(word)
  const result = falsify(broken, {pattern:'MMMMMVVM', small:7})
  assert.equal(result.checked, 1)
  assert.equal(result.kind, 'cost')
  assert.equal(result.pattern, 'MMMMVVM')
  assert.ok(result.probes > 0)
  const word = result.pattern
  for (let i=0; i<word.length; i++) {
    const pattern = word.slice(0,i) + word.slice(i+1)
    assert.notEqual(falsify(broken, {pattern}).kind, result.kind)
    assert.ok(falsify(greedy, {pattern}).ok)
  }
})

test('replay rejects forged optimal lengths, incomplete traces, and solver exceptions', () => {
  const fake = word => {
    const moves = quadratic(word)
    moves[0].at = 0
    return {moves}
  }
  const result = falsify(fake, {pattern:'MVVMM'})
  assert.equal(result.kind, 'invalid')
  assert.equal(result.actual, result.expected)
  assert.equal(result.pattern.length, 1)
  assert.match(result.error, /outside/)
  assert.equal(falsify(() => []).kind, 'invalid')
  assert.equal(falsify(() => null).kind, 'invalid')
  const thrown = falsify(() => { throw Error('test') })
  assert.equal(thrown.kind, 'exception')
  assert.match(thrown.error, /test/)
})

test('invalid or empty audits fail loudly', () => {
  for (const options of [{pattern:''},{pattern:'M?'},{small:17},{small:0,trials:0},
    {trials:-1},{max:5},{seed:2**32}]) assert.throws(() => falsify(undefined,options))
})

test('CLI loads a named solver, distinguishes failure from misuse, and emits replayable JSON', () => {
  const local = file => fileURLToPath(new URL(file,import.meta.url))
  const run = (...args) => spawnSync(process.execPath, [local('falsify.mjs'),...args], {encoding:'utf8'})
  const fail = run('--solver','greedy','--pattern','MMMMMVVM')
  assert.equal(fail.status, 1)
  const {pattern} = JSON.parse(fail.stdout)
  assert.equal(pattern, 'MMMMVVM')
  const replay = run('--solver',local('quadratic.mjs')+'#quadratic','--pattern',pattern)
  assert.equal(replay.status, 0)
  assert.equal(JSON.parse(replay.stdout).checked, 1)
  assert.equal(run('--seed','-1').status, 2)
  assert.equal(run('--solver',local('quadratic.mjs')+'#missing').status, 2)
})
