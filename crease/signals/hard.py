"""Index a large family with identical substring counts. No selector oracle here.

Usage: python3 -B hard.py [n [context [rank]]]
Context h preserves all overlapping word counts through length h+1.
Without a rank, report the finite description budget. With one, emit the
corresponding word. A chosen or random rank need not certify hardness.
"""
from collections import defaultdict
from math import comb, prod
from pathlib import Path
from runpy import run_path
import sys

easy = run_path(str(Path(__file__).with_name('hard-review.py')))['word']


def binary_rank(seq):
    """Lexicographic rank among words with fixed M/V counts."""
    left = len(seq)
    low = seq.count('M')
    ways = comb(left, low)
    rank = 0
    for c in seq:
        skip = ways * low // left
        if c == 'M':
            ways = skip
            low -= 1
        else:
            rank += skip
            ways -= skip
        left -= 1
    return rank


def binary_unrank(left, low, rank):
    ways = comb(left, low)
    if not 0 <= rank < ways:
        raise ValueError('binary rank out of range')
    seq = []
    while left:
        skip = ways * low // left
        if rank < skip:
            seq.append('M')
            ways = skip
            low -= 1
        else:
            seq.append('V')
            ways -= skip
            rank -= skip
        left -= 1
    return ''.join(seq)


class Deck:
    """Order outgoing bits independently except for the final exit at each vertex."""
    def __init__(self, base, h):
        if not 0 <= h < len(base) or set(base)-set('MV'):
            raise ValueError('expected an M/V word and 0 <= h < n')
        self.n, self.h = len(base), h
        self.start = base[:h]
        self.spec = {}
        for key, seq in sorted(self._lists(base).items()):
            lo = seq[:-1].count('M')
            self.spec[key] = (len(seq)-1, lo, seq[-1], comb(len(seq)-1, lo))
        self.size = prod(v[3] for v in self.spec.values())
        self.bits = self.size.bit_length()-1

    def _lists(self, word):
        table = defaultdict(list)
        for i in range(self.n-self.h):
            table[word[i:i+self.h]].append(word[i+self.h])
        return table

    def rank(self, word):
        if len(word) != self.n or not word.startswith(self.start) or set(word)-set('MV'):
            return None
        lists = self._lists(word)
        if lists.keys() != self.spec.keys():
            return None
        rank = 0
        for key, (length, lo, last, ways) in self.spec.items():
            seq = lists[key]
            if len(seq) != length+1 or seq[-1] != last or seq[:-1].count('M') != lo:
                return None
            rank = rank*ways + binary_rank(seq[:-1])
        return rank

    def word(self, rank):
        if not 0 <= rank < self.size:
            raise ValueError('rank out of range')
        order = {}
        for key in reversed(self.spec):
            length, lo, last, ways = self.spec[key]
            rank, part = divmod(rank, ways)
            order[key] = iter(binary_unrank(length, lo, part)+last)
        state = self.start
        out = [state]
        for _ in range(self.n-self.h):
            b = next(order[state])
            out.append(b)
            state = (state+b)[1:]
        return ''.join(out)


def budget(deck, radius=0):
    """Inputs use a material site, side, sign and reset bit for each turn.
    Error masks have separate fixed fields for weight and fixed-weight rank.
    """
    n = deck.n
    if not 0 <= radius <= n//2:
        raise ValueError('radius out of range')
    turn_bits = (n-1).bit_length()+3
    error_bits = radius.bit_length() + (comb(n, radius)-1).bit_length()
    return turn_bits, error_bits, (deck.bits-1-error_bits)//turn_bits


def decode(n, instructions):
    """A superset decoder. No guard, clearance, or effectiveness assumptions.
    Each paid turn identifies one originally straight material site at its axis.
    Retain ink between resets. Empty final sites are filled with M.
    """
    x = list(range(n+2))
    ink = ['M']*n
    for step in instructions:
        site = 1+(step >> 3)
        if site > n:
            return None
        if step & 4:
            x = list(range(n+2))
        h = x[site]
        for i in range(1, n+1):
            if x[i] == h and x[i-1] != x[i+1]:
                ink[i-1] = 'MV'[(step & 1) ^ (x[i-1] > x[i+1])]
        if step & 2:
            x = [h+abs(z-h) for z in x]
        else:
            x = [h-abs(z-h) for z in x]
    return ''.join(ink)


def range_map(deck, radius, seed):
    """Total map from B-1 bits to B bits. A missing output is a hard rank.
    Evaluates a seed in polynomial time. Finding a missing output is separate.
    """
    width, e, k = budget(deck, radius)
    if k < 0 or not 0 <= seed < 1 << (deck.bits-1):
        raise ValueError('insufficient bits or seed out of range')
    n = deck.n
    steps = [(seed >> (e+i*width)) % (1 << width) for i in range(k)]
    word = decode(n, steps)
    if word is None:
        return 0
    if radius:
        weight = seed % (1 << radius.bit_length())
        rank = (seed % (1 << e)) >> radius.bit_length()
        if weight > radius or rank >= comb(n, weight):
            return 0
        mask = binary_unrank(n, n-weight, rank)
        word = ''.join('M' if c == d else 'V' for c,d in zip(word,mask))
    y = deck.rank(word)
    return y if y is not None and y < 1 << deck.bits else 0


if __name__ == '__main__':
    n = int(sys.argv[1]) if len(sys.argv)>1 else 65536
    h = int(sys.argv[2]) if len(sys.argv)>2 else (n.bit_length()-1)//2
    d = Deck(easy(n), h)
    if len(sys.argv)>3:
        print(d.word(int(sys.argv[3])))
    else:
        print('marks', n, 'same counts through length', h+1, 'rank bits', d.bits)
        for r in [0,n//16]:
            w,e,k = budget(d,r)
            print('corrections', r, 'bits per turn', w, 'error bits', e,
                  'budget excluded at a missing rank', k if k>=0 else 'vacuous')
