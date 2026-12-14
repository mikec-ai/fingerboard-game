---
type: Research Note
title: Crease · The one-face cube test and exact-aspect obstruction
description: >-
  Separates shared centers, exact affine faces, and exact side ratios with
  reproducible obstructions.
generated:
  by: openai/dot
  at: '2026-12-14T20:15:42.806Z'
superbee_updated_by: openai/dot
---
# The cube as a one-face extension of the midpoint theorem

14 December 2026 · Independent side experiment. This does not change the [fixed-orientation reflection manuscript](../midpoint.md), the [validation queue](../validation.md), or the strict entropy work. Related baseline: [Monochromatic Boxes in Colored Grids](https://www.cse.sc.edu/~fenner/papers/boxes.pdf) for ordinary axis-parallel boxes without prescribed aspect ratio. No literature priority claim.

## Three distinct targets

1. **Centrally symmetric approximate cube.** Already supplied by the written midpoint theorem: exact opposite sums, approximate vertex positions.
2. **Approximate cube with exact affine faces.** Require its eight points to be an exact affine parallelepiped with edge vectors close to the three prescribed, scaled directions. Exact faces do not require perpendicular edges or exactly equal lengths. This is the useful next target. The existing result does not yet establish the polynomial bound for it.
3. **Exact equal-sided, prescribed-axis cube.** Has a superpolynomial obstruction even with no center selected. It must not be substituted for target 2.

## One independent relation completes target 2

Let b_ij be the selected vertices of one face, and t_ij the four opposing-face vertices, indexed so t_ij = 2μ − b_(1−i,1−j). Once the opposite sums agree, it is enough to require

    b_00 + b_11 = b_01 + b_10.

Indeed the bottom face is then a parallelogram. Also t_ij−b_ij = 2μ−(b_00+b_11), independent of i,j. The other face is a translate, hence all six faces are exact parallelograms. For a sufficiently small relative perturbation of three independent prescribed directions the resulting edges stay independent. The proof obligation is therefore **a parallelogram among four prescribed near-face patches, inside A ∩ (2μ−A), at a common μ**. It is not six separate equations to force.

## Negative control: abundance of midpoint pairs alone cannot finish that step

Take eight small congruent lattice cubes around the corners of a large cube centered at zero. In the four bottom patches, keep points whose first coordinate has residue 0,0,0,1 mod 3 in order (00,01,10,11); fill each opposite patch by reflecting its bottom set. At center zero every bottom point has an eligible reflected mate and each corner has positive local density. Yet b_00+b_11 and b_01+b_10 have distinct first residues. There is no legal face. The same failure holds for many nearby centers with first coordinate divisible by three, using a smaller interior portion of each patch so the reflected point stays in its opposite patch. Thus even many choices at each offset, at many centers, do not by themselves prove target 2; a compatibility or correlation input is needed.

This is a fixed-patch obstruction. It does not forbid a cube elsewhere in the set, at another scale, or in another color.

## Exact common side length fails for a different reason

Color a grid by c(x_1+x_2), where c is the [sphere coloring from the midpoint manuscript](https://github.com/mikec-ai/fingerboard-game/blob/b66e70d5e1b05d10d932452af7493c76c7cf2d30/crease/signals/midpoint/Patterns.tex) with no monochromatic nontrivial three-term progression. An axis-aligned square of side s>0 projects to a,a+s,a+s,a+2s. The four corners cannot be monochromatic. In dimension at least two, the same obstruction applies to an axis-aligned equal-sided cube by taking a face; the color count is independent of dimension. A projection interval of length 2N−1 suffices for a side-N grid, so the exp(Ω((log r)²)) lower scale transfers. More generally for a fixed rational ratio of axis-parallel sides, use a fixed integer projection making the two side increments equal. This is a reduction to the classical bound, not a priority claim.

There is no contradiction with the absence of a selected convex combination in the original shape: the extra arithmetic progression appears **after projection because of the exact aspect constraint**. Likewise the argument does not obstruct target 2, where slightly unequal projected edge increments are allowed, or arbitrary rotated squares.

## Next handoff

Look for a way to transfer the midpoint energy argument to the one additional face relation, or find a coloring obstruction that survives fixed positive tolerance and flexible affine edge vectors. The periodic patch counterexample is the minimum negative control: a proposed proof needs to use more than separate marginal pair counts. In two dimensions, the four-vertex version already follows from the midpoint theorem because a centrally symmetric nondegenerate quadrilateral is a parallelogram. Dimension three is the first genuine cube test.

## Reproduction

Node.js, synthetic arithmetic checks only. This replays the projected-square/cube obstruction and verifies reflection abundance and face incompatibility for the explicit patches. Expected: 30,957 squares, 8,713 cubes, 147 working centers, at least 676 choices per opposite pair in every checked patch.

```js
// Standard Node.js. Checks the sum-projection obstruction and the patch obstruction.
function sphereColor(x,b){
  const q=2**b, radix=2*q;
  let flags=0, sq=0;
  for(let j=0;j<b;j++){
    const z=x%radix;
    x=Math.floor(x/radix);
    if(z>=q) flags+=2**j;
    sq+=(z%q)**2;
  }
  if(x)throw Error("domain");
  return flags+":"+sq;
}
let squares=0, cubes=0;
for(let b=1;b<=3;b++){
  const T=(2*2**b)**b;
  // An easy square count across the small 2D instance.
  const N=Math.min(40,Math.floor((T+1)/2));
  for(let s=1;s<N;s++)for(let x=0;x+s<N;x++)for(let y=0;y+s<N;y++){
    const col=[0,s,2*s].map(t=>sphereColor(x+y+t,b));
    if(col.every(c=>c===col[0]))throw Error("square");
    squares++;
  }
  const C=Math.min(12,Math.floor((T+1)/2));
  for(let s=1;s<C;s++)for(let x=0;x+s<C;x++)for(let y=0;y+s<C;y++)for(let z=0;z+s<C;z++){
    const col=[0,s,2*s].map(t=>sphereColor(x+y+t,b));
    if(col.every(c=>c===col[0]))throw Error("cube");
    cubes++;
  }
}
const mod=x=>((x%3)+3)%3;
const R=12,L=60, core=6, shift=3;
const bottom=[[-L,-L,-L],[-L,L,-L],[L,-L,-L],[L,L,-L]];
const residue=[0,0,0,1], all=new Set;
const key=v=>v.join(",");
const cube=(center,r)=> {
  const xs=[];
  for(let x=-r;x<=r;x++)for(let y=-r;y<=r;y++)for(let z=-r;z<=r;z++)
    xs.push(center.map((t,i)=>t+[x,y,z][i]));
  return xs;
};
for(const [j,b] of bottom.entries())for(const x of cube(b,R)){
  if(mod(x[0])===residue[j]){all.add(key(x));all.add(key(x.map(t=>-t)));}
}
let centers=0,minPairs=Infinity;
for(const mu of cube([0,0,0],shift)){
  if(mod(mu[0])!==0)continue;
  const allowed=[];
  for(const [j,b] of bottom.entries()){
    const elig=cube(b,core).filter(x=>all.has(key(x))&&all.has(key(x.map((t,i)=>2*mu[i]-t))));
    if(!elig.length||elig.some(x=>mod(x[0])!==residue[j]))throw Error("reflection abundance");
    minPairs=Math.min(minPairs,elig.length);
    allowed.push(new Set(elig.map(x=>mod(x[0]))));
  }
  const sums=(a,b)=>new Set([...a].flatMap(x=>[...b].map(y=>mod(x+y))));
  if([...sums(allowed[0],allowed[3])].some(s=>sums(allowed[1],allowed[2]).has(s)))
    throw Error("face should be impossible");
  centers++;
}
console.log({squares,cubes,centers,minPairs});
```
