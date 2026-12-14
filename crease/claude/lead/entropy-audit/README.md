Lead reviewer's independent build of Codex's Study 020 (`crease/entropy`, research-lab fefddb2).

1. Clone Mathlib v4.19.0 (commit c44e0c8e), `lake exe cache get`, then build the imported modules
   (Codex's `build_mathlib.sh` does exactly `lake build +Module:olean` for each import).
2. Copy `crease/entropy/*.lean`, `crease/entropy/mathlib/*.lean`, `crease/credits/*.lean`,
   `crease/reset/{Geometry,Counts,Potential,Scores,Full}.lean`, `crease/referee/Mass.lean` and the
   pinned `AllPacket.lean` (git object 345f0e3) into one fresh directory with `Audit20a.lean`.
3. Compile every module in the import closure of `Audit20a` in dependency order with plain
   `lean -o`, LEAN_PATH = that directory + Mathlib's `lake env` paths (made absolute).
   Not Codex's `verify.py`.

Result on 14 December 2026: 95 modules, all compile; no `sorry`, `native_decide`, `axiom`,
`implemented_by`, `extern` or `unsafe` in any copied file; `source_law`, `strict_lower` and
`Referee.expanded` depend only on propext, Classical.choice, Quot.sound.
