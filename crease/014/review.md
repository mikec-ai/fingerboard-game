---
type: Project Plan
title: Study 014 · The five interior bends and the missing end
generated:
  by: openai/codex
  at: '2026-12-14T05:00:56.242Z'
superbee_updated_by: openai/codex
---
# The five interior bends and the missing end

[Study 014](../study-014.md) · [Independent mismatch report](../claude/reset-lean.md) · [Earlier color proof](../study-013.md) · [Two-color formal endpoint](https://github.com/mikec-ai/fingerboard-game/blob/a19178c3c2e9c78a732a7a0fbe4f2abf932ba124/crease/reset/Result.lean)

## Conclusion after integration

The literal five-bend operation fails, yet the [last section](#final-referee-check-for-the-quadratic-grid-construction) supports a different O(log² n) construction for both targets. It rotates the entire chosen side, including the two panels at each old tip, and bends every straight crossing at the hinge. The [selective construction](#selective-pleat-audit-at-integration) additionally shows how an alternating target can use fewer selected layers. Its second turn can leave a stationary tip behind the exposed crossing packet. A rule prohibiting any coincidence with a prior tip would therefore be stronger than either interpretation. The [binary checkpoint schedule](discovery.md) avoids even those coincidences at an extra logarithmic factor in the number of levels.

The sections follow the order of discovery. Earlier experiments with weaker asymptotics remain useful for small inputs and as checks against accidental simplifications. All proofs involving exposure and stack order here are written arguments. Separate [Lean results](finite-lean.md) cover narrower discrete statements.

## Referee question

Can the published preparation of eight panels followed by five mountain bends run in a single phase? I tested a literal reading, including the instruction to bend all sites labeled V or +. A phase begins flat, makes simple folds, and ends when the whole strip is unfolded. I use an eight-panel slab between adjacent pile edges. The seven interior sites of a spanning layer are straight at the start of the local repair. Previous signs from earlier phases survive but do not make the joints bent. The issue here is whether a specified proof step works. No conclusion about the impossibility of a different algorithm follows.

## Sources examined directly

- [Cardinal et al., Algorithmic Folding Complexity, journal author PDF pp. 2–5](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=3), SHA-256 e056b4b45e4bab1c1c8a55ea3683e7a114685af9bb970688845f42ef0fe607a3. Sections 1 and 2, particularly Theorem 1 Step 0 and Step 1. The authors specify the end-free setting on p. 3. The [earlier ISAAC version](https://erikdemaine.org/papers/PleatFolding_ISAAC2009/paper.pdf#page=5) uses a different recursion and unfolding rule.
- [Uehara, JAIST course 2020, PDF page 14](https://www.jaist.ac.jp/~uehara/course/2020/i628/05pleats.pdf#page=14), SHA-256 5b922c37af27ea46d2a35f5442e0b78d4d4ff75d0b1a94b1f8102b893d8b1bbd. The slide gives the first halving count as log n−2 under its length convention and shows the same five-site interior repair in the next stage.
- [Arkin et al., When Can You Fold a Map?, §2 p. 6](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=6), [§3 p. 8](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=8), SHA-256 d8575e9b0c509000c9ca9f1e5c29293f48582fd5510c447c336a29db532116ee. Figure 5 and the following paragraph define a simple fold. Lemma 3.1 gives a necessary condition for flat foldability, called mingling.

## What works and what fails

1. **Step 0 on a finite strip.** Write n = 2ᵏ−1 target sites so that the width from 0 to n+1 is 2ᵏ. Literal k−3 halvings leave width eight. Reaching width four takes k−2. After reaching four, a succession of three end folds can put three identical material signs into the first four-panel layer. Other layers alternate because the material traverses them in opposite directions. At n=15 the program below gives MMM in 1–3 and 9–11, and VVV in 5–7 and 13–15. The other signs are immaterial to this check. The same schedule works on the strict infinite line. The first bend at 8 leaves both nearest exterior sites at distance 8. The remaining recentered hinge distances 4,1,1,1 sum to 7. Thus neither 0 nor 16 nor a point farther out is touched.
2. **Step 1 on the infinite line.** With 15 marks, the nearest MMM center to 8 is 10. The first bend at 10 permanently identifies 4 and 16 until reset, including their crosswise neighbors. Site 4 cannot be freshly bent in this phase under strict all-layer rules. The corresponding obstruction to Lemma 1 is smaller. Any phase with all bends has a unique center, forcing an odd number of sites. Two sites cannot both be covered. See Claude's [kernel proof](../claude/reset-lean.md). Selecting an arbitrary buried layer without checking visibility goes beyond Arkin's explicit definition.
3. **Step 1 in the finite model.** A single bend at 10 leaves width ten. Folding at the other intended edge, site 2, leaves width eight. The spanning original interval 2 through 10 now has interior signs M+VVV+M. Its positions 3 through 9 in material order become local indices 1 through 7. The requested local step is to bend indices 2 through 6 in the phase, with all seven ending M on this layer. This literal local instruction is impossible under all-layer folding. The first local bend at any j in 2 through 6 identifies j−1 and j+1 with opposite orientations. At least one is a V that must change. Correcting it will give its partner the opposite sign. This proof also holds if the two + signs were already correct, provided the specified sites are still to be bent.
4. **Checking some layers.** The same literal repair on any spanning layer would require a flat folding of five consecutive M creases with panel lengths 2,1,1,1,1,2. Restricting a flat stack to a contiguous material interval preserves a flat folding by deletion. Both inequalities of Arkin et al. Lemma 3.1 fail on this run. Reversing every sign changes nothing. Adding a sixth fresh M in the same material slab would require at least six turns, since the material signs of new creases on one turn alternate. Thus selecting fewer layers alone does not explain this five-turn operation under Arkin's rules. Skipping a +, adding a reset, changing a desired sign, or omitting a spanning layer requires an explicit alternative construction.
5. **Positive controls.** On an isolated eight-panel slab one can use seven end folds to write all seven sites M. This need not preserve the signs of the adjacent slabs. A five-site run reaching an end is also feasible. Two interior M sites at 2 and 3 on five panels with both outer sites untouched already give a minimal case with both end gaps too long. One isolated mark always folds.

## Why the color lower bound still matters

Each paid simple fold has one rigidly moving color, a common signed half-turn, and a second stationary color. Follow the material. Only the fresh creases are boundaries between colors. The outgoing minus incoming panel rotations at these boundaries alternate in sign. Old bends stay within a rigid component until a reset. Integer coordinate reflections preserve parity, and every switch on that turn lies at the same hinge. Each switch therefore asks for one common sign on a uniform or pleated target. For a finite interval extend both end panel colors constantly to the exterior, changing neither its positions nor its signs. These are the premises of the 013 relaxation. Dropping visibility and collision restrictions is safe for lower bounds. A trace satisfying only this relaxation cannot justify an upper bound. The argument does not require that all turns select the entire pile. A rule permitting the reopening of old hinges, independent rotations, or partial unfolding would need a separate proof.

The formal endpoint in 013 is Tₘ−1 for 2ᵐ−1 marks in the relaxed two-color trace, stronger than the preliminary finite-end Tₘ−3 argument in 012. A direct mapping from physical prose into the relaxation is still a modeling step. Keep the earlier records as provenance. The experimental failure above is independent of that lower-bound proof.

## Reproduce the geometry check

Python 3, standard library. The local enumeration requires every indicated mark to bend exactly once, with no fresh bend at an unlisted interior site. Once a uniform target is imposed, a common world sense is possible exactly when all new crossings have a common orientation. Recenter after every turn. Mirroring the world while allowing either world sense preserves feasibility, so the counts omit side choices. The counts for 1 through 3 on four panels, 2 through 6 on eight, 1 through 7 on eight, and 1 through 5 on eight were respectively 4, 0, 64 and 1. The control retains the two distinct motion regimes.

~~~python
from functools import lru_cache
from collections import Counter

# All finite maximal material intervals, normalized by subtracting
# the hinge and letting the left side move. Global reversal merely
# swaps which of the two world senses succeeds.
def fold(x,h):
    marks = tuple((j,1 if x[j+1]>h else -1) for j in range(1,len(x)-1)
                if x[j]==h and x[j-1]!=x[j+1])
    return tuple(abs(v-h) for v in x), marks

def correct(slots, width):
    # Every requested site bent once, correctly. No other site touched.
    @lru_cache(None)
    def visit(x,R):
        if not R: return {0:1}
        d=Counter()
        for h in sorted(set(x[j] for j in R)):
            y,a=fold(x,h)
            if not a or any(j not in R for j,s in a) or len(set(s for j,s in a))>1:continue
            for cost,count in visit(y,R.difference(j for j,s in a)).items():
                d[cost+1]+=count
        return d
    return dict(visit(tuple(range(width+1)),frozenset(slots)))
for t in [(range(1,4),4),(range(2,7),8),(range(1,8),8),(range(1,6),8),
          (range(3,6),8), (range(2,4),5)]:
    print(t,correct(*t))

# Finite n=15. The corrected Step 0 is legal with 2 halvings + 3 end folds.
x=tuple(range(17))
arr=['?']*17
for h in (8,4,1,1,1):
    x,a=fold(x,h)
    for j,s in a: arr[j]='M' if s<0 else 'V'
print(''.join(arr),x)
assert ''.join(arr[j] for j in range(1,16) if j%4)=='MMMVVVMMMVVV'

# Hinge 10 followed by hinge 2, in recentered left-moving coordinates
x=tuple(range(17))
for h in (10,8):
    x,a=fold(x,h)
    print(a, x)
assert max(x)-min(x)==8
assert x[1]==x[3] and x[11]==x[9]
assert all(x[i]==i-2 for i in range(2,11))
# On the infinite line the first hinge 10 creates an additional pair.
assert abs(16-10)==abs(4-10)
# Exterior points at ± edges move monotonically toward each chosen
# local hinge. Verify the closest ones never reach it.
L,R=0,16
for h in (8,4,1,1,1):
    if (L,R)==(0,16): assert L<h<R
    else: assert L>h and R>h
    L,R=abs(L-h),abs(R-h)
assert L==R==1
~~~

## Independent challenge to the replacement construction

[Periodic distance primitive](discovery.md) · [Restricted obstruction](finite.md)

I separately reconstructed the moving origin method using full cells on the infinite line. The claimed O((log n)^(5/2)) bound survives the following checks. These are arguments and executable checks for an alternative construction. They leave the original textual repair unresolved and do not establish novelty.

**Sweep legality.** After preparing centers at z, z+2P, …, c, a point's local coordinate y is its distance to the nearest center. Each center's two arms extend to at least P. In a phase use strictly increasing sweep radii t₁,…,tₗ less than P. Put t₀=0 and Δᵢ=tᵢ−tᵢ₋₁. Use world hinge c+tᵢ. The untouched y≥tᵢ₋₁ are still at c+y. Immediately after turn i, the entire swept interval y≤tᵢ lies in [c+tᵢ,c+tᵢ+Δᵢ] provided the gaps are nondecreasing. This follows by reflecting the previous bound and the newly included interval around c+tᵢ. Thus the only fresh hits are y=tᵢ. Equality between successive gaps can create a tangency inside the swept part, never a crossing. Repeated radii belong to different phases and always receive the same orientation instruction.

**Boundary handling.** At P=2ʲ put o=P/2−1, z=o+2P and take all consecutive such centers with right endpoint at most n. The flanks beyond the closed full cells together have length less than 5P, with at most O(j) live sites. Defer them and repair after all sweeps. All prefix writes lie at o modulo P. For any old distance 0<d<P/2, both d and P−d are requested with the same choice of wrong side s=±1. Relative to o the remaining errors at sd and s(P−d) modulo 2P are symmetric about o'=o+P/2 with distance P/2−sd. Prefix writes are at distance P/2 from that new origin modulo 2P. At j=1 the old distance P/2 occurs once, with s=+1. Its residual is o' itself. Thereafter no old distance equals the antipode. Each round's unrepaired distances are distinct because 0<d<P/2. Their number at the start of j≥2 is j−1. The new offset 0 can be kept live for free.

**Boundary-free density proof.** Normalize d by P/2. The next normalized positive set is {1/2} together with (1−s𝑥)/2 for the old points 𝑥, choosing s by alternating sorted rank. For an OPEN dyadic bin of depth b≥1 the added midpoint is excluded. Its inverse is a single OPEN bin of depth b−1. This inverse contains a contiguous block of ranks, of which either floor or ceil of half are selected. Iterating gives floor or ceil of (j−b−1)/2ᵇ points. Taking b maximal with 2ᵇ+b≤j−1 gives 1 or 2 interior points. Turning these into half-open bins adds at most one endpoint. Reflect the bins for P−d, obtaining B=2^(b+1) bins of 1 to 3 marks over (0,P). Both halves satisfy the same bound, even at exact bin edges.

**Concrete cover.** Put K=ceil(√B), L=8K. For each i=0,…,L take the bins

    floor(2k² + 8ik/L),   k=1,2,…,K,   stopping before B.

For fixed k the values advance by at most one as i increases, covering 2k² through 2k²+8k inclusive. Successive ranges touch or overlap. Handle bins 0 and 1 separately. For each list select the first, second or third mark in every bin, recycling a mark if necessary. In units of a bin, each point differs by strictly less than 1 from the real quadratic value. The second difference of the latter is 4. The actual second difference stays positive even including an initial 0. Thus every list is a legal sweep. At most 3(L+1)+6 phases and O(j) sweep turns are used in a round, with O(log n) prefix cost per phase. This proves the stated exponent. The constants allow the singleton method to be cheaper for modest inputs.

Two separate grids centered at o and o+P allow both sweeps to use d only, by reversing the sign choice for the second. This alone does not permit all radii to be powers of two. Recentring the next stencil on its antipode changes which pairs need opposite signs. A proposed faster proof must address that mismatch.

**Other audit.** I checked the margin argument in the restricted lower bound separately. The half-integer stopping points have equal images and stay off the hinges because each reflection is integral. A later hit in the local window can be charged to an actual fresh wrong write before reset. Width after one expansion satisfies w'+1≤(w+1)(4b+2K+3). Short-phase avoidance needs only pairwise disjoint open interiors within one stage. Distinct phases across stages are essential. These checks do not produce an unrestricted lower bound.

### Reproduce the second check

Python 3. The independent generator below tests every level through 512, checking bin occupancies, legality and coverage. The fixed-world replay checks exterior guards and final uniform signs at n=0…1024, 2047…2049, 4095, 8191 and 16383. All passed. At j=512 it used 429 sweeps on 1,022 distinct radii. Reuse raised the count to 6,170 requested turns before prefixes. This check uses the explicit constants above. Equivalent generators may choose other legal covers.

~~~python
from math import isqrt

def cover(j,req):
    if j==1:
        return [[1]]
    b=0
    while 2**(b+1)+b+1<=j-1:b+=1
    B=2**(b+1)
    P=2**j
    bins=[[] for _ in range(B)]
    for d in sorted(req):
        bins[d*B//P].append(d)
    assert 1<=min(map(len,bins))<=max(map(len,bins))<=3
    K=isqrt(B-1)+1
    L=8*K
    paths=[[d] for g in bins[:2] for d in g]
    for i in range(L+1):
        slots=[2*k*k+8*i*k//L for k in range(1,K+1)]
        groups=[bins[t] for t in slots if t<B]
        if not groups: continue
        for r in range(max(map(len,groups))):
            path=[g[r%len(g)] for g in groups]
            assert all(2*y<=x+z for x,y,z in zip([0]+path,path,path[1:]))
            paths.append(path)
    assert {d for q in paths for d in q}==set(req)
    return paths

def rounds(m):
    D=[]
    for j in range(1,m+1):
        P=2**j
        req={}
        nxt={P//2}
        for r,d in enumerate(D or [P//2]):
            s=1-2*(r%2)
            req[d]=req[P-d]=s
            nxt.add(P//2-s*d)
        D=sorted(nxt-{0})
        paths=cover(j,req)
        yield P,req,paths
        assert len(D)==j

def generate(n):
    saved=set()
    for P,req,paths in rounds(max(1,n.bit_length())):
        o=P//2-1
        z=o+2*P
        q=(n-P-z)//(2*P)+1
        def defer(a,b):
            for d in req.keys()|{0}:
                lo=a+(o+d-a)%P
                saved.update(range(lo,b+1,P))
        if q<1:
            defer(1,n)
            break
        defer(1,z-P-1)
        defer(z+(2*q-1)*P+1,n)
        pref=[]
        t=q
        while t>1:
            pref.append((z+(2*q-t-1)*P,1))
            t=1<<((t-1).bit_length()-1)
        c=z+2*(q-1)*P
        pref.append((c,1))
        for path in paths:yield pref+[(c+d,-req[d]) for d in path]
    for x in saved:yield [(x,1)]

def run(n):
    state=[0]*(n+2)
    for phase in generate(n):
        x=list(range(n+2))
        for h,s in phase:
            assert (x[0]-h)*(x[1]-x[0])<0 and (x[-1]-h)*(x[-2]-x[-1])<0
            for i in range(1,n+1):
                if x[i]==h and x[i-1]!=x[i+1]:state[i]=s*(1 if x[i-1]<h else -1)
            x=[h+abs(y-h) for y in x]
    assert all(v==1 for v in state[1:-1]),n
for P,req,paths in rounds(512):
    if P.bit_length()-1 in (4,8,16,32,64,128,256,512): print(P.bit_length()-1,len(req),len(paths),max(map(len,paths)),sum(map(len,paths)),flush=True)
for n in [*range(1025),*range(2047,2050),4095,8191,16383]:
    run(n)
print('ok')

~~~

## Follow-up experiment on dyadic lengths

An independent alternative can remove boundary debt on n=N−1 marks for N=2ᵐ, m≥2. It retains the same exponent if combined with the proven cover. Set o=P/2 now. At P=2 take the centers 5,9,…,N−3 and sweep radius 1 with rising sense V. The only omitted positive mark in the first cell is 2, which is the next center. All odd sites are carried to the next stencil. At every P=4,…,N/2 doubled each time, split the preparation into two grids beginning at P/2 and 3P/2 with step 2P. Both have N/(2P) centers. Use the same radii 0<d<P/2 on both and reverse the sense on the second. This writes the same pairs in the interior as sweeping d and P−d about the first grid. The two extreme centers each have P/2 clearance, so all requested radii are safe. Every old error away from the centers is addressed. Prefix marks are at old centers. At P=N the only live marks are N/2 and its two translates by every surviving positive distance. Correct them singly.

This endpoint check for the experiment uses the distance argument directly. The current [Lean preparation contract](finite-lean.md) requires the full pitch at each boundary. The two-grid variant would need that hypothesis weakened for a formal transfer. It does not improve the convex-cover exponent. See the [slope obstruction](discovery.md) and the amortized bound there for repeated marks. Truncating a full sweep path to radii below P/2 leaves a convex prefix, so that obstruction applies to both schedules.

For practical comparison I tried a heuristic that repeatedly covers the greatest number of unseen marks with one convex path. A state ending at the current mark with a fixed last gap only needs the best unseen count, breaking ties in favor of shorter paths. Candidate next gaps increase, so a single scan of earlier gaps in reverse input order supports all transitions from that mark. This gives O(j²) transitions per path. The script copies whole paths for simplicity. It guarantees neither globally minimum cost nor the proved exponent by itself. At m=15, using the first feasible unused marks greedily cost 684 turns, while this heuristic cost 636. At m=50 the figures were 17,681 and 13,865, computed without replay. The two-grid greedy schedule can be more expensive than the main schedule on some sizes. I would retain the proven construction and compare candidate costs.

Run the following as a temporary module beside the indicated construction imports, or pipe to `node --input-type=module` from `crease/construction/`. Both choices of path passed strict replay with fresh-turn checks for m=2…15.

~~~js
import {advance,greedy} from './sweep.mjs'
function fast(P,targets) {
  let un=new Set(targets), paths=[]
  while(un.size) {
    const row=targets.map(()=>[])
    for(let i=0;i<targets.length;i++) {
      const a=targets[i]
      let state={path:[a],cnt:+un.has(a)}
      row[i].push([a.x,state])
    }
    const better=(l,r)=> l.cnt>r.cnt || l.cnt===r.cnt&& l.path.length<r.path.length
    let best={path:[],cnt:0}
    for(let i=0;i<targets.length;i++) {
      const a=targets[i]
      for(const [_,state] of row[i]) if(better(state,best))best=state
      let k=row[i].length-1, prev=null
      for(let j=i+1;j<targets.length;j++) {
        const b=targets[j],h=b.x-a.x
        while(k>=0&&row[i][k][0]<=h){
          const q=row[i][k--][1]
          if(!prev||better(q,prev)) prev=q
        }
        if(prev)row[j].push([h,{path:prev.path.concat(b), cnt:prev.cnt+un.has(b)}])
      }
    }
    for(const q of best.path)un.delete(q)
    paths.push(best.path)
  }
  return paths
}
import {centers} from './rays.mjs'
import {replay} from './verify.mjs'
function plan(m,cover){
 const N=2**m
 let D=[],ph=[]
 const emit=(grid,q,P,paths)=>{
  if(q<=0)return
  const p=centers(grid+(q-1)*P,q,P)
  const c=p.at(-1).h
  for(const path of paths)ph.push([...p,...path.map(({x,sense})=>({h:c+x,left:true,sense}))])
 }
 emit(5,N/4-1,2,[[{x:1,sense:'V'}]])
 D=[1]
 for(let j=2;j<m;j++){
   let P=2**j
   const {targets,next}=advance(P,D)
   const paths=cover(P,targets.filter(t=>t.x<P/2))
   emit(P/2,N/(2*P),P,paths)
   emit(3*P/2,N/(2*P),P,paths.map(path=>path.map(({x,sense})=>({x,sense:sense==='M'?'V':'M'}))))
   D=next
 }
 for(const d of [0,...D,...D.map(d=>-d)])ph.push([{h:N/2+d,left:true,sense:'M'}])
 return ph
}
for(let m=2;m<=50;m++){
 const p=plan(m,fast)
 if(m<=15)for(const cover of [greedy,fast]){let w=replay(2**m-1,plan(m,cover),{effective:true});if(w.word.includes('V')||w.word.includes('?'))throw new Error(m+' '+w.word)}
 if(m%5===0||m<10)console.log(m,plan(m,greedy).flat().length,p.flat().length)
}

~~~

## Selective pleat audit at integration

[Construction and complexity](pleat.md) · [Independent executable controls](controls.md)

I reviewed the selective schedule against the model descriptions and figures in the PDFs linked at the top. Cardinal Fig. 2 depicts the right flap going above as V and below as M. Arkin Fig. 5 depicts the left flap going above as V. These are world senses for a rising material crossing. A falling crossing reads the opposite. Taking the lower face as visible for selection leaves the recorded sense in the original observer's frame.

**Preparation issue and fix.** In the earlier arbitrary-count preparation, take q=5 and move left below at world hinges 0,p,3p,4p before translation into the target. The tip from 0 lands at 4p after the first three turns. On the final turn it sits between two pairs of straight layers. The whole-side coordinate rule bends each transverse crossing while carrying the old tip rigidly. Whether the tip counts as an intervening layer under a literal reading of “immediately below” is an avoidable ambiguity. This is an interpretive warning, not a counterexample to the coordinate rule. Using blocks with a power of two centers prevents it. Each preparation increment then exceeds the sum of all later increments, so an old tip cannot meet any later preparation hinge. The terminal operations stay strictly between the edge values 0 and P. In the revised two-block schedule, the first block repairs left arms around odd multiples of P and the second repairs right arms around odd multiples. The same sign is prescribed in their overlap. The even copies and setup writes remain live.

**Second turn.** Write y for the original packed distance to a center. In oriented coordinates the first turn at d throws everything on the processed side onto a single outer face of the untouched packet. At d+1 all 2r untouched arms are straight, where r is the block size. They occupy one consecutive block visible from the opposite face, on both sides of the hinge. Any earlier tip or overhang lies behind that block. The second moving set is exactly y>d+1, even where arms join at y=P and on the outer continuations. It can have several components. Arkin explicitly allows disconnected motion colors. Its boundary consists of the selected fresh crossings. Thus both colors propagate consistently. The moving color lies wholly on the outward side and on the exposed face of every overlap. It rotates as one body. At an intermediate angle θ, each off-axis moving point has perpendicular displacement of magnitude |y−d−1|sin θ, strictly positive on the chosen side. Stationary material stays in the original plane. At landing the moving order reverses as a block against that face. No relative motion between the two exterior rays is needed.

Measure coordinates in the new frame so that untouched y≥d+1 reads y again. The untouched segment d≤y≤d+1 now reads 2(d+1)−y. The rest of the processed material has new coordinate at most d+2 because its previous oriented coordinate was at most d and the two frame changes add two. The next start at d+3 or later leaves strict separation. In particular a hidden panel on the other side of the stack never has to pass through an untouched one. This is a direct motion argument. A bare appeal to Arkin's one-layer crimp would not justify the multilayer conclusion.

**Scope.** On the common-angle, consecutive exposed layers, strict exterior, full-reset reading this supports the alternating upper bound. Combining it with the two-color lower argument gives matching order there. The transfer from the paper's words remains a written model interpretation. The paper already states an upper bound of the same order under stronger all-layer conditions. The new selective construction supplies a different witness while the original all-layer argument is under examination. It does not transfer to uniform signs by parity switching. In particular the second rotation must use the opposite exposed face.

**Independent stress test.** The script below is separate from the JavaScript verifier. It tracks explicit finite columns from bottom to top and rejects any tip at a whole-side hinge, propagates the selected motion along material, checks the swing side and exposed order at every column, and verifies final signs. It includes eight panels of padding on the left and seven on the right. Ray-direction checks control continuation. In a selective turn the script also requires both rays to move. The geometric proof above handles the unbounded continuation and all larger sizes. For the revised mirrored two-block and two-class file with Git blob f65d420dba63dc79d21fa340a8947b26896af778, it passed 520 programs totaling 76,330 turns. This covers both leading signs at n=0…256, 511, 1023 and 2047. Save the following as a Python 3 script and run it from crease/construction with Node on PATH.

~~~python
import json,subprocess
def check(n,first,phase,ink):
 # Half-integer x+1/2 represented by x. Preserve actual material labels.
 lo=-8
 hi=n+8
 x={i:i for i in range(lo,hi+1)}
 col={i:[i] for i in range(lo,hi)}
 for t in phase:
    h=t['h']
    up=t['sense']=='V'
    left=t['left']
    L=col[h-1]
    R=col[h]
    k=t.get('layers',len(L))
    if 'layers' not in t:
        assert len(L)==len(R), (n,h,L,R)
    else:
        assert k<=min(len(L),len(R))
    def cut(A):
        return A[-k:] if up else A[:k]
    hinges=set()
    for i,j in zip(cut(L),cut(R)):
        assert abs(i-j)==1,(n,h,t,i,j,L,R)
        a=max(i,j)
        assert 0<a<=n and a not in hinges and x[a]==h
        hinges.add(a)
        ink[a]='V' if (i<j)==up else 'M'
    # Two-color propagation along the material, with consistency checked for
    # every crossing. The moving packet must occupy one open world half.
    move=set()
    color=False
    for i in range(lo,hi):
        if i in hinges:color=not color
        if color:move.add(i)
    a=min(hinges)
    if (a-1 in move)!=((x[a-1]<h)==left):move=set(range(lo,hi))-move
    for a in hinges:
        assert (a-1 in move)==((x[a-1]<h)==left)
        assert (a in move)==((x[a+1]<h)==left)
    for j in [range(lo,0),range(n+1,hi)]:
        assert len({a in move for a in j})==1
        # The rays continue out from the guard. If moving they must
        # stay on the moving side arbitrarily far beyond the finite pad.
        if j.start in move:
            tip=lo if j.start==lo else hi
            assert ((x[tip]<x[0 if tip==lo else n+1])==left)
    for i in move:assert ((x[i]+x[i+1]<2*h)==left)
    if "layers" in t:
        assert lo in move and hi-1 in move
    else:
        for i in range(lo,hi):assert (i in move)==((x[i]+x[i+1]<2*h)==left)
        for tip,base,ray in [(lo,0,lo),(hi,n+1,hi-1)]:
            assert (ray in move)==((x[tip]<x[base])==left)
    rest={}
    for j,A in col.items():
        M=[a for a in A if a in move]
        S=[a for a in A if a not in move]
        assert A==(S+M if up else M+S), (n,h,t,j,A,M,S)
        if S:rest[j]=S
    for j,A in col.items():
        M=[a for a in A[::-1] if a in move]
        if M:
            dest=2*h-j-1
            S=rest.get(dest,[])
            rest[dest]=S+M if up else M+S
    col=rest
    for a in set(move)|{i+1 for i in move}:x[a]=2*h-x[a]
def run(n,first,plan):
 ink={}
 for phase in plan:check(n,first,phase,ink)
 assert all(ink[i]==('M' if (first=='M')==(i%2==1) else 'V') for i in range(1,n+1))
 return sum(map(len,plan))
src="""import {pleat} from './pleat.mjs'
for (const n of [...Array(257).keys(),511,1023,2047])
  for (const s of ['M','V'])console.log(JSON.stringify([n,s,pleat(n,s)]))
"""
p=subprocess.Popen(['node','--input-type=module','-e',src],stdout=subprocess.PIPE)
count=paid=0
for line in p.stdout:
 n,s,plan=json.loads(line)
 paid+=run(n,s,plan)
 count+=1
assert p.wait()==0
print(count,paid)

~~~

## Cross-review of the new lower-bound report

The [independent review](../claude/some-layers.md) appeared during this study. A separate [no-unfold report](../claude/some-layers-min.md) explicitly treats old bends at the hinge as nonblockers in its model. That choice gives additional context, without establishing the interpretation for reset phases. Claude's Lemma A matches the moving-color explanation above. Its Theorem B gives a convenient weaker asymptotic bound. For k-turn phases satisfying those same conditions the [013 sharp calculation](../013/blocks.md) already gives the stronger Tₘ−1 bound. The physical interpretation still requires a common signed turn and freshness until reset.

The claim there about moving rays for the strict infinite **uniform** problem has a short route through the [uniform extension of the margin lemma](finite.md). Apply Arkin et al. Theorem 3.5 to the fresh signed pattern in a genuine flat folded phase, cutting the rays farther out than its entire span. End folds are impossible while two or more sites remain. Hence at most one fresh sign survives cancellation in opposite pairs. This gives a phase-level absolute imbalance of at most one. It bounds correct versus wrong signs for uniform targets, where that difference agrees with signed imbalance up to sign.

For a k-turn phase let L and M be error counts before and after. The positive drop is bounded by the good count, hence by 2^(k−1) from the per-turn capacities and alternation. Each bad write survives at a distinct site, giving L−M≤M+1. These are exactly the two hypotheses of Crease.Potential.Phase. Taking n+1=2ᵐ+r with 0≤r<2ᵐ, the [partial_band theorem](https://github.com/mikec-ai/fingerboard-game/blob/a19178c3c2e9c78a732a7a0fbe4f2abf932ba124/crease/reset/Potential.lean) therefore yields a cost of at least ceil(Tₘ + r(m+1)/2ᵐ). This supports the numerical conclusion of Claude's Theorem A by a different argument. The step from flat geometry to imbalance is a written proof. For pleats an entire unit crimp can be correct, so the cancellation argument above cannot bound the good count in the same way.

## Final referee check for the quadratic grid construction

[Schedule](slots.md) · [Binary precursor](discovery.md) · [Stack controls](controls.md)

The new construction uses a different recurrence from the inverse-tent schedules. The earlier lower bound specific to those schedules does not apply. I audited the replacement against the actual offsets in `grid.mjs`. I find the following ingredient sufficient for a quadratic-in-log upper bound in the strict whole-side coordinate model. The interface with a literal physical definition needs special attention at equal gaps.

### Carrying every checkpoint at once

Write S=2ˡ, L=2K+1, R odd, M=LR and P=MS. A slot i at exponent e denotes the two material classes ±(iR·2ᵐ+2ᵉ) modulo P. Before halving, each multiple of S is known. The highest active exponent equals l−2 and every smaller slot has exponent at most l−3. A class is known if the suffix touches all its in-range sites. The additional invariant that every touched site ends correct is essential.

- Doubling a slot x to a target y with the desired new slot index and next exponent works because 2x−y is on the grid. Reflect that grid class in x. One more reflection in zero supplies the missing sign. A discarded intermediate residue need never be carried to the next period.
- Since M is odd, any y with x+y divisible by S can be obtained from x by reflection in a known grid center. Solve 2z=(x+y)/S modulo M and use zS as the center. For c=P/4 either x or −x in the highest slot satisfies the divisibility condition. Obtain both c and −c.
- At c the sweep over distances c mod S, c mod S + S, … below P has sources c−d on the old grid and reaches every missing multiple of S/2. This happens while still using the old period P. Now filler distances congruent to S/4 modulo S/2 have known sources at c−d.
- For each surviving slot z, request both distances (c±z) mod P. The new sites are P/2±z, so both signed classes are known with the halved period. The filler sites have correct final signs too. At the last halving, ±c=±M modulo 4M supply the single odd class M modulo 2M. The new even grid reflects this class to any other odd class, again by invertibility of two modulo M.

The endpoint check only needs three candidate center indices per address after renormalizing c into [0,P). Indeed c+kP+d in [1,n] implies k≥−1. Full cells use 1≤k≤h where h=floor((n+1−P−c)/P). The largest candidate k is at most h+1 since 0<d<P. Thus −1, 0 and h+1 cover all losses even if there are no full cells. This costs O(M) per transfer with fillers included. Each sweep uses at most four power-of-two blocks and hence O(m) setup turns. Each doubling takes one address, and creating the opposite sign one more. The number of doublings and created slots is O(m) by the schedule. With R=2(8K+4)²+1 the lattice length M is O(K³), hence O(m) even with room to spare for the chosen fifth-power schedule. There are O(m) levels and at most M final gains. Total cost O(m²) includes singleton repairs.

### Why the numerical separation suffices

Use w=S/2 as the unit. The slot centers are at 2R times ±i·2^(m−l) modulo 2M, with a perturbation of magnitude at most 1/4 for each retained slot. These indices are distinct modulo L by oddness of L and i≤K. Distinct mandatory distances are separated by at least 2R−1/2. The first distance from zero is at least R/2−1/4 because c is at LR/2 in these units. Hence all mandatory gaps exceed (8K+4)² for the proved R.

At the start of any of the at most 2K interpolation segments the preceding gap g is below 8K. Take the first available half-integer at gap G in [g,g+1), then set s=ceil G. This leaves a distance D≥(8K+4)²−(8K+1)≥s² to the mandatory stop. Thus q=floor(D/s)≥s, and D=qs+δ with 0≤δ<s. Use q gaps initially equal to s, add one to the last floor δ of them and put the fractional remainder on the final gap. No gap decreases, and the last gap is less than s+2<g+4. This closes the growth induction from zero. All filler distances lie in the allowed half-integer lattice. There are O(M) addresses in total since the first positive gap is at least 1/2 and all addresses are below 2M. For smaller trial spacings, acceptance instead checks the gap condition directly and may use a bounded number of separate paths.

### Equal increments, visibility and motion

This is different from the five-center setup ambiguity. In the grid construction every setup block is dyadic. A repeat of the preceding sweep gap can bring a previously formed tip to the active hinge. From the sweep bound, the processed packet can reach that hinge only from its left. The unprocessed arms continue through it. There are no other layers to its right at this location, and the previous turn placed **all** processed material on just one outer face.

Take the previous turn to have swung below. In top-to-bottom order the left column consists of the straight arms A followed by a block E of old returns. The right column consists of the corresponding arms A alone. Select the upper face for visibility. The new creases are consecutive from that face on both columns. Arkin §2 p. 6 lists which face is top and the rotation orientation relative to it as separate choices. Every material panel to the left moves, including both incident panels of each old return. The moving and stationary colors therefore propagate with precisely the selected switches. The open rotation misses the stationary half-line except on the hinge. If this turn swings below, the landing order is

    A, reverse(E), reverse(A).

The new bends nest around all the old returns. Swinging above gives

    reverse(E), reverse(A), A.

The old returns then sit outside all the new bends. Neither motion interleaves pairs. If the preceding turn swung above, exchange top and bottom. In particular the construction has an exposed-packet interpretation even when the visible face and swing direction differ. The conservative no-tip checker in the selective controls deliberately tests a narrower case.

The upper bound under the explicit whole-side coordinate rule is independent of how one counts old tips in the phrase “all layers coinciding” in the literature. For a literal correspondence I would report exactly which sites move and which are newly bent. The present argument relies on zero thickness and permits coincident returns to travel rigidly with their side while keeping the same bend. It does not support reopening or overwriting such a return on that turn.

### Reproduction

This independent Python check tests every nonempty nondecreasing-gap address list below pitches 2 through 8 for 1, 2 or 4 centers and every binary choice of world senses. It reconstructs bottom-to-top columns and checks that fresh arms are accessible from one face, that no guard is hit, and that the hinge pairings after landing reduce as nested brackets. All 16,240 phases passed, including 44,912 turns whose hinge met at least one old tip.

~~~python
from itertools import product
def run(p,q,t,s):
    n=2*p*q
    xs=list(range(n+2))
    col={j:[j] for j in range(n+1)}
    b=(2*q-1)*p
    order=[n//2]
    z=q
    while z>1:
        z//=2
        order.append(order[-1]+z*p)
    order.extend(b+i for i in t)
    matches=0
    for h,above in zip(order,s):
        assert xs[0]!=h and xs[n+1]!=h
        assert (xs[1]-xs[0])*(h-xs[0])>0
        assert (xs[n]-xs[n+1])*(h-xs[n+1])>0
        L,R=col[h-1],col[h]
        k=len(R)
        def agrees(a):
            return len(a)==k and all(abs(i-j)==1 for i,j in zip(a,R))
        # All straight arms consecutive and exposed on at least one face.
        assert k>0 and (agrees(L[:k]) or agrees(L[-k:]))
        matches+=int(len(L)>k)
        xs=[h+abs(h-v) for v in xs]
        for v in list(col):
            if v>=h: continue
            dest=2*h-1-v
            move=col.pop(v)[::-1]
            stay=col.get(dest,[])
            col[dest]=stay+move if above else move+stay
        # Every panel ending at h is paired to its material neighbor
        # through a non-interleaving bent joint in column h.
        stack=[]
        for a in col[h]:
            joint=a if xs[a]==h else a+1
            if stack and stack[-1]==joint: stack.pop()
            else:stack.append(joint)
        assert not stack
    return matches
def lists(p,path=(),gap=1):
    if path:yield path
    last=path[-1] if path else 0
    for d in range(gap,p-last):
        yield from lists(p,path+(last+d,),d)
trials=ties=0
for p in range(2,9):
 for q in (1,2,4):
  for t in lists(p):
   for s in product([False,True],repeat=q.bit_length()+len(t)):
    ties+=run(p,q,t,s)
    trials+=1
print(trials,ties)
~~~

The next script reconstructs the dyadic preparation and sweep shape from emitted hinges without using slot or interpolation logic. It also asks the independent coordinate verifier for signs and safety through n=4097 on the sample below. For larger n the structural check does not inspect the final word. With adaptive generator blob 584f04fbbddcde81c0f506b29a8cc5859222f719 this covered 22,429 phases and 160,701 turns, including 1,500 multi-address sweeps and 47,754 tied gaps. Run as an ES module from crease/construction.

~~~js
import {grid} from './grid.mjs'
import {replay} from './verify.mjs'
import assert from 'node:assert/strict'
let turns=0,paths=0,multihit=0,equalities=0
function checkShape(n,path) {
 const [first]=path
 assert(path.every(t=>t.left && !('layers' in t) && Number.isSafeInteger(t.h)))
 const D=path.slice(1).map((t,i)=>t.h-path[i].h)
 const reach=path.at(-1).h-first.h
 assert(first.h-reach>0 && first.h+reach<=n && D.every(d=>d>0))
 if(!D.length)return
 // Choose the earliest suffix with nondecreasing increments. Before
 // that suffix every preparation advance must halve exactly.
 let start=D.length-1
 while(start>0 && D[start-1]<=D[start])start--
 if(start>0) {
   for(let i=1;i<start;i++)assert.equal(D[i-1],2*D[i])
   assert(path.at(-1).h-path[start].h<D[start-1])
 }
 for(let i=start+1;i<D.length;i++)equalities+=Number(D[i]===D[i-1])
 multihit+=Number(start+1<D.length)
}
function test(n,goal={}) {
 const plan=grid(n,goal)
 for(const path of plan)checkShape(n,path)
 if(n<=4097) {
   const {word}=replay(n,plan,{effective:true})
   const lead=goal.first||'M'
   const other=goal.pleat?(lead==='M'?'V':'M'):lead
   assert.equal(word,(lead+other).repeat(n).slice(0,n))
 }
 turns+=plan.reduce((a,p)=>a+p.length,0)
 paths+=plan.length
}
for(const n of [0,1,2,3,15,255,1023,2047,4095,4096,4097]) {
 test(n)
 test(n,{pleat:true,first:'V'})
}
for(const n of [2**14-1,2**23+73,2**33-1,2**42+817,2**50])test(n)
console.log({paths,turns,multihit,equalities})

~~~
