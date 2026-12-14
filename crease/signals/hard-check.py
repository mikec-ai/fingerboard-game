"""Independent tests for the indexing and range reduction, with no avoidance oracle."""
from collections import Counter
from itertools import product
from math import comb
from hard import Deck, binary_rank, binary_unrank, budget, decode, easy, range_map


def hist(text, length):
    return Counter(text[i:i+length] for i in range(len(text)-length+1))


def challenge_ranks():
    total = 0
    for n in range(1, 12):
        for low in range(n+1):
            for i in range(comb(n, low)):
                w = binary_unrank(n, low, i)
                assert w.count('M') == low and binary_rank(w) == i
        for h in range(n):
            # Walk every rank in every distinct class once.
            seen = set()
            for seq in product('MV', repeat=n):
                word = ''.join(seq)
                if word in seen:
                    continue
                d = Deck(word, h)
                for j in range(d.size):
                    v = d.word(j)
                    assert v not in seen and d.rank(v) == j
                    assert v.startswith(word[:h]) and v.endswith(word[n-h:])
                    assert hist(word,h+1) == hist(v,h+1)
                    seen.add(v)
            assert len(seen) == 1 << n
            total += len(seen)
    print('Exact index round trips', total)
    d = Deck('MMMMMVVVMMVVMVV', 2)
    assert d.size == 8 and d.word(1) == 'MMMMMVVVMMVVMVV' and d.word(4) == 'MMMVVMMMMVVVMVV'
    for i in [1,2,3]:
        assert hist(d.word(1),i) == hist(d.word(4),i)
    assert hist(d.word(1),4) != hist(d.word(4),4)
    assert d.rank('MMMMMVVVMMVVMVM') is None


def encode_plan(n, phases):
    # Input world axes, segmented at resets. Choose the last straight
    # representative to exercise moving preimages as well as stationary ones.
    code = []
    for phase in phases:
        pos = list(range(n+2))
        for j, (h,left,sense) in enumerate(phase):
            x = max(i for i in range(1,n+1) if pos[i]==h and pos[i-1]!=pos[i+1])
            code.append(8*(x-1)+4*(j==0)+2*left+(sense=='V'))
            for i,z in enumerate(pos):
                if (z<h if left else z>h):
                    pos[i]=2*h-z
    return code


def challenge_map():
    a = [(8,False,'V'), (4,False,'M'), (2,False,'M'), (1,False,'M')]
    b = [(3,True,'M')]
    assert decode(15,encode_plan(15,[a,b])) == 'MMMMMVVVMMVVMVV'
    assert decode(15,encode_plan(15,[a])) != 'MMMMMVVVMMVVMVV'
    # Use a genuine complete bisection program, with and without an error.
    # At h=0 all words with this weight and final bit share one deck.
    for n in (127,255):
        axes = [(1<<j,False,'M') for j in range(n.bit_length()-1,-1,-1)]
        raw = ''.join('MV'[(i//(i & -i))%4 == 3] for i in range(1,n+1))
        code = encode_plan(n,[axes])
        assert decode(n,code) == raw
        for radius in (0,1,2):
            # Select a word whose rank is in the retained initial power of two.
            mask = 'V'*radius + 'M'*(n-radius)
            target = ''.join('M' if a == b else 'V' for a,b in zip(raw,mask))
            d = Deck(target,0)
            w,e,k = budget(d,radius)
            assert k>=len(code)
            pad = [4]*(k-len(code))
            seed = sum(v << (e+i*w) for i,v in enumerate(pad+code))
            seed += (binary_rank(mask) << radius.bit_length()) + radius
            r = d.rank(target)
            if r >= 1 << d.bits:
                # Mirror all senses so the rank is reflected in the order.
                target = target.translate(str.maketrans('MV','VM'))
                d = Deck(target,0)
                seed ^= sum(1 << (e+i*w) for i in range(k))
                r = d.rank(target)
            assert 0 < r < 1 << d.bits
            assert range_map(d,radius,seed) == r and d.word(r)==target
    # Exact image on toy circuits. The default output covers invalid encodings.
    for n,radius in ((16,0),(24,1),(26,0)):
        d = Deck(easy(n),1)
        image = {range_map(d,radius,i) for i in range(1 << (d.bits-1))}
        assert len(image) <= (1 << (d.bits-1)) and 0 in image
        print('Toy map',n,radius,d.bits,'image size',len(image))


def wide():
    print('n h B exact-k radius robust-k')
    for m in (12,14,16,18,20):
        n = 1<<m
        h = m//2
        d = Deck(easy(n),h)
        r = n//16
        exact, robust = budget(d,0)[2],budget(d,r)[2]
        print(n,h,d.bits,exact,r,robust)
        if m==20:
            assert (d.bits,exact,robust) == (833516,36239,20862)
        # Probe a rank spread across the entire index, without calling it hard.
        i = (1 << d.bits)//3
        probe = d.word(i)
        assert d.rank(probe)==i and hist(easy(n),h+1)==hist(probe,h+1)


if __name__ == '__main__':
    challenge_ranks()
    challenge_map()
    wide()
