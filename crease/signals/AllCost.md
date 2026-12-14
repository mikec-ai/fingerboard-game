# What the Lean cost proof establishes

[AllCost.lean](AllCost.lean) gives a finite bound for the **original dyadic method** in [all-words.tex](all-words.tex). For a successful numeric plan of `t` turns on `n` sites, theorem `AllCost.coefficient` proves

$$
1000 k L t \le (1789 k+17734)n .
$$

Take $L=\lfloor\log_2 n\rfloor\ge100$, $s=\lfloor\log_2 L\rfloor+1$, $k=\lfloor\sqrt{s}\rfloor$, $P=L-\lfloor L/k\rfloor$ and $e=\lfloor\log_2 P\rfloor$. Use the least depth $b$ with $L^2 2^b\le3^b$. The parameter hypotheses also permit some other choices. For the displayed choices $k\to\infty$ and $L/\log_2 n\to1$, so this finite estimate implies an asymptotic upper coefficient of **1.789** provided the construction succeeds for all sufficiently large inputs. The correction term $17.734/k$ is large. The threshold $L\ge100$ belongs to the accounting proof alone.

## Reproduce

From this directory, run

```sh
lean +leanprover/lean4:v4.19.0 AllCost.lean
lean +leanprover/lean4:v4.19.0 AllCostMass.lean
```

Both files import only Std. To inspect dependencies, append `#print axioms AllCost.coefficient` and `#print axioms AllCostMass.no_drop` to temporary copies of their respective sources and recheck them. In Lean 4.19.0 the first uses `propext`, `Classical.choice`, `Quot.sound`. The second uses `propext`, `Quot.sound`. The table theorem `grid` uses no axioms. It runs `decide +kernel`. Replacing `178900*256` by `175000*256` in a scratch copy caused the checker to reject the table. This negative control tests the certificate, without establishing a lower bound.

## The price of a batch

A lane has $N$ post-clipping sites and starts with at most $N/2$ active minority requests. A batch removes $r2^d$ requests from a current count $x$ at price $d+1+r$. The relation `Batches` requires $d\le e$, $d\le s$, $r\ge s^2$ and

$$
x^{2^{d+1}}2^P\le N^{2^{d+1}}.
$$

The manuscript chooses maximal feasible depth. For the price upper bound the failure or equality of the next depth already suffices.

For $i\ge1$, let $c_i$ be the largest integer $z\le N$ with $z^{2^i}2^P\le N^{2^i}$. Instead of a real integral, use the integer potential

$$
V_e(x)=x+\sum_{i=1}^e 2^{e-i}\min(x,c_i).
$$

The next-depth inequality holds at every deeper power. Each term for $i>d$ drops by its weight times the number removed. Together with the base price, the drop is at least $2^e r$. Theorem `amortize` includes setup turns and preserves a nonnegative residual potential.

To bound the starting potential, group $P/2^e$ into 256 bins from 1 to 2. In bin $q=\lfloor 256P/2^e\rfloor$ use $t/10000$ with $t^{256}2^q\ge10000^{256}$. This bounds $c_e/N$ from above. Squaring bounds each successive ratio $c_{e-i}/N$. Round up the first four contributions at scale 100000 and bound the remaining geometric tail by twice its first term. The table checks every bin, including the bin's upper multiplier $(q+1)/256$, entirely by integer inequalities. It proves $1000P V_e(x)\le1789\cdot2^e N$ for any initial minority count.

## What the plan counts

`Plan` tracks the exact lane sizes $\lfloor(n+4)/6\rfloor,\lfloor(n+1)/6\rfloor$ and recurses on $\lfloor n/3\rfloor,\lfloor(n+2)/3\rfloor$. Each `Lane` permits at most one clipped site and charges the binary majority initialization, at most $4\lceil N/L^4\rceil+2$ edge corrections, the batches, and at most $N/L^2$ residual singletons. All terminal sites pay individually. Before simplifying constants, `global_cost` gives

$$
t\le\left(\frac{1.789}{P}\frac{s^2+s+1}{s^2}+\frac{6}{L^2}\right)n
+2^b\bigl(2((L+1)(L+2)+7)+1\bigr).
$$

This is cost bookkeeping. The relation has no target-word argument. In particular a plan with zero minority requests requires no batch at all. A proof that every target has a correct realization with these costs must still supply the counts, selection and signs of actual turns. A failed search with too many residual singletons lies outside the bound.

## Conditional mass bound

[AllCostMass.lean](AllCostMass.lean) separately checks the arithmetic of the first-drop argument for *every finite prefix*. In a width $M$ with $m$ bases use an integer certificate $M^s\le m^s2^a$. Each tick of $a$ represents $1/s$ bits. With $d$ remaining pairings and $B,K$ upper bounds for $\log_2(4C),\log_2(19s)$, define

$$
U=s((2^d-1)(a+8)+dBs)+K2^d(a+8).
$$

The `Prefix` relation assumes the local inequalities for a new width $w$ with $v$ survivors. A concentration spends at most $Ks$ ticks of log count and lowers $a$ by at least $s^2$. A pairing assumes $m^2\le2^BMv$ and a density certificate with new exponent $2a+8$. Lean derives a pairing count loss of at most $a+Bs$ ticks. The budget $U$ pays for all such losses multiplied by $s$. For any prefix ending with $p$ survivors, `no_drop` proves $T<p$ if $T^{s^2}2^U<m^{s^2}$.

The following connections are **written arguments**. In the manuscript's large-width regime $C/M,w/M\le1/s$ and $s\ge2$. The pairing density loss factor is at most $(1+1/s)^2/(1-1/s)\le(1+1/s)^4$. Its $s$-th power is below $2^8$. The pairing count follows from $M+w\le2M$ and $1-1/s\ge1/2$. Concentration improves density by at least $C/(38s)\ge2^s$ for sufficiently large $s$, giving the asserted drop. If $a$ initially rounds up $s\log_2(M/m)$ and $2^d\log_2(M/m)\le P$, then $2^d(a+8)\le sP+9\cdot2^d$. Taking $B=O(s)$ and $K=O(\log s)$, the budget in bits is at most $P+O(L/s+s^2+L\log(s)/s)$. With the draft's initial mass this leaves room for its threshold $T$.

## Outstanding proof obligations

The local search inequalities, their asymptotic room, formation of a separated cube with enough offsets, and the bridge from those offsets to successful lanes still require proof in Lean. [AllPacket.lean](AllPacket.lean) checks local geometry separately. Neither cost file proves clipping safety, reflection, preservation of completed signs under embedding or correspondence with the compiler. The later mixed-color construction in [referee.md](referee.md) has a different price argument and no certificate here.
