// A finite comparison. Neither replay receives a decomposition, intended
// coverage, costs or sign guarantees from the planner.
import assert from 'node:assert/strict'
import {createHash} from 'node:crypto'
import {reconstruct} from './batches-audit.mjs'
import {auditTips} from '../transfer/tips.mjs'
import {replay} from '../construction/verify.mjs'
import {batches} from './batches.mjs'
import {cubic} from './cubic.mjs'

const sizes = Array.from({length:64}, (_,i) => i+1)
const fragmented = new Set()
for (let m=4; m<=8; m++) {
  fragmented.add(4**m-2)
  for (let d=-3; d<=2; d++) sizes.push(4**m+d)
}
sizes.push(1000,10000,43690,52428)
assert.equal(new Set(sizes).size, 98)
const extended = [4**9-2,4**9-1,4**9,4**9+1,4**10-2]

// Concatenate the complement, independent of the hinge sign convention.
const flip = s => s === 'M' ? 'V' : 'M'
let target = 'M'
while (target.length < Math.max(...sizes,...extended)) target += target.replace(/[MV]/g, flip)

function attempt(run) {
  try {
    return run()
  } catch (e) {
    if (!(e instanceof RangeError) || !/exterior material|idle turn|no fresh crossing|old tip/.test(e.message)) throw e
    return null
  }
}

// Null means that both strict checkers reject the motion. Valid motion can
// still leave a blank or the wrong sign, so keep those outcomes distinct.
function inspect(n, phases) {
  const a = attempt(() => reconstruct(n, phases))
  const b = attempt(() => auditTips(n, phases, {strict:true, visibility:'swing'}))
  assert.equal(!!a, !!b, `legality mismatch at ${n}`)
  if (!a) return null
  assert.equal(b.contacts, 0)
  assert.equal(a.cost, b.cost)
  assert.equal(a.crossings, b.crossings)
  assert.equal(a.word, b.word)
  return a
}

function checked(n, phases) {
  const r = inspect(n, phases)
  assert.ok(r, `illegal motion at ${n}`)
  assert.equal(r.word, target.slice(0,n), `wrong target at ${n}`)
  return r
}

assert.deepEqual(cubic(0), [])
for (const n of [-1,1.5,2**50+1]) assert.throws(() => cubic(n), RangeError)

// A third right turn at 4 still writes through two straight crossings.
// The coincident tip from 8 makes this illegal despite those fresh writes.
const right = h => ({h, left:false, sense:'M'})
const contact = [[8,6,4].map(right)]
assert.equal(auditTips(16, contact, {visibility:'whole'}).contacts, 1)
assert.equal(inspect(16, contact), null)
assert.equal(inspect(16, [[right(16),right(15)]]), null) // right guard
assert.equal(inspect(16, [[{...right(1),left:true},right(2)]]), null) // left guard
assert.equal(inspect(16, [[right(8),right(9)]]), null) // vacated side

const editCounts = () => ({
  liveFlips:0, overwrittenFlips:0,
  shifts:{illegal:0, spoiled:0, survived:0},
  omittedPhases:{blanks:0, wrong:0, both:0, survived:0}
})
function challenge(n, phases, result, edits) {
  const live = new Uint32Array(result.cost+1)
  for (const t of result.writer) live[t]++
  let most = 1
  for (let t=2; t<=result.cost; t++) if (live[t] > live[most]) most=t
  // Edit one occurrence, even when the same object appears in other phases.
  function mutate(index, change) {
    let k = 0
    return inspect(n, phases.map(phase => phase.map(t => ++k === index ? change(t) : t)))
  }
  const dead = live.indexOf(0,1)
  for (const id of [most, dead]) {
    if (id < 0) continue
    const changed = mutate(id, t => ({...t,sense:flip(t.sense)}))
    assert.ok(changed)
    for (let i=0; i<n; i++) {
      assert.equal(changed.word[i] !== result.word[i], result.writer[i] === id)
    }
    if (id === most) edits.liveFlips++
    else edits.overwrittenFlips++
  }
  for (const d of [-1,1]) {
    const r = mutate(most, t => ({...t,h:t.h+d}))
    edits.shifts[!r ? 'illegal' : r.word === result.word ? 'survived' : 'spoiled']++
  }
  // Complete resets let us remove each phase separately without changing
  // any other phase's geometry. Check even the first and last positions.
  if (fragmented.has(n)) for (let p=0; p<phases.length; p++) {
    const r = inspect(n, phases.toSpliced(p,1))
    assert.ok(r)
    let blank=false, wrong=false
    for (let i=0; i<n; i++) {
      if (r.word[i] === '?') blank=true
      else if (r.word[i] !== result.word[i]) wrong=true
    }
    edits.omittedPhases[blank ? (wrong ? 'both' : 'blanks') : (wrong ? 'wrong' : 'survived')]++
  }
  return live[most]
}

const summary = () => ({wins:0, ties:0, losses:0, batches:0, cubic:0})
function record(s,a,b) {
  s[b<a ? 'wins' : b>a ? 'losses' : 'ties']++
  s.batches += a
  s.cubic += b
}
function compare(inputs, expectedDigest, testBaselineEdits) {
  const turns=summary(), phases=summary(), crossings=summary(), fragmentation=summary()
  const baselineEdits=editCounts(), candidateEdits=editCounts()
  const digest=createHash('sha256')
  console.log('n batches cubic basePhases cubicPhases baseCrossings cubicCrossings largestFinalWrite')
  for (const n of inputs) {
    const base=batches(n), plan=cubic(n)
    digest.update(JSON.stringify([n,base])+'\n')
    const a=checked(n,base), b=checked(n,plan)
    if (testBaselineEdits) challenge(n,base,a,baselineEdits)
    const spoiled=challenge(n,plan,b,candidateEdits)
    record(turns,a.cost,b.cost)
    record(phases,base.length,plan.length)
    record(crossings,a.crossings,b.crossings)
    if (fragmented.has(n)) record(fragmentation,a.cost,b.cost)
    console.log(n,a.cost,b.cost,base.length,plan.length,a.crossings,b.crossings,spoiled)
  }
  // Pin the actual f959be3 control programs. No Git dependency for archives.
  assert.equal(digest.digest('hex'),expectedDigest)
  console.log({turns,phases,crossings,candidateEdits})
  if (testBaselineEdits) console.log({fragmentation,baselineEdits})
  return turns
}

const frozen=compare(sizes,'bbc4624f91f16c9dd184d4c96a482155e613b0d07ca68876c0568951cbeb4308',true)
assert.deepEqual(frozen,{wins:19,ties:79,losses:0,batches:14138,cubic:11275})

// Overlapping regression set, reported separately. Also track every
// material vertex forward. This last interpreter alone allows tip contact.
const extra=summary()
for (let n=1; n<=1024; n++) {
  const plan=cubic(n), b=checked(n,plan), a=checked(n,batches(n))
  const direct=replay(n,plan,{effective:true})
  assert.equal(direct.word,b.word)
  assert.equal(direct.cost,b.cost)
  record(extra,a.cost,b.cost)
}
console.log('1 through 1024 separately',extra)

// Added after the original freeze to reach a larger odd phase even in
// fragmented prefixes. Keep its transcript fingerprint and counts separate.
console.log('Extended set')
const wide=compare(extended,'28629dede2587416e8fb433dccab23864e50b1411531436eedd2d5deb5fcef2f',false)
assert.deepEqual(wide,{wins:5,ties:0,losses:0,batches:7152,cubic:3529})
