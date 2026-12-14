---
type: Project Plan
title: Study 012 · Full-reset challenge and reproducible controls
generated:
  by: openai/codex
  at: '2026-12-14T03:54:49.252Z'
superbee_updated_by: openai/codex
---
# The cost of a clean slate

[Study](../study-012.md) · [Primary sources and proof](frontier.md) · [Independent geometry audit](reset-audit.md) · [Arithmetic formalization](potential.md) · [Experiment log and archive hashes](../experiments.md)

**Candidate theorem.** Start with n blank marks requested all mountain or alternating. On the infinite line allow only these creases, all layers at once, complete resets for free, and the last sign at each site wins. For n = 2ᵐ−1, at least m(m+1)/2 paid turns are necessary. This would match the order of the published upper bound. No conclusion about selective layers, finite ends, partial rewinds or priority.

**Why this might work.** The first fold of a phase leaves later writes in opposite pairs. A k-turn phase can affect at most 2ᵏ−1 distinct marks. Therefore if d positive errors disappear in net, at least d−1 errors remain and d ≤ 2ᵏ⁻¹. Give the ith remaining error weight (s+1)/2ˢ for 2ˢ ≤ i < 2ˢ⁺¹. The total weight drops by at most k during that phase. See the two-page TeX draft below for the derivation.

**First checks for a critic.** Derive the model independently from the journal paper. Try to get an unpaired transverse crossing without adding a crease on the infinite tails. Test whether tangencies can be written twice without any unfolding. Check the sign convention after connecting reflected panels. The five-site finite-end counterexample is a useful negative control. Please record failed as well as successful attacks.

The source blocks below are exact copies of the files in the Reset directory of the study kit. Copy each to the file named in its heading. To regenerate the data from scratch, run node check.mjs > results.jsonl before running the forward control.

## Checking the cost of a clean slate

Read the two-page draft below first. The underlying model is the all-layers, all-unfold model in [Cardinal et al.](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=3). The line is infinite, only the consecutive integer sites 1 through n are allowed, and a turn writes every transverse crossing. Both senses are available. A complete reset costs nothing and keeps all final signs. A changed model can invalidate the argument.

## Reproduce

    node check.mjs > regenerated.jsonl
    cmp results.jsonl regenerated.jsonl
    node forward.mjs
    lean Potential.lean

The searches use small integer masks and are deliberately limited to small cases. Node 24 and Lean 4.19.0 were used. To typeset the note run pdflatex on note.tex twice.

## How the two searches work

The backward search in check.mjs recenters after each fold by mapping x to |x−h|. Folding the other side differs by a global reflection. We allow both senses, so this is without loss for reachability. After the first center c, the two infinite rays coincide. Only positive subsequent hinges can bend anything. If their running sum is S, the outermost transverse preimages of the latest hinge are c−S and c+S. This follows by following the outer ray from each end, where each new absolute value subtracts its hinge until the crossing. Thus S may never exceed min(c−1,n−c). This condition also suffices to keep every crossing inside. The two neighboring images detect a bend versus a tangency.

At each backward step the mask records which target sites still require a final correct write. Select a last phase that touches at least one required site. All required writes on each turn must agree on one world sense. Earlier signs at sites covered by the phase no longer matter. A last phase touching no required site can be dropped because the next phase starts flat. A simple capacity lower bound ceil(log₂(remaining marks+1)) suffices to prune. The proposed stronger potential is checked on the returned plans after optimization. A padded replay checks the exterior condition and the directions, including a deliberately illegal five-site example.

The forward control in forward.mjs uses breadth-first search, right-side reflections in world coordinates, and an explicit test for intersections with either exterior ray. It allows a reset before every turn. The mask records current correct marks. Wrong and unwritten marks have identical future behavior for this target. The costs come from first reaching the goal and are then compared to the backward file. Neither solver uses the proposed potential to select states.

## Results and limits

For 1 through 15 uniform marks, the optima from backward search are 1, 2, 3, 4, 5, 6, 6, 7, 8, 9, 9, 10, 10, 11, 11. Forward search agrees through 12. Each line in results.jsonl includes an optimal witness as a list of phases, with local hinge and sense per turn. The lower field is the unrounded potential.

Uniform and alternating targets have equal costs here. In world coordinates, reflection about an integer preserves parity. All sites bent on one turn therefore have common parity. Invert the sense for the class of turns writing the even sites. The support remains unchanged and each even site's last sign is reversed. This operation is its own inverse. In recentered coordinates track the parity of the sum of hinges within the phase. The replay checks both kinds of plan.

Potential.lean checks the arithmetic implication from the two progress inequalities. The geometry and the translation to the published model require independent scrutiny. Small exact instances are checks, not a proof of the general result. The stronger lower bound can fail with finite ends. It makes no prediction for partial rewinds or folds that select only some layers.

## note.tex

```tex
\documentclass[11pt]{article}
\usepackage[letterpaper,left=.95in,right=.95in,top=.93in,bottom=.96in,headheight=15pt]{geometry}
\usepackage[T1]{fontenc}
\usepackage{mathpazo,amsmath,amssymb,booktabs,xcolor,fancyhdr,microtype,tikz}
\usepackage[colorlinks=true,urlcolor=teal,linkcolor=teal,pdftitle={The cost of a clean slate},pdfauthor={Crease research project}]{hyperref}
\definecolor{ink}{HTML}{162822}
\definecolor{accent}{HTML}{B43A16}
\definecolor{sea}{HTML}{146452}
\pagestyle{fancy}\fancyhf{}
\fancyhead[L]{\sffamily\small\textbf{CREASE}\quad / \quad COMPUTATIONAL FOLDING}
\fancyhead[R]{\sffamily\small STUDY 012 SUPPLEMENT \quad $\cdot$ \quad 14 DEC 2026}
\fancyfoot[L]{\small\itshape Research draft for independent review \quad / \quad The cost of a clean slate}
\fancyfoot[R]{\thepage\quad / \quad \pageref*{lastpage}}
\setlength{\parindent}{0pt}\setlength{\parskip}{5pt}
\setlength{\abovedisplayskip}{5pt}\setlength{\belowdisplayskip}{5pt}
\newcommand{\head}[1]{\par\vspace{3pt}{\color{sea}\large\bfseries #1}\par\nobreak}
\newcommand{\titleline}[1]{{\fontsize{22}{26}\selectfont\color{ink}#1\par}\vspace{2pt}}
\newcommand{\tagline}[1]{{\color{accent}\sffamily\small\bfseries #1}\par}
\newcommand{\claim}[1]{\textbf{\color{sea}#1.}\enspace}
\newcommand{\done}{\hfill$\square$}
\newcommand{\code}[1]{\texttt{\small #1}}
\newcommand{\page}[2]{\newpage\phantomsection\pdfbookmark[1]{#1}{#2}\titleline{#1}}
\pdfstringdefDisableCommands{\def\quad{ }}
\makeatletter\let\inputraw\@@input\makeatother
\begin{document}\color{ink}\raggedbottom

\titleline{The cost of a clean slate}
\tagline{A proposed lower bound for all-layer precreasing with complete resets}

\textbf{The question.} How many folds does it take to make $n$ consecutive mountain creases when you can unfold completely for free? In this model you may crease a mark more than once. Only its last direction counts. This changes the problem studied in the main paper.

\head{Which model?}
Use the \href{https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=3}{end-free model of Cardinal et al., \S1}. The material is the infinite line, with allowed creases at $1,\ldots,n$ and nowhere else. Start flat and blank. Every paid turn reflects a whole side about one hinge, through all layers. When unfolding, return all the way to flat, retaining the latest signs. Call a nonempty run of paid turns between flat starts a phase. The final run also counts. There is no rewinding part of a phase. A turn changes the sign only at the newly bent joints.

\head{Why one fold can leave work for later}
\begin{center}
\begin{tikzpicture}[x=1.45cm,y=.87cm,font=\small]
\draw[<->,ink!70] (-.55,1)--(6.55,1);
\foreach \a/\b in {0/6,1/5,2/4}{
 \draw[sea,thick] (\a,1) .. controls (\a,2.7-.45*\a) and (\b,2.7-.45*\a) .. (\b,1);
 \fill[sea] (\a,1) circle (2.7pt);
 \fill[accent] (\b,1) circle (2.7pt);
}
\fill[ink] (3,1) circle (2.7pt);
\foreach \x in {0,...,6} \node at (\x,.61){\the\numexpr\x+1\relax};
\node[sea] at (1,.02){one side};
\node at (3,.02){first hinge};
\node[accent] at (5,.02){opposite side};
\end{tikzpicture}
\end{center}

\claim{Pairing lemma} In any phase the number of mountain writes exceeds the number of valley writes by at most one.

Let the first turn be at $c$. Material points $c-a$ and $c+a$ now coincide, with opposite orientations. Every later all-layer reflection acts on both in the same way. If one point is newly bent, so is its twin, and they receive opposite signs. The end-free rule prevents an unmatched partner outside the target. Old bends remain tangencies because there is no undo within the phase. Only $c$ itself is unpaired.\done

\claim{Capacity lemma} In a phase of $k$ turns, at most $2^k-1$ marks are written. Initially one material point lies at a coordinate. Each reflection can at most double the maximum number of preimages. The successive turns therefore write at most $1,2,4,\ldots,2^{k-1}$ marks.\done

\textbf{The same pairing holds for alternating targets.} A reflected pair has equal index parity, so both members request the same sign. Exactly one gets it. Measure successes relative to the requested signs in what follows.

\page{From one phase to a quadratic logarithm}{potential}

\claim{Candidate theorem} For $n=2^m-1$ marks, at least $m(m+1)/2$ paid turns are necessary. More generally at least $\lceil\Phi(n)\rceil$ are necessary, where
\[
 w(i)=\frac{s+1}{2^s}\quad(2^s\le i<2^{s+1}), \qquad
 \Phi(L)=\sum_{i=1}^L w(i).
\]
The weights never increase. The band beginning at $2^s$ contributes $s+1$.

\head{Proof}
Let $L$ be the number of wrong or blank marks at the beginning of a $k$-turn phase and $M$ the number at the end. If $d=L-M\le0$, potential cannot decrease. Otherwise, let $a$ and $b$ count correct and incorrect writes in this phase. The pairing and capacity lemmas give
\[
 d\le a,\qquad a\le b+1,\qquad b\le M,\qquad a+b\le 2^k-1.
\]
Consequently $M\ge d-1$ and $d\le2^{k-1}$. By monotonicity of the weights,
\[
 \Phi(L)-\Phi(M)\le A(d),\qquad A(d)=\sum_{i=d}^{2d-1}w(i).
\]
Since $A(d+1)-A(d)=w(2d)+w(2d+1)-w(d)\ge0$, the drop is at most
$A(2^{k-1})=k$. Sum over all phases from $n$ wrong or blank marks to zero. The potential telescopes even if an intermediate phase makes things worse.\done

\head{Testing the argument}
\begin{center}
\small
\begin{tabular}{@{}lrrrrrrrrrr@{}}
\toprule
Marks & 3 & 4 & 5 & 6 & 7 & 8 & 9 & 10 & 11 & 15\\
\midrule
Lower bound & 3 & 4 & 5 & 6 & 6 & 7 & 7 & 8 & 8 & 10\\
Exact search & 3 & 4 & 5 & 6 & 6 & 7 & 8 & 9 & 9 & 11\\
\bottomrule
\end{tabular}
\end{center}
Backward search checks the uniform target through 15 marks without using the proposed potential for pruning. A separately written forward search agrees through 12. All returned plans replay on padded material. Lean checks the potential theorem given the two local inequalities. The geometry argument remains a written proof.

\head{What this would settle}
\href{https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=4}{Cardinal et al., Theorem 1} give an $O(\log^2 n)$ construction. Under the stated rules the bound above would match its order. Their Theorem 2 lower bound covers the more permissive \emph{some-layers} model. Our pairing can fail there. Partial unfolding can also separate a later update from its twin. Even finite ends matter. A five-mark construction taking four folds on finite material introduces an illegal exterior crease here.

\textbf{Status.} Internal research note. Independent mathematical review and a wider priority check are needed. No claim is made for manufacturing, general maps or other unfolding rules.
\label{lastpage}\end{document}
```

## check.mjs

```js
// Infinite strip. Only original integer positions 1..n may bend.
// After every phase unfold completely. Original signs keep the last bend.
// Orient folded coordinates anew after each bend: x -> |x-h|. This
// always moves the left side. Global reflection changes no reachable
// pattern since all world senses are independently selectable.
import assert from 'node:assert/strict'
const all=n=>2**n-1
const size=mask=>{let k=0;for(;mask;mask&=mask-1) k++;return k}
const vec=n=>Array.from({length:n+2},(_,i)=>i)

function phases(n){
  const output=[]
  function visit(x,reach,steps,bent){
    for(let h=1;h<=reach;h++){
      let up=0,down=0
      for(let i=1;i<=n;i++) if(x[i]===h && x[i-1]!==x[i+1]){
        if(x[i-1]<h) up|=1<<(i-1)
        else down|=1<<(i-1)
      }
      const touched=up|down
      assert.ok(touched && !(touched&bent))
      assert.equal(Math.abs(size(up)-size(down)),steps.length?0:1)
      const next=[...steps,{h,up,down}]
      const union=bent|touched
      assert.ok(size(union)<=all(next.length))
      output.push({steps:next,union})
      // Farthest preimage on each infinite ray increases by h.
      const limit=steps.length ? reach-h : Math.min(h-1,n-h)
      visit(x.map(v=>Math.abs(v-h)),limit,next,union)
    }
  }
  visit(vec(n),n,[],0)
  return output
}

function potential(L){
  let total=0
  for(let i=1;i<=L;i++){
    const s=Math.floor(Math.log2(i))
    total+=(s+1)/2**s
  }
  return total
}

// Solve backward. Each bit still needs to receive its final correct
// direction. If a phase touches any such bit, it must satisfy it now.
function optimize(n,target=all(n)){
  const list=phases(n).sort((a,b)=>b.steps.length-a.steps.length)
  const dp=new Map([[0,{cost:0,plan:[]}]])
  function solve(mask){
    if(dp.has(mask))return dp.get(mask)
    let best={cost:size(mask),plan:[]}
    for(let j=1;j<=n;j++) if(mask&(1<<(j-1))) best.plan.push([[j,target&(1<<(j-1))?'M':'V']])
    const floor=Math.ceil(Math.log2(size(mask)+1))
    if(floor!==best.cost) outer:for(const {steps,union} of list){
      const left=mask&~union
      if(left===mask || steps.length+Math.ceil(Math.log2(size(left)+1))>=best.cost)continue
      const chosen=[]
      for(const {h,up,down} of steps){
        const m=mask & ((up&target)|(down&~target))
        const v=mask & ((down&target)|(up&~target))
        if(m && v)continue outer
        chosen.push([h,v?'V':'M'])
      }
      const prefix=solve(left), cost=prefix.cost+steps.length
      if(cost<best.cost) best={cost,plan:[...prefix.plan,chosen]}
      if(cost===floor) break
    }
    dp.set(mask,best)
    return best
  }
  return {...solve(all(n)),states:dp.size,shapes:list.length}
}

// Independent replay over a padded interval. A coordinate with an
// exterior preimage is illegal. The two rays past the padding are
// monotone and their nearest values are beyond each chosen hinge.
function check(n,plan,target=all(n)){
  const margin=2*n+4
  let correct=0,steps=0
  for(const phase of plan){
    const before=n-size(correct)
    let x=Array.from({length:2*margin+n+1},(_,i)=>i-margin)
    let used=0,surplus=0
    for(const [h,s] of phase){
      assert.ok(x.at(-1)>h && (!used?x[0]<h:x[0]>h))
      let crossings=0
      for(let i=1;i+1<x.length;i++){
        if(x[i]!==h || x[i-1]===x[i+1]) continue
        const position=i-margin
        assert.ok(position>0 && position<=n,'exterior crease '+position)
        const bit=1<<(position-1)
        assert.ok(!(used&bit))
        used|=bit;crossings++
        const m=(s==='M')===(x[i-1]<h)
        const hit=m===Boolean(bit&target)
        if(hit) correct|=bit
        else correct&=~bit
        surplus+=hit?1:-1
      }
      assert.ok(crossings)
      x=x.map(v=>Math.abs(v-h))
      steps++
    }
    const after=n-size(correct)
    assert.ok(surplus<=1 && size(used)<=all(phase.length))
    assert.ok(potential(before)-potential(after)<=phase.length)
  }
  assert.equal(correct,all(n))
  return steps
}

for(let n=1;n<=15;n++){
  const result=optimize(n)
  assert.equal(check(n,result.plan),result.cost)
  assert.ok(result.cost>=potential(n))
  const alternating=all(n)&0x55555555
  const flip=result.plan.map(phase=>{
    let parity=0
    return phase.map(([h,s])=>{
      parity^=h&1
      return [h,parity?s:(s==='M'?'V':'M')]
    })
  })
  assert.equal(check(n,flip,alternating),result.cost)
  console.log(JSON.stringify({n,lower:potential(n),...result}))
}
assert.throws(()=>check(5,[[[2,'M'],[2,'M']]]),/exterior crease/)
```

## forward.mjs

```js
// Independent small breadth-first search. Keep actual vertex positions,
// world signs in material order, and optional complete resets. Fold the
// right side in world coordinates. Reject crossings on either outer ray.
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
function forward(n,target) {
  const flat=Array.from({length:n+2},(_,i)=>i)
  const queue=[[flat,0,0]], seen=new Set(), reset=new Set()
  for(let a=0;a<queue.length;a++){
    const [coords,signs,cost]=queue[a]
    if(signs===target) return cost
    const origins=[coords]
    if(!reset.has(signs)) {
      reset.add(signs)
      if(coords!==flat) origins.push(flat)
    }
    for(const x of origins){
      for(const h of new Set(x.slice(1,-1))){
        if((h-x[0])*(x[1]-x[0])<=0 ||
           (h-x[n+1])*(x[n]-x[n+1])<=0) continue
        const y=x.map(v=>v<=h?v:2*h-v)
        for(const sense of [1,-1]){
          let active=false, after=signs
          for(let j=1;j<=n;j++){
            if(x[j]!==h||x[j-1]===x[j+1]) continue
            active=true
            if((x[j]-x[j-1])*sense>0) after|=1<<(j-1)
            else after&=~(1<<(j-1))
          }
          if(!active) continue
          const key=y.join(',')+'|'+after
          if(seen.has(key)) continue
          seen.add(key)
          queue.push([y,after,cost+1])
        }
      }
    }
  }
  return Infinity
}
const data=readFileSync(new URL('results.jsonl',import.meta.url),'utf8').trim().split('\n').map(JSON.parse)
for(const {n,cost} of data.filter(r=>r.n<=12)){
  const actual=forward(n,2**n-1)
  assert.equal(actual,cost)
  console.log(n,cost)
}
```

## results.jsonl

```jsonl
{"n":1,"lower":1,"cost":1,"plan":[[[1,"M"]]],"states":2,"shapes":1}
{"n":2,"lower":2,"cost":2,"plan":[[[1,"M"]],[[2,"M"]]],"states":2,"shapes":2}
{"n":3,"lower":3,"cost":3,"plan":[[[1,"M"]],[[2,"M"]],[[3,"M"]]],"states":2,"shapes":4}
{"n":4,"lower":3.75,"cost":4,"plan":[[[1,"M"]],[[2,"M"]],[[3,"M"]],[[4,"M"]]],"states":6,"shapes":6}
{"n":5,"lower":4.5,"cost":5,"plan":[[[1,"M"]],[[2,"M"]],[[3,"M"]],[[4,"M"]],[[5,"M"]]],"states":17,"shapes":10}
{"n":6,"lower":5.25,"cost":6,"plan":[[[1,"M"]],[[2,"M"]],[[3,"M"]],[[4,"M"]],[[5,"M"]],[[6,"M"]]],"states":43,"shapes":14}
{"n":7,"lower":6,"cost":6,"plan":[[[4,"M"],[2,"M"],[1,"M"]],[[5,"M"]],[[2,"M"]],[[1,"M"]]],"states":100,"shapes":22}
{"n":8,"lower":6.5,"cost":7,"plan":[[[5,"M"],[2,"M"],[1,"M"]],[[6,"M"]],[[2,"M"],[1,"M"]],[[1,"M"]]],"states":221,"shapes":30}
{"n":9,"lower":7,"cost":8,"plan":[[[6,"M"],[2,"M"],[1,"M"]],[[4,"M"],[3,"M"]],[[2,"M"],[1,"M"]],[[1,"M"]]],"states":475,"shapes":46}
{"n":10,"lower":7.5,"cost":9,"plan":[[[7,"M"],[2,"M"],[1,"M"]],[[8,"M"]],[[4,"M"],[1,"M"]],[[2,"M"],[1,"M"]],[[1,"M"]]],"states":985,"shapes":62}
{"n":11,"lower":8,"cost":9,"plan":[[[6,"M"],[3,"M"],[1,"M"],[1,"M"]],[[8,"M"]],[[7,"M"]],[[2,"M"],[1,"M"]],[[1,"M"]]],"states":2009,"shapes":94}
{"n":12,"lower":8.5,"cost":10,"plan":[[[7,"M"],[2,"V"],[2,"M"],[1,"M"]],[[10,"M"]],[[6,"M"],[3,"M"]],[[2,"M"],[1,"M"]],[[1,"M"]]],"states":4057,"shapes":126}
{"n":13,"lower":9,"cost":10,"plan":[[[7,"M"],[3,"M"],[2,"V"],[1,"M"]],[[12,"M"]],[[5,"M"],[1,"V"]],[[6,"M"],[5,"M"]],[[1,"M"]]],"states":8154,"shapes":190}
{"n":14,"lower":9.5,"cost":11,"plan":[[[8,"M"],[3,"M"],[2,"M"],[1,"M"]],[[12,"M"]],[[6,"M"]],[[5,"M"],[4,"M"]],[[2,"M"],[1,"M"]],[[1,"M"]]],"states":16345,"shapes":254}
{"n":15,"lower":10,"cost":11,"plan":[[[8,"M"],[4,"M"],[2,"M"],[1,"M"]],[[13,"M"]],[[10,"M"]],[[4,"M"]],[[2,"M"]],[[5,"M"],[4,"M"]],[[1,"M"]]],"states":32722,"shapes":382}
```

## Potential.lean

```lean
import Std

/-!
# A triangular cost lower bound for reset phases

Only the two local inequalities in `Phase` are assumed. Connecting those
inequalities to a particular geometry is a separate proof obligation.

Multiply the desired weights by 2^K. On each band [2^s, 2^(s+1))
with s ≤ K, the scaled weight is (s+1) * 2^(K-s). Beyond that, keep
the last weight constant. K can be chosen after seeing the whole run.
No rounding, logarithm or bound on intermediate mark counts is needed.
-/

namespace Crease.Potential

def weight : Nat → Nat → Nat
  | 0, _ => 1
  | K+1, i => if i < 2^(K+1) then 2 * weight K i else K+2

-- Prefix sum on [0,n). Only differences are used, so index 0 cancels.
def total (K : Nat) : Nat → Nat
  | 0 => 0
  | n+1 => total K n + weight K n

private theorem add_one (K n : Nat) : total K (n+1) = total K n + weight K n := rfl

variable {K s i j d k L M : Nat}

private theorem low (K i : Nat) : K+1 ≤ weight K i := by
  induction K with
  | zero => exact Nat.le_refl _
  | succ K ih =>
    rw [weight]
    split <;> omega

private theorem last (hi : 2^K ≤ i) : weight K i = K+1 := by
  cases K with
  | zero => rfl
  | succ K => simp [weight, Nat.not_lt_of_le hi]

theorem antitone (K : Nat) (le : i ≤ j) : weight K j ≤ weight K i := by
  induction K with
  | zero => exact Nat.le_refl _
  | succ K ih =>
    by_cases small : j < 2^(K+1)
    · rw [weight, weight, if_pos small, if_pos (show i < 2^(K+1) by omega)]
      omega
    · rw [last (Nat.le_of_not_lt small)]
      exact low _ _

-- Replacing index d by indices 2d and 2d+1 never loses weight.
theorem pair (K d : Nat) : weight K d ≤ weight K (2*d) + weight K (2*d+1) := by
  induction K with
  | zero => simp [weight]
  | succ K ih =>
    by_cases small : 2*d+1 < 2^(K+1)
    · rw [weight, weight, weight, if_pos (show d < 2^(K+1) by omega),
        if_pos (show 2*d < 2^(K+1) by omega), if_pos small]
      omega
    · have deep : 2^K ≤ d := by rw [Nat.pow_succ] at small; omega
      have first := low (K+1) (2*d)
      have second := low (K+1) (2*d+1)
      rw [weight, last deep]
      split <;> omega

theorem on_band (sk : s ≤ K) (lo : 2^s ≤ i) (hi : i < 2^(s+1)) :
    weight K i = (s+1) * 2^(K-s) := by
  induction K with
  | zero =>
    have : s = 0 := by omega
    simp [this,weight]
  | succ K ih =>
    by_cases eq : s = K+1
    · subst s
      simp [last lo]
    · have small := Nat.pow_le_pow_right (n:=2) (by decide)
        (show s+1 ≤ K+1 by omega)
      rw [weight, if_pos (show i < 2^(K+1) by omega), ih (by omega),
        show K+1-s = (K-s)+1 by omega, Nat.pow_succ, Nat.mul_left_comm]
      simp [Nat.mul_comm]

private theorem increasing (K : Nat) (le : i ≤ j) : total K i ≤ total K j := by
  induction le with
  | refl => exact Nat.le_refl _
  | step h ih => rw [total]; omega

-- Moving a fixed-length window to the right cannot increase its sum.
private theorem shift (K d : Nat) (le : i ≤ j) :
    total K (j+d) + total K i ≤ total K (i+d) + total K j := by
  induction d with
  | zero => simp [Nat.add_comm]
  | succ d ih =>
    have := antitone K (show i+d ≤ j+d by omega)
    rw [← Nat.add_assoc, ← Nat.add_assoc i, add_one, add_one K (i+d)]
    omega

-- The sum on [d,2d) is nondecreasing as d grows. One step removes
-- d and adds 2d,2d+1. This avoids interpolation inside a dyadic band.
theorem widening (K : Nat) (le : i ≤ j) :
    total K (2*i) + total K j ≤ total K (2*j) + total K i := by
  induction le with
  | refl => exact Nat.le_refl _
  | @step j _ ih =>
    have := pair K j
    rw [show 2*j.succ = 2*j+1+1 by omega, add_one K (2*j+1),
      add_one K (2*j), add_one K j]
    omega

private theorem constant_window (sk : s ≤ K) (range : d ≤ 2^s) :
    total K (2^s+d) = total K (2^s) + d*((s+1)*2^(K-s)) := by
  induction d with
  | zero => simp
  | succ d ih =>
    rw [← Nat.add_assoc, total, ih (by omega), on_band sk (by omega)
      (by rw [Nat.pow_succ]; omega), Nat.succ_mul d, Nat.add_assoc]

theorem band_sum (sk : s ≤ K) :
    total K (2*2^s) = total K (2^s) + (s+1)*2^K := by
  rw [Nat.two_mul, constant_window sk (Nat.le_refl _), Nat.mul_left_comm,
    ← Nat.pow_add, Nat.add_sub_of_le sk]

/-- A paid phase from L wrong marks to M. The two conditions have
content only for a positive net reduction d = L-M. A phase may stall
or increase the number of wrong marks. -/
structure Phase (L M k : Nat) : Prop where
  paid : 0 < k
  capacity : L-M ≤ 2^(k-1)
  covered : L-M ≤ M+1

/-- Chains of paid phases, including the empty chain. -/
inductive Run : Nat → Nat → Nat → Prop where
  | empty {L : Nat} : Run L L 0
  | next {L M R k c : Nat} (phase : Phase L M k) (tail : Run M R c) : Run L R (k+c)

-- A positive drop d discards the weight on [M+1,M+d+1).
-- Slide that window left to [d,2d), then widen to the entire
-- [2^(k-1), 2^k) band. Its weight is exactly k * 2^K.
theorem phase_drop (phase : Phase L M k) (scale : k-1 ≤ K) :
    total K (L+1) ≤ total K (M+1) + k*2^K := by
  by_cases gain : M < L
  · let d := L-M
    have slide := shift K d (i:=d) (j:=M+1) phase.covered
    rw [show M+1+d = L+1 by omega, ← Nat.two_mul] at slide
    have widen := widening K (i:=d) phase.capacity
    have bound := band_sum scale
    have := phase.paid
    rw [show k-1+1 = k by omega] at bound
    omega
  · have := increasing K (show L+1 ≤ M+1 by omega)
    omega

theorem run_drop {R c : Nat} (run : Run L R c) (scale : c ≤ K) :
    total K (L+1) ≤ total K (R+1) + c*2^K := by
  induction run with
  | empty => simp
  | next phase _ ih =>
    have := phase_drop phase (K:=K) (by omega)
    have := ih (by omega)
    rw [Nat.add_mul]
    omega

def triangle : Nat → Nat
  | 0 => 0
  | m+1 => triangle m + (m+1)

theorem twice_triangle (m : Nat) : 2*triangle m = m*(m+1) := by
  induction m with
  | zero => rfl
  | succ m ih =>
    rw [triangle, Nat.mul_add, ih, Nat.succ_mul m, Nat.mul_succ m (m+1)]
    omega

-- The potential at 2^m-1 is the sum of m complete bands.
theorem initial {m : Nat} (scale : m ≤ K) :
    total K (2^m) = total K 1 + triangle m * 2^K := by
  induction m with
  | zero => simp [triangle]
  | succ m ih =>
    have mk : m ≤ K := by omega
    rw [Nat.pow_succ', band_sum mk, ih mk, triangle, Nat.add_mul (triangle m), Nat.add_assoc]

-- Any larger source inherits the same lower bound. No assumption
-- that later phases stay below that source is made.
theorem at_least {m c : Nat} (start : 2^m-1 ≤ L) (run : Run L 0 c) :
    m*(m+1)/2 ≤ c := by
  let K := m+c
  have bound := run_drop run (K:=K) (by omega)
  have reach := increasing K (show 2^m ≤ L+1 by omega)
  rw [initial (show m ≤ K by omega)] at reach
  rw [show 0+1 = 1 by rfl] at bound
  have scaled : triangle m * 2^K ≤ c * 2^K := by omega
  have le := Nat.le_of_mul_le_mul_right scaled (Nat.pow_pos (by decide))
  rw [← twice_triangle]
  omega

theorem lower {m c : Nat} (run : Run (2^m-1) 0 c) : m*(m+1)/2 ≤ c :=
  at_least (Nat.le_refl _) run

-- Non-dyadic sources keep the fractional contribution of every
-- additional index in the last band. Multiply by 2^m to avoid rounding.
theorem partial_band {m c r : Nat} (inside : r ≤ 2^m) (start : 2^m+r ≤ L+1)
    (run : Run L 0 c) :
    triangle m * 2^m + r*(m+1) ≤ c * 2^m := by
  let K := m+c
  have scale : m ≤ K := by omega
  have bound := run_drop run (K:=K) (by omega)
  have reach := increasing K start
  rw [constant_window scale inside, initial scale] at reach
  rw [show 0+1 = 1 by rfl] at bound
  have scaled : triangle m * 2^K + r*((m+1)*2^(K-m)) ≤ c * 2^K := by omega
  apply Nat.le_of_mul_le_mul_right _ (show 0 < 2^(K-m) from Nat.pow_pos (by decide))
  rw [Nat.add_mul, Nat.mul_assoc, Nat.mul_assoc r, Nat.mul_assoc c, ← Nat.pow_add,
    Nat.add_sub_of_le scale]
  exact scaled

-- In the abstract model the bound is sharp. Each phase removes the
-- top complete band. This construction makes no geometric assertion.
theorem sharp (m : Nat) : Run (2^m-1) 0 (m*(m+1)/2) := by
  have witness : Run (2^m-1) 0 (triangle m) := by
    induction m with
    | zero =>
      change Run 0 0 0
      exact .empty
    | succ m ih =>
      rw [triangle, Nat.add_comm (triangle m)]
      refine .next ?_ ih
      have pos : 0 < 2^m := Nat.pow_pos (by decide)
      rw [Nat.pow_succ]
      constructor
      · omega
      · rw [Nat.add_sub_cancel]
        omega
      · omega
  rw [← twice_triangle, Nat.mul_div_cancel_left _ (by decide : 0 < 2)]
  exact witness

#print axioms antitone
#print axioms pair
#print axioms on_band
#print axioms widening
#print axioms band_sum
#print axioms phase_drop
#print axioms run_drop
#print axioms initial
#print axioms twice_triangle
#print axioms lower
#print axioms at_least
#print axioms partial_band
#print axioms sharp

end Crease.Potential
```
