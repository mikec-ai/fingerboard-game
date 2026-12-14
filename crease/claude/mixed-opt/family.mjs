// Theorem 3 family: m pins, 2^(m-1) left-only scripts, all legal, all ending on
// the same interval [L,N] with pairwise different canonical pin words.
import { child } from './lib.mjs'
import { canonical } from '../../review/mixed.mjs'
export function family(m){
  const g=8*m, a=Array.from({length:m},(_,j)=>1+j*g), L=a[m-1]+g/2, N=L+2*g, n=N-1
  const w=Array(n).fill('?'); for(const x of a) w[x-1]='M'
  return {g,a,L,N,n,word:w.join('')}
}
export function hinges(f,bits){ // bits[j] in {0,1} for j=1..m-1 ; eps=2 or 4
  const {a}=f, m=a.length, c=[]
  for(let j=1;j<m;j++){const e=(j%2?-1:1)*(bits[j-1]?4:2); c.push((a[j-1]+a[j]+e)/2)}
  c.push(f.L); return c
}
export function run(word,cs){ // left-only folds at absolute hinges cs
  let l=0,s=word
  for(const c of cs){const t=child(s,c-l,true); if(t===null) return null; s=t; l=c}
  return {l,s}
}
if(import.meta.main){
  for(let m=2;m<=11;m++){
    const f=family(m), seen=new Set(); let illegal=0
    for(let b=0;b<2**(m-1);b++){
      const bits=Array.from({length:m-1},(_,i)=>(b>>i)&1)
      const r=run(f.word,hinges(f,bits)); if(!r||r.l!==f.L){illegal++;continue}
      if([...r.s].filter(c=>c!=='?').length!==m) illegal++
      seen.add(canonical(r.s))
    }
    console.log(`m=${m} n=${f.n} scripts=${2**(m-1)} illegal=${illegal} distinctCanonicalWordsOn[L,N]=${seen.size}`)
    if(illegal||seen.size!==2**(m-1)) throw Error('family check failed')
  }
}
if(import.meta.main){
  const { solve } = await import('./solver.mjs'); const { shortestMixed } = await import('../../review/mixed.mjs')
  console.log('context: the searches do NOT visit these states (their bounds certify early):')
  for(let m=2;m<=6;m++){const f=family(m); const a=shortestMixed({gaps:Array(f.n+1).fill(1),signs:f.word}), b=solve(f.word)
    console.log(`m=${m} n=${f.n} opt=${b.turns} states: shortestMixed ${a.stats.states}, budgeted ${b.stats.states}`)}
}
