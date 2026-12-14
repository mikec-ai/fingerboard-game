#!/bin/sh
# One-command rerun of the core checks (about 3-6 minutes).  Longer runs: see REPORT.md.
set -e
cd "$(dirname "$0")"
cc -O3 -o ida2_run ida2.c
echo "== exact search n=1..36 (IDA*, exhaustive below each optimum) =="
: > exact_quick.jsonl
for n in $(seq 1 36); do ./ida2_run $n 100 0 27 2>/dev/null >> exact_quick.jsonl; done
python3 - <<'PY'
import json
q={r['n']:r['cost'] for r in map(json.loads,open('exact_quick.jsonl'))}
print("f(1..36) =",[q[n] for n in range(1,37)])
ref=[1,2,3,4,5,6,6,7,8,9,9,10,10,11,11]
assert [q[n] for n in range(1,16)]==ref, "disagrees with the two earlier searches"
import os
if os.path.exists('exact.jsonl'):
    full={r['n']:r['cost'] for r in map(json.loads,open('exact.jsonl')) if r.get('cost')}
    assert all(full[n]==q[n] for n in q if n in full); print("long-run file exact.jsonl agrees; it reaches n =",max(full))
PY
echo "== independent replay of every optimal plan (uniform and alternating targets) =="
SRC=exact.jsonl; [ -f $SRC ] || SRC=exact_quick.jsonl
python3 convert.py < $SRC > exact.named.jsonl
python3 replay.py exact.named.jsonl
echo "== negative controls for the replay checker =="
python3 - <<'PY'
from replay import replay
def rejects(n,plan):
    try: replay(n,plan)
    except AssertionError as e: return str(e)
    return None
print(" 5 sites, fold 2 then fold at site 4 (twin of 4 about 2 is 0, not a site):", rejects(5,[[[2,'M'],[4,'M']]]))
print(" refolding a bent site:", rejects(3,[[[2,'M'],[2,'M']]]))
print(" incomplete plan:", rejects(3,[[[2,'M'],[1,'M']]]))
assert rejects(5,[[[2,'M'],[4,'M']]]) and rejects(3,[[[2,'M'],[2,'M']]]) and rejects(3,[[[2,'M'],[1,'M']]])
PY
echo "== lower-bound tables =="
python3 bounds.py 4095 | tail -12
echo "== no perfect chain T4 -> T3 (exact linear algebra, 40320 systems) =="
python3 nochain.py | tail -2
echo "== Algorithm C (cascade + teeth, proved): plans for 2^m-1, m<=12, replayed =="
python3 gen.py 4095 --nobase 1 3 7 15 31 63 127 255 511 1023 2047 4095 > ubC.jsonl
python3 convert.py < ubC.jsonl > ubC.named.jsonl; python3 replay.py ubC.named.jsonl
python3 -c "
import json
print(' n: cost ->',[(r['n'],r['cost']) for r in map(json.loads,open('ubC.jsonl'))])"
echo "== Algorithm R (block rounds; replay-verified, cost not proved in closed form) =="
python3 gen2.py 63 127 255 511 1023 2047 4095 > ubR.jsonl
python3 convert.py < ubR.jsonl > ubR.named.jsonl; python3 replay.py ubR.named.jsonl
python3 -c "
import json
print(' n: cost ->',[(r['n'],r['cost'],r['how']) for r in map(json.loads,open('ubR.jsonl'))])"
echo "ALL CORE CHECKS PASSED"
