// Study 009. Quick counterexamples for synchronous shortest A1 solvers.
// Run node crease/lab/falsify.mjs --help from the repository root.
import { parseArgs } from 'node:util'
import { pathToFileURL } from 'node:url'
import { minimum } from '../oracle.mjs'
import { patternsThrough } from '../patterns.mjs'
import { families, quadratic, verify } from './quadratic.mjs'
import { sparse } from './sparse.mjs'

const flip = sign => sign === 'M' ? 'V' : 'M'

function* corpus({ small, trials, max, seed, pattern }) {
  if (pattern !== undefined) {
    if (typeof pattern !== 'string' || !/^[MV]{1,65535}$/.test(pattern))
      throw new RangeError('Expected 1–65535 M/V signs')
    yield pattern
    return
  }
  if (trials && max <= small) throw new RangeError('max must exceed small for larger trials')
  if (!small && !trials) throw new RangeError('No cases requested')
  if (small) yield* patternsThrough(small)
  function draw(k) {
    seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0
    return Math.floor((seed / 2**32) * k)
  }
  for (let i=0; i<trials; i++) {
    const n = i ? small + 1 + draw(max-small) : max
    const { equal, alternating, paperfold, fibonacci } = families(n)
    const random = Array.from({length:n}, () => draw(2) ? 'M' : 'V').join('')
    const signs = [...[random, equal, alternating, paperfold, fibonacci][i%5]]
    if (draw(2)) signs.reverse()
    // Plant a deep compatible overlap, then sometimes puncture it.
    if (draw(2)) {
      const h = Math.floor(n/2)
      for (let d=1; h+d<n; d++) signs[h+d] = flip(signs[h-d])
    }
    for (let j=draw(5); j>0; j--) {
      const p = draw(n)
      signs[p] = flip(signs[p])
    }
    yield signs.join('')
  }
}

function assess(solve, word, small) {
  let expected
  if (word.length <= small) expected = minimum(word)
  else {
    const reference = quadratic(word)
    verify(word, reference) // A broken baseline must fail the harness itself.
    expected = reference.length
  }
  let moves
  try {
    const answer = solve(word)
    moves = Array.isArray(answer) ? answer : answer?.moves
  } catch (error) {
    return {kind:'exception', expected, error:String(error)}
  }
  try {
    verify(word, moves)
  } catch (error) {
    return {kind:'invalid', expected, actual:Array.isArray(moves) ? moves.length : null, error:String(error)}
  }
  if (moves.length !== expected) return {kind:'cost', expected, actual:moves.length}
}

// Shrink by block deletions. Restart after each success. The final pass
// tries every single deletion, so the result is locally minimal.
function minimize(original, initial, check) {
  let pattern = original, failure = initial, probes = 0
  for (let k=Math.ceil(pattern.length/2); k>=1; k=Math.floor(k/2)) {
    for (let i=0; k<pattern.length && i+k<=pattern.length;) {
      const next = pattern.slice(0,i) + pattern.slice(i+k)
      const result = check(next)
      probes++
      if (result?.kind === initial.kind) {
        pattern = next
        failure = result
        i = 0
      } else i += k
    }
  }
  return {original, pattern, probes, ...failure}
}

// solve(word) returns a move array or {moves}. checked excludes shrink probes.
// A successful audit only covers the generated cases. Replay a failure by
// passing its minimized pattern and the same small cutoff.
export function falsify(solve=sparse, { small=8, trials=96, max=256, seed=817223, pattern }={}) {
  if (typeof solve !== 'function') throw new TypeError('Expected a solver function')
  for (const [name,value,limit] of [['small',small,16], ['trials',trials,Number.MAX_SAFE_INTEGER],
    ['seed',seed,0xffffffff], ['max',max,65535]]) {
    if (!Number.isSafeInteger(value) || value<0 || value>limit || (name==='max' && !value))
      throw new RangeError('Invalid ' + name)
  }
  const check = word => assess(solve, word, small)
  let checked = 0
  for (const word of corpus({small,trials,max,seed,pattern})) {
    checked++
    const failure = check(word)
    if (failure) return {ok:false, checked, seed, ...minimize(word, failure, check)}
  }
  return {ok:true, checked, seed}
}

async function candidate(name) {
  if (name === 'sparse') return sparse
  if (name === 'greedy') {
    const { search } = await import('../strip/search.ts')
    const { leftmostLargest } = await import('../strip/policies.ts')
    return word => search(word, leftmostLargest).program()
  }
  const [file, key='default'] = name.split('#')
  const solve = (await import(pathToFileURL(file).href))[key]
  if (typeof solve !== 'function') throw new TypeError('Missing solver export ' + key)
  return solve
}

if (import.meta.main) {
  try {
    const string = {type:'string'}
    const { values } = parseArgs({options:{
      solver:{...string, default:'sparse'}, pattern:string, small:string,
      trials:string, max:string, seed:string, help:{type:'boolean',short:'h'}
    }})
    const { solver, help, ...config } = values
    if (help) console.log(`node crease/lab/falsify.mjs [options]
  --solver sparse | greedy | ./path.mjs#export   Default sparse. Greedy is a negative control (≤64).
  --small 8       Exhaustive geometric oracle cutoff (0–16, exponential).
  --trials 96     Number of larger quadratic reference checks.
  --max 256       Largest generated sign count (≤65535, quadratic memory).
  --seed 817223   Unsigned 32-bit seed.
  --pattern MMMMVVM   Replay just this word using the same cutoff.
Pass a trusted local solver relative to the working directory. Omit #export for default.
Exit 0 on agreement, 1 on a minimized failure (JSON), 2 on a harness error.`)
    else {
      for (const key of ['small','trials','max','seed']) if (key in config) {
        if (!/^\d+$/.test(config[key])) throw new Error('Invalid --' + key)
        config[key] = Number(config[key])
      }
      const result = falsify(await candidate(solver), config)
      console.log(JSON.stringify({solver,...result}))
      if (!result.ok) process.exitCode = 1
    }
  } catch (error) {
    console.error(String(error))
    process.exitCode = 2
  }
}
