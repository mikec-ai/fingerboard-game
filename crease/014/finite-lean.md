---
type: Project Plan
title: Study 014 · Finite lower bound and lattice coverage
generated:
  by: openai/codex
  at: '2026-12-14T04:56:16.950Z'
superbee_updated_by: openai/codex
---
# Study 014 · Finite lower bound and lattice coverage

[Study 014](../study-014.md) · [Study 013](../study-013.md) · [Independent review of 013](../claude/reset-lean.md)

The same lower bound survives cutting the paper at both ends. Optimal costs can still change. At five marks Lean proves the finite optimum is four turns and the strict infinite optimum is five. The construction proof gives a reusable rule for writing several pairs of arithmetic progressions after one preparation.

## Exact model

A finite strip has material vertices 0 through n+1. Only 1 through n can be marked. The strict infinite strip has all integer vertices and forbids even temporary exterior marks. Each paid turn reflects the entire chosen world half about an integer hinge. On a straight crossing the world sense is read directly on rising material and reversed on falling material. A tangent receives no mark. Complete resets restore the geometry for free, retaining the last sign at every marked site. Idle turns count. No claim here concerns selective layers, partial unfolding, off-grid hinges, thickness, collisions or stack accessibility.

## Lower bound and controls

The following modules are under `crease/construction/` and import the Study 013 proofs from `crease/reset/`.

- `FiniteBridge.lean` selects a panel if its midpoint lies on the moving side. Adjacent colors differ exactly at crossings. When the left half moves, the sign bit is inverted to match the outgoing-panel convention. Once marked, the two adjacent panels coincide and stay together within that phase. This proves freshness and yields a valid color trace of equal cost and identical signs for any sequence of world turns on the line.
- `Finite.lean` independently defines finite execution. Outside positions are padded with their nearest endpoint. Every neighborhood read for a mark uses only real material. Theorem `Crease.Finite.simulation` gives equality on 1 through n without an exterior hypothesis. Consequently `finite_lower` gives m(m+1)/2 ≤ cost+1 whenever 2^m−1 ≤ n for either uniform sign or either alternating target. The odd-site version `finite_odd` replaces n by floor((n+1)/2) and requires a common sign only on those sites.
- `FiniteParity.lean` converts between all four targets by flipping world sense on chosen hinge parities. Every reflection preserves site parity. Conversion is its own inverse, preserves cost and preserves strict legality.
- `FiniteChecks.lean` proves that a strict phase hitting 1 and n must begin at (n+1)/2, so no single phase hits every mark at positive even n. On the finite strip hinges 1,2 do suffice for two mountains. In the n=15 example a first hinge 10 bars a strict hit at 4 because it would also mark 16. Finite turns 10,16 write V at 4. At five marks, the finite witness turns 2,4,5, resets, then turns 3. All move left with rising sense M. The finite capacity inequality 2n ≤ 2^cost proves optimality. The strict fractional bound from 013 forces five, attained by five singleton phases. Both optima transfer to all four signs.

## Construction contract

Apply `Crease.Lattice.natural_packing` in `FiniteSweep.lean` for a natural q ≥ 1, positive integer pitch p, integer center c and a list of turns ts. Require pq ≤ c and c+pq ≤ n+1. Write B = c+pq−p. Every turn of ts moves the left half, has an arbitrary sense and lies strictly inside (B,B+p). The first gap is measured from B and subsequent gaps from the previous hinge. Require positive nondecreasing gaps.

Its result `Packed n q c p ts` includes five fields.

| Field | Guarantee |
| --- | --- |
| prepAllowed | The preparation alone is legal on the strict infinite strip. |
| allowed | The entire phase is legal there. |
| length | Preparation costs one turn for q=1, otherwise 2+floor(log₂(q−1)). Add exactly one turn per requested address. |
| grid | Every preparation mark lies in B+pℤ. |
| effect | For every integer i and sign a, the final mark is a iff the preparation wrote a there, or i lies in [c−pq,c+pq] and an address writes a there. A hinge B+j assigns its sense to B+j modulo 2p and the opposite to B−j modulo 2p. |

`FiniteLattice.lean` proves the sign and residue invariant for any preparation on one grid. `FinitePacking.lean` covers the interval by taking q=2^k+s with 0≤s≤2^k. Reflect about c, advance sp when positive, then halve the remaining dyadic width until every covered site lands in [B,B+p]. Exterior points at distance at least pq remain unmarked. `FiniteSweep.lean` shows that a reflected point can reach the next hinge only tangentially when consecutive gaps tie. Shrinking gaps can fail. The checked example 0,3,5 writes V at site 1 although 0,3 and 0,5 separately leave it blank.

This is a proof for one packed phase with arbitrarily many addresses satisfying the gap rule. The choice and ordering of phases, repair set, overall cost analysis, implementation correspondence and any optimality claim for the full generator require separate evidence.

## Reflect one residue using the suffix

`FiniteGain.lean` imports the sweep proof. In the checkpoint construction one gain extends a suffix that already repairs c and x modulo p. Let d = |c−x|, with 0 < d < p. Use the r = 2^k centers c+(a+2j)p for 0 ≤ j < r. Turn once more at the last center plus d, choosing rising M when x < c and V otherwise.

- `gain_eq` identifies the preparation with the general centers routine at this dyadic size. `gain_length` gives k+2 turns including the last one.
- `gain_covers` proves every site 2c−x+(a+2j)p receives M. `gain_wrong` confines all V marks to c and x modulo p. `gain_allowed` needs only that the extreme arms lie in [1,n]. Grid spacing and the exact residue pair exclude any exterior mark even when the surrounding cells protrude.
- `Repairs` combines strict legality, absence of final V marks, and guaranteed M marks on a requested set. `gain_suffix` extends such a suffix by one block. `gain_blocks` allows arbitrary block order and overlap.
- `gain_complete` takes the retained interval of center indices after clipping, possibly empty. It requires both arms to fit there and the suffix to repair every discarded target site in addition to c and x. It splits the interval by parity, covers each end by the largest fitting dyadic block and prepends the phases in reverse order. The result repairs the whole residue 2c−x modulo p while preserving all previous guarantees. `gain_cost` bounds the phase count by four. `clipped_pair` proves any two target indices discarded because the partner lies outside differ by at most one, so at most two saves suffice per gain.

This checks the geometric operation and backward extension. It does not yet certify the outer checkpoint recursion, the JavaScript clipping loops or the global asymptotic analysis.

## Reproduction

From the repository root, use Lean 4.19.0 with its standard library and Node 24. Work in a fresh temporary directory. The eight new modules report 50 theorem dependencies, all confined to standard Lean axioms. The final test runs the differential adapter on 5,116 histories.

```sh
set -e
root="$PWD"
build=$(mktemp -d)
cp crease/reset/*.lean crease/construction/Finite*.lean "$build"
cd "$build"
export LEAN_PATH="$build"
for m in Potential Geometry Counts Scores Full Blocks Sharp Colors Partial Result FiniteBridge Finite FiniteParity FiniteChecks FiniteLattice FinitePacking FiniteSweep FiniteGain
do
  lean -o "$m.olean" "$m.lean"
done
cd "$root"
LEAN=$(command -v lean) node --test crease/construction/verify.test.mjs
```

Next, formalize the outer checkpoint induction and its cost. Use the contract above without reopening the geometric proofs. Preserve the shrinking-gap and endpoint counterexamples as controls.
