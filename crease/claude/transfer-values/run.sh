#!/bin/sh
# Reproduces the default checks (about 1-2 minutes). Needs python3 with numpy+scipy, and a C compiler.
set -e
cd "$(dirname "$0")/src"
TMP=$(mktemp -d)
echo "== 1. k-point criterion vs brute-force LP"; python3 criterion_check.py
echo "== 2. exact r_k(eps,N): C branch-and-bound vs Python exhaustive search, and stored data"
cc -O2 -o "$TMP/rk" rk.c; python3 brute_small.py "$TMP/rk"
echo "== 3. two-cluster recursion vs exact r_3 data"; python3 twocluster.py
echo "== 4. regenerate the nine k=3 case-2 interval certificates (Theorem B) and verify independently"
for pr in "11/100 12/100" "10/100 11/100" "9/100 10/100" "8/100 9/100" "7/100 8/100" "65/1000 70/1000" "60/1000 65/1000" "55/1000 60/1000" "50/1000 55/1000"; do
  set -- $pr; python3 ub3.py --eps $1 --eps-s $2 --case2 --out "$TMP/c_$(echo $1 | tr / -).json"; done
python3 verify3.py "$TMP"/c_*.json
echo "== 5. verify all stored certificates (k=3 and k=4 upper bounds, k=4 lower bound)"
python3 verify3.py ../certs/k3_*.json; python3 verifyk.py ../certs/k4_full_*.json; python3 lbk.py ../certs/k4_lower_*.json
echo "== 6. two-piece lower bound (Theorem K) exact admissibility, k=3..6, with perturbation controls"
python3 - <<'PY'
import lbk
from fractions import Fraction as Fr
for k in (3,4,5,6):
    for eps in ('9/20','3/10','1/10','1/100'):
        for J in range(2,k):
            P=lbk.two_piece(k,eps,J); assert lbk.check(k,eps,P)[0]
            e=Fr(1,1000)
            assert not lbk.check(k,eps,[(P[0][0],P[0][1]+e),P[1]])[0] and not lbk.check(k,eps,[P[0],(P[1][0]-e,P[1][1])])[0]
        print(k,eps,'balanced two-piece admissible; d >=',lbk.moran_lower(lbk.two_piece(k,eps)))
PY
echo "== 7. negative controls"
python3 - <<'PY'
import json,subprocess,sys,tempfile,os
c=json.load(open('../certs/k3_case2_10-100_11-100.json')); c['s']='0.50'   # claim a smaller (stronger, false) exponent: must break
c2=json.load(open('../certs/k3_case2_10-100_11-100.json')); c2['rho']='3/4' # weaker hypothesis: must break
d=tempfile.mkdtemp()
for name,obj in (('tamper_s',c),('tamper_rho',c2)):
    fn=os.path.join(d,name+'.json'); json.dump(obj,open(fn,'w'))
    r=subprocess.run([sys.executable,'verify3.py',fn],capture_output=True,text=True)
    print(name,'rejected' if r.returncode!=0 else 'ACCEPTED (BAD)'); assert r.returncode!=0
r=subprocess.run([sys.executable,'ub3.py','--eps','1/10','--s','0.5513','--maxnodes','3000','--maxpts','14'],capture_output=True,text=True)
print('prover below the true value (eps=1/10, s=s2-0.002):',r.stdout.split('\n')[0][-40:]); assert r.returncode!=0
PY
echo "ALL DEFAULT CHECKS PASSED"
