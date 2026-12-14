# How many different futures can sparse pins create?

A unit strip starts with $N$ panels and $p$ prescribed interior marks, called pins. Other marks can be M or V. A turn bends every straight joint at one coordinate. No unfolding, thickness or layer-order constraint is modeled. A **geometry script** records original hinge numbers and moving sides. It succeeds if some choice of world senses works.

## Result

Fix any $p\ge3$. For infinitely many $N$, one strip with $p$ M pins has $\Omega_p(N^p)$ prefixes of globally shortest programs that all end at the same surviving interval, at the same depth. Each leaves exactly $p$ V pins, all at even offsets. For every ordered pair of different prefixes there is a remaining geometry script that completes the second optimally and cannot complete the first with any senses.

This matches the $O_p(N^p)$ upper bound on different nonempty continuation languages at fixed interval and depth. Each original pin is either discharged or contributes one signed position inside the surviving interval. The stationary segment still contains an original unit panel at every position. Reflected layers are aligned with this grid. Free straight joints can be assigned when they bend and old bends never reopen. Thus those $p$ records, each with at most $1+2(N-1)$ options, determine all future acceptance tests.

This rules out bounding the number of explicit states by $f(p)N^c$ with a constant $c$ for methods that preserve all optimal suffixes. Choose $p>c$ and let $N$ grow. Even pruning by pairwise inclusion of these suffix sets fails here. **One optimal script still works for the entire family of residuals.** Finding a single optimum in fixed-parameter time remains open.

## Two facts about halves

1. A turn can at most halve the current width. Thus $\lceil\log_2 N\rceil$ is a lower bound. A unit strip with $p$ pins has an elementary upper bound of $\lceil\log_2 N\rceil+\max(0,p-1)$. While at least two pins remain, turn at the leftmost pin if it is on the left half, and otherwise at the rightmost. No other pin moves. The remaining single pin can always be satisfied by choosing the sense of its turn in a sequence of nearest-midpoint folds.
2. For a power-of-two interval, exact halvings divide the interior marks into groups according to $v_2(x)$, the exponent of 2 in a positive offset $x$ measured throughout from the **initial** left end. A group of valuation $q$ bends together. In material order its assigned signs alternate, so two members with equal residue modulo $2^{q+2}$ require the same sign. Before the interval reaches width $2^{q+1}$, every midpoint $t$ is a multiple of $2^{q+1}$. A reflection to $2t-x$ preserves the valuation and negates the residue modulo $2^{q+2}$. It also negates the required sign. At width $2^{q+1}$ the group is exactly the set now at the midpoint. Different groups bend on different turns.

The second fact applies when the material is a subinterval occupying more than half the padded length. The padded midpoint is strictly inside the material. Turn the shorter material side onto the longer, and retain the corresponding half of the padding. The material again occupies more than half the new padded length. This realizes the restriction of a full halving sequence, leaving one material panel at the end. Treat missing positions as unpinned.

## One strip and many prefixes

Use one-based pin indices in this proof. Let $m\ge2p+6$ and set

$$
P=2^m,\quad F=P/64,\quad B=2^{2p-1},\quad W=12P,\quad
S_{p+1}=W,\quad S_{i-1}=2S_i-P.
$$

Take $N=S_0=(11\cdot2^{p+1}+1)P$ and $L=N-W$. Prescribe M at the $p$ original positions $x_i=N+W-2S_i$. Choose $p$ offsets independently,

$$
a_i=b_i F+2^{q_i}+u_i B,\qquad
(b_1,b_2,b_3,\ldots)=(35,41,43,\ldots),\qquad
q_i=\max(1,2i-2),\qquad 0\le u_i<F/B
$$

with integer $u_i$ and $b_i=43$ for every $i\ge3$. In particular $b_iF<a_i<(b_i+1)F$, $v_2(a_i)=q_i$, and changing a digit leaves its residue modulo $B$ fixed. Put $a_0=a_{p+1}=0$.

Perform $p+1$ left turns at $h_i=N-S_i+a_i/2$. The width after turn $i$ is $S_i-a_i/2$. Twice that width minus the previous width is $P-a_i+a_{i-1}/2>0$, so the left side is shorter. With $h_0=0$, the identities

$$
x_i-h_{i-1}=W-P-a_{i-1}/2>0,\qquad
h_i-x_i=S_i-W+a_i/2>0
$$

put the next original pin strictly inside its own flap. Turn $i$ moves it to $2h_i-x_i=L+a_i$ with sign V. These positions are distinct, beyond all remaining prefix hinges. The last turn at $L$ moves no pin. All prefixes now have the same residual interval $[L,N]$.

There are $(F/B)^p=\Theta_p(N^p)$ choices. Every prefix admits the same optimal unsigned continuation. Measured from $L$, turn the right side at $8P$, then repeatedly halve the retained interval of length $8P$. The valuations $q_i$ are distinct, so the pins can be satisfied independently. This takes $m+4$ more turns. The total $m+p+5$ equals $\lceil\log_2 N\rceil$.

## A test separating any two prefixes

Use local offsets from $L$ throughout. Let $a$ be the residual vector to reject and $c$ the one to accept. At least one of the following pair sums must differ,

$$
a_1+a_j\quad (2\le j\le p),\qquad a_2+a_3.
$$

Indeed the first two star sums minus the extra sum give $2a_1$, and then all other coordinates follow. Choose any differing pair $(i,j)$.

First halve three times, retaining the left side each time. This leaves width $3P/2=96F$ and moves none of the pins, which are below $44F$. Turn the left side at $h=(a_i+a_j)/2$. This hinge is integral. For $(1,j)$ it lies strictly between $38F$ and $40F$, moving just pin 1 in either residual. For $(2,3)$ it lies strictly between $42F$ and $43F$, moving pins 1 and 2.

The first residual puts two V pins together with opposite orientations. They cannot both be satisfied when their joint bends. In the second, pin $i$ becomes M at $y=2h-c_i$, distinct from $c_j$ by choice of the pair. Here $y\equiv c_j\bmod B$ and $(b_j-1)F<y<(b_j+2)F$.

Complete the second residual by restricting exact halvings of $[z,z+P]$, where $z=y-P/8=y-8F$. For $j=2$ the bound on $y$ gives $32F<z<35F$, and for $j\ge3$ it gives $34F<z<37F$. In either case $z<h$ and $z+P>96F$. The actual interval $[h,96F]$ fits inside and has length above $53F>P/2$. To verify signs, measure offsets from $z$.

- The new M lies at $P/8$, of valuation $m-3$.
- Pin $j$ lies at $P/8+c_j-y$. The difference $c_j-y$ is a nonzero multiple of $B$ with magnitude below $2F$. Its valuation, and hence that of the offset, is at least $2p-1$ and below $m-3$.
- Every pin $k>j$ is stationary, V, and has $q_k\ge q_j+2$. Since $v_2(z)=q_j$, all their offsets agree modulo $2^{q_j+2}$ and have valuation $q_j$. Their equal signs are compatible.
- Every stationary pin $k<j$ retains its distinct lower valuation $q_k$. In the extra pair $(2,3)$, moving pin 1 leaves it at offset $P/8+c_2-c_1$ of valuation 1, also distinct.

Thus every repeated group is compatible. The three preliminary turns, the test turn and $m$ final halvings again take exactly $m+4$ turns. Interchanging the two vectors gives the opposite separation. If a representation normalizes global midpoint ties, switching the retained half and reflecting the remaining hinges preserves feasibility for both residuals.

## Reproduction and limits

Run `node crease/slack/pins/check.mjs` with Node 24. The generator uses exact safe integers and zero-based arrays. It constructs scripts directly from the formulas. A separate checker tracks the original prescribed joints, including superposed pins, until their actual bending turns. It checks both acceptance and rejection and verifies the common unsigned witness separately. One complete trace is also replayed by inspecting every original vertex and panel at each turn.

The finite fixtures cover 173 directed separations. For $p=3,m=12$ they include all 56 ordered pairs of distinct binary vectors on a strip of 724,992 panels. For $p=4$ through $9$ they exercise every separating pair using extreme digit values. The hash in the check covers all generated separators and accepted signed traces. This is a mathematical construction with deterministic regression checks. It is independent of the deficit search, makes no timing or novelty claim and addresses ideal unit-panel folds.
