# Independent review cycle · shared brief

This directory holds work by an independent reviewer (Claude) on the Crease
research lab, which was written entirely by another model (Codex). The lab's own
retrospective asks for exactly this: a reader who did not write the code trying
to break, re-derive and extend the strongest claims.

Repository worktree: `/Users/collier/projects/fingerboard-game-crease`, branch
`crease/claude-review`. Source lives in `crease/`. The research notebook (prose
only) is a separate checkout at `/Users/collier/projects/fingerboard-game/crease/`
(start with `retro-010.md`, `atlas.md`, `experiments.md`, `study-0NN.md`).
Study 011, the newest, is documented only in source: `crease/review/README.md`
and `crease/review/paper.tex`.

## The model (stated independently of any solver)

A strip has `N` panels with positive integer widths `g[0..N-1]`, laid on a line
with vertices `x[0] = 0 < x[1] < ... < x[N]`. Interior vertices `1..N-1` are
**marks**. Every mark must end up bent. Each mark carries a sign: `M`, `V`, or
`?` (free; it must still bend, either way). "Fixed-sign"/"assigned" strips have
no `?`. "Unit" strips have all widths 1.

A **turn** (simple all-layers fold) picks a position `h` on the current folded
state such that:

1. no layer's panel interior lies across `h` (every layer present at `h` has a
   vertex exactly there), and at least one still-straight mark is at `h`;
2. everything on one side of `h` is reflected through `h` (180 degrees), all
   layers together; equivalently the shorter side moves onto the longer one;
3. every still-straight mark located at `h` bends on this turn. A mark whose
   layer currently has reversed orientation receives the opposite world sense,
   so all marks bending on one turn must agree once each sign is corrected for
   its layer's orientation; `?` marks impose nothing;
4. marks already bent stay bent; nothing ever unfolds. Zero thickness, no layer
   ordering, no continuous-motion check.

A **program** is a sequence of turns after which no straight mark remains. Its
cost is the number of turns.

Reduced view on a unit strip with marks `1..n`: while the state is the original
interval `[l, r]`, a turn at mark `c` is legal iff the shorter side mirrors onto
the longer one with opposite signs at mirrored marks (the hinge itself is
unconstrained), and the survivor is the longer side with the moved pins
transferred, negated, onto their mirror images. With unequal widths the mirrored
inner panels must also have equal widths and the moving end panel may be shorter
than its partner.

## Codex's three headline claims plus the newest experiment

1. **Mixed decision (Studies 007, 008, 011).** Linear-time test whether a strip
   with `M/V/?` signs and arbitrary widths folds at all, and one hinge schedule
   valid for every feasible completion; `2^f` completions for `f` free hinges.
   Code: `crease/review/scan.mjs`, `crease/mixed/`.
2. **Fixed-sign shortest program (Study 009).** `O(N log^2 N)` ("dyadic") and
   `O(N sqrt N)` ("sparse") exact solvers for unit strips; unequal widths via
   `crease/lab/assigned.mjs`. Quadratic reference in `crease/lab/quadratic.mjs`.
3. **All cuts (Study 010).** `O(N)` preparation, `O(1)` feasibility/obstruction
   query for every contiguous piece, with unknown signs.
   Code: `crease/frontier/`, `crease/lab/cuts.mjs`.
4. **Shortest program with unknown signs (Study 011).** Exact but exponential
   search with lower bounds: `crease/review/mixed.mjs`,
   `crease/review/explore/span.mjs`. Complexity is open.

## Ground rules for every contributor

- Write only inside your own subdirectory of `crease/claude/`. Do not edit any
  other file in the repository. Do not run `git commit`, `git switch`, `git
  stash`, `git checkout` or anything else that changes repository state; other
  agents are working in this same worktree at the same time.
- Node 26 is installed (`node file.mjs`; `.ts` imports work natively). Python
  3.12 and Lean (via `~/.elan/bin`) are available. Put scratch output in your
  own directory, not `/tmp`.
- Evidence standard: every positive claim needs something a sceptic can rerun
  (a script with a fixed seed and its expected output), and every claim says
  what kind of evidence it is: theorem with proof, exhaustive check up to a
  stated bound, random testing, or conjecture. A timeout is "unknown". Keep
  negative results and dead ends; they are findings.
- Do not overclaim novelty. If something follows from a published result, say
  so.
- Finish by writing `REPORT.md` in your directory: what you set out to do,
  what you established, how to rerun it, what failed, what you are unsure of.
  Your final message back should be a faithful summary of that report with the
  key numbers, and must clearly separate verified results from unverified ones.
