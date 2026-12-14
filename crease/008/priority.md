---
type: Project Plan
title: Study 008 · Publication record and priority review
generated:
  by: openai/codex
  at: '2026-12-14T01:27:31.051Z'
superbee_updated_by: openai/codex
---
# Study 008 · Publication record and the strongest prior-art objection

[Study](../study-008.md) · [Prior screen](../007/prior.md) · [Extreme-choice review](review.md)

**14 December 2026.** The final edition confirms the quadratic sketch and the invitation to improve it. The strongest counterargument to a novelty claim is that the linear bound may follow by a short combination of published techniques. I found no explicit mixed linear theorem in the sources screened. Priority remains unresolved.

## The journal edition is available

The legacy journal URL in the earlier screen now fails. [ISSN 1686-0209 in OpenAlex](https://api.openalex.org/sources/issn:1686-0209) identifies the current host. The [archived article record](https://web.archive.org/web/20240909181345/https://thaijmath2.in.cmu.ac.th/index.php/thaijmath/article/view/1563) and [zbMATH 1549.68052](https://zbmath.org/7829474) agree with the bibliographic details.

- [Official record](https://thaijmath.com/index.php/thaijmath/article/view/1563) and [issue 21(4)](https://thaijmath.com/index.php/thaijmath/issue/view/78), Thai Journal of Mathematics, 31 December 2023, pp. 1025–1046. [Published PDF](https://thaijmath.com/index.php/thaijmath/article/download/1563/1523), SHA-256 `ba2a0038231a59e0517b27d2fcc5cfab9d95e27826449eba87487423da1eceee`.
- [§3, pp. 1033–1036](https://thaijmath.com/index.php/thaijmath/article/download/1563/1523#page=9) distinguishes geometry from sign validity. Lemma 3.1, pp. 1034–1035, permits a plausible crease of minimum physical distance to an end. Theorem 3.2, pp. 1035–1036, states polynomial time. Its proof gives cubic time. The [footnote at the bottom of p. 1036](https://thaijmath.com/index.php/thaijmath/article/download/1563/1523#page=12) proposes a quadratic outside-in improvement and explicitly leaves further optimization via Arkin et al. and Akitaya et al. open. This is the same question as [arXiv v1, footnote 1 on p. 11](https://arxiv.org/pdf/2306.00702v1#page=11). The publication identifies the question as open in 2023. Its status today requires separate evidence.

## Could linear time already be implicit?

[Arkin et al. (2004), §4, Lemma 4.1 and §4.2](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=11) describe the endpoint inequality, retention of the longer substring, comparison of length symbols, two-sided scanning and charging work to removed symbols. [Akitaya et al. (2020), §3, Algorithm A, Lemma 1 and Theorem 1](https://erikdemaine.org/papers/InfiniteSimpleFolds_GC/paper.pdf#page=5) give a deterministic linear procedure for fully assigned or fully unassigned inputs. **Their [§6, pp. 10–11](https://erikdemaine.org/papers/InfiniteSimpleFolds_GC/paper.pdf#page=11) already conjectures that the §3 algorithm will find a solution on partially assigned 1D inputs when one exists.** Its implementation for mixed labels is unspecified. The [2021 abstract, §2 item 2](https://erikdemaine.org/papers/MixedSimpleFolds_TJCDCGGG2021/paper.pdf#page=2) announces the geometry-first greedy rule.

A short route to the bound, inferred from these results, is to race two **unassigned** searches. The winner is outermost plausible on its own side. The [extreme-choice argument](review.md) explains why the 2023 exchange proof needs only that local condition. A winner at rank k costs O(k) with the §3 scan guarantee, even paying for the unfinished search if the scans advance in lockstep. After testing and transferring signs on k−1 pairs, k marks leave. On conflict or terminal failure pay at most one final linear scan. This route assumes views of unchanged gaps, lazy scratch initialization and no full copies per round. The exact nearest-by-distance policy in Study 007 needs its own proof because the two orders can differ.

This is a deduction, not an attribution of a mixed theorem to the 2020 paper. Direct sign comparisons with an unassigned symbol coded zero would reject legal mixed overlaps. For instance gaps [2,1,1,2] and signs M?? admit a central turn by forcing the third sign to V. Exact complement equality between M and an unassigned mark fails. A literal wildcard substitution also requires a fresh justification for mirrored failure reuse. The current geometry-only index avoids that dependency.

**Pseudocode caution.** In [arXiv:1901.08564, p. 4](https://arxiv.org/pdf/1901.08564#page=4), condition (i) above Algorithm A uses the opposed symbol S[2k−1], whereas line 6 prints S[2k+1]. At the first crease k=2, the direct test compares widths at indices 1 and 3. Index 5 would already be outside a one-crease instance. Use Lemma 1's stated search guarantee when discussing the reduction. Crease's own geometric test and running-time argument do not rely on copying that line.

## Related results screened against the same objective

| Source | Why it matters |
| --- | --- |
| [Damian et al., 1D origami forcing sets, Lemmas 4–5 and Theorem 2](https://arxiv.org/pdf/1703.06373#page=10) | Crimp forests have assignment-independent structure and yield linear minimum forcing sets for flat-foldable M/V patterns. This is substantial prior art for organizing constraints by a forest. The nodes represent crimpable sequences. The all-layer retirement edges and count of compatible assignments require separate proofs. |
| [Jia, Tsukuba PhD (2021), ch. 2 and Theorems 5.3.2–3](https://tsukuba.repo.nii.ac.jp/record/2001002/files/DA09812.pdf) and [Jia, Mitani and Uehara, Theorem 1.1](https://www.jstage.jst.go.jp/article/ipsjjip/28/0/28_816/_pdf) | Linear tests for specified boundary or total layer orders, with different input and goal. [Their 2023 paper, Theorem 3.13](https://thaijmath.com/index.php/thaijmath/article/download/1565/1525) compares reachability of orders under different fold models. |
| [Ito and Neshiba (2026), Theorem 27](https://doi.org/10.1587/transfun.2025DMP0021) | Linear-time flat folding for parallel creases on axis-convex polygons with given assignments. Their algorithm uses crimping, separating and end-folding. |
| [Hull et al. (2025), §2](https://arxiv.org/pdf/2503.23661) and [Fofonov (2026), abstract](https://arxiv.org/abs/2609.16776) | These count or classify layer orders given signs. Study 007 counts sign completions regardless of orders. |

## Search record and residual uncertainty

- [OpenAlex W7217441664](https://api.openalex.org/works/W7217441664) merges the journal and preprint. Its zero indexed citations in Study 007 cannot establish absence. Screened the 81 titles returned by [the 2004 journal citation query](https://api.openalex.org/works?filter=cites:W2118063590&per_page=100&select=id,title,doi,publication_year) and two by the corresponding W2950451792 preprint query. Followed W3111016689, W3193664871, W3112185474, W3135205116, W4200489001, W4385783450 and W2604180341 for neighboring results. Catalog counts vary by query.
- [zbMATH reference-text query](https://api.zbmath.org/v1/document/_search?search_string=rft%3A%22mixed%20orthogonal%20crease%20patterns%22) and “complexity of simple folding” yielded no indexed matches. “Infinite all-layers simple foldability” led to the mixed article. Also checked [arXiv metadata](https://export.arxiv.org/api/query?search_query=all:%22simple%20foldability%22) and DataCite descriptions with “simple foldability”, “mixed crease”, “all-layers” plus “foldability”, and “one-dimensional origami”.
- [MIT DSpace](https://dspace.mit.edu/server/api/discover/search/objects?query=%22simple%20foldability%22) plus “all-layers simple”, “map folding” and “mixed orthogonal crease patterns”, [DataCite dissertation titles](https://api.datacite.org/dois?query=titles.title%3Aorigami%20AND%20types.resourceTypeGeneral%3ADissertation&page%5Bsize%5D=100) across two pages, and OpenAlex dissertations citing W2118063590 produced no direct matching result in title or abstract screening. The [MIT Map folding thesis](https://hdl.handle.net/1721.1/77030) addresses general flat-folded map states, per its abstract. The Tsukuba thesis above was checked in full text.
- Several OpenAlex keyword queries and arXiv API calls failed or were rate-limited. Search coverage misses unindexed proceedings, recent manuscripts, theses, aliases and private experience. No authors were contacted. A publication review should ask an independent expert to evaluate the short corollary argument and any known precedents before claiming discovery.
