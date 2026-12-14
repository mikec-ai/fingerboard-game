# Transfer search: does any real system have this structure?

You are one of eight literature-search agents, one per field. Your job is to find out whether a
specific abstract structure, described below, occurs in YOUR field in a way that would let a
known theorem transfer. "No match found" is an acceptable and useful answer. A vague analogy is
not. Do not write code. Do not write files into any repository; return your report as your
final message.

## Where the structure comes from (background only)

A research project studied creasing a paper strip. A strip has n positions; each must end up
with a binary mark (mountain M or valley V). One "fold" reflects the whole strip on one side of
a point, through all layers; every layer lying on the fold point gets marked. Because stacked
layers alternate orientation, the marks written by later folds in the same folded state come in
mirror-image pairs with opposite values. The strip can be unfolded flat for free; marks persist;
a later mark at a position overwrites the earlier one. Cost = number of folds.

## The three abstract statements (this is what you are matching)

**S1. Cost law for mirrored, overwriting bulk writes.** A memory of n cells, each to hold one
bit. One *session* consists of k steps (cost k). A session of k steps can write up to 2^k − 1
cells, but after its first step the cells it writes come in pairs that receive OPPOSITE values
(a write and its mirrored complement), so within a session the number of 0s and 1s written
differ by at most 1. Sessions are independent; later writes overwrite earlier ones. Theorem:
making all n cells equal costs Θ(log² n) steps, not Θ(log n) — lower bound m(m+1)/2 for
n ≥ 2^m − 1 (machine-checked), matched by constructions. The lower bound uses ONLY: (i) a
k-step session writes at most 2^k − 1 cells, (ii) the pairing/balance property, (iii) last
write wins. Any system with (i)–(iii) obeys it.

**S2. Evenly spaced writes capture structure that repeat-based compression cannot.** A session
may be "dilated": run on every q-th cell (an arithmetic progression) without touching other
cells. Consequently there are binary strings of length n that can be produced with only
polylog(n) steps (even ~3·log n) and yet have almost no repeated substrings (substring
complexity δ ≥ √n or even ~n / log n), so grammar compression, Lempel–Ziv (also with
reverse-complement copies) and string attractors all do badly on them. The step count of the
cheapest program is a computable complexity measure of a string that is provably different from
the standard repetitiveness measures.

**S3. Universal bound (claimed, under review).** In this write model every n-bit string can be
produced in O(n / log n) steps, matching the counting lower bound. The trick: stacking k places
and writing a block there necessarily writes its mirrored complement next to each; that
garbage falls exactly on a union of residue classes, which can be repaired independently by
dilated programs with geometrically shrinking total size.

Two further techniques that might match something: a schedule that places unavoidable wrong
writes exactly where a later step will overwrite them, using windows of the irrational rotation
x ↦ frac(φx) (cut-and-project / quasicrystal sets); and the fact that the only strings reaching
the minimum cost ⌈log2(n+1)⌉ are the regular paperfolding (dragon curve) words.

## What counts as a match

For each candidate system give:
1. The system and its primitive operation, with a primary source (paper, standard, patent,
   textbook section) and URL. Open the source if you can; say explicitly if you could not.
2. Which of (i) bulk write growing exponentially with steps, (ii) forced mirror/complement
   pairing, (iii) overwrite semantics, (iv) free reset between sessions, (v) writes along
   arithmetic progressions, hold EXACTLY, which hold approximately, and which fail.
3. What would transfer if the match is exact: which of S1/S2/S3 and what it would say in that
   field's terms (a lower bound someone cares about? a cheaper procedure? a new measure?).
4. Whether the field already knows the corresponding fact under another name (cite it).
5. A grade: EXACT (the theorem applies as is) / CLOSE (one named assumption differs) /
   ANALOGY ONLY / NO MATCH.

Rules: at most 6 candidates, ranked; fewer is fine. Do not pad. Prefer one EXACT or CLOSE
candidate examined properly over six analogies. Quote at most one sentence per source. If you
find nothing better than ANALOGY ONLY, say so in the first line. End with the single most
promising lead (or "none") and what one would need to check next. Flag anything you
reconstructed from memory rather than read.
