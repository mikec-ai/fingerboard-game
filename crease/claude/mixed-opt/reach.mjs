import { children } from './lib.mjs'
import { canonical } from '../../review/mixed.mjs'
export function reach(word,cap=2e6){
  const seen=new Set(), canon=new Set(), per=new Map()
  const st=[[0,word]]; seen.add('0|'+word)
  while(st.length){const [l,s]=st.pop(); if(!s.length) continue
    if(seen.size>cap) return {plain:Infinity,canon:Infinity,mx:Infinity}
    const ck=l+'|'+s.length; const cw=canonical(s); canon.add(l+'|'+cw)
    if(!per.has(ck)) per.set(ck,new Set()); per.get(ck).add(cw)
    for(const {h,left,t} of children(s)){const nl=left?l+h:l; const k=nl+'|'+t; if(!seen.has(k)){seen.add(k);st.push([nl,t])}}}
  let mx=0; for(const v of per.values()) mx=Math.max(mx,v.size)
  return {plain:seen.size,canon:canon.size,mx}
}
