// Both certificates produce all moves and may only short-circuit on success.
import { readFileSync } from 'node:fs'
import assert from 'node:assert/strict'
import { quadratic, verify } from '../../lab/quadratic.mjs'
import { sparse } from '../../lab/sparse.mjs'
import { dyadic } from '../../lab/dyadic.mjs'
import { digest, corpus, fingerprint } from './inputs.mjs'

export const source='be934d9afe2eb9d844e4315444a665430a953887'
export const rounds=7
export const names=['quadratic','threshold','multiscale']
export const inputs='5a7690b34ea5e5e12828ee6df5319039ef66731aff8c34668a9c1b1fc0cdabc9'
const read=path=>readFileSync(new URL(path,import.meta.url),'utf8').replaceAll('\r\n','\n')
const sources=['../../lab/quadratic.mjs','../../lab/sparse.mjs','../../lab/dyadic.mjs',
  '../../lab/light.mjs','../../lab/persistent.mjs','../../strip/interval.ts']
export const solvers=digest(JSON.stringify(sources.map(path=>[path,read(path)])))

export function frozen() {
  assert.equal(digest(read('./inputs.mjs')),'894ed9c60fdc594d642bd402826045d70017dee6a93bd655365451da8f936695')
  const rows=corpus()
  assert.equal(fingerprint(rows),inputs)
  return rows
}

export function certificate(word) {
  const n=word.length
  let single=true
  for (let i=2;i<n;i++) if (word[i]!==word[i-2]) { single=false; break }
  const moves=[]
  for (let l=0;l<n;) {
    const h=single ? l+1 : (l+n+1)>>1
    for (let d=1;d<h-l;d++)
      if (word[h-1-d]===word[h-1+d]) return null
    moves.push({at:h,left:true,sense:word[h-1]})
    l=h
  }
  return {proof:single?'single':'halves',moves}
}

const methods={
  quadratic:word=>({moves:quadratic(word),states:(word.length+1)*(word.length+2)/2}),
  threshold:word=>{
    const {moves,threshold,heavy,wideStates,bandStates}=sparse(word)
    return {moves,threshold,heavy,states:wideStates+bandStates}
  },
  multiscale:dyadic
}

// No clock reads during deterministic audits.
export function solve(word,name,sample) {
  const build=methods[name]
  const start=sample && performance.now()
  const cert=certificate(word)
  const split=sample && performance.now()
  const answer=cert ?? build(word)
  if (sample) {
    const end=cert ? split : performance.now()
    sample.ms=end-start
    sample.probe=split-start
    sample.fallback=cert ? null : end-split
  }
  return answer
}

export function replay(word,{moves,proof=null,...stats}) {
  verify(word,moves)
  if (proof) assert.equal(moves.length,proof==='single'?word.length:Math.ceil(Math.log2(word.length+1)))
  return {proof,turns:moves.length,witness:digest(JSON.stringify(moves)),...stats}
}

export function summary(samples) {
  const result={}
  for (const key of ['ms','probe','fallback']) {
    const data=samples.map(s=>s[key]).toSorted((a,b)=>a-b)
    if (data.every(x=>x===null)) continue
    assert.ok(data.every(x=>Number.isFinite(x)&&x>=0))
    result[key]={min:data[0],median:data[rounds>>1],max:data.at(-1)}
  }
  return result
}
