"""Generate a fresh random index once or reproduce a supplied one.
Checks word statistics and a counting bound, not the cost of the sampled word.
"""
import argparse
from collections import Counter
from hashlib import sha256
from pathlib import Path
from secrets import randbits
from hard import Deck, budget, easy


def run():
    ap = argparse.ArgumentParser()
    ap.add_argument('--draw', type=Path, help='write ONE new random index to a new file')
    ap.add_argument('--index', type=Path, help='replay a saved index')
    ap.add_argument('--out', type=Path, help='export both M/V strings into this directory')
    opt = ap.parse_args()
    if opt.index and opt.draw:
        ap.error('choose one index source')
    n = 2**20
    base = easy(n)
    d = Deck(base,10)
    assert d.bits == 833516
    size = (d.bits+7)//8
    if opt.draw:
        with opt.draw.open('xb') as out:
            out.write(randbits(d.bits).to_bytes(size,'big'))
        path = opt.draw
    else:
        path = opt.index or Path(__file__).with_name('hard-sample.bin')
    raw = path.read_bytes()
    i = int.from_bytes(raw,'big')
    if len(raw)!=size or i >= 1 << d.bits:
        raise ValueError('invalid index')
    candidate = d.word(i)
    assert d.rank(candidate)==i
    assert base[:10]==candidate[:10] and base[-10:]==candidate[-10:]
    for j in range(1,12):
        def inventory(text):
            return Counter(text[p:p+j] for p in range(n-j+1))
        assert inventory(base)==inventory(candidate)
    print('All 11 inventories agree. Hamming distance', sum(a!=b for a,b in zip(base,candidate)))
    for r, k in [(0,36233), (n//16,20856)]:
        w,e,_ = budget(d,r)
        print('radius', r, 'budget', k, 'failure fraction at most 2^', e+k*w-d.bits)
    print('index', sha256(raw).hexdigest())
    for name, word in [('easy', base), ('sample', candidate)]:
        print(name, sha256(word.encode()).hexdigest())
        if opt.out:
            opt.out.mkdir(exist_ok=True, parents=True)
            (opt.out / (name+'.txt')).write_bytes(word.encode())


if __name__ == '__main__':
    run()
