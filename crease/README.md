# Crease · Study 01

From the repository root, run `npm run dev` and visit `/crease/`. This is a local research entry point separate from the games and the Pages build. For a standalone file and automated checks with Node 24 and the repo's Playwright dependency, run

```sh
node crease/export.mjs /tmp/Crease.html
node crease/check.mjs /tmp/Crease.html
node crease/census.mjs
```

Set CHROMIUM to override /usr/bin/chromium. The check loads the exported markup in a browser and tests touch controls at phone and desktop widths. The diagram projects hinges in motion and merges coincident panels. It does not simulate thickness, forces, layer order or continuous collisions.

## Model A1

Input is 1–64 assigned M/V creases on a zero-thickness strip of unit panels. One move folds all layers through one interior integer point by 180 degrees. No unfolding. Minimize moves to make every assigned bend and reduce to one panel. Either end can always peel one panel so feasibility alone is trivial. The code limits input size for interactive use.

A state [l,r] keeps the longer stationary portion, breaking ties to the right. Turning the opposite portion instead gives a congruent stack with future bend directions inverted. A hinge h can lead to completion exactly when every pair of interior marks at equal distance across h has opposite signs. Necessity follows because the layers stick together and a turned layer flips its sign. Sufficiency follows because, after reflection, every surviving mark agrees with its stationary representative and end folds always remain possible. Thus no earlier stack history affects future costs. The candidate cost is one plus the optimum for the longer interval. Minimize over legal hinges, with cost zero at width one. Induction on width gives optimality. The lower bound ceil(log2(width)) holds since the remaining width is at least half the previous width. Direct implementation takes O(n^4) time at worst including mirror scans and path copies, O(n^3) space including stored paths.

The baseline takes maximum overlap, leftmost hinge on ties. Replay tracks original vertex positions without the interval test. The breadth-first oracle enumerates reachable vertex chains, merging translations and choosing a canonical moving side. It checks assignments only when a bend is made. Permanently bent vertices remain bent because their two neighbors coincide. Thus depth of the first unit-width chain gives the minimum independently of the interval recurrence. The methods share the idealized model.

The initial census covers all 8,190 strings of lengths 1–12. Both policies replay successfully. The oracle matches the DP for all strings. Greedy loses one fold on 1,104 and ties elsewhere. This is exploratory data. See the Superbee board under crease/ for research context and future experiments.
