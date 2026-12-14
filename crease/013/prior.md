---
type: Project Plan
title: 'Study 013 · Some-layer alternation, model check and prior art'
generated:
  by: openai/codex
  at: '2026-12-14T04:08:27.886Z'
superbee_updated_by: openai/codex
---
# Some-layer folds, fixed signs and the publication search

[Protocol](../study-013.md) · [Study 012 scope](../012/frontier.md) · [Arithmetic correction for finite ends](../012/reset-audit.md) · [Separate review of all layers](../claude/reset-review.md)

## A further candidate lower bound for some layers

The argument below is a hand proof under the simple-fold definition in the cited papers. It goes beyond the all-layer proof. The strongest reason for independent review is the transfer from the physical rule to the combinatorial hypotheses.

**Sources checked directly.** [Cardinal et al. §1, pp. 2–3](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=2) use the Arkin simple-fold model. Their all-unfold operation returns all the way to flat, preserving the last sign at each previously written mark. Their some-layers operation picks k successive layers directly below the crease point. They explicitly describe reversal on every other layer. [Arkin et al. §2, p. 6, below Fig. 5](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=6) define a simple fold as adding creases, specifically “newly creases the piece of paper at ℓ points”. Color the local left part blue and the right red at every new crease. Propagate. A conflict invalidates the move. Rotate the blue portion rigidly by 180° while red remains rigid. Self-intersection also invalidates the move.

**Alternation in material order.** Sort the newly bent sites along the original strip. At each, the incident facets go from one color to the opposite color. Between successive new sites the material belongs to one rigid color, even across older bends. Thus the transitions alternate blue-to-red, red-to-blue, and so on. In an oriented traversal of the original strip the signed change of tangent at a newly bent joint is the outgoing facet's rotation angle minus the incoming facet's. Those differences alternate between θ and −θ because the same directed half-turn θ acts on every blue facet. Hence the *new material signs* alternate. This does not require the material order to agree with stack order. Allowing a freely chosen subset of transverse crossings without this propagation rule would be a different model.

**Persistence and capacity.** The two facets at any earlier bend belong to the same rigid color on each later turn until unfolding. Otherwise the bend would be a boundary of the two portions and would have to be a *new* crease. Reopening an already folded joint counts as unfolding and invokes the all-unfold rule. “Possibly many times” in Cardinal et al. concerns repeated writes after resetting. An old mark therefore keeps its sign within the phase. At any single turn all selected sites have one world coordinate h. At any world coordinate t after the move, all points came from t or 2h−t immediately before, even when only part of a stack moves. The multiplicity bound doubles from an initial one, hence turn i writes at most 2^(i−1) marks. Integer reflections also preserve parity. Every site written on a turn requests the same direction for uniform or pleat targets. All these claims hold with finite ends too, when every writable interior site belongs to the target. One may count just one entire prescribed parity class, as each turn either misses it or writes only that class.

**Counting.** In a k-turn phase, call the numbers of successful and unsuccessful writes A and B among the selected classes. Each turn has imbalance at most one. The first turn writes at most one correct sign and turn i≥2 writes at most 2^(i−2) correct signs. Thus |A−B|≤k and A≤2^(k−1). When the number of unsatisfied marks changes from L to M, the positive net reduction d=L−M is at most A and all B unsuccessful writes remain wrong. Therefore d≤M+k and d≤2^(k−1). These are the only inputs needed by the [finite-end correction](../012/reset-audit.md). Subject to that separate arithmetic proof, the same Φ(n)−4 strict lower bound follows, giving at least m(m+1)/2−3 for 2^m−1 uniform marks or pleats. There is no reason to import the stronger all-layer d≤M+1 step into this argument.

**Short alternative for the order alone.** For total cost C≥1 shift every error count by C−1. In shifted coordinates d≤M′+1 follows immediately from k≤C. The capacity inequality remains unchanged. The [ordinary potential](../012/potential.md) now gives C≥Φ(n+C−1)−Φ(C−1). If C≥log² n there is nothing more to prove for the order. Otherwise the correction is O((log log n)²). This yields C≥(1/2−o(1))log² n under all-unfold even with some-layer operations. It does not need the sharper additive-constant argument. This is a model deduction from the two papers, not a result attributed to their authors.

**Scope.** No partial rewind, general unfolding, added sacrificial marks outside the target, noninteger creases or separate rotations of disconnected components. The [journal text](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=4) states the O(log² n) upper bound in Theorem 1. Its proof specializes to n=2^k−1, and its displayed sum over i=1,…,k−2 appears to omit Step 0. Cite the stated order. This check does not certify the construction, constant, or extension to arbitrary lengths. Theorem 2 and Corollary 1 state Ω(log² n / log log n) for some-layers all-unfold. Their question about arbitrary words near Theorem 4 has different hypotheses.

## Falsification on a relaxed system

From flat finite material, try every nonempty subset of straight crossings at each hinge. Assign the facets between consecutive selected sites one color and reject conflicts. Explore both moving colors and both world senses. Ignore stack visibility and collisions, giving a superset of allowed moves. There are no resets inside one phase. At each depth deduplicate states by projected positions and two signed-write masks. Check tangencies, sign alternation, parity, capacity and accumulated imbalance. The last column below counts signed masks with neither geometry nor depth. A failure of imbalance ≤1 in this relaxation is not a witness of physical feasibility.

Python 3, no dependencies. With n=8 the search visits 480,733 distinct depth-state pairs, considers 1,141,456 compatible selections and rejects 26,800 conflicts. Every checked inequality above held for n=1 through 8. These results test the combinatorial implication and do not settle the modeling question.

| n | Conflicting | Compatible | Depth-state pairs | Imbalance above 1 | Signed masks |
|---|---|---|---|---|---|
| 1 | 0 | 1 | 5 | 0 | 3 |
| 2 | 0 | 10 | 29 | 10 | 9 |
| 3 | 0 | 91 | 169 | 50 | 27 |
| 4 | 0 | 740 | 933 | 402 | 81 |
| 5 | 20 | 5,433 | 4,861 | 2,136 | 243 |
| 6 | 232 | 35,478 | 23,625 | 11,336 | 729 |
| 7 | 3,256 | 209,691 | 109,085 | 55,024 | 2,187 |
| 8 | 26,800 | 1,141,456 | 480,733 | 254,838 | 6,561 |

~~~python
from itertools import combinations
from math import inf
def phase(n):
    seen={}; steps={(tuple(range(n+2)),0,0)}; k=0
    bad=good=0; proofs=0; fail=0
    while steps:
        todo=set()
        for x,A,B in steps:
            assert A&B==0
            assert all((x[i+1]==x[i-1])==bool((A|B)>>i&1) for i in range(1,n+1))
            key=(A,B)
            seen.setdefault(key,k)
            for h in set(x[1:-1]):
                J=[i for i in range(1,n+1) if x[i]==h and x[i-1]!=x[i+1]]
                for l in range(1,len(J)+1):
                    for I in combinations(J,l):
                        # For each selected new crease mark the neighboring edges.
                        # Propagate the colors across all unselected joints.
                        color={};pos=0; ok=True
                        for e in range(n+1):
                            if e in I: pos+=1
                            for edge in [e,e+1]:
                                if edge in I:
                                    q=(x[2*e+1-edge]<h)
                                    if color.setdefault(pos,q)!=q:ok=False
                        if not ok:
                            bad+=1;continue
                        good+=1
                        assert l<=2**k and len({i%2 for i in I})==1
                        signs=[x[i+1]>h for i in I]
                        assert all(u!=v for u,v in zip(signs,signs[1:]))
                        U=sum(1<<i for i,s in zip(I,signs) if s)
                        V=sum(1<<i for i,s in zip(I,signs) if not s)
                        assert not ((U|V)&(A|B))
                        for moving in (True,False):
                            y=tuple((2*h-a if color[sum(j<i for j in I)]==moving else a) for i,a in enumerate(x))
                            for p,q in [(U,V),(V,U)]:todo.add((y,A|p,B|q))
            a=A.bit_count();b=B.bit_count()
            assert abs(a-b)<=k and max(a,b)<=2**max(0,k-1)
            proofs+=1
            fail+=abs(a-b)>1
        steps=todo;k+=1
    print(n,bad,good,proofs,fail,len(seen))
for n in range(1,9):phase(n)
~~~

## Additional prior-art search on 14 December 2026

No matching later lower bound surfaced. The previous [citation screen](../012/frontier.md) already lists the main forward-citation databases. This follow-up focused on the unresolved Kyoto item, Japanese-language variants and two other indexes.

- Recovered [Jean-Paul Allouche, Surveying some notions of complexity for finite and infinite sequences, RIMS B34 (2012), §6 p. 33](https://repository.kulib.kyoto-u.ac.jp/server/api/core/bitstreams/91c6489f-4124-4c1d-af18-2ec4037b362d/content#page=7) via the repository's public [handle resolver](https://repository.kulib.kyoto-u.ac.jp/server/api/pid/find?id=2433%2F198090). The first item defines the binary folding measure and cites [37], [19], [18], respectively Ito et al. and Cardinal et al. 2009 and 2011. It supplies no new bound.
- [Ryuhei Uehara, じゃばら折りの一般化とその複雑さの研究, ERATO talk 2010, volume issued June 2011, pp. 67–73](https://eprints.lib.hokudai.ac.jp/repo/huscap/all/48475/10_all.pdf). The abstract calls the time result nearly optimal, points to Cardinal et al. in the slides and develops a different space measure. [等間隔の折り目を持つ紙の折り畳みの計算量について, 2011](https://cir.nii.ac.jp/crid/1572543026893377792) concerns crease width and layer ordering, confirmed from its bilingual abstract only.
- Screened 264 [CiNii Research](https://cir.nii.ac.jp/opensearch/all?q=%22%E3%81%98%E3%82%83%E3%81%B0%E3%82%89%E6%8A%98%E3%82%8A%22&format=json&count=100) metadata hits across 35 queries, 191 unique record IDs. Duplicates across catalog entries and unrelated hits are included. OpenAIRE for “complexity of pleat folding” and “pleat folding” led back to Ito et al. HAL full-text exact English phrases produced zero hits. Further calls to OpenAlex, arXiv, Google Books and DBLP hit rate limits, timeout or a challenge. No exhaustive global or dissertation coverage. A negative search does not establish priority.

CiNii search parameters were format=json, count=100, q set to each line below.

~~~text
"Algorithmic Folding Complexity"
"pleat folding"
"蛇腹折り"
"折り紙" "折り回数"
"折り回数"
"蛇腹折り" "計算量"
"折り紙" "計算量"
"pleat" "origami"
"複雑さ" "折り紙"
"蛇腹" "折り紙"
"折り" "ジャバラ"
"蛇腹" "アルゴリズム"
"山折り" "計算量"
"折りたたみ" "折り紙"
"1次元" "折り紙"
"一次元" "折り紙"
"折り紙" "最小回数"
"折り紙" "回数"
"折紙" "折り数"
"pleat" "complexity" "folding"
"折紙" "計算量"
"folding" "all-unfold"
"pleats folding"
"mountain-valley" "folding" "complexity"
"折紙" "折り回数"
"algorithmic folding"
"蛇腹折" "計算量"
"折り" "谷折り"
"じゃばら折り"
"じゃばら折り" "複雑さ"
"じゃばら折り" "計算"
"じゃばら" "折紙"
"プリーツ" "計算量"
"じゃばら折り" "アルゴリズム"
"折り紙" "山折り" "谷折り"
~~~
