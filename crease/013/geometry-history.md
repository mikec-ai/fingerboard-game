---
type: Project Plan
title: Study 013 · A reusable paper ruler from an 1893 geometry exercise
generated:
  by: openai/codex
  at: '2026-12-14T04:15:14.964Z'
superbee_updated_by: openai/codex
---
# A reusable paper ruler from an 1893 geometry exercise

[Study 013](../study-013.md) · [Exploration queue](../exploration.md) · [Original signed folding problem](../012/frontier.md)

The sources checked here are nineteenth- and early twentieth-century records of teaching geometry by folding. They do not date the invention of origami, establish an ancient origin, or trace transmission between India and Japan. The model proposed below uses one finite auxiliary sheet and one edge to measure. This is a separate objective from making a specified mountain-valley pattern on the infinite line.

## Read the images directly

- **Madras, 1893.** T. Sundara Row, [Geometrical Exercises in Paper Folding, title page](https://archive.org/download/geometricexerci00raogoog/geometricexerci00raogoog.pdf#page=5), Addison & Co. The [introduction](https://archive.org/download/geometricexerci00raogoog/geometricexerci00raogoog.pdf#page=11) credits Kindergarten Gift No. VIII. On [printed p. 71, chapter XII, §30](https://archive.org/download/geometricexerci00raogoog/geometricexerci00raogoog.pdf#page=87) Row starts with n equal segments on a rectangular sheet, folds perpendicular guides at the marks, and lays an edge of a second sheet across the guides. The endpoint goes on the nth line. By similar triangles the intervening crossings divide that edge equally. The guide marks are supplied in advance. The previous [§29 on p. 70](https://archive.org/download/geometricexerci00raogoog/geometricexerci00raogoog.pdf#page=86) uses a different construction involving a fan of lines.
- **Chicago, 1901.** [Geometric Exercises in Paper Folding](https://archive.org/download/tsundararowsgeo00raogoog/tsundararowsgeo00raogoog.pdf#page=12) was edited and revised by Wooster Woodruff Beman and David Eugene Smith for Open Court. Their [preface](https://archive.org/download/tsundararowsgeo00raogoog/tsundararowsgeo00raogoog.pdf#page=14) describes modifications. The same ruler passage now appears on [printed p. 95, §173](https://archive.org/download/tsundararowsgeo00raogoog/tsundararowsgeo00raogoog.pdf#page=120). These two witnesses describe the same technique.
- **Boston, 1863.** Mrs. Horace Mann and Elizabeth P. Peabody, [Moral Culture of Infancy, and Kindergarten Guide](https://archive.org/download/moralcultureofin00mann/moralcultureofin00mann.pdf#page=9). On [printed p. 67](https://archive.org/download/moralcultureofin00mann/moralcultureofin00mann.pdf#page=75) the reader unfolds a twice-folded sheet and sees four squares. The teacher then challenges the claim that any oblong divides into two squares by giving the pupil a shorter oblong. This is a useful design pattern for a viewer. Let a person predict, unfold and then try the same rule on a carefully chosen failure.
- **New York, 1871.** In the [E. Steiger catalogue](https://archive.org/download/kindergartenmanu00doua/kindergartenmanu00doua.pdf#page=187) bound with Adolf Douai's [manual introducing Froebel's system](https://archive.org/download/kindergartenmanu00doua/kindergartenmanu00doua.pdf#page=7), paper folding is the Eighteenth Gift. The catalogue belongs to the publisher. The differing number in Row's introduction is a reason to avoid identifying methods solely by gift number. These pages establish no direct attribution of the ruler to Froebel.

The links use one-based PDF pages. The relevant title pages, exercises and catalogue entry were checked on scan images. Optical character recognition was used to locate passages. The 1893 scan's catalogue title differs slightly from the book's title page.

## A compiler question suggested by Row

**How few preparation folds and how little height suffice for one reusable ruler to divide a unit edge into any requested number q from 2 through Q = 2ᵏ?**

Fix a unit-width rectangular template and k ≥ 2. Only straight all-layer folds parallel to the same pair of sides are allowed. Crease direction is immaterial. One may reset to flat between turns. After preparation, both outside edges and all creases serve as parallel guides. Endpoints and every requested division of the second unit segment must lie on distinct guides. Extra intersections may be ignored. The whole segment must fit on the rectangle. We allow a horizontal placement when the endpoints span the full width. Row describes the strictly oblique placement, where the segment exceeds its horizontal span. One can instead make the ruler slightly narrower to keep all placements oblique. These assumptions and the optimization question are ours.

**Fold count.** A phase of j turns creates at most 2ʲ−1 creases, since each turn can at most double the multiplicity above any location. Splitting turns over several phases only decreases this upper bound, as (2ᵃ−1)+(2ᵇ−1) ≤ 2ᵃ⁺ᵇ−1. A single request q=Q needs Q+1 distinct guides including the endpoints. Thus at least k folds are necessary. Repeatedly halve the current packet k times to make the grid i/Q. This supplies every q by taking its first q intervals, provided the template is tall enough. In particular three midpoint folds suffice for thirds, fifths and sevenths on the same tool. This counts preparation folds only. Transferring the points and making any target creases have separate costs.

**Height at the optimal fold count.** The q=Q request uses every guide, including both outside edges. It forces equal spacing on the template because horizontal projection along the measured segment is affine. Thus every successful k-fold design has that exact grid. To divide by q, choose guides with stride d=floor(Q/q). They span qd/Q horizontally, so the required vertical span is sqrt(1−(qd/Q)²). No other placement can have a larger horizontal span, since equal divisions force a positive integer stride. For q ≤ Q/2 the remainder Q mod q is at most q−1, hence qd ≥ Q/2+1. For q>Q/2 the stride is one. The smallest span is attained at q=Q/2+1. Therefore the exact minimum height is

    H = sqrt(1 − ((Q/2+1)/Q)²).

**Smallest useful challenge.** With Q=8, q=8 fits horizontally. Try q=5 on height 3/4. The required height is sqrt(39)/8, approximately 0.781, so the segment protrudes. At height 0.8 it fits. For q=3 use every second guide, reducing the height from sqrt(55)/8 to sqrt(28)/8. Using only consecutive guides needlessly wastes material.

## Independent controls

An exhaustive search over grid-aligned bends with optional resets and both moving sides checked the maximum number of marked sites through k=4. There are 94,848 distinct pairs of projected geometry and unsigned marks after four paid turns under the program's coordinate conventions. This is a bounded check. The proof above permits real-valued hinges. An independent enumeration of endpoint pairs and all fractional division points confirmed the worst denominator through Q=256. The script uses integer arithmetic and Python 3.12.14 with no packages.

Next investigate whether additional folds on a nonuniform grid reduce height more than adding midpoint folds, or optimize worst transfer error under guide misalignment. The present calculation models ideal geometry. No historical novelty, physical accuracy, pleat result or Lean verification is claimed.

Save as ruler.py and run python3 ruler.py. SHA-256 6d4292ef41364c5cd6dcf51a7f695c8192c30fcdda6bff30274b8aa040e212fe.

```python
# Coordinates scaled by Q. Exhaustive over both moving sides, either
# bend sense suppressed, optional flat reset. A reset only retains marks.
def reach(k):
    q = 1 << k
    flat = tuple(range(q+1))
    states = {(flat, frozenset())}
    for step in range(k):
        new = set()
        for bent, done in states:
            for x in {flat, bent}:
                for h in set(x[1:-1]):
                    fresh = {i for i in range(1,q)
                             if x[i] == h and x[i-1] != x[i+1]}
                    if not fresh: continue
                    for side in [-1,1]:
                        y = tuple(side*abs(t-h) for t in x)
                        new.add((y,done|fresh))
        states = new
        assert max(len(done) for x,done in states) == (1 << (step+1))-1
    full = [(x,d) for x,d in states if len(d)==q-1]
    assert full and all(max(x)-min(x)==1 for x,d in full)
    return len(states)

# Given all the guides, enumerate pairs of endpoints. At interpolation
# points require exact coincidence with another guide, by cross-products.
def height_squared(k):
    q = 1 << k
    lower = []
    for n in range(2,q+1):
        longest = max(b-a for a in range(q)
                      for b in range(a+1,q+1)
                      if all(((n-j)*a+j*b)%n==0 for j in range(1,n)))
        assert longest == n*(q//n)
        lower.append(q*q-longest*longest)
    assert max(lower)==q*q-(q//2+1)**2
    return max(lower), q*q, [i+2 for i,x in enumerate(lower) if x==max(lower)]

for k in range(1,9):
    print(k, height_squared(k), reach(k) if k<=4 else '-')
```
