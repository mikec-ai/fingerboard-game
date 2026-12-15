# A placement test that also holds parity fixed

**Provisional follow-up.** The finite arithmetic certificate is executable. The lift to arbitrary lengths and its application to the strip are hand arguments. Neither is in the Lean replay. This is a test of whether the first experiment was explained completely by parity.

At height four, **110111100 costs 6** and **111101100 costs 7**. The second word moves the internal zero two places right. They share every substring count through length three, the number of ones on odd sites and the number of ones on even sites.

Number sites from one. To attain six turns on nine sites one must partition the sites into three equally spaced triples with opposite outer signs. Each triple must use one of the three zeros at an end and have a one at its center. In the first word the triples are (1,2,3), (4,6,8), (5,7,9). In the second, none of the possible triples with a one at the center and opposite outside bits contains site 2. Seven turns suffice using (1,3,5), (4,6,8) and three singles.

## Scaling test

Repeat every bit s times. The words become

    A = 1^(2s) 0^s 1^(4s) 0^(2s)
    B = 1^(4s) 0^s 1^(2s) 0^(2s)

Moving the internal zero run by 2s preserves both parity counts. Every window through length 2s+1 has identical multiplicity. To see this, shorten the longer run of ones to length 2s in either word. Both shorten to the same word. A window of length at most 2s+1 cannot see both sides of a run of at least 2s ones. Extending either run by 2s therefore adds just 2s copies of the all-ones window at every such length. Windows crossing an adjacent boundary keep the same contents.

For A, repeat each of the three triples within the expanded blocks, using the same offset at all three sites. This costs 6s turns and attains the height lower bound.

For B, take s=12t, t any positive integer. The 108 integers in [check_parity.py](check_parity.py) give the following proposed lower bound.

| Sites | Matching windows through | A optimum | B lower bound |
| --- | --- | --- | --- |
| 108t | 24t+1 | 72t | ⌈291t/4⌉ |

The claimed additive separation is at least 3t/4 turns. In particular, it grows linearly. The relative bound is 97/96, smaller than in the first experiment, with stronger controls.

## Why the certificate should lift

Split B into 108 consecutive bins of t sites, indexed from zero. Give every site in bin i weight wᵢ from the integer table. The signs are constant within a bin. Charge each site to the **last phase that writes it**. A one-turn phase can earn at most 160. A two-turn phase earning at most two sites can earn at most 320.

For all three sites to count, the two-turn phase must write an arithmetic progression with opposite signs at the ends. This follows by reflecting the straight infinite strip at the first hinge. The second strict hinge intersects its two arms at equal distance from the first hinge. The middle site's sign is free.

If the two outside sites have zero-based coordinates it+u and jt+v, where 0 ≤ u,v < t, their midpoint belongs to bin ⌊(i+j)/2⌋ or ⌈(i+j)/2⌉. For every pair of bins with opposite signs the checker verifies wᵢ+wₖ+wⱼ ≤ 320 for **both** possible middle bins k. All weights are between 0 and 160. The height theorem precludes any third turn before reset. Earlier wrong ink cannot raise the amount earned for a site.

The 108 weights sum to 11,640. Therefore 160 times the total number of turns must be at least 11,640t. The inequality is valid under the height rule. The two-crossing rule alone would not justify it.

The table was found by linear programming followed by exact integer checking. Run `python3 -B crease/breadth/law/check_parity.py` with assertions enabled. It needs no solver. It checks all 3,888 midpoint inequalities, rejects a sum-preserving corruption, solves the two original words by exhaustive reverse search, checks window and parity counts at seven scales and replays the cheap construction. A complete formal proof should first establish the weighted three-site bound for every strict height-four phase and then discharge the finite table.
