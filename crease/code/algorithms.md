---
type: Project Plan
title: Sequence search and its nearest comparators
generated:
  by: openai/codex
  at: '2026-12-14T01:06:16.826Z'
superbee_updated_by: openai/codex
---
# Sequence search and its nearest comparators

[Research atlas](../atlas.md)

14 December 2026. No directly comparable optimizer implementation emerged from the GitHub survey. The [literature review](../papers/related.md) identifies prior work on this very objective. The closest code by movement counts final stacks. The closest code by objective constructs marks on a square. The most useful external test comes from a third field, checking the final ordering of overlapping faces. We used that checker on actual Crease outputs below.

## Search scope and exclusions

We searched GitHub repository metadata and READMEs with terms including `"simple folds" origami`, `"1D folding" origami`, `"paper strip" fold`, `"all-layers" "origami" "strip"`, `"Algorithmic Folding Complexity"`, `"When Can You Fold a Map"`, `"minimum number of folds" "origami"` and `"folding sequence" origami`. We inspected public source snapshots at the revisions below. Searches covered ranked results in English and had limited recall for unindexed software, supplementary code and non-English work. Further citation and author searches are warranted.

A1 asks for the minimum number of 180° all-layer folds on a unit strip with fixed M/V signs and no unfolding. [Akitaya et al., section 3](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf) gives the reflected-sign compatibility rule and the reduction to the longer side. The freedom to choose a valid hinge for a **decision** algorithm leaves the shortest-program question unanswered. [Cardinal et al.](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf) study minimum precreasing cost with unfolding. Their count applies under different rules. The published sources and repositories here establish design precedents. They do not support a speed or novelty claim for A1.

## Four code reviews

### 2mem333/map-folding-problem · packet motion

Revision `aa8a9f074a451e88be7fc035a7d072b83cef92b2` · [GPL v3 text](https://github.com/2mem333/map-folding-problem/blob/aa8a9f074a451e88be7fc035a7d072b83cef92b2/LICENSE#L1-L12).

[CalculateProtected](https://github.com/2mem333/map-folding-problem/blob/aa8a9f074a451e88be7fc035a7d072b83cef92b2/src/Source.cpp#L106-L161) explores row and column hinges in both directions and deduplicates terminal stack encodings. [FoldRControl and FoldR](https://github.com/2mem333/map-folding-problem/blob/aa8a9f074a451e88be7fc035a7d072b83cef92b2/src/MapClass.h#L150-L260) first assess protected cells and then reflect a column index about a boundary. Distinguish panel indices from vertex indices when replaying a packet. With zero-based panel indices the reflected panel is `2h−1−i`, whereas its left endpoint maps to the opposite endpoint at `2h−i`. The stack projection below uses the former. Leave protected-cell pruning out of A1. Its objective gives no reason to privilege particular visible panels.

### mochikinako0317/origami-lab · minimum operations

Revision `a3adc2170a86b227a51f69a9d4ed64e977d62c77` · [MIT, with a GPL v2 or later exception for the ReferenceFinder benchmark](https://github.com/mochikinako0317/origami-lab/blob/a3adc2170a86b227a51f69a9d4ed64e977d62c77/LICENSE#L1-L25).

The [rational construction engine](https://github.com/mochikinako0317/origami-lab/blob/a3adc2170a86b227a51f69a9d4ed64e977d62c77/src/search.cpp#L1-L11) adds a line using one of six geometric operations. It [hashes eight symmetry images](https://github.com/mochikinako0317/origami-lab/blob/a3adc2170a86b227a51f69a9d4ed64e977d62c77/src/search.cpp#L197-L228) and [checks for equal subdivisions](https://github.com/mochikinako0317/origami-lab/blob/a3adc2170a86b227a51f69a9d4ed64e977d62c77/src/search.cpp#L482-L497). Even those subdivisions specify crease locations without a signed final stack. Its [independent Python search](https://github.com/mochikinako0317/origami-lab/blob/a3adc2170a86b227a51f69a9d4ed64e977d62c77/tools/bfs_check.py#L79-L116) uses exact fractions without that symmetry reduction. Preserve this asymmetry between optimizer and oracle. For A1 compare costs under string reversal and M/V exchange, keeping the leftmost tie policy separate because reversal changes which tied move wins. Use exact small keys instead of relying on a hash alone.

We rebuilt this repository's rational engine with GCC 14.2.0 and ran its checker with Python 3.12.14. At depth 4 and denominator cap 1024 the minima agreed in all 207 crease, 1,032 mark and 1 subdivision entries. This tests a reproduction method in its native model. To repeat from its root with GMP and OpenMP installed, run

```sh
g++ -O2 -fopenmp -std=c++17 -o /tmp/search src/search.cpp -lgmpxx -lgmp
OMP_NUM_THREADS=1 /tmp/search 4 > /tmp/d4.txt
python3 -B tools/bfs_check.py /tmp/d4.txt 4
```

### tophcodes/beloch · executable folding language

Revision `efe697dc7b2e09072f7f0b808540764511ba7076` · [MIT](https://github.com/tophcodes/beloch/blob/efe697dc7b2e09072f7f0b808540764511ba7076/LICENSE.md#L1-L7).

The [OCaml evaluator](https://github.com/tophcodes/beloch/blob/efe697dc7b2e09072f7f0b808540764511ba7076/packages/core/lib/eval.mli#L11-L32) ties executed statements to source locations, parent applications and frame indices. [State invariants](https://github.com/tophcodes/beloch/blob/efe697dc7b2e09072f7f0b808540764511ba7076/packages/core/lib/fold_state.mli#L39-L81) include rank validity, connectivity and noninterleaving. The [FOLD exporter](https://github.com/tophcodes/beloch/blob/efe697dc7b2e09072f7f0b808540764511ba7076/packages/core/lib/fold_emit.ml#L765-L800) adds a viewing frame for the starting sheet. Follow the same convention for study replay. A verified program with k moves has k+1 snapshots. A future textual editor should highlight which original bends each statement made. Beloch already demonstrates a language for executing a supplied folding sequence, so writing a parser is low priority for testing search quality.

### google-deepmind/origami-design · checking final flat states

Revision `6d59e2a1bed6c292202bfd3e5a32b404f6d77d9d` · [Apache 2.0 and explicit MIT attribution to Jason S. Ku for Flat-Folder](https://github.com/google-deepmind/origami-design/blob/6d59e2a1bed6c292202bfd3e5a32b404f6d77d9d/packages/bp_pipeline_flat_folder/src/bp_pipeline_flat_folder/fast_flat_folder_core.cc#L1-L20).

The [component solver](https://github.com/google-deepmind/origami-design/blob/6d59e2a1bed6c292202bfd3e5a32b404f6d77d9d/packages/bp_pipeline_flat_folder/src/bp_pipeline_flat_folder/fast_flat_folder_core.cc#L2374-L2447) uses reversible decisions, propagation and backtracking over relative layer order. Its separate [exact checker](https://github.com/google-deepmind/origami-design/blob/6d59e2a1bed6c292202bfd3e5a32b404f6d77d9d/packages/bp_pipeline_flat_folder/src/bp_pipeline_flat_folder/sat_certificate_checker.py#L1199-L1242) reparses the original crease document and reconciles solver faces against the resulting geometry. Its [reference interface](https://github.com/google-deepmind/origami-design/blob/6d59e2a1bed6c292202bfd3e5a32b404f6d77d9d/packages/bp_pipeline_flat_folder/src/bp_pipeline_flat_folder/sat_certificate_checker.py#L1728-L1769) expects a [per-face rank vector](https://github.com/google-deepmind/origami-design/blob/6d59e2a1bed6c292202bfd3e5a32b404f6d77d9d/packages/bp_pipeline_flat_folder/src/bp_pipeline_flat_folder/sat_certificate_checker.py#L1435-L1454) inside `faceOrders`. Passing standard FOLD triples directly would misrepresent the order. Keep this conversion confined to a research adapter. A1 can solve the interval problem without importing the constraint solver.

## External cross-check of final stacks

We expanded each A1 move into stacks of labeled panels. Turning a packet reverses its internal order and flips every panel. World M puts it underneath and V on top. The external checker reconstructed each rectangle from a fresh crease document and checked the final rank and orientation claim. We deliberately reversed all ranks without flipping orientations as a negative control.

On the interval solver the same test passed for all three policies across the 8,190 patterns with 1–12 creases. It accepted 24,570 final stacks and rejected all 24,570 corrupted versions. The two-ends optimizer contributed another 8,190 valid stacks and 8,190 rejected controls. Repeated solutions count separately by policy or solver. This is independent evidence for **final layer consistency**. Motion, move count optimality and physical feasibility remain separate questions.

To reproduce, save the following Python as `/tmp/crossing.py` and run the shell block from the Crease repository root with Node 24 and Python 3.12. Set `ORIGAMI` to the pinned origami-design checkout. No upstream source is bundled here.

```py
import sat_certificate_checker as s, sys, json
ok = bad = 0
for raw in sys.stdin:
    program = json.loads(raw)
    assert program["model"] == "crease/strip-a1/v1"
    p, moves = program["pattern"], program["moves"]
    n = len(p)+1
    stacks = {i:[i] for i in range(n)}
    ori = [0]*n
    for m in moves:
        h=m['at']
        for i in list(stacks):
            if (i<h)==m['left']:
                j=2*h-1-i
                moving=stacks.pop(i)[::-1]
                for k in moving: ori[k]^=1
                stacks[j]=moving+stacks[j] if m['sense']=='M' else stacks[j]+moving
    final,=stacks.values()
    ranks=[final.index(i) for i in range(n)]
    cp=f'1 0 0 {n} 0\n1 {n} 0 {n} 1\n1 {n} 1 0 1\n1 0 1 0 0'
    for i,c in enumerate(p,1): cp+=f'\n{2 if c=="M" else 3} {i} 0 {i} 1'
    for r in (ranks,[n-1-x for x in ranks]):
        result=s.verify_reference_sat_certificate(cp,unfolded_vertices=[[x,y] for y in [0,1] for x in range(n+1)],face_vertices=[[i,i+1,i+n+2,i+n+1] for i in range(n)],folded_state_fold={'faceOrders':[r],'faceOrientations':ori})
        if r==ranks:
            assert result.ok,(p,r,result)
            ok+=1
        else:
            assert not result.ok,(p,r,result)
            bad+=1
assert (ok, bad) == (32760, 32760)
print(ok,bad)
```

```sh
export PYTHONPATH="$ORIGAMI/packages/bp_pipeline_flat_folder/src/bp_pipeline_flat_folder"
node --experimental-strip-types --input-type=module <<'JS' | python3 -B /tmp/crossing.py
import {search} from './crease/strip/search.ts'
import {twoEnds} from './crease/strip/two-ends.ts'
import {unrestricted, largest, leftmostLargest} from './crease/strip/policies.ts'
for(let i=2;i<8192;i++){
  const pattern=i.toString(2).slice(1).replaceAll('0','M').replaceAll('1','V')
  for (const policy of [unrestricted, largest, leftmostLargest])
    console.log(JSON.stringify(search(pattern, policy).program()))
  console.log(JSON.stringify(twoEnds(pattern)))
}
JS
```
