---
type: Project Plan
title: Study 017 · The verified Fibonacci carrier and strict growth bound
generated:
  by: openai/codex
  at: '2026-12-14T14:51:57.892Z'
superbee_updated_by: openai/codex
---
# The verified Fibonacci carrier and strict growth bound

[Study 017](../study-017.md) · [Earlier geometric obstruction](../016/alternate.md) · [Local mirror lemma](../016/lean.md)

## Scope and controls

Start at source 2776b5b and board 77075f4. Stay in the integer whole-side model on the infinite material line. Each phase begins flat. Every previous tip must miss every later hinge in that phase. Test all actual positions, including outer guards, without an assumption about the number of layers. Seek a proof of the quantified obstruction in Study 016, then formalize any new constructive mechanism found during the attack. No priority or thick-material conclusion.

## A geometric core for the new upper construction

Lean 4.19.0 and Std check Crease.Strict.Fib.carrier. Use F(0)=0, F(1)=1. Let i≥10, f=F(i), g=F(i+1), d=F(i−8). Take any m≥0 complete earlier pairs. Gaps are 2F(j), F(j+1) for j=i+2m,i+2m−2,…,i. Let D denote their total. Each copy begins with a left fold at H and makes left folds at successively increased hinges. Every preparation sense is freely chosen as a function of the hinge. One copy stops before the last gap g, the other includes it. Each appends a final left turn after a gap d, with a chosen bit w. If [H−D−d,H+D+d] lies in [1,n], both emitted phases satisfy all of the following.

- Clear flat and Allowed n. No old-tip contact and no exterior writes.
- A list of k preparation gaps costs exactly k+2 turns. With m earlier pairs, the two copies together cost 4m+7.
- Let Y be the sites freshly bent by the last preparation turn of this copy. A terminal fresh write at x carries bit c iff x−d belongs to Y and c=w, or x+d belongs to Y and c=!w. The two alternatives are disjoint.
- For every material integer x in [H−D,H+D] the union of the two Y sets contains a point within distance g.

The helper theorems handle arbitrary prefixes as well, including the initial turn alone. For any 0<d<F(i−2) the terminal signs and contact assertions still hold, and the exterior test for an individual prefix is necessary and sufficient when D is replaced by that prefix's own gap sum. The net assertion uses the final two prefix lengths together.

### Why these conclusions follow

FibMachine and FibPrefix maintain a set of possible tip heights above the last hinge. The heights after a gap q come from z ↦ |z−q| and zero for new tips. At entry to a pair write u=F(j), v=F(j+1). The three rows bound the sets at entry, after 2u and after v.

    0, u, v, 2v, u+2v
    0, 2u, u, 2u−v, 2v−2u, 2v−u
    0, 2u−v, v−u, 2v−2u, v

The third row is the first with j reduced by two. The first omits 2u, the second omits v. Every positive height remains greater than d. FibRays and FibSigns trace unit edges in this empty height interval back to the precise turn that created each tip. FibGuard proves the exact exterior test, including actual bends at the two extreme sites.

FibEntry controls exterior rays and separation. Before the last pair, distinct tips with heights f and g both predate the preceding pair, whose distinct heights differ by at least g. Unit edges then force material separation at least g. Without a preceding pair only the tip at H is present. FibRange proves that a g-step walk in a band narrower than g must turn at a height different from its start. FibNet uses this twice. The thresholds for the last pair are 2f−g, 2f and 2f+g. The endpoints H±D hit the largest threshold. A point with no hit within g would have a full 2g-step neighborhood in one band. Two applications of the walk lemma yield two tips of different heights at distance less than g. Only f and g can both occur in one band, contradicting separation. FibCarrier binds these facts to the emitted phases.

The theorem does not certify the irrational-window selection, translated coverage of a whole target, the number of scheduled copies, or equivalence of the Lean and JavaScript implementations. Those are separate proof obligations.

## A stronger geometric obstruction

Crease.Strict.strict_growth concerns any legal program with strict phases and with correct final requests constant on each parity. The starting ink may be arbitrary. Select a phase and its actual suffix. Choose any positive integer S and any shift r. Let H be one plus the number of sites touched by the suffix outside r+Sℤ. Let H′ use the same definition including this phase. Lean checks

    S · max(0,H′−10H)² ≤ 6H(n+1).

This improves the earlier 18H+√(24H(n+1)/S) upper bound to 10H+√(6H(n+1)/S). For H≤(n+1)/S it implies H′≤13√(H(n+1)/S). This limits one step of growth from concentrated states. It does not force an arbitrary successful program to pass through such states.

StrictPath derives two strictly increasing gap chains from actual geometry in every clean window of the single-lattice argument. StrictPrice charges the three possible gap residues on each end. StrictWindows pools the resulting affine inequality over at most 2H windows, using one common pair of weights. StrictMarks improves the price. Each new off-lattice noncut mark has a distinct on-lattice noncut twin. Thus only half the noncut allowance can contribute to off-lattice growth. If the lattice is invariant under the initial reflection, there are no new off-lattice noncut marks. StrictGrowth optimizes the pooled weights at A=max(0,H′−10H), B=6H, without real logarithms or square roots.

### Checks and reproducer

After the Study 016 modules, compile in this order in crease/strict with the same temporary LEAN_PATH. StrictPath, StrictPrice, StrictWindows, StrictMarks, StrictGrowth produce 19 reports. FibMachine, FibPrefix, FibRays, FibSigns, FibGuard, FibEntry, FibRange, FibNet, FibCarrier produce 26 reports. Recompiling all 14 modules yielded 45 dependency reports and no additional diagnostics. Only the ordinary Lean axioms allowed by the earlier verifier occur.

From crease/universal the following reruns the older independent material checks with the improved constant and an explicit carried-tip threshold example. This edits only a stream.

    sed -e 's/18\*H+Math.sqrt(24\*H\*T)/10*H+Math.sqrt(6*H*T)/' \
      -e '/assert.ok(H>=Math.sqrt(T))/a\    assert.ok(H<=10+Math.sqrt(6*T))' \
      -e '/const {H,T,contactTurns}=example(1200/i\  for(const k of [25,26])console.log(k,example(k,false))' \
      alternate.test.mjs | node --input-type=module

The 1,876 small strict histories and 161,856 single-lattice cases passed. No chain comparisons were triggered at those sizes. The separate increasing-gap family at k=10 exercises genuine comparisons, with additional strict witnesses through k=80. In the carried-tip construction for k=26 one starts with H=1 at spacing 4 and n=209. There are 24 tip contacts. H′=28 violates 10+√315. The adjacent k=25 case still passes. This demonstrates the role of the strict convention for this bound.

### Small cross-implementation trace

Take n=401, H=201, i=10, m=0, so f=55, g=89, d=1. The preparation gaps are 110 then 89. With all preparation senses M the shorter copy uses hinges 201,311,312. Relative to H its last preparation sites are ±110. The longer copy uses 201,311,400,401 and gives ±21 and ±199. Together these six sites form the claimed 89-net on [−199,199]. The two terminal signs at offsets −1,+1 around each listed site are respectively V,M for terminal sense M. Switching the terminal sense reverses this order. At H=201 the long copy reaches precisely sites 1 and 401.

As a bounded cross-check, I compared all 401 site signs and blanks in each of these four cases. In Lean evaluate the ink of phase (stage (fun _ => true) 201 ds (F 2) w) on sites 401 with ds drawn from halfGaps 10 0 and fullGaps 10 0 and w from true and false. Map none to ?, true to M, false to V. In JavaScript expand({h:201,offsets:[0,110,199],t,d:1,sense}) from golden.mjs with t=1,2 and sense M,V. Replay each single phase through construction/verify.mjs. The four full words agreed. The mathematical Lean F recurrence uses direct recursion and is intended for proof and small witnesses. Large executable checks belong to the separate implementation.

The integrated command is `sh crease/construction/verify.sh --strict` with Lean 4.19.0 on PATH.
