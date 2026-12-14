# Beyond repetition · several independent rotations

[Claude's progression argument for Sturmian words](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/claude/ambitious.md) suggests a useful transfer. One can let several clocks run at arbitrary real rates, read a binary label from their joint position, and still meet the logarithmic stack bound. This is a class of mathematical signals. No particular application speedup is implied.

## Disjoint progressions

Set Q=min(K,R), or Q=R in the absence of a hinge limit. If the n positions partition into m finite arithmetic progressions with constant sign on each progression, then the strict turn cost satisfies

    T ≤ O(n/Q + m^(1/7) n^(6/7)).

Indeed the [uniform tiling theorem](reuse.md) applies to each length a with cost O(a/Q + a^(6/7)). Translate and dilate every hinge back to its progression. Since every real-line reflection conjugates by this map, no off-progression mark is bent. Complete resets allow the progressions to be interleaved in material coordinates. The sum of the powers is bounded by concavity. Any e arbitrary changes in the target cost at most e additional singleton turns at the end. This also covers piecewise periodic signals with m bounded by the sum of their periods.

## A fixed-dimensional class with no periodicity assumption

Take a fixed positive integer s and real vectors α,β of length s. At index i read the fractional parts of β+iα coordinatewise. Cut each circle into finitely many half-open intervals and assign a binary sign to each product cell. The grid and dimension are fixed. The label map can be any function of the cells, including a joint threshold event. No rational independence or discrepancy estimate is needed.

Let H=⌈n^(1/(s+1))⌉. Partition the unit cube into Hˢ equal boxes. Among the Hˢ+1 positions of jα modulo one for j from zero through Hˢ, two occupy the same box. Their index difference q satisfies 1≤q≤Hˢ. For each coordinate j, the step qαⱼ differs from an integer by a signed εⱼ of magnitude at most 1/H.

Along a residue class modulo q with a samples, the lifted jth coordinate therefore moves monotonically through a real interval of length ≤(a−1)/H. Each fixed boundary modulo one can be crossed at most 1+(a−1)/H times. An exact boundary hit follows the same half-open convention and a stationary coordinate causes no change. A sign transition requires at least one boundary crossing. Summing over residues and boundaries gives m=O(q+n/H)=O(n^(s/(s+1))) constant runs, each a finite arithmetic progression.

Consequently

    Ω(n/Q) ≤ T ≤ O(n/Q + n^(1−1/(7(s+1))) + e).

In particular T=Θ(n/Q) for Q ≤ n^(1/(7(s+1))) and e=O(n/Q). This gives O(n/log₂ n) turns at logarithmic stack, even after O(n/log n) arbitrary changes. Constants can depend on the dimension and grid size. This family does not include every stationary source or all zero-entropy words by this argument.

## A finite loss worth preserving

[rotation.py](rotation.py) chooses a stride minimizing the exact run count up to ⌈√n⌉ by counting disagreements with a shifted bit string. The test window is a fixed engineering choice, smaller than the proof's allowed search for s>1. It runs both the tiling and the [finite planner](plan.md) on those runs. A third option applies [capped segmentation](../capfold.py) directly to the whole word. The three approaches use the same n=100,000, K=32 and R=256. Every program is signed and independently replayed.

| Signal | Best searched stride | Runs | Tiling turns | Planner turns | Segmentation turns |
| --- | ---: | ---: | ---: | ---: | ---: |
| Mechanical word of slope √2−1 | 169 | 587 | 103,778 | 55,474 | 45,230 |
| √2 and √3 phases both below 1/2 | 41 | 3,125 | 100,000 | 93,934 | 46,174 |
| Seeded pseudorandom bits | 5 | 49,582 | 100,000 | 100,000 | 42,852 |

The first two signals use integer square roots for exact comparisons. The small-case stride tests compare 150 choices to direct enumeration. The [nine measured programs](rotation.csv) all fit the budgets. Segmentation wins all three comparisons. Breaking the word into many short runs loses setup sharing, and the first tiling program even loses to 100,000 singletons. No inference about a finite crossover follows from the asymptotic proof.
