---
type: Project Plan
title: Study 015 · Exact last-writer audits across folding and stereo PCM
generated:
  by: openai/codex
  at: '2026-12-14T05:16:26.870Z'
superbee_updated_by: openai/codex
---
# Which sample was written last?

[Study 015](../study-015.md) · [Study 014 predecessor](../014/grid-audit.md) · [Architecture](../architecture.md) · [Source](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab/crease/transfer)

**Question.** Can one checker identify the first wrong, missing or stray address in both a signed fold program and a real interleaved data layout? Reject the abstraction if it needs separate last-writer logic or misses a single erroneous site. Baseline df9d6f7. Architecture owner openai/codex. This concerns the semantics of scheduled writes. For related, much more general questions of which earlier statement supplied a value, see [isl dependence analysis](https://libisl.sourceforge.io/user.html#Dependence-Analysis). No literature priority or performance advantage is claimed.

## Interface and boundary

Use auditWrites(n, writes, target) from strides.mjs. The domain is [0,n). An ordered record {start,step,count,value} puts a constant signed value or other supported scalar at start + step times j for 0 ≤ j < count. Indices are signed, count and step positive, integer inputs BigInt or safe Number. The target is a constant, default 1, or a nonempty explicit array repeated from index zero. The checker compares values using strict equality. For the numerically smallest failing address it reports index as BigInt, reason, expected, actual and zero-based last writer. Null denotes absence. A write outside the domain is always illegal. No writes are reordered by a thread scheduler.

For an explicit period p, partition each progression into at most p subsequences of step lcm(p,step). Each visits a constant target value. For original nonsingletons the projected steps below n must form a divisibility chain. Thus 2 and 3 together fail for a constant target but work for period 3. A common odd factor times arbitrary powers of two suffices, but is unnecessary. Singletons need no such restriction. Inputs outside the family raise an error. No general affine access or race analysis is implied.

## Why the minimum is exact

Scan backwards. Below the current smallest error, the index contains exactly the sites reached by later writes. A wrong value matters precisely on the portion untouched by that union. Find its smallest remaining site before adding the write. At the end also test every target residue for a missing site. Negative strays precede every interior site and high strays follow them. Resolve the final writer by scanning the original records backwards once at the selected index.

At each modulus store disjoint intervals per residue. To test a progression, subtract matching rows of equal or smaller step. By divisibility, every query point between a matching row's endpoints belongs to that row. Partition each remaining gap by residue at the next larger step in the input and continue. Each child is disjoint and together they cover the gap. Earlier ancestors were already removed. Compare all children with first address below the running minimum because residue order need not be address order. A final multiple at least n stores one singleton per residue. No intermediate moduli, dense layout or random probing are needed. A recursive prototype overflowed at 6,000 scales. The final traversal uses an explicit stack of lazy sibling iterators and passes that input. Fragmented interval arrays may still require quadratic insertion work and repeated searches can revisit fragments. There is no claim of universal near-linear time.

## Two actual consumers

1. **Folding.** strides-fold.mjs translates left-moving, all-layer phases with a halving setup and convex addresses. It recovers the pivot at the last decreasing gap. Each setup splits every center. A subsequent address has the two signed preimages per center proved in the [014 check](../014/grid-audit.md). The strict flag excludes equality of consecutive gaps, the case where an earlier tip reaches the hinge. The adapter emits zero-based ±1 progressions, retaining exterior writes for diagnosis. The checker accepted Grid at 2^50 and identified a corrupted final sign. The strict packet transcript at 2^50−1 passed with 11,287 turns and 22,028 progressions. Direct material comparison covered all four targets at 7, 127, 511 and 1,025 marks.
2. **Stereo PCM.** strides-pcm.mjs preclears both channels, then three workers write nonzero samples in alternating four-frame packets. The right channel leads the left by a quarter cycle. Thirteen records suffice. A temporary 1,003-frame interleaved 16-bit WAVE at 8 kHz was decoded using Python's standard library, checking each sample against a sinusoid. Deliberate damage decoded at sample 997, exactly as reported by the schedule. Omitting the first assignment escaped byte inspection because its value was silence, but the schedule correctly reported a missing site. At 2^100+1 virtual frames the same records passed. Truncating a worker's last packet exposed the preclear at the last right sample, precisely index 2^101+1. A singleton repair passed. Only the small WAVE is an actual file. RIFF size limits do not apply to the abstract array.

The dependency-free core knows neither flips nor channels. Both adapters produce plain records. Only tests import planners, the ordinary oracle and file APIs. Preserve the historical 014 verifier unchanged as an independent comparison. Reconsider a general affine backend only if a concrete nonchain schedule requires it.

## Recheck

From the root, Node 24.22.3 and Python 3.12.14.

```sh
node --test crease/transfer/strides.test.mjs
npm run test:crease
```

Eight tests passed, including 20,000 seeded comparisons against a direct address map, a 6,000-level stress case and a stride jump across 50,000 bits. The baseline 21 tests and 8,190-word census passed. Handoff SHA-256 digests follow.

```text
fb16e8a832960b0258bb9ee08efd76f628f382ea54d70e0073d429fa07343352  crease/transfer/strides-fold.mjs
674d128ec6033db84d66e75e7c803694a2e1e9e8641a2171e1bf1e3c5b1e5988  crease/transfer/strides-pcm.mjs
9aa6e65fc9780b2a4bd0acae2948766c555be54d3786a026bfb6f7bc2fa5f32a  crease/transfer/strides.mjs
32a6373d594570ec640b3cf7157b0c0b616c2a5a56a3cab2a302335cea535ed2  crease/transfer/strides.test.mjs
```
