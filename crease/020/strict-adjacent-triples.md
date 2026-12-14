---
type: Research Note
title: Crease · Strict adjacent triples with one farther guard
description: 'Three-turn local writer, exact collateral, and 1%-switch Markov diagnostic.'
generated:
  by: openai/dot
  at: '2026-12-14T20:02:15.995Z'
superbee_updated_by: openai/dot
---
# A strict adjacent-triple ending with one farther guard

14 December 2026 · Independent local experiment for the [post-020 strict entropy question](../../context-notes/crease-after-020.md). Compare the [two-bit strict ending](../signals/next/entropy.md), [carried unit roll](roll.md), and [source-layout criterion](../source-layout.md). This proves a local ending and a restricted obstruction. It does not prove a global writer, a new source-rate upper bound, or literature priority.

## Strict local triple

In a clean V-shaped depth band, a peak at material site c has depth 0, its two arms have depth d at c±d, and there are no other preimages or old tips at the depths used by the ending. This hypothesis must be verified for *all* replicas and guard bands in a global phase. Let a ≥ 4. In depth coordinates use a turn at each of

    a, a+2, a+3,

always reflecting the shallower side toward greater depth. The target is the consecutive triple at depths a,a+1,a+2. The exact depth preimages hit at the three turns are respectively {a}, {a−2,a+2}, and {a−3,a−1,a+1,a+3}. These follow by substituting through the maps d ↦ h+|d−h|. In particular, the outer preimage a−3 in the third turn must not be dropped.

For a right arm whose original material orientation increases with depth, the three target orientations at the moments of writing are +, −, + in turn order. If the target signs in material order are (b0,b1,b2), choose world signs (b0,b2,−b1). The farther guard a+3 receives −b1; the three shallower guards a−3,a−2,a−1 receive (b1,−b2,−b1). The mirrored left arm receives complementary signs at corresponding depths.

Strictness in the clean profile: the original tip moves to 2a after the first turn and stays strictly beyond a+3 since a≥4. The first-turn crease moves to a+4 after the second turn. The second-turn tips are at a+2 before the third. None lies at the next hinge. All the listed preimages are fresh through-joints. Unlike the carried unit roll, old contact is never silently allowed.

## Literal two-peak example, from flat

Start on the infinite flat line and fold at 0 then B, always moving the shallower/left side right. With B>a+3 the world coordinate is B+||x|−B|, giving two clean peaks at ±B and an old central tip outside the ending band. Append the three world hinges B+a, B+a+2, B+a+3. The two material right arms give the same target triple simultaneously. Every actual crease lies within [−2B,2B] including setup, equivalent to a translate inside a finite marked word. The other arms and guards are **real collateral writes**. This is not a claimed two-peak global packing theorem.

## Why the farther guard matters

In this local model (one prepared V, no reset, normalization to ever-greater depth), suppose no depth beyond a+2 may be written. No legal hinge can exceed a+2 because the untouched deep ray would supply a fresh exterior crossing. Before the first target hinge, any guard-only turns are below a and leave the triple unmoved. If depth a+1 is hit first, the two outside targets merge and have opposite orientation forever, so they cannot both receive the same final sign. If a+2 is hit first, the other targets move above the cap. If a is hit first, hitting a+2 next sends the middle target beyond the cap, whereas hitting a+1 next sends the old crease from a onto the last target at a+2. Any intervening lower guard turns leave these obstructions in place. So an all-equal triple is impossible without a farther write under these stated restrictions. With the displayed ending one farther depth suffices, though three shallower guards are also used. This is not an obstruction to multi-phase strict folding or to a different initial profile.

## Implication for the 1%-switch diagnostic

For a stationary symmetric Markov source with switch rate p, the entropy per sign for contiguous blocks of length k is [1+(k−1)H₂(p)]/k. At p=.01 the pair price is about .54040 bits/sign, triple price .38720, and the source limit .08079. All-equal triples occur with probability .9801, so a restriction that loses them loses the main class, not an edge case. A whole strict compiler with the Study 020 pricing machinery for triples would improve the pair bound, but this ending does not provide it: the farther guard gets an opposite sign even on the common all-equal triple. A direct substitution into the descending sweep can overwrite an already completed neighbor. The next test is a sweep invariant or a reserved one-site guard layout with the repair charged, not a claim of .38720 as an achieved coefficient.

## Independent finite replay

Node.js, direct material coordinates and signs, no project verifier imported. Tested 1,464 programs from flat covering every triple, for a=4…64 and three peak spacings per a. Exact replay checked 17,568 target/mirror signs, 23,424 guard signs, every bend support, and two deliberate old-tip failures.

```js
// Independent material-coordinate replay from flat; positive world side remains fixed.
function replay(B, axes, signs) {
  const lo=-2*B-2, hi=2*B+2;
  let x=Array.from({length:hi-lo+1},(_,j)=>lo+j);
  const ink=new Map, hits=[];
  for(let j=0;j<axes.length;j++){
    const h=axes[j], turn=[];
    for(let i=1;i<x.length-1;i++){
      if(x[i]!==h) continue;
      const l=x[i]-x[i-1],r=x[i+1]-x[i];
      if(l!==r) throw Error("old tip");
      const z=i+lo;
      if(z< -2*B||z>2*B)throw Error("exterior");
      const s=signs[j]*l;
      ink.set(z,s); turn.push(z);
    }
    if(!turn.length) throw Error("idle");
    hits.push(turn);
    x=x.map(v=>h+Math.abs(v-h));
  }
  return {ink,hits};
}
let programs=0,targetSigns=0,guardSigns=0;
for(let a=4;a<=64;a++) for(const B of [a+4,a+7,2*a+11]) {
 for(let m=0;m<8;m++){
  const b=[0,1,2].map(j=>(m>>j&1)?1:-1);
  const p=replay(B,[0,B,B+a,B+a+2,B+a+3],[1,1,b[0],b[2],-b[1]]);
  const expected=[ [a], [a-2,a+2], [a-3,a-1,a+1,a+3] ];
  for(let j=0;j<3;j++){
    const hits=[];
    for(const c of [-B,B])for(const d of expected[j])hits.push(c-d,c+d);
    if(JSON.stringify(hits.sort((u,v)=>u-v))!==JSON.stringify(p.hits[j+2]))
      throw Error("wrong support");
  }
  for(const c of [-B,B]){
    for(let j=0;j<3;j++){
      if(p.ink.get(c+a+j)!==b[j]||p.ink.get(c-a-j)!==-b[j])
        throw Error("wrong target");
      targetSigns+=2;
    }
    for(const [d,v] of [[a-3,b[1]],[a-2,-b[2]],[a-1,-b[1]],[a+3,-b[1]]]){
      if(p.ink.get(c+d)!==v||p.ink.get(c-d)!==-v)throw Error("wrong guard");
      guardSigns+=2;
    }
  }
  programs++;
 }
}
for(const [B,axes] of [[7,[0,7,11,13,14]],[16,[0,16,17,18]]]){
  let denied=false;
  try {replay(B,axes,axes.map(()=>1));}
  catch(e){if(e.message!=="old tip")throw e;denied=true;}
  if(!denied)throw Error("control accepted");
}
console.log({programs,targetSigns,guardSigns,oldTipControlsRejected:2});
```
