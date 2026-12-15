# How long must a receiver wait to pair the digits?

15 December 2026 · Coding experiment · Provisional written result with finite checks

Recovering a prefix of $t$ fresh symbols costs **order $t^2$ observed levels** in the one-bit construction when the alphabet at level $i$ has order $i$ bits. One fixed schedule works at every depth. A crossed pair proves the lower bound even if the receiver sees each bit paired with its current symbol. The full-prefix schedule of [Sidon.tex §3](https://github.com/mikec-ai/fingerboard-game/blob/dbef5ab8643dc129ece9d1a4001cb45a4d8d728c/crease/signals/weights/Sidon.tex) needs $t^3$ levels for large $t$.

## Observation rule

Fix $h\ge2$. At stage $i\ge1$ a path chooses any of $L_i\ge2$ fresh letters. Its tag is a deterministic bit of its history through $i$. The receiver sees the multiset of $h$ **pairs** (fresh letter, tag) at each stage, with repetitions. Let $m(t)$ be the first level by which these observations determine the multiset of length-$t$ prefixes for all paths, including all continuations. Let

$$
P_t=\prod_{i\le t}L_i,\qquad W(t)=\sum_{i\le t}\lceil\log_2 L_i\rceil.
$$

For $P_{t-1}\ge3$ the best order is $\Theta_h(W(t))$. In particular this holds for all $t\ge3$. We count observed levels. A bit can read a whole prefix. The separate minimum-probe result in [Study 026, pages 2 and 8](https://github.com/mikec-ai/fingerboard-game/blob/084b26328f52ff8ccfa9f5fc6fc80dbb65e41a56/crease/unified/History.tex) charges the older letters it reads.

## Send only the missing checks

The binary adder channel outputs integer bit counts. [Gu §1.1](https://arxiv.org/pdf/1809.07364v1#page=2) gives the shared codebook formulation with multiset recovery. [Paolini, Valentini, Tralli and Chiani §III.2 and Remark 3](https://arxiv.org/pdf/2207.06495v1#page=3) use the Bar-David, Plotnik and Rom construction from a BCH parity-check matrix and discuss sharing the codebook. Here the receiver already knows the first block of that matrix. We give the argument including repeated messages and the zero field element.

Write each fresh letter in its fixed binary width. Regard the first $n$ concatenated bits as $x$ in a fixed binary basis of $\mathbb F_{2^n}$. The receiver knows the integer sum of each of those bits from the fresh-letter histograms. In later stages use one tag per bit of

$$
x^3,\ x^5,\ \ldots,\ x^{2h-1}.
$$

These $(h-1)n$ extra counts determine the multiset of $x$'s. Suppose two lists disagree and let $c_x$ be the signed difference of multiplicities. The total, all raw bit sums and all check bit sums weighted by $c_x$ vanish over the integers. Divide the coefficients by their largest common power of two. The labels with odd coefficients now form a nonempty set $D$ of size at most $2h$. Reduction modulo two gives zero sums on $D$ for the constant function and every odd power through $2h-1$. Squaring supplies every intervening positive even power. The Vandermonde matrix on $D$ with exponents $0,\ldots,|D|-1$ would annihilate the all-ones vector, a contradiction.

Reserve stage 1. Concatenate the blocks for $n=1,2,4,\ldots$. Before block $n$, exactly $1+(h-1)(n-1)\ge n$ stages have passed, so every tag uses only the past. The first $n\ge W(t)$ suffices and ends at $1+(h-1)(2n-1)\le4(h-1)W(t)$.

## A lower bound that keeps the pairing

Fix two choices $a,b$ at stage $t$ and give every path the same continuation after $t$. For each earlier prefix $y$, record the two tags at $t$ on $ya,yb$, then the differences of their tags at each subsequent level through $m=m(t)$. Equal records for $y\ne z$ would make

$$
(ya,zb)\quad\text{and}\quad(yb,za)
$$

indistinguishable. Before $t$ both lists use the same two histories. At $t$ both tags must match at their respective letters. After $t$ the common fresh letter makes equality of tag sums sufficient. For larger $h$ pad both lists identically. This proves

$$
P_{t-1}\le4\cdot3^{m-t}.
$$

Exchanging the two roles directly fails. With just two earlier prefixes the current tag can identify the prefix, recovering any number of current letters immediately. Instead fix **three** earlier prefixes. For each current letter choose two of them whose tags at that letter agree. One pair $y,z$ works for at least $L_t/3$ letters. Within this group the future tag differences on $ya,za$ must be different for every letter $a$. A tie with another letter $b$ would give the same crossing, with tags already matched at each current letter. Thus $L_t\le3\cdot3^{m-t}$ and $W(t)\le t+4+2(m-t)\log_2 3$.

If tags read only the past the factor four in the bound on $P_{t-1}$ becomes two. Both factors are sharp for $h=t=2$, $L_2=2$. Take $L_1=c\,3^k$ for $c=4$ or $2$. Label each first letter by a class and $k$ ternary digits. At stage 2 each class specifies a different pair of tags for the two possible second letters. With past-only tags use the two constant pairs. At each later stage choose the tags for those same second letters so their difference encodes one ternary digit in $\{-1,0,1\}$. A crossed pair is the only possible ambiguity and equal observations force the two labels equal by stage $2+k$.

## What this buys in the compact construction

Use $L_i=\lfloor |S_i|/2\rfloor$ and inject (fresh letter, bit) into the finite $B_h$ alphabet $S_i$ of Sidon.tex. With its primes $\log L_i=\Theta(i)$, giving $W(t)=\Theta(t^2)$. The total loss in $\log P_m$ against the unrestricted alphabet product is $O(m)$. The original smooth translations are sums of functions of individual earlier encoded letters. The path law and tags never read the translation table. These are the properties used by the cancellation and moment arguments.

For that translation rule, matched columns through $m$ imply sup-norm distance of the two sums at most $h/Q_m$. A first disagreement by $m$ gives at least $(C-h)/Q_m$ by the integer gap, cancellation of earlier terms and the tail boxes. Since $\log Q_m=\Theta(m^2)$, the worst-case precision needed to separate unequal depth-$t$ prefix multisets has order $t^4$ bits for this schedule. The lower bound applies to every one-bit schedule with this arithmetic.

In the original design, stage $t^3$ records the whole prefix for large $t$. Cross two fresh letters at $t$ between histories differing only at $t-1$. Stage $t$ reads fewer than $t-1$ letters, and every later tag before $t^3$ reads at most $t-1$. With a common fresh continuation the crossing survives through $t^3-1$. Thus that particular design costs order $t^6$ bits of precision. This comparison concerns recovery latency within two specified designs. It gives no improvement of the Fourier dimension or endpoint decay.

## Reusing the old tag budget

The old prefix classes cost order $i^{2/3}$ bits at level $i$. With $r_i=\lceil i^{2/3}\rceil$ bits available, choose $L_i=\lfloor |S_i|/2^{r_i}\rfloor$. This still gives $\log L_i=\Theta(i)$ and the same order of total entropy loss as the original. The best recovery level under this budget is $\Theta_h(t^{6/5})$ for fixed ambient dimension.

For necessity, repeat the crossing with two fixed final letters and record both full tag strings from $t$ through $m$. Then $\log_2 P_{t-1}\le 2\sum_{i=t}^m r_i=O(m^{5/3})$. For sufficiency, after each dyadic depth $u$ release the BCH checks on its $W(u)$ bits. Send available checks in order, up to $r_i$ bits per level. Through the first dyadic $u\ge t$ the jobs total $O_h(t^2)$ bits. All are available after $u$ and the slots from $u+1$ to $C' t^{6/5}$ have enough capacity for large fixed $C'$. The paired-symbol observations give the integer count for each individual tag bit.

## Disproof attempts and comparison

From the repository root run `python3 -B crease/signals/unique/tests/bridge.py` with assertions enabled. Python 3.12.14, script SHA-256 `ad54c009a6c58652703b7815c4266aa9780f39b5ce46ff0a9850fd2430666c1f`. The finite oracle adds bits as integers and independently groups actual paired columns for causal tests.

| $h$ | Binary widths | Multisets | With repeats | BCH bits at largest width | Projection bits | Singleton bits |
|---|---|---:|---:|---:|---:|---:|
| 2 | 1–8 | 43,945 | 510 | 8 | 28 | 256 |
| 3 | 1–6 | 52,704 | 5,460 | 12 | 15 | 64 |
| 4 | 1–5 | 56,606 | 18,755 | 15 | 20 | 32 |

The last three columns count extra tests for one block. The projection comparator tests all products of 2 through $\lfloor\log_2(2h)\rfloor$ distinct bits as in Study 026. The singleton count is the literal list of all full words at that width. BCH and projections both separated every tested multiset. BCH loses at $h=n=4$ with 12 tests against 10. Replacing integer tag counts by parity loses the doubled rectangle $(0,0,3,3)$ versus $(1,1,2,2)$ even with exact raw counts.

Of all 256 stage-2 tables on alphabets of sizes 4 and 2, exactly 24 identify every pair by that stage. None work with separate tag and letter counts. With sizes 2 and 5 two past-only tables work. With sizes 3 and 4 even current-dependent tags fail in all 4,096 tables. The two sharp examples at $k=2$ passed 10,440 and 41,616 pair checks respectively and both failed when the last reading was dropped. The doubling schedule recovered depth 3 by stage 8 on all 73,920 pairs for fresh sizes $3,2,\ldots,2$. The original schedule separated the four-path crossing at 27.

A separate cost check used $h=2$ and exactly $i$ fresh bits at stage $i$. With the wider tags the blocks for depths 64 and 4,096 finished at levels 157 and 23,021. This check only accounts for the queue of bits.

The next test is whether bounded probes per tag can still achieve this delay. The general delay argument and its application here are written proofs. There is no Lean verification or priority claim for them.
