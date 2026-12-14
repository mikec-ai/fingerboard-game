"""Compile equal-sign runs on a common stride. No external Python packages.
Run python3 -B crease/signals/aperiodic.py from a Crease research checkout.
The replay step requires Node 24+ and the adjoining Study 015 sources.
"""
from itertools import product
from math import isqrt
from pathlib import Path
import json
import subprocess

from check_crease import corr


def words(n):
    # Fixed points M -> MV, V -> M and M -> MV, V -> VM respectively.
    a, b = 'M', 'MV'
    while len(b) < n:
        a, b = b, b+a
    tm = ''.join('MV'[i.bit_count() % 2] for i in range(n))
    return {'Fibonacci': b[:n], 'Thue-Morse': tm,
            'MMVV': ('MMVV' * ((n+3)//4))[:n], 'uniform': 'M'*n}


def stride_counts(w):
    """Position i is a new run iff i < q or x[i-q] differs from x[i]."""
    n = len(w)
    bits = int(w.translate(str.maketrans('MV', '01')), 2)
    mask = (1 << n)-1
    for q in range(1, n+1):
        mask >>= 1
        yield q + ((bits ^ (bits >> q)) & mask).bit_count(), q


def runs(w, q):
    for j in range(q):
        start = j
        for i in range(j+q, len(w), q):
            if w[i] != w[start]:
                yield [start+1, (i-start)//q, w[start]]
                start = i
        yield [start+1, 1+(len(w)-1-start)//q, w[start]]


def near_rotation(n):
    # Nearest integer to j * (3-sqrt(5))/2. Test the half-integer
    # threshold exactly by flooring j sqrt(5) before integer division.
    # If j sqrt(5) = k + f, 0<f<1, then floor((3j+1-k-f)/2)
    # is (3j-k)//2.
    def nearest(j):
        return (3*j - isqrt(5*j*j)) // 2
    # Record every improvement on the previous nearest-integer distance.
    # Compare |A - B sqrt(5)| via exact signs of linear forms.
    def sign(a, b):
        return (a - isqrt(5*b*b) - 1 >= 0 if b > 0 else a + isqrt(5*b*b) >= 0)
    p = q = 1
    for j in range(1, isqrt(n)+1):
        a = 3*j-2*nearest(j)
        b = j
        if not sign(a,b):
            a, b = -a, -b
        if j == 1 or sign(p-a,q-b):
            p, q = a, b
    return abs(q)


def mechanical(n):
    def floor(j):
        return (3*j - isqrt(5*j*j) - 1)//2
    return ''.join('MV'[floor(j+1)-floor(j)] for j in range(1,n+1))


# Reuse Packet for finite witnesses only. Its practical costs do not
# establish the hand bound, which invokes the Study 015 Chunks theorem.
REPLAY = r"""
import {packet} from '../transfer/packet.mjs'
import {auditTips} from '../transfer/tips.mjs'
import {readFileSync} from 'node:fs'
import assert from 'node:assert/strict'
const cases=JSON.parse(readFileSync(0,'utf8'))
const cache=new Map()
const costs=cases.map(([word,q,rows])=>{
  const plan=[]
  for(const [start,n,first] of rows){
    const key=n+first
    if(!cache.has(key)) cache.set(key,packet(n,{first,pleat:false}))
    for(const phase of cache.get(key))
      plan.push(phase.map(t=>({...t,h:start+q*(t.h-1)})))
  }
  const audit=auditTips(word.length,plan,{strict:true,visibility:'whole'})
  assert.equal(audit.word,word)
  assert.equal(audit.contacts,0)
  assert.ok(audit.cost<=word.length)
  return audit.cost
})
console.log(JSON.stringify(costs))
"""


def main():
    for n in range(1,10):
        for chars in product('MV',repeat=n):
            w = ''.join(chars)
            c = (*corr(w),0)
            for m,q in stride_counts(w):
                assert 2*m == n+q-c[q]
                assert len(list(runs(w,q))) == m
    assert list(stride_counts('MVVVMMVMM')) == list(stride_counts('MVVMVVVMM'))
    cases, labels = [], []
    sizes = [*range(1,65), 127, 128, 129, 512, 1000, 4096, 16384, 65536]
    for n in sizes:
        for name,w in words(n).items():
            m, q = min(stride_counts(w))
            if name == 'Fibonacci':
                assert w == mechanical(n)
                d = near_rotation(n)
                assert 1 <= d <= isqrt(n)
                assert m <= len(list(runs(w,d))) <= 5*isqrt(n)+2
                assert m * (2+isqrt(8*n)) >= n
            if name == 'Thue-Morse':
                assert 5*m >= n
            for stride in sorted({q,1,near_rotation(n)}):
                rows = list(runs(w,stride))
                if stride == q:
                    assert len(rows) == m
                labels.append((n,name,stride,len(rows),q,near_rotation(n)))
                cases.append((w,stride,rows))
    r = subprocess.run(['node', '--input-type=module', '-e', REPLAY],
                       input=json.dumps(cases), text=True, check=True,
                       cwd=Path(__file__).resolve().parent, stdout=subprocess.PIPE)
    prices = json.loads(r.stdout)
    assert len(prices)==len(labels)
    print('n word stride runs turns min_run_stride rotation_stride')
    for label,cost in zip(labels,prices):
        n,name,stride,m,q,d = label
        if n >= 512:
            print(n,name,stride,m,cost,q,d)
    print(f'{len(prices)} strict plans replayed, {len(sizes)} lengths')


if __name__ == '__main__':
    main()
