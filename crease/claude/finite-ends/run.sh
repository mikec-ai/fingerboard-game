#!/bin/sh
# One-command rerun (about one minute).  sh run.sh          everything below
#                                         sh run.sh --long   also model B exact optima for n = 12..15 (several minutes)
# Outputs go to out/.  Everything is deterministic.
set -eu
cd "$(dirname "$0")"
mkdir -p out
cc -O2 -o exact exact.c
echo "== exact optima, all layers, complete unfolds: infinite line (A) n=1..15, finite strip (B) n=1..11"
./exact A 1 15 > out/exact-A.jsonl
./exact B 1 11 > out/exact-B.jsonl
if [ "${1:-}" = "--long" ]; then ./exact B 12 15 > out/exact-B-long.jsonl; fi
python3 -c "
import json,glob
for f in sorted(glob.glob('out/exact-*.jsonl')):
    rows=[json.loads(l) for l in open(f)]
    print('  ',f,'n=%d..%d'%(rows[0]['n'],rows[-1]['n']),'optima',[r['optimum'] for r in rows],'all inequality checks hold:',all(r['perTurnImbalanceAtMost1'] and r['turnCapacity'] and r['desiredPerTurnAndPhase'] and r['correctMinusWrongAtMostTurns'] and r['dropInequalitiesHold'] for r in rows),'max correct-wrong in a phase',max(r['maxCorrectMinusWrong'] for r in rows))
"
echo "== the paper's Lemma 1 and Theorem 1, replayed literally (paper.mjs)"
node paper.mjs 9 > out/paper.jsonl
python3 - <<'PY'
import json
for l in open('out/paper.jsonl'):
    if not l.startswith('{'): continue
    o=json.loads(l)
    if 'lemma' in o:
        print('   Lemma 1  model %s  %-12s legal for %2d of 64 n; all creases folded within the bound for %2d; first failure: %s' % (o['model'],o['variant'],len(o['legalFor'].split(',')) if o['legalFor'] else 0,o['allBentWithinBound'], (('n=%d: %s' % (o['firstFailure']['n'], o['firstFailure'].get('why','legal but not all folded'))) if o['firstFailure'] else 'none')))
    else:
        f=o['failure']
        print('   Thm 1  k=%d  %s  %-6s %-10s  %s' % (o['k'],o['model'],o['reading'],o['order'], ('ILLEGAL in %s (%s), fold %d at hinge %d would crease material point %s' % (f['phase'],f['what'],f['foldNumber'],f['hinge'],f['nonSitesAtHinge'])) if not o['legal'] else ('legal; folds %d (paper formula %d); wrong after each phase %s; leftover singles %d' % (o['totalFolds'],o['paperFormula'],[int(p.split('wrong after ')[1].split(',')[0]) for p in o['phases']],o['finalSingles']))))
PY
echo "== the pile of Step 1: can positions 2..6 be creased alike with 1 and 7 untouched, without unfolding? (pile7.mjs)"
node pile7.mjs | tee out/pile7.jsonl | python3 -c "
import sys,json
for l in sys.stdin:
    o=json.loads(l); print('   %-32s %-52s %s (states %d)'%(o['pile'],o['rule'],'POSSIBLE' if o['sites2to6MountainWith1and7Untouched'] else 'impossible',o['statesSearched']))"
echo "== Lemma 1 as a statement: least number of folds that creases all n sites in one phase (bendall.mjs)"
node bendall.mjs 10 | tee out/bendall.jsonl | python3 -c "
import sys,json
for l in sys.stdin:
    o=json.loads(l); print('   n=%2d bound %d   A %s  B %s  C %s  C-finite %s'%(o['n'],o['lemma1Bound'],o['A'],o['B'],o['C'],o['Cfinite']))"
echo "== model A algorithms replayed by the independent checker (algoA.mjs), k = 3..15"
node algoA.mjs 15 | tee out/algoA.jsonl | python3 -c "
import sys,json
for l in sys.stdin:
    o=json.loads(l); print('   %-7s k=%2d n=%5d legal=%s allMountain=%s folds=%4d  lower bound %3d  folds/k^2=%.3f folds/k^3=%.3f  singles=%d'%(o['unfold'],o['k'],o['n'],o['legal'],o['allMountain'],o['folds'],o['lowerBound'],o['ratioToLgSq'],o['ratioToLgCubed'],o['staleSingles']))"
echo "== reverse-unfold on the infinite line: exhaustive optima and pairing check (revopt.mjs)"
node revopt.mjs 13 | tee out/revopt.jsonl | python3 -c "
import sys,json
rows=[json.loads(l) for l in sys.stdin]
print('   optima n=1..13',[r['optimum'] for r in rows],'= all-unfold optima:',all(r['optimum']==r['optimumAllUnfold'] for r in rows),' max correct-wrong',max(r['maxCorrectMinusWrong'] for r in rows),' written <= 2^k-1:',all(r['writtenAtMost2kMinus1'] for r in rows))"
echo "== model C (some-layers), complete unfolds: exhaustive optima and pairing (copt.mjs)"
node copt.mjs rays 9 > out/copt-rays.jsonl
node copt.mjs finite 8 > out/copt-finite.jsonl
python3 -c "
import json
for f in ['out/copt-rays.jsonl','out/copt-finite.jsonl']:
    rows=[json.loads(l) for l in open(f)]
    print('  ',rows[0]['ends'],'optima',[r['optimum'] for r in rows],'model A optima',[r['optimumA'] for r in rows],'max correct-wrong in a phase',[r['maxCorrectMinusWrong'] for r in rows])
"
echo "== referee of the finite-end extension: abstract optimum and every step of the excess argument (referee.py)"
python3 referee.py 4095 | tee out/referee.txt | sed 's/^/   /'
echo "== Lean"
sh lean/rebuild.sh | tee out/lean.txt | tail -22
