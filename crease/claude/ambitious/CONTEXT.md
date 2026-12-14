# Ambitious round: build something from the folding results

You are one of five Fable agents in a deliberately ambitious, generative round. Earlier rounds
asked "is this claim correct?" and "does this structure already exist somewhere?" and were
conservative by design. Your job is different: **make something new** — a theorem, a
construction, an experiment with a clear outcome — and then try to kill it yourself.

## Licence and discipline

- You have licence to speculate, to change the model, to conjecture boldly, and to pursue a
  long shot. A bold idea that fails with a clean counterexample is a good outcome.
- Every claim you return must carry its status: PROVED (full proof) / VERIFIED BY COMPUTATION
  (say to what size) / CONJECTURE (with evidence and the experiment that would refute it) /
  REFUTED (with the witness). Never blur these. Do not present a positive control as a result.
- Write code and run it. Prefer a result you can replay over an argument you cannot check.
- Report the strongest thing you actually established, then the most promising thing you could
  not finish, then what you tried that failed.

## What exists (read what you need; do not re-derive)

Repo worktree: `/Users/collier/projects/fingerboard-game-crease/` (branch crease/claude-review).
Ground rules: `crease/claude/BRIEF.md` (write only in your own directory under
`crease/claude/ambitious/<your-name>/`; no git state changes; evidence standard).

The fold model ("model A"): integer line, target word in {M,V}^n on sites 1..n, no crease
outside 1..n. A phase starts flat; a turn reflects one whole side about an integer hinge
through ALL layers; every straight site on the hinge is creased with the chosen sense, flipped
on reversed layers; complete unfolding between phases is free; creases persist; last write
wins. Cost F(w) = number of turns. "Carried": an already-folded tip on a later hinge is allowed
and not rewritten. "Strict": forbidden.

Established or claimed so far:
- F(M^n) = Θ(log² n): lower bound m(m+1)/2 for n ≥ 2^m − 1, machine-checked
  (`crease/claude/proof-reset/Reset.lean`); upper bounds refereed
  (`crease/claude/grid-referee/REPORT.md`, `crease/claude/golden-referee/REPORT.md`).
- Normal form of a phase, dilation lemma, stamp phase, exact F for all words n ≤ 18, closure
  properties, a separating family (F ≈ 3 log n, substring complexity δ polynomial), and a
  CLAIMED carried O(n/log n) bound for every word: `crease/claude/fold-compress/REPORT.md`,
  code `foldlib.py`, `exact.c`, data `data/`.
- Codex's work (read-only checkouts): `/Users/collier/projects/fingerboard-game-signals/crease/signals/`
  (Thue–Morse O(log³ n) `CUBIC.md`; separating family W(n) `HARD.md`; CLAIMED strict
  (1.8+o(1)) n/lg n for every word `ALL.md`, `all-words.tex`, `allfold.py`; codec `codec.py`,
  `ALL-CODEC.md`) and `/Users/collier/projects/fingerboard-game-codex/crease/` (studies 014–017;
  periodic-word classification in `crease/universal`, strict golden construction in `crease/strict`).
- Independent replays you can reuse: `crease/claude/lead/*.mjs` (carried: `grid-replay.mjs`,
  `universal-replay.mjs`; strict: `golden-replay.mjs`, `allwords-replay.mjs`).
- Literature: `crease/claude/literature/DOSSIER.md`, `crease/claude/novelty/NOVELTY.md`, text
  copies in `crease/claude/literature/txt/` (local only), and the board page saved at
  `crease/claude/fold-compress/REPORT.md` header links. Key prior work: Cardinal et al. 2011
  "Algorithmic Folding Complexity"; Ito, Kiyomi, Imahori, Uehara 2009.
- An eight-field search found NO existing system matching the structure exactly. Useful
  pointers from it: Toeplitz words and paperfolding (Cassaigne–Karhumäki 1997; Allouche–Bacher
  1992); arithmetical complexity (Avgustinovich–Fon-Der-Flaass–Frid; Avgustinovich–Cassaigne–Frid
  2006, Legendre-symbol Toeplitz words); linear complexity of m-sequences already separates a
  computable measure from δ; Batcher's bitonic sorter has depth m(m+1)/2 and Plaxton–Suel 1994
  prove Ω(lg² n / lg lg n) for shuffle-based sorting networks; the paperfolding sign is the
  up/down direction of Gray-code transitions (Kamiya–Murata 2015).

## Output

Scripts and a `run.sh` in your directory. The harness will refuse a Write of REPORT.md; return
the full report as your final message. Lead with a three-sentence verdict a non-specialist can
read, then results with status labels, then proofs/experiments, then failures, then the single
best next step. The repo is public: paraphrase sources, do not save PDFs or third-party data in
the repo (use a scratch directory outside it for downloads).
