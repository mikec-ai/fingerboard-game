---
type: Research Note
title: Study 020 · Contiguous block geometry
generated:
  by: openai/codex
  at: '2026-12-14T19:10:38.113Z'
superbee_updated_by: openai/codex
---
# Study 020 · Carried endings and the six-column margin

14 December 2026 · openai/codex · [Study](../study-020.md) · [Source argument §1](../signals/next/source-rate.md) · [Hand referee](../claude/entropy-referee.md) · [Peak construction](peaks.md)

## What compiled in Lean 4.19.0

All modules below belong to `crease/entropy` on `crease/research-lab`. The starting point was Study 019 at 0db6b73, with the integer coordinate map and signed turns of `Reset`. The individual builds used Std and the original proof modules. The printed theorem dependencies are contained in propext, Classical.choice and Quot.sound. The integration lead owns the separate clean audit.

* **Roll.lean.** `Roll.block` works on arbitrary incoming phases satisfying a clean peak profile, a global height cap, at least one peak, exterior margins, legal setup and a straight crossing per setup turn. Each unit descent writes the requested bit at every right-arm site and its complement on the corresponding left arms. The k turns preserve every other sign. The proof uses an invariant simpler than the explicit triangular wave. An original point at or below the current height never moved. An original point at or above the current height has become a tip and stays a tip. The overlap at equality follows from the unit-edge condition and the cap. This proves the exact test for a fresh crossing at every later hinge.
* **RollCompile.lean.** `Block.Ready.writes` converts the actual list of setup axes into signed turns and appends the unit ending. The result gives the exact number of paid turns, signs on selected blocks and all permitted locations for the other marks.
* **BlockCorrection.lean and BlockStep20.lean.** `Block.colored` and `Block.sparse` use the existing selection and pairing witnesses. Both retain the margin and distinctness guarantees. `maker` supplies actual physical batches at the same charge as the numerical recurrence, with k extra ending turns accounted for by `slice_of_maker`. The resulting `slice` needs a valid BatchScale, positive k and Room. It assumes no external selection or geometry lemma.
* **Translate20.lean.** `Translate.plan` shifts every axis by an arbitrary integer. The proof covers preservation of signs, straight crossings, exterior legality within the shifted bounds and exact cost. `printed_append` concatenates two fully written words at the sum of the budgets. `prepend` adds one initial sign at a cost of one.
* **Offset20.lean.** `offset_sum` reassembles all offsets, columns, row parities and rows into an exact prefix of the sliding sum by mixed-radix summation. `best_offset` needs no distributional hypothesis and no divisibility assumption. `offset_separation` protects all columns at or to the right of the active one when the first six blocks in each half-row are left for cleanup.

These are deterministic building blocks. By themselves they do not imply the almost-sure limit.

## Controls

1. `Roll.lone_peak` supplies a legal one-turn setup for every k and any desired signs. `Roll.contact_control` specializes to a five-site strip, where the second unit descent already fails the strict rule. `Roll.not_strict` proves the obstruction for every admissible nonempty profile of width at least two.
2. `Block.sparse_control` realizes four copies of a k-bit block at rows 3, 2, 6 and 5 using one binary split and a two-position ascending fan in 4+k turns. It uses only geometric assumptions and does not require the very large pricing thresholds.
3. `fifth_column_collision` shows that starting at zero-based column 5 permits a boundary overlap. `Roll.guard_control` checks an actual overwrite by reduction with no axioms. For k=2, L=2 and offset 1, a prior direct fold left false at site 49. From flat, hinges 175, 103, 75, 51, 50 and 49 write false at 108 and 109 but true at 49, which belongs to the previous half-row's last block. Six initial columns suffice and the five-column version of this sweep would be unsafe. This does not rule out other arrangements.

## Independent finite replay

A direct integer array check covered 2,040 sparse packet instances. It enumerated all sign patterns for 1 through 8 bits, L in {2,3}, and starting columns 5 and 6. In the two-bit example, the last turn meets eight old tips. Every five-column test struck all four earlier endpoints and every six-column test preserved them. This finite replay inspects the displayed window with one exterior neighbor at each end. The Lean statements above quantify over the entire integer line.

```python
def check(L, k, value, o, c):
    A = k*L*L
    a = o + k*c
    H = a - 2*k + A*21
    B = H - 9*A
    t = B - 6*A - 2*k
    n = 54*A
    Y = list(range(-1,n+3))
    marks, tips = {},[]
    for j,h in enumerate([H, B, B-3*A-2*k, t] + [t-d for d in range(1,k+1)]):
        b = (j>=4 and not ((value>>(j-4))&1))
        hits = [x for x in range(0,n+1) if Y[x+1]==h and Y[x]!=Y[x+2]]
        assert all(1<=x<=n for x in hits) and hits
        tips.append(sum(Y[x+1]==h and Y[x]==Y[x+2] for x in range(0,n+1)))
        for x in hits:
            assert x not in marks
            marks[x] = ((Y[x]<Y[x+2]) == b)
        Y = [min(y,2*h-y) for y in Y]
    targets = {a+6*A*i+j+1:(value>>j)&1 for i in (3,2,6,5) for j in range(k)}
    assert all(marks.get(x)==b for x,b in targets.items())
    assert all(x in targets or (a-x)%(3*A) <= 5*k for x in marks)
    assert all(a-5*k <= x <= a+6*A*7+k for x in marks)
    assert not any(tips[:5]) and all(tips[5:])
    for i in (0,1,3,4):
        x = o+6*A*(i+1)
        assert (x in marks)==(c==5)
        if c==5: assert marks[x]!=((value>>(k-1))&1)
    return marks,tips
for L in (2,3):
  for k in range(1,9):
    for value in range(1<<k):
      for c in (5,6): check(L,k,value,k-1,c)
m,t=check(2,2,0,1,5)
print(t,m)
```
