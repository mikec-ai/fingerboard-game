"""Checks for Arity.md. Standard library Python 3.10+, assertions enabled."""
from fractions import Fraction as R
from itertools import combinations_with_replacement, product


def crosses(triple):
    # The affine functionals 32(y-x)-(z-x), 32(z-y)-(z-x)
    # must both be positive to beat the gap bound. As x=a+t and z=c+t
    # vary over a common offset t in [0,1], feasible middle positions
    # sweep ((31a+c)/32, (a+31c)/32+1). Independent offsets cannot
    # enlarge these extreme bounds. This works for repeated labels.
    a,b,c=triple
    assert a<c
    return 32*(b+1)>31*a+c and 32*b<a+31*c+32


def test_block(n):
    h=33**n
    M=33*h
    digits=[sum(d*33**j for j,d in enumerate(word))
            for word in product((0,32),repeat=n)]
    tested=0
    for cut in [0]+[M-x for x in digits if x]:
        shifted=sorted((x+cut)%M for x in digits)
        assert all(v-u>1 for u,v in zip(shifted, shifted[1:]))
        for xyz in combinations_with_replacement(shifted,3):
            if xyz[0]==xyz[-1]:
                continue
            assert not crosses(xyz), (n,cut,xyz)
            tested+=1
    return tested


def main():
    p=R(18,32)
    assert 1-R(1,4)**2/2 > R(14,15)  # cos(pi/16), since pi < 4
    assert 33**3 < 2**16 and R(11,6)**16 < 32**3
    assert 16*p**5 < 1 < 16*p**4
    w=R(1,64)
    assert (1-3*w)/2 > R(1,32)
    assert (1-w)/6+w < R(30,32)*(1-2*w)
    assert 1-R(2,32)==R(30,32)
    assert not crosses((0,0,32))   # exact threshold from 0,1,32
    assert crosses((0,0,31))       # moving the last child one left
    total=sum(test_block(n) for n in range(1,6))
    print(f'net factor for 5 samples: {16*p**5}, for 4: {16*p**4}')
    print(f'{total} nonconstant label triples checked by rotation classes')


if __name__=='__main__':
    main()
