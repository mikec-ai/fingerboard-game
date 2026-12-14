# Problem-first search: where do practitioners STATE a bottleneck of this kind?

You are one of eight literature-search agents, one per domain. An earlier search started from
a mathematical structure and asked "where does this exist?"; it found nothing. This search
runs the other way. **Start from documented, stated practical difficulties** in your domain and
report them accurately. Do NOT try to make them fit our mathematics; the lead will do the
matching afterwards. "Nothing found that meets the bar" is an acceptable and useful answer.
A list of loose analogies is a failure. Do not write code. Do not write files into any
repository. Return your report as your final message.

## The three kinds of difficulty to look for

**P1. Stack-at-once operations.** A process in which one physical or logical action acts on
many layers / plies / items / cells together, and practitioners treat the NUMBER of such
actions (passes, folds, strokes, exposures, cycles, commands) as a real cost that they try to
minimise. Especially: cases where the items in the stack are alternately flipped or mirrored,
or where there is a hard limit on how many can be processed at once.

**P2. Forced unwanted by-products of each operation.** A process where every operation
necessarily also produces a mirrored, complementary, inverted or otherwise unwanted copy or
side effect somewhere else, which must be tolerated, hidden or cleaned up by later operations,
and where scheduling the operations so the by-products land harmlessly is a recognised problem.

**P3. Layout versus available operations.** A system where the cost of writing or producing
some content depends strongly on how the content is laid out relative to the operations
available (which positions one operation can reach together), and where practitioners describe
the choice of layout / ordering / interleaving as hard, heuristic or poorly understood.

## The bar for a reportable finding

Each finding needs ALL of:
1. **A source in which people in the field state the difficulty** — a paper, standard,
   industry white paper, patent background section, thesis, review article, or engineering
   blog from a practitioner. Give the URL. Open it if you can and say explicitly whether you
   opened it, saw only an abstract/snippet, or are recalling it from memory. Quote at most one
   sentence.
2. **The cost measure they use**, in their terms (number of exposures, cycle count, passes,
   seek time, synthesis cycles, …), and a rough sense of scale (how many, how much it costs).
3. **The current best approach** and whether it is exact, heuristic, or known to be hard
   (NP-hard, open, "rule of thumb").
4. **The real constraints** an idealised model would ignore (thickness, alignment error,
   irreversibility, yield, time per operation). Be concrete: these decide whether any theory
   could matter.
5. **Who cares and how much**: is this a niche inconvenience or something with money,
   throughput or scientific output attached? Any evidence (market size, stated yield loss,
   "limits scaling of X").

Rank at most five findings; fewer is better than padded. For each, add one line: which of P1,
P2, P3 it is, and "strength of evidence that the difficulty is real and unsolved": STRONG
(explicitly stated as open/limiting in a recent primary source) / MODERATE / WEAK.

## Context you may use but must not force

The project behind this search has results about creasing a strip by folding (one fold marks
every layer in a stack, with alternate layers mirrored; later marks overwrite earlier ones;
the strip can be unfolded and refolded). The two results with any physical meaning:
- With at most K layers marked per operation, making n identical marks takes about 2n/K
  operations, and this is optimal; with a limit t on total stack thickness the saving is only
  about t/(4 log t).
- The cost of producing a pattern depends on (a) its information content and (b) whether the
  available operations can reach related positions together; scrambling the layout can make a
  low-information pattern as expensive as a random one.
Do not report something merely because it resembles these. Report it because practitioners
say it is a problem.

End with: the single finding you would bet on as most real and least solved (or "none"), and
the one question you would ask a practitioner in that field to find out whether a better
scheduling or layout theory would actually help them.
