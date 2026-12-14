---
type: Research Note
title: Crease · Mixed midpoint compatibility for periodic masks
description: >-
  A modular obstruction, exact periodic feasibility test, and mixed-energy
  target.
generated:
  by: openai/dot
  at: '2026-12-14T19:49:39.619Z'
superbee_updated_by: openai/dot
---
# Mixed midpoint compatibility for periodic masks

14 December 2026 · Side experiment, separate from the [common-midpoint campaign](../midpoint.md) and its [single-set selection proof](../height/review.md). This is a hand derivation with executable finite checks, not a Lean proof or a priority claim.

## Counterexample: density does not survive a change of roles

Require the near pair to have both endpoints in 0 mod 3 and the far pair to have both endpoints in 1 mod 3. Both sets are evenly interleaved at density 1/3. But the doubled midpoint would have to be both 0 and 2 mod 3. No choice of width, midpoint, separation, or band can repair that mismatch. The single-set lemma is unaffected.

## Exact periodic test

Take the integer sites in [0,W), with W ≥ 4q and positive integer period q. For band i let L_i and R_i be its allowed endpoint residues modulo q, with radius restricted to the half-open interval [a_i,b_i), 0 < a_i < b_i ≤ W/4. Let H_i(s) = |L_i ∩ (s − R_i)|, for residue s.

* Necessity: a pair with doubled midpoint m has x+y=m. Hence m mod q must belong to every sumset L_i+R_i.
* Sufficiency and counts: pick a common sum residue s and choose m ≡ s nearest W−1. Its center differs from the middle of the interval by at most q/4, so all permitted radii fit. Each of the H_i(s) allowed left residues contributes at least floor((b_i−a_i)/q) choices of x, because m/2−x lies in a half-open interval of length b_i−a_i. Each fixes y=m−x. This yields at least H_i(s)·floor((b_i−a_i)/q) pairs in band i at the same midpoint.
* Thus for bands at least a period wide, existence is equivalent to nonempty intersection of the modular sumsets. For prescribed pair quotas, the count bound gives a sufficient test. Deleting d left/right eligible sites in total destroys at most d of those pairs at the chosen midpoint; each site has just one partner there.

Example positive control: near left/right residues 0/1 and far left/right residues 1/0 modulo 3 both allow doubled center 1 mod 3. Arbitrarily large separation between the bands is harmless as long as both fit.

## Beyond periodic masks: a finite overlap target

Let C_i(m) count eligible pairs in band i about m/2. Separate density or separate large energy in each band is not the relevant guarantee. A sufficient statistic for two bands is the mixed sum Σ_m C_1(m)C_2(m). If this is at least εW³, then at least εW/2 doubled centers have both counts at least εW/8: fewer than 2W sums are possible, each C_i ≤ W, and sums thin in either band contribute at most εW³/2 combined. Each remaining summand is at most W². This observation only reduces the problem; it does not show the required mixed sum from density alone. The next generalization needs a natural, checkable overlap hypothesis or an argument that forces one at a suitable scale. The residue test is relevant only for an actuator actually sharing a center, not for the separate AOD rectangle-cover model.

## Reproduction

Run the following block in Node.js. It enumerates residues and independently loops over literal integer pairs, checks exact counts for period-multiple widths and the lower bound for uneven widths, then brute-forces actual common doubled centers for same-color endpoint masks in each band. Expected: 5,213 mask pairs, 59,368 exact count comparisons, 29,684 uneven-width checks, and 5,213 two-band existence comparisons.

```js
const mod = (x, q) => ((x % q) + q) % q;
let masks = 0, direct = 0, same = 0, uneven = 0;
for (let q = 2; q <= 6; q++) {
  const sumsets = [], W = 40*q, M = (1<<q)-1;
  for (let left = 1; left <= M; left++) for (let right = 1; right <= M; right++) {
    const counts = Array.from({length:q}, (_,s) =>
      Array.from({length:q}, (_,x)=>x).filter(x =>
        (left>>x&1) && (right>>mod(s-x,q)&1)).length);
    for (let s = 0; s < q; s++) {
      const m = W-1 + mod(s-(W-1),q);
      for (const [a,b] of [[q,3*q],[5*q,8*q],[q,2*q+1]]) {
        let actual = 0;
        for (let x=0;x<W;x++) {
          const y=m-x;
          if (y>=0 && y<W && 2*a<=y-x && y-x<2*b &&
              (left>>mod(x,q)&1) && (right>>mod(y,q)&1)) actual++;
        }
        const multiple = (b-a)%q===0;
        if (actual < counts[s]*Math.floor((b-a)/q) ||
            (multiple && actual !== counts[s]*(b-a)/q)) throw Error("count");
        if (multiple) direct++; else uneven++;
      }
    }
    sumsets.push(counts.reduce((m,h,i)=>m|(h?1<<i:0),0)); masks++;
  }
  const has = (mask,m,lo,hi) => {
    for (let x=0;x<W;x++) {
      const y=m-x;
      if (y>=0 && y<W && 2*lo<=y-x && y-x<2*hi &&
          (mask>>mod(x,q)&1) && (mask>>mod(y,q)&1)) return true;
    }
    return false;
  };
  for (let a=1;a<=M;a++) for (let b=1;b<=M;b++) {
    const A=sumsets[(a-1)*(M+1)], B=sumsets[(b-1)*(M+1)];
    let found = false;
    for (let m=W-q;m<W+q;m++) if (has(a,m,q,3*q) && has(b,m,5*q,8*q)) {
      found=true; break;
    }
    if (found!==!!(A&B)) throw Error("same center");
    same++;
  }
}
console.log({masks,direct,uneven,same});
```

## Separate consequence for logarithmic height

From the existing [height lower bounds](../height.md), one turn writes at most min(K, floor(R/2)) sites. If R ∼ c log₂ n and K ∼ d log₂ n, the normalized worst-case coefficient is at least max(1, 2/c, 1/d) by combining the write and counting bounds. In particular c ≥ 2 and d ≥ 1 are necessary for coefficient one; neither is shown sufficient. This is a corollary of the existing lower bounds, not a new height construction.
