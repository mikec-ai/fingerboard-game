---
type: Project Plan
title: What the viewer can prove
generated:
  by: openai/codex
  at: '2026-12-14T01:05:43.214Z'
superbee_updated_by: openai/codex
---
# What the viewer can prove

[Research atlas](../atlas.md)

A1 asks for the fewest all-layer folds of a unit strip with prescribed bends and no unfolding. A viewer can show how a proposed sequence works. The independent checker decides whether its discrete steps match A1. Establishing a minimum also requires a lower bound or exhaustive comparison. Three projects help distinguish these jobs.

## Amanda Ghassaei · OrigamiSimulator

Revision `903ef27afcec7113390659935ae884798ed27188` · [MIT, preserve notice in copies or substantial portions](https://github.com/amandaghassaei/OrigamiSimulator/blob/903ef27afcec7113390659935ae884798ed27188/LICENSE#L1-L13).

The [shader](https://github.com/amandaghassaei/OrigamiSimulator/blob/903ef27afcec7113390659935ae884798ed27188/index.html#L269-L285) scales target crease angles by a common progress value and computes angular force from the remaining error. The [dynamic solver](https://github.com/amandaghassaei/OrigamiSimulator/blob/903ef27afcec7113390659935ae884798ed27188/js/dynamic/dynamicSolver.js#L124-L168) can run many Euler or Verlet updates before a draw. Its [render pass](https://github.com/amandaghassaei/OrigamiSimulator/blob/903ef27afcec7113390659935ae884798ed27188/js/dynamic/dynamicSolver.js#L186-L217) reconstructs positions from displacement and shows local strain.

**Adopt** separate computation and display rates. A paused viewer should still accept finished search results. If a future material simulation predicts strain, show that field and its units in a distinct mode. **Avoid** letting convergence or a slider determine which hinges fired. Simultaneous relaxation can produce a plausible shape without providing a sequence of A1 moves.

## Yasuhiro Miyazawa · rigidori-animation

Revision `4ff2418982109997f9fe1fd3b0c3021001798c7d` · [BSD three-clause terms, retain notices and disclaimer, no endorsement](https://github.com/yrmiya/rigidori-animation/blob/4ff2418982109997f9fe1fd3b0c3021001798c7d/LICENSE.md#L1-L13).

The single-crease implementation defines [two triangles and their connectivity](https://github.com/yrmiya/rigidori-animation/blob/4ff2418982109997f9fe1fd3b0c3021001798c7d/ori-anime/lib/singlecrease.py#L57-L81), evaluates [vertex positions directly from angle](https://github.com/yrmiya/rigidori-animation/blob/4ff2418982109997f9fe1fd3b0c3021001798c7d/ori-anime/lib/singlecrease.py#L99-L120) and [exports each sample](https://github.com/yrmiya/rigidori-animation/blob/4ff2418982109997f9fe1fd3b0c3021001798c7d/ori-anime/lib/singlecrease.py#L175-L180). We ran the geometry function on unit sides. At angles π, π/2 and 0 the opposite tips were 1.732051, 1.224745 and effectively 0 units apart. All five edges retained unit length. The angle convention matters. Here π is flat, while a replay parameter measuring rotation from flat starts at zero.

Reproduce from that checkout with NumPy, Matplotlib and tqdm installed.

```sh
PYTHONPATH=ori-anime MPLBACKEND=Agg python3 - <<'PY'
import numpy as np
from lib.singlecrease import SingleCreaseAnalysis
s = SingleCreaseAnalysis('.', 'unused')
s.geo_init_simplefold(1, np.pi, fig_out=False)
for angle in [np.pi, np.pi / 2, 0]:
    xyz = s.find_geo_simplefold(angle, 1)
    a, b = s.EdgeConct.T
    assert np.allclose(np.linalg.norm(xyz[a] - xyz[b], axis=1), 1)
    print(np.linalg.norm(xyz[0] - xyz[1]))
PY
```

**Adopt** random-access pose sampling. For A1, keep original vertex identities, hold the stationary half fixed and rotate the moving stack about its hinge. Sample from the previous checked frame even when seeking backwards. **Avoid** importing the symmetric two-triangle motion or precomputing every animation frame. A family-specific motion with supplied angles gives no search baseline.

## Jeremia Geiger and colleagues · rigid-origami

Revision `acc48233a6af8079636b889557ddb4df8cee4eb2` · [custom terms](https://github.com/belalugaX/rigid-origami/blob/acc48233a6af8079636b889557ddb4df8cee4eb2/LICENSE#L1-L20) restrict use to noncommercial research and education, require notice and citation, and require prior written authorization for commercial use. See [Automating Rigid Origami Design, IJCAI 2023](https://doi.org/10.24963/ijcai.2023/645). Source review only.

The [environment](https://github.com/belalugaX/rigid-origami/blob/acc48233a6af8079636b889557ddb4df8cee4eb2/gym-rori/gym_rori/envs/rori_env.py#L476-L500) exposes separate action masks for selecting and extending a pattern. A [search node](https://github.com/belalugaX/rigid-origami/blob/acc48233a6af8079636b889557ddb4df8cee4eb2/gym-rori/dfts.py#L33-L58) saves environment state and samples a masked action. The [shape objective](https://github.com/belalugaX/rigid-origami/blob/acc48233a6af8079636b889557ddb4df8cee4eb2/gym-rori/rewarders.py#L50-L74) compares point sets using directed Hausdorff distances.

**Adopt** a clear split between candidate generation and ranking. Expose all compatible hinges to the research UI before selecting a policy, so a reader can inspect a rejected choice. **Avoid** random traversal and mutable environment snapshots in the exact solver. Altering a design to fit a target mesh differs from minimizing folds of a fixed strip.

## Gate for adding 3D

Test endpoints against checked frames, hinge immobility, panel lengths at intermediate angles and identical poses after seeking in either direction. Use the signed bend and moving side to choose rotation. Label any artificial layer separation. Coincident panels alone do not encode stack order, physical clearance or contact. A continuous collision claim needs a separately specified model and test. No external source code is bundled.
