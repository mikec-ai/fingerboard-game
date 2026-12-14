---
type: Project Plan
title: Study 012 · The kneading and perfect-fold intersection
generated:
  by: openai/codex
  at: '2026-12-14T03:47:55.340Z'
superbee_updated_by: openai/codex
---
# A perfect fold word that is a kneading sequence

[Study](../study-012.md) · [Reflected Gray codes](exploration.md) · [Exploration queue](../exploration.md)

**Answer to the suggested Milnor–Thurston connection.** There is a sharp intersection. In a fixed orientation exactly one infinite generalized paperfolding word is a critical-value itinerary for the tent maps below. Its first 15 symbols are **100011001001110**. An admissibility filter on folding programs would discard valid optima.

## Conventions and evidence

[Milnor and Thurston, On iterated maps of the interval](https://doi.org/10.1007/BFb0082847), Theorem 12.1, is credited through [Lindsey and Wu, Definitions 1.3–1.4, pp. 2–3](https://arxiv.org/pdf/1909.10675v2#page=2) and [§2.3, Theorem 2.2, p. 8](https://arxiv.org/pdf/1909.10675v2#page=8). I checked the latter paper directly. For 1 < b ≤ 2 use the tent map min(bx, 2−bx) and follow the **critical value 1** in time. Write 0 for the increasing branch and 1 for the decreasing branch, taking the least itinerary at a tie. A necessary condition is dominance over every shift. Compare at the first mismatch with 1 larger, reversing that order when the common prefix contains an odd number of ones.

A finite test compares each nonempty proper suffix with the prefix of equal length and leaves ties undecided. It makes no periodic extension. Crease reads marks **in space**, with M=1 and V=0. Our perfect words represent k turns on 2^k unit panels, hence every turn must halve. Each level inserts an arbitrary pivot between a shorter word and its reversed complement. See [Kamiya and Murata, §1 pp. 150–152](https://jtnb.centre-mersenne.org/item/10.5802/jtnb.896.pdf#page=3) for the paperfolding background and the [earlier note](exploration.md) for how Crease uses it.

## One exact symbolic classifier

Write aᵢ for the bit at position 2^i, starting positions at 1. The signed reflection recursion gives w[2^i(2t+1)] = aᵢ XOR (t mod 2). To see this, reflecting an old position across a new central pivot preserves the power of two and negates the odd part modulo four, flipping its bit. The central pivot supplies the next free bit. **For k ≥ 3 the finite test passes exactly two of the 2^k words**, those with pivot bits 1,0,…,0 followed by a free final bit.

For an even shift d = 2^(i+1)u with u odd, the first changed symbol sits at position 2^i. Earlier symbols retain both their power of two and their odd part modulo four. At 2^i the bit flips. The unshifted bit must therefore satisfy aᵢ XOR parity(first 2^i−1 bits) = 1. The parity is zero for i=0 and a₀ for i=1. For i≥2 it is 1 XOR aᵢ₋₁ because the preceding perfect word contains 2^(i−1)−1 complementary pairs and that pivot. Taking shifts 2,4,…,2^(k−1) forces a₀=1 and a₁ through a_(k−2) zero. This also handles every other even shift.

For k≥4 the prefix is 1000. A suffix starting at an even position and matching 100 must start at 2 modulo 4 since its second symbol is odd-indexed and zero. Its fourth symbol, if present, is 1, which loses after odd parity. Earlier differences also lose. At k=3 the two survivors 1000110 and 1001110 pass by inspection. Taking all lengths fixes the unique infinite candidate.

## Realizing the infinite candidate

Here is our additional argument for existence. For b in [1.5,2], assign each suffix starting at j a value xⱼ by composing the inverse branches 0 ↦ (x ↦ x/b), 1 ↦ (x ↦ (2−x)/b) in symbol order, first symbol outermost. Both preserve [0,2/b]. Truncation after m symbols with tail value 0 has error at most (4/3)(2/3)^m uniformly in j and b. The supremum over suffixes is continuous since each truncated supremum is a maximum over finitely many distinct words.

At b=2 that supremum is at most 1. At b=1.5 the prefix 1000 gives x₁ ≥ 2/b − 2/b⁵ > 1. Choose a parameter with supremum 1. All suffix values now lie in [0,1]. The inverse images of that interval are ordered with disjoint interiors, so the first differing branch and the orientation of the common prefix order the values, allowing equality. Shift dominance gives x₁=1. Applying the tent map advances one symbol.

Any visit to the branch boundary would return to 1. For a least return period p, all symbols off multiples of p would repeat every p steps because only the immediate predecessor of 1 is ambiguous. Even p violates the even-shift mismatch above at a position smaller than p. Odd p>1 fails at positions 1 and 1+2p, whose bits differ. A fixed point 1 would require b=1. Thus the coding is unambiguous. A numerical check using 500 symbols, 160 decimal digits and 435 bisections of x₁−1 gave b≈1.919698215732303 and 350 matching forward symbols at full working precision. This computation is illustrative.

## Why it cannot prune Crease

- The perfect word 100111011000110 fails at shift 8, comparing 1001 to 1000. Reversal and complement alone begin with 0 and later contain 1. Applying both still fails at shift 8.
- At slope 2 the critical value follows 1000… . Its first n≥3 marks need exactly n−1 turns. Only one mirrored pair can be opposite with a single M, so at most one two-panel turn is possible and all others peel one panel. The two-panel turn works at the left.
- [Tiozzo §2, pp. 3–4](https://arxiv.org/pdf/1310.7647v2#page=3) distinguishes branch signs from their cumulative products. If the fold signs are interpreted as the latter, difference adjacent bits with initial bit 0 to recover branch bits. All 16 depth-four words then fail, ruling out every longer perfect word under that convention by restriction to its first 15 symbols.

Our finite checks covered all perfect words through depth ten. The independent vertex oracle checked depths three and four and the slope-two family through 15 marks. These are internal results. No priority claim or general classification of arbitrary unimodal maps or partial folds is implied.

```sh
node --input-type=module <<'JS'
import assert from 'node:assert/strict'
import {minimum} from './crease/oracle.mjs'
const mirror = w => [...w].reverse().map(x=>1-x).join('')
const diff = w => [...w].map((x,i)=>Number(x)^Number(w[i-1]??0)).join('')
function passes(w) {
  for (let d=1; d<w.length; ++d) {
    let p=0
    for (let i=0; i+d<w.length; ++i) {
      if (w[i]!==w[i+d]) {
        if ((w[i]^p)===0) return false
        break
      }
      p ^= Number(w[i])
    }
  }
  return true
}
let list=['']
for (let k=1; k<=10; ++k) {
  list = list.flatMap(w=>[w+'0'+mirror(w),w+'1'+mirror(w)])
  if (k<3) continue
  for (const w of list) {
    const a = Array.from({length:k},(_,i)=>w[2**i-1]).join('')
    assert.equal(passes(w), /^10+[01]$/.test(a))
    if (k>=4) assert.equal(passes(diff(w)),false)
    if (k<=4) assert.equal(minimum(w.replaceAll('1','M').replaceAll('0','V')),k)
  }
}
for(let n=3;n<=15;n++) assert.equal(minimum('M'+'V'.repeat(n-1)),n-1)
JS
```

For the separate numerical illustration use

```python
from decimal import Decimal as D, getcontext
getcontext().prec = 160
w = [int(((i & -i) == 1) ^ ((i // (i & -i)) % 4 == 3)) for i in range(1,501)]
lo, hi = D('1.5'), D(2)
for _ in range(435):
    b = (lo + hi)/2
    x = D(0)
    for bit in w[::-1]: x = ((2-x) if bit else x)/b
    if x < 1: hi = b
    else: lo = b
print(b)
x = D(1)
for bit in w[:350]:
    assert (x*b > 1) == bit
    x = 2-b*x if bit else b*x
```
