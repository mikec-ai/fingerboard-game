"""A common random shift per level leaves a translate of the base-four law."""
from cmath import exp
from itertools import product
from math import cos, pi, prod

def character(x):
    return exp(-2j*pi*x)

digits=[sum(d*4**j for j,d in enumerate(word)) for word in product((0,2),repeat=5)]
for k in range(4):
    # Reduce mod 1 before evaluating at the two frequencies.
    def modulus(freq):
        return abs(sum(character((x*freq%1024)/1024) for x in digits)/len(digits))
    assert modulus(4**k)<1e-12
    value=modulus(2*4**k)
    expected=prod(abs(cos(4*pi/4**j)) for j in range(1,6-k))
    assert abs(value-expected)<1e-12 and value>.68
for choices in product(range(4),repeat=5):
    # Cyclic shifts on {0,2} add the parity of the shift to the two-digit set.
    for j in choices:
        assert sorted((x+j)%4 for x in (0,2))==[j%2,2+j%2]
print('Shared shifts, depth 5: 1024 choices. Modulus zero at 4^k, above 0.68 at 2*4^k for 0<=k<4.')
