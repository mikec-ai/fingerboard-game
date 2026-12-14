"""A strict polylogarithmic plan with all short factors distinct.
Run python3 -B crease/signals/hard-review.py with Node 24.2+ available.
"""
from math import comb, isqrt
from pathlib import Path
import json
import subprocess
import sys


def layout(n):
    """Return prime fields and an upper bound on the widest residue."""
    product = 1
    fields = []
    p = 1
    while True:
        p += 1
        if any(p % d == 0 for d in range(2, isqrt(p)+1)):
            continue
        product *= p
        r = (p-1).bit_length()
        fields.append((p, r))
        width = r+5 + sum(k+2 for _, k in fields)
        if width * product >= n:
            return fields, r, width


def carrier(count):
    """Material signs on greedy chunks, every world sense M."""
    while count:
        side = 1 << ((count+1).bit_length()-1)
        for i in range(1, side):
            # The bit just above the lowest set bit counts reflections mod 2.
            yield (i // (i & -i)) % 4 == 3
        count -= side-1


def word(n):
    """Direct M/V text, independent of the Node motion simulators."""
    if n < 1:
        raise ValueError('expected positive length')
    fields, r, width = layout(n)
    rows, tail = divmod(n, width)
    result = [''] * (rows+bool(tail))
    flip = str.maketrans('MV', 'VM')
    for p,k in [(1,0), *fields]:
        for residue in range(min(p, len(result))):
            code = ('M'+'V'*(r+3)+'M' if p == 1 else
                    'MV'+format(residue, f'0{k}b').translate(str.maketrans('01','MV')))
            slots = range(residue, rows, p)
            inverse = code.translate(flip)
            for x, reverse in zip(slots, carrier(len(slots))):
                result[x] += inverse if reverse else code
            if tail and rows % p == residue:
                result[rows] += code
    return ''.join(result)[:n]


def verify(word, fields, r, width):
    """Decode each pilot, residue and row directly from final ink."""
    n = len(word)
    marker = 'M' + 'V' * (r+3) + 'M'
    flip = str.maketrans('MV', 'VM')
    for x, start in enumerate(range(0, n, width)):
        row = word[start:start+width]
        prefix = row[:r+5]
        assert prefix == marker[:len(prefix)] or prefix.translate(flip) == marker[:len(prefix)]
        col = r+5
        for p, k in fields:
            field = row[col:col+k+2]
            if not field:
                break
            if field[0] == 'V':
                field = field.translate(flip)
            expected = 'MV' + format(x % p, '0%db' % k).translate(str.maketrans('01', 'MV'))
            assert field == expected[:len(field)]
            col += k+2
    # Every window, including the clipped last row.
    length = width+r+5
    seen, window = set(), 0
    for i, c in enumerate(word):
        window = (2 * window + (c == 'V')) % (1 << length)
        if i + 1 >= length:
            seen.add(window)
    assert len(seen) == max(0, n-length+1)
    return length, len(seen)


AUDIT = """
import {auditTips} from '../transfer/tips.mjs'
import {reconstruct} from './batches-audit.mjs'
import {readFileSync} from 'node:fs'
import assert from 'node:assert/strict'
for (const [n,fields,r,w] of JSON.parse(readFileSync(0,'utf8'))) {
  const ps = []
  const rows = Math.floor(n/w)
  let col = 0
  function batch(period,size,code) {
    for (let y=0;y<period && y<=rows;y++) {
      const bits = code(y)
      for (let i=0;i<size;i++) {
        let a = y*w+col+i+1
        const stride = period*w
        let remain = Math.max(0,Math.ceil((rows-y)/period))
        while (remain>0) {
          let width=2
          while (2*width-1<=remain) width*=2
          const phase=[]
          for (let h=width/2; h>=1; h/=2) {
            phase.push({h:a+(h-1)*stride,left:false,sense:bits[i]})
          }
          ps.push(phase)
          a+=(width-1)*stride
          remain-=width-1
        }
        if (a<=n) ps.push([{h:a,left:false,sense:bits[i]}])
      }
    }
    col+=size
  }
  batch(1,r+5,()=> 'M'+'V'.repeat(r+3)+'M')
  for (const [p,k] of fields) {
    batch(p,k+2,y=>'MV'+y.toString(2).padStart(k,'0').replaceAll('0','M').replaceAll('1','V'))
  }
  assert.equal(col,w)
  const a=reconstruct(n,ps)
  const b=auditTips(n,ps,{strict:true,visibility:'swing'})
  assert.equal(a.word,b.word)
  assert(!a.word.includes('?'))
  assert.equal(b.cost,a.cost)
  assert.equal(b.contacts,0)
  assert.equal(a.crossings,n)
  assert.equal(b.crossings,n)
  console.log(a.cost,a.word)
}
"""


def check_last_exits():
    """Exhaustive fibers by original text, without an Euler trail generator."""
    from hard import Deck
    examples = groups = ranked = 0
    for n in range(1,16):
        for h in sorted(set(range(n.bit_length())) | {n-1}):
            fibers = {}
            for i in range(1 << n):
                w = format(i, f'0{n}b')
                end = w[n-h:]
                labels = {}
                for j in range(h,n):
                    v = w[j-h:j]
                    labels[v] = labels.get(v, '') + w[j]
                # Ordered record of each vertex, free counts and fixed exit.
                # The planner fixes even the terminal vertex's final exit.
                signature = []
                ways = 1
                for v,out in sorted(labels.items()):
                    free, last = out[:-1], out[-1]
                    ones = free.count('1')
                    signature.append((v,len(free),ones,last))
                    ways *= comb(len(free), ones)
                if n <= 12:
                    # Compare to the actual rank implementation only after
                    # independent reconstruction of the class and size.
                    text = w.translate(str.maketrans('01','MV'))
                    family = Deck(text,h)
                    assert family.size == ways
                    assert family.word(family.rank(text)) == text
                    ranked += 1
                key = (w[:h], end, tuple(signature))
                fibers[key] = fibers.get(key, ways)-1
            assert all(count == 0 for count in fibers.values())
            groups += len(fibers)
            examples += 1 << n
    print('Exact last-exit counts:', examples, 'word/context tests,', groups, 'fibers,', ranked, 'ranking checks.')


def main():
    if len(sys.argv) == 3 and sys.argv[1] == '--word':
        print(word(int(sys.argv[2])))
        return
    sizes = [*range(1,65), 123, 1000, 4095, 65536, 1048576]
    data = [[n, *layout(n)] for n in sizes]
    rows = subprocess.check_output(['node', '--input-type=module', '-e', AUDIT],
                                    cwd=Path(__file__).resolve().parent,
                                    input=json.dumps(data), text=True).splitlines()
    assert len(rows) == len(sizes)
    print('n width factor-length distinct-factors turns')
    for (n, fields, r, width), row in zip(data, rows):
        turns, replay = row.split()
        assert len(replay) == n and word(n) == replay
        length, count = verify(replay, fields, r, width)
        if n >= 64:
            print(n, width, length, count, turns)
    assert count > 1+2*length*int(turns)
    print('Checked', len(rows), 'plans under two strict replays, one write per site.')
    check_last_exits()
    # Compare the lead's same-deck example to the older vertex optimizer.
    from check_crease import optimum
    from hard import Deck
    a, b = 'MMMMMVVVMMVVMVV', 'MMMVVMMMMVVVMVV'
    d = Deck(a, 2)
    assert (d.size,d.rank(a),d.rank(b)) == (8,1,4)
    assert [optimum(w, True) for w in (a,b)] == [5,9]
    print('Verified ranks 1 and 4 by backward vertex optimization: 5 and 9 turns.')


if __name__ == '__main__':
    main()
