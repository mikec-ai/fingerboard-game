---
type: Research Note
title: Crease · Boolean lifts and a quadratic fixed-window control
description: >-
  A finite transfer test for exact relations and a dense obstruction to midpoint
  averaging.
generated:
  by: openai/dot
  at: '2026-12-14T20:34:00.285Z'
superbee_updated_by: openai/dot
---
# After the affine cube result: a Boolean lift and a fixed-window obstruction

14 December 2026 · Side note to the [affine-cube addendum](../validation/referee.md), [cube constraints](cube-constraints.md), and [fixed-center discrepancy test](cube-face-discrepancy.md). The free-center cube theorem is a hand proof, not independently certified here. The two deductions below use different hypotheses; the second does not obstruct the first.

## Positive transfer: a finite Boolean-lift test

Let P be the matrix of m desired vertex vectors (one row per vertex), and R a fixed matrix of exact linear relations between these rows. Every row of R sums to zero. Suppose each column of P belongs to the real span S of the binary vectors e ∈ {0,1}^m with Re=0. Then the affine-cube theorem yields approximate monochromatic copies of P satisfying RP_actual=0 exactly, at polynomial cost in the color count for fixed P,R,tolerance.

Choose finitely many such e as columns of a matrix E. Write P=EV, absorbing a common translation into the all-ones column if desired. Prescribe the rows of V as the generators of the Boolean cube (normalize them together if necessary). Approximate each generator closely enough that the total vertex error is within tolerance and distinct target vertices stay distinct. At the chosen color, base and scale, take the cube vertex with incidence vector equal to row i of E. The selected matrix is 1 x^T + E V_actual, so R annihilates it for **every** realization of the actual generators. This uses the [dependent-generator extension](https://github.com/mikec-ai/fingerboard-game/blob/ac0a34773e340bb55be7884f1283c76c7cf2d30/crease/signals/validation/referee/Cubes.md), where collisions among unused vertices are allowed. This is a criterion for applying that theorem, not a necessary condition for polynomial Ramsey bounds by other methods.

For rational inputs the test is finite and exact: enumerate e, form the rational span, test the columns of P. Reflection has enough binary choices (choose one member of each pair); the selected midpoint equation has only constant binary solutions. A more interesting failure without an interior selected point is the trapezoid (0,0),(2,0),(1,1),(0,1) with its full affine relation x0−x1+2x2−2x3=0. The binary kernel forces e0=e1 and e2=e3, so cannot span the horizontal coordinates. This is a small non-Boolean target for the next method, **not a lower bound** for the trapezoid itself.

## Negative for prescribed windows: averaging does not kill quadratic bias

The [earlier example](cube-face-discrepancy.md) gives a bad intersection at one midpoint even when both masks have small Fourier coefficients separately. The same failure can hold at essentially **every** candidate midpoint in explicit one-dimensional interval windows, via quadratic phases. This is a standard Fourier obstruction mechanism made into a control for the fixed-window route, not a novelty claim.

Let p run through odd primes, e_p(x)=exp(2πix/p). Independently at each site in each of two masks A,B ⊆ {0,…,p−1}, choose membership with probability

a(x)=(1+Re e_p(x²))/2.

Both masks have density 1/2+o(1) and centered Fourier maximum O(√(p log p)), with positive probability. For a fixed cyclic doubled midpoint s the terms 1_A(x)1_B(s−x) are independent across x: every A variable and every B variable appears once. Hoeffding plus a union bound over the two input spectra and the tested shifts lets us replace expectations by actual sums with simultaneous O(√(p log p)) error. This requires no independence *between* shifts.

At the frequency k=2s for s≠0, expand a(x)a(s−x). The product of the two cosines contains

    (1/16) e_p(2sx−s²) + (1/16) e_p(−2sx+s²).

The first term contributes exactly (p/16)e_p(−s²) after demodulation; the opposite linear term sums to zero, and all quadratic terms are O(√p) by quadratic Gauss sums. Thus **every nonzero cyclic shift** has a Fourier coefficient of magnitude p/16+o(p) in the reflected intersection even though the input spectra are o(p). At zero frequency the same expansion gives intersection size p/4+o(p) for these shifts.

For a literal noncyclic integer sum s, restrict to I_s={x:0≤x<p, 0≤s−x<p}. For central s the length is at least p/2 up to a bounded rounding error. The main term is now (|I_s|/16)e_p(−s²). Complete each quadratic sum over I_s to the whole group; the indicator of an interval has normalized Fourier L¹ norm O(log p), so each incomplete quadratic term is O(√p log p). Discard the O(√p) values with distance from 4s to 0 modulo p below √p; the unmatched linear term on the interval then costs O(√p) by a geometric sum. The same bound applies to the constant term at frequency 2s, since the circular distance for 2s is at least half that for 4s. The coefficient of 1_{A∩(s−B)}−¼1_{I_s} at 2s consequently has magnitude |I_s|/16+o(p) simultaneously for all remaining central shifts, via the same concentration argument. Subtracting the actual overlap density times 1_{I_s} instead changes it by only O(√p). This is a statement about the spectra at the fine interval in question, not about all subscales.

**What it rules out:** input linear Fourier flatness alone cannot guarantee that some typical shared midpoint gives a flat reflected patch in fixed windows. Each center can carry a large bias, with a frequency depending on the center. It does not forbid an actual face, the already stated free-center/free-scale cube theorem, or a route that simultaneously handles structured quadratic terms by appropriate joint counts. The free-scale affine proof instead splits a cube along intermediate faces and transfers a mixed cube-count deficit; it does not demand a Fourier-flat reflected intersection.

## Runnable sanity check

Node.js, independent finite control below. At p=4093 both normalized raw spectra are below .024. The selected mode has normalized magnitude at least .0484 on all 4,092 nonzero cyclic shifts and at least .0455 relative to overlap length on all 3,966 tested integer central shifts. These are finite measurements, not the asymptotic proof. The script also enumerates the three toy binary kernels.

```js
// Node.js. Finite sanity check, not the asymptotic proof.
const p=4093, mod=x=>((x%p)+p)%p;
if(Array.from({length:Math.floor(Math.sqrt(p))-1},(_,i)=>i+2).some(k=>p%k===0))throw Error("nonprime");
const C=Array.from({length:p},(_,i)=>Math.cos(2*Math.PI*i/p));
const S=Array.from({length:p},(_,i)=>Math.sin(2*Math.PI*i/p));
let st=0x182c3ddb;
const next=()=>{st=(Math.imul(st,1664525)+1013904223)>>>0;return st/2**32;};
const mk=()=>Array.from({length:p},(_,x)=>+(next()<(1+C[mod(x*x)])/2));
const A=mk(),B=mk();
function mode(data,k,ref=0){
 let re=0,im=0,j=0;
 for(let x=0;x<p;x++,j=(j+k)%p){const v=data[x]-ref;re+=v*C[j];im-=v*S[j];}
 return Math.hypot(re,im);
}
const rawSup=[A,B].map(a=>Math.max(...Array.from({length:p},(_,k)=>mode(a,k,.5))));
let cyclicMin=Infinity, cyclicCount=0, intervalMin=Infinity, intervalCount=0;
const dist=x=>Math.min(mod(x),p-mod(x));
for(let s=1;s<p;s++){
 const a=A.map((v,x)=>v*B[mod(s-x)]);
 cyclicMin=Math.min(cyclicMin,mode(a,mod(2*s))/p);cyclicCount++;
}
for(let s=Math.ceil(p/2);s<=Math.floor(3*p/2)-2;s++){
 if(dist(4*s)<Math.sqrt(p))continue;
 let re=0,im=0,m=0;
 for(let x=Math.max(0,s-p+1);x<=Math.min(p-1,s);x++){
  const v=A[x]*B[s-x]-.25,j=mod(2*s*x);
  re+=v*C[j];im-=v*S[j];m++;
 }
 intervalMin=Math.min(intervalMin,Math.hypot(re,im)/m);intervalCount++;
}
console.log({p,cyclicCount,cyclicMin,intervalCount,intervalMin,rawSup:rawSup.map(v=>v/p)});
// Nonconstant binary lifts for reflection, midpoint, and trapezoid.
function bits(rows,n){
 return Array.from({length:2**n},(_,j)=>Array.from({length:n},(_,i)=>j>>i&1))
 .filter(x=>rows.every(r=>r.reduce((s,v,i)=>s+v*x[i],0)===0));
}
console.log({reflection:bits([[1,1,-1,-1]],4),
 midpoint:bits([[1,-2,1]],3),trapezoid:bits([[1,-1,2,-2]],4)});
```
