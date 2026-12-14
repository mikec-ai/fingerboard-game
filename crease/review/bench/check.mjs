// Node 24. No measurement or file changes. Check the archived data as a whole.
import { report } from './table.mjs'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { quadratic, verify } from '../../lab/quadratic.mjs'
import { firstCosts } from '../../oracle.mjs'
import { patternsThrough } from '../../patterns.mjs'
import { digest } from './inputs.mjs'
import { names, rounds, frozen, inputs, source, solvers, certificate, solve, replay, summary } from './methods.mjs'

function canonical(s) {
  const normalize=word=>[...word].map((c,i)=>Number(c===word[i%2])).join('')
  return [normalize(s),normalize([...s].reverse().join(''))].sort()[0]
}

// An extra, direct vertex check on each reconstructed solution. Keep only
// current coordinates, so even the largest strips do not need a frame log.
function vertices(word,moves) {
  const x=Int32Array.from({length:word.length+2},(_,i)=>i)
  let made=0
  for (const {at,left,sense} of moves) {
    const before=made
    for (let i=1;i+1<x.length;i++) {
      if (x[i]!==at || x[i-1]===x[i+1]) continue
      if ((x[i-1]<at)!==(word[i-1]===sense)) throw Error('Wrong sense at crease '+i)
      made++
    }
    assert.ok(made>before)
    for (let i=0;i<x.length;i++) if (left ? x[i]<at : x[i]>at) x[i]=2*at-x[i]
  }
  assert.equal(made,word.length)
  assert.equal(Math.max(...x)-Math.min(...x),1)
}

function checkCell(word,name,cell,optimal) {
  const {samples,summary:stats,peakKiB,...info}=cell
  const answer=solve(word,name)
  assert.deepEqual(info,replay(word,answer))
  vertices(word,answer.moves)
  assert.equal(info.turns,optimal)
  assert.ok(Number.isSafeInteger(peakKiB) && peakKiB>0)
  assert.equal(samples.length,rounds)
  for (const s of samples) {
    assert.equal(s.fallback===null,info.proof!==null)
    assert.ok(s.ms>0 && s.probe>=0 && Math.abs(s.ms-s.probe-(s.fallback??0))<1e-9)
  }
  assert.deepEqual(stats,summary(samples))
}

const raw=readFileSync(new URL('timings.json',import.meta.url),'utf8').replaceAll('\r\n','\n')
assert.equal(digest(raw),'442d71482486d0fd4e1996f4ca30a0b48c6ef5af245d29f0036bbeb717ea8cf5','Archived measurements changed')
const archive=JSON.parse(raw)
assert.equal(readFileSync(new URL('results.md',import.meta.url),'utf8').replaceAll('\r\n','\n'),report(archive))
for (const [k,v] of Object.entries({source,solvers,inputs,rounds})) assert.equal(archive[k],v)
const targets=frozen()
assert.equal(archive.rows.length,targets.length)
assert.equal(new Set(targets.map(({word})=>canonical(word))).size,targets.length)
let hits=0
for (const [i,{n,family,seed,word}] of targets.entries()) {
  const row=archive.rows[i]
  assert.deepEqual([row.n,row.family,row.seed],[n,family,seed])
  // Independently run the bare reference, including every certified case.
  const reference=quadratic(word)
  verify(word,reference)
  for (const method of names) checkCell(word,method,row[method],reference.length)
  if (row.quadratic.proof) hits++
}
let small=0
for (const word of patternsThrough(12)) {
  const c=certificate(word)
  if (!c) continue
  verify(word,c.moves)
  assert.equal(c.moves.length,Math.min(...firstCosts(word)))
  small++
}
assert.equal(small,162)
console.log('Verified',targets.length,'rows,',targets.length*names.length,'reconstructed plans,',
  hits,'certified benchmark rows and',small,'small certificates.')
