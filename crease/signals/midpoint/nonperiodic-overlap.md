---
type: Research Note
title: Crease · A discrepancy condition for nonperiodic midpoint overlap
description: >-
  One-sided Fourier control, explicit Rudin–Shapiro example, and a nonperiodic
  obstruction.
generated:
  by: openai/dot
  at: '2026-12-14T19:52:41.912Z'
superbee_updated_by: openai/dot
---
# A one-sided discrepancy bound for nonperiodic midpoint overlap

14 December 2026 · Side result, separate from the [original midpoint campaign](../midpoint.md), [periodic compatibility test](periodic-compatibility.md), and the entropy formalization.

**Result.** If one endpoint mask per radial band has small Fourier discrepancy on a window shared by candidate centers, the opposite endpoints can be chosen arbitrarily within their windows, even after seeing the first masks. A sufficient amount of discrepancy control forces many of the *same* centers to support all bands. Density by itself does not, even after making the periodic obstruction nonperiodic. The argument is standard Fourier machinery applied to this mixed-midpoint problem, not a priority claim.

## Lemma and proof

Work on integers, embedded with enough zero padding in a cyclic group Z/NZ that the relevant sums do not alias. Fix a set M of candidate doubled midpoints. For band i choose a left window U_i, its eligible subset A_i, and a right set B_i of size b_i > 0. Require that for every m in M and y in B_i, the reflected position x=m−y lies in U_i and the pair (x,y) has positive radius y−m/2 in the requested band. This is a geometry hypothesis, not implied by the density of the masks.

Choose a baseline density p_i in (0,1]. Put f_i=1_{A_i}−p_i1_{U_i} and F_i=max_k |Σ_x f_i(x) exp(−2πikx/N)|, including k=0. The eligible pair count C_i(m) is (1_{A_i}*1_{B_i})(m). On M, therefore,

    C_i(m) = p_i b_i + (f_i*1_{B_i})(m).

With the stated unnormalized transform, convolution and Parseval give

    Σ_m |(f_i*1_{B_i})(m)|² ≤ F_i² b_i.

So, for 0<θ<1, at most F_i²/((1−θ)² p_i² b_i) candidate centers fail C_i(m) ≥ θp_i b_i. Sum these bounds over bands. If their sum is less than |M|, at least one center works for every band, and at least the difference works if it is positive. The bound is uniform over the geometry-compatible right sets; it does not use independence, typicality, or their Fourier spectra. [Standard Fourier background](https://www.cambridge.org/core/books/abs/additive-combinatorics/fourieranalytic-methods/BE0D44ABFC98C7A8DF0012DE0056B7E1).

If the right sets have size Θ(L), p_i is bounded below, and F_i=O(√L), a fixed number of bands excludes only O(1) centers from a shared window of Θ(L) candidates. This is a different regime from selecting a good scale for an arbitrary dense set.

## Explicit nonperiodic family and controls

Take M={0,…,192}. In the near band choose *any* 32 right sites from {128,…,191}; in the far band choose *any* 32 from {384,…,447}. For base a=128 or 384, the reflected left window is [−a−63,192−a], length 256. The two radius ranges lie in [32,191] and [288,447], respectively. On each left window, use the positive signs of the length-256 Rudin–Shapiro sequence. With P_0=Q_0=1 and P_{j+1}=P_j+z^{2^j}Q_j, Q_{j+1}=P_j−z^{2^j}Q_j, the identity |P_j|²+|Q_j|²=2^{j+1} on |z|=1 follows by cancellation of the cross terms. For p_i=1/2, this implies F_i²≤256/2=128. At θ=1/2 the lemma excludes at most 64 centers per band: **at least 65 common centers have eight or more eligible pairs in each band, for every choice of the two 32-site right sets.** These numbers are theorem guarantees, not Monte Carlo estimates.

The direct integer replay below tested 1,003 pairs of right sets, including clustered and parity-biased fixtures and seeded choices. Minimum observed common-center count was 191, with at most one failing center per band in those trials. The negative control removes one point from each endpoint mask of the earlier modular obstruction, so the masks are not exact residue classes but the incompatibility persists: 65 and 64 individually viable centers, zero shared. This distinguishes disruption of periodicity from the actual discrepancy hypothesis.

## Reproduction

Run in Node.js; it checks literal integer pairs without using FFT or the analytic proof.

```js
// Node.js, no dependencies. A concrete trial, not the proof.
let p=[1], q=[1];
while (p.length<256) [p,q]=[p.concat(q),p.concat(q.map(v=>-v))];
const M=193, L=256;
function profile(offset, right, allowed) {
  const left0=-offset-63;
  return Array.from({length:M}, (_,m)=>right.reduce((s,j)=>{
    const x=m-(offset+j);
    if (x<left0 || x>=left0+L) throw Error("window");
    const r=offset+j-m/2;
    const lo=offset-96, hi=offset+63;
    if (r<lo || r>hi) throw Error("radius");
    return s+Number(allowed(x,x-left0));
  },0));
}
const rs=(x,j)=>p[j]===1;
const denseHalf=Array.from({length:32},(_,i)=>i);
const alternating=Array.from({length:32},(_,i)=>2*i);
const perm=Array.from({length:32},(_,i)=>(13*i+11)%64);
const fixtures=[denseHalf,alternating,perm];
let state=0x31ceb33f;
const rand=()=>{state=(Math.imul(state,1664525)+1013904223)>>>0;return state/2**32;};
function sample() {
  const arr=Array.from({length:64},(_,i)=>i);
  for(let i=63;i>0;i--){const j=Math.floor(rand()*(i+1));[arr[i],arr[j]]=[arr[j],arr[i]];}
  return arr.slice(0,32);
}
const good=(counts,m,t)=>counts[m]>=t;
let minCommon=M,worstBad=0;
for(let i=0;i<1003;i++){
  const near=i<3?fixtures[i]:sample();
  const far=i<3?fixtures[2-i]:sample();
  const a=profile(128,near,rs), b=profile(384,far,rs);
  const bad=[a,b].map(c=>c.filter(v=>v<8).length);
  if(Math.max(...bad)>64) throw Error("bad bound");
  const common=a.filter((v,m)=>good(a,m,8)&&good(b,m,8)).length;
  if(common<65) throw Error("joint bound");
  minCommon=Math.min(minCommon,common);worstBad=Math.max(worstBad,...bad);
}
// High-density independent-band obstruction with an aperiodic hole in each mask.
// Keep both endpoints congruent to 0 in the near band, and 1 in the far band.
const residue=(x,q)=>((x%q)+q)%q;
const raw=(offset,res)=>Array.from({length:64},(_,j)=>j)
  .filter(j=>residue(offset+j,3)===res).filter((_,i)=>i!==3);
const blocked=(offset,res)=>profile(offset,raw(offset,res),
  x=>residue(x,3)===res && x!==(-offset-63+residue(res+offset+63,3)+3*7));
const a=blocked(128,0),b=blocked(384,1);
const separate=[a,b].map(c=>c.filter(v=>v>0).length);
if(separate.some(v=>v===0)||a.some((v,m)=>v>0&&b[m]>0)) throw Error("negative control");
console.log({trials:1003,minCommon,worstBad,obstructedCentersPerBand:separate,obstructedOverlap:0});
```

## Boundary and next test

This proves common centers for a deterministic nonperiodic family and provides a checkable sufficient inequality on data. It does not impose a bound on physical folds, search over scales, or improve the arbitrary-set height theorem. The strongest next extension is localization: prove a test after conditioning on feasible residue classes, and determine when histogram imbalance in a few Fourier modes can be separated from the rest to recover overlap. A positive application would still need an operation whose legality is controlled by the same center.
