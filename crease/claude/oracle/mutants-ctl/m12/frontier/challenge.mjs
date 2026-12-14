// Seeded all-cut challenge for a trusted index builder. Compare complete
// words and their prices directly, independent of the interval argument.
import { vertexMasks } from '../lab/vertex-masks.mjs'
import { mixedIndex } from './mixed.mjs'
import { isDeepStrictEqual } from 'node:util'
import { pathToFileURL } from 'node:url'

const solvers=Array.from({length:10},(_,i)=>i ? vertexMasks(i) : null)
const puzzle={gaps:[1,3,1,1,2,2,1,1,3],signs:'VM???V??'}
function reference({gaps,signs,prices}) {
  const n=gaps.length
  const words=solvers[n](gaps)
  let all=0, best=Infinity, ties=0
  outer: for (let w=0; w<words.length; w++) {
    if (!words[w]) continue
    let cost=0
    for (let j=0; j<n-1; j++) {
      const bit=(w>>j)&1
      if (signs[j]!=='?' && signs[j]!=='VM'[bit]) continue outer
      cost+=prices[j][1-bit]
    }
    all++
    if (cost<best) { best=cost; ties=1 }
    else if (cost===best) ties++
  }
  return {
    possible:!!all, exponent:all ? Math.log2(all) : null,
    optimum:all ? {cost:BigInt(best),exponent:Math.log2(ties)} : null,
  }
}
function slice({gaps,signs,prices},l,r) {
  return {gaps:gaps.slice(l,r),signs:signs.slice(l,r-1),prices:prices.slice(l,r-1)}
}

function compare(build,strip) {
  const n=strip.gaps.length
  const facts=Array.from({length:n},()=>[])
  let total=0n
  for (let l=0;l<n;l++) for (let r=l+1;r<=n;r++) {
    const fact=facts[l][r]=reference(slice(strip,l,r))
    if (fact.possible) total++
  }
  try {
    const index=build({gaps:strip.gaps.slice(),signs:strip.signs},{prices:structuredClone(strip.prices)})
    for (let l=0;l<n;l++) for (let r=l+1;r<=n;r++) {
      const fact=facts[l][r]
      fact.blocker=null
      if (!fact.possible) {
        search: for (let x=r-1;x>=l;x--) for (let y=x+1;y<=r;y++)
          if (!facts[x][y].possible) { fact.blocker={l:x,r:y}; break search }
      }
      for (const [kind,expected] of Object.entries(fact)) {
        const actual=index[kind](l,r)
        if (!isDeepStrictEqual(expected,actual)) return {kind,l,r,expected,actual}
      }
    }
    if (index.count!==total) return {kind:'total',expected:total,actual:index.count}
  } catch (error) { return {kind:'exception',message:String(error)} }
}

// Retain the failure type while stripping context and releasing pins.
function reduce(build,strip,failure) {
  for (;;) {
    const n=strip.gaps.length
    const options=n>1 ? [slice(strip,1,n),slice(strip,0,n-1)] : []
    for (let i=0;i<n-1;i++) if (strip.signs[i]!=='?')
      options.push({...strip, signs:strip.signs.slice(0,i)+'?'+strip.signs.slice(i+1)})
    const shorter=options.find(test=>compare(build,test)?.kind===failure.kind)
    if (!shorter) return {strip,...compare(build,strip)}
    strip=shorter
  }
}

// Negative control. A wrong shortcut checks the two requested signs
// locally and treats each encounter with an undecided mark independently.
export function localOnly(strip,options) {
  const index=mixedIndex(strip,options)
  const {gaps,signs}=strip
  return {...index,possible(l,r) {
    for (let i=l; i<r; i++) for (let j=i+2; j<r; j++) {
      if (Math.max(...gaps.slice(i+1,j))>=Math.min(gaps[i],gaps[j])) continue
      if ((j-i)%2===0) return false
      for (let a=i+1,b=j; a<b; a++,b--) {
        if (signs[a-1]!=='?' && signs[a-1]===signs[b-1]) return false
        if (a+1<b && gaps[a]!==gaps[b-1]) return false
      }
    }
    return true
  }}
}
export function challenge(build=mixedIndex,seed=1293083,trials=192) {
  let state=seed, queries=0
  const draw=n=>Math.floor(((state=(Math.imul(state,1664525)+1013904223)>>>0)/2**32)*n)
  for (let i=0; i<trials; i++) {
    const n=i ? 1+draw(9) : 9
    const gaps=Array.from({length:n},()=>1+draw(4))
    if (i%2===0) for (let j=0; j<n/2; j++) gaps[n-1-j]=gaps[j]
    const signs=Array.from({length:n-1},()=> 'VM???'[draw(5)]).join('')
    const prices=Array.from({length:n-1},()=>[draw(7),draw(7)])
    const strip={...(!i ? puzzle : {gaps,signs}),prices}
    const failure=compare(build,strip)
    if (failure) return {ok:false,seed,trial:i,original:strip,...reduce(build,strip,failure)}
    queries+=n*(n+1)/2
  }
  return {ok:true,seed,trials,queries}
}

if (import.meta.main) {
  const [file,key='default']=(process.argv[2] ?? '').split('#')
  const solve=file==='local' ? localOnly : file ? (await import(pathToFileURL(file).href))[key] : mixedIndex
  if (typeof solve!=='function') throw TypeError('Missing index builder')
  const result=challenge(solve)
  console.log(JSON.stringify(result,(_,v)=>typeof v==='bigint'?v.toString():v))
  if (!result.ok) process.exitCode=1
}
