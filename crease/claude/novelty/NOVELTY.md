# Prior-art check: an all-layers Θ(lg² n) lower bound for uniform and pleat folding

Search done 13–14 Dec 2026 by an independent reviewer (Claude). This is retrieval only. Nothing here judges whether the candidate's proof is correct.

**The candidate** (`fingerboard-game/crease/012/frontier.md`, `reset.md`). It works in the model of Cardinal, Demaine, Demaine, Imahori, Ito, Kiyomi, Langerman, Uehara, Uno, *Algorithmic Folding Complexity* (GC 27:341–351, 2011): end-free, all-layers fold, all-unfold. It claims that the uniform string and the pleat with n = 2^m − 1 creases need at least m(m+1)/2 folds, which would give Θ(lg² n) together with the paper's Theorem 1. The proof combines two ideas:
- **Pairing.** The first fold of a phase makes material twins, and every later all-layers fold writes the two twins in opposite directions.
- **Potential.** A weighted potential is amortised over the phases.

## Bottom line

**Found prior result: no** for the bound itself. **Partial** for the idea:
- I found no publication, preprint, thesis, lecture note or slide giving any of the following, in any of the paper's models, for the uniform string or the pleat:
  - a lower bound of order lg² n;
  - any improvement on lg² n / lg lg n;
  - an exact value;
  - a better constant than (3/2) lg² n.
- The newest sources that state the bounds still call the gap open:
  - Demaine's MIT 6.849 notes (Oct 2012);
  - Uehara's JAIST lecture slides (2017, 2018, 2020).
- **What is already published (the "partial").** Cardinal et al. note that folding several piled creases at once gives alternate creases opposite directions. The proof of their Theorem 2 already uses "half of the creases folded at once become valleys". Proposition 1 gives the parity fact.
- **What I did not find.** The phase-wide twin pairing (twins fixed by the first fold of an all-unfold phase, then opposite at every later write in that phase) and the weighted-potential amortisation do not appear anywhere I could reach.

## 1. What the original paper says

Page numbers are those of the author PDF (https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf), which runs 1–10. Journal page = author page + 340 (inferred from the 341–351 range).

### Model (pp. 2–3)
- Last fold wins, and unfolding is free.
- Two fold models: all-layers and some-layers.
- Three unfold models: all-unfold, reverse-unfold and general-unfold.
- Only end-free algorithms are considered.
- The authors exclude one-layer folds as trivial (n folds).

### Bounds for the uniform string and the pleat

| Statement | Page | Model as stated | Content |
|---|---|---|---|
| Lower bound ⌈lg(n+1)⌉ | p. 4 | any | Every pattern needs this many folds just to crease every position. |
| Lemma 1 | p. 4 | end-free all-layers, **no unfolding**, creases unassigned | 1 + ⌈lg(n+1)⌉ folds suffice. |
| **Theorem 1** | pp. 4–5 | **all-layers fold, all-unfold** | Uniform string and pleat take at most (3/2) lg² n folds. Exact count for n = 2^k − 1: k(k−2) + (k−2)(k−1)/2 − 2. |
| **Theorem 2** | pp. 5–6 | **some-layers fold, all-unfold** | Uniform string needs at least lg² n / (4 lg lg n) − o(·). |
| Proposition 1 | p. 6 | — | Two creases can be piled at one point iff their indices have the same parity. |
| **Corollary 1** | p. 7 | **some-layers fold, all-unfold** | The same lower bound holds for the pleat, by the parity of Proposition 1. |
| Abstract and p. 4 | pp. 1, 4 | none stated | Ω(lg² n / lg lg n) is called "quite close" to the upper bound. |

- **No separate all-layers lower bound.** The paper states no lower bound specifically for the all-layers model. Since all-layers is a restriction of some-layers, the Theorem 2 bound applies to all-layers *a fortiori*. That inference is mine; the paper does not state it.
- **The paper is silent on what restriction would buy.** It never says whether restricting to all-layers would improve the bound.
- **What the Theorem 2 proof uses** (reading only, no judgement):
  - monotonicity of f(n), argued by padding with "virtual paper";
  - an averaging step: some fold creases at least n/f(n) positions;
  - the upper bound f(n) < 2 lg² n, used to bound lg f(n);
  - the claim that half the creases folded together come out valleys;
  - iteration of these steps, about lg n / (2 lg lg n) times.
- **No step names the some-layers freedom.** The lg lg n loss comes from the averaging step and from substituting f(n) < 2 lg² n.
- **Restriction alone does not change the output.** The same chain of steps, read literally under all-layers, outputs the same bound. Nothing in the paper suggests that all-layers alone gives lg² n.
- **ISAAC 2009 version** (https://erikdemaine.org/papers/PleatFolding_ISAAC2009/paper.pdf), read in full for the relevant sections:
  - Theorem 1 states O(lg^{1+√2} n) in the **all-layers, reverse-unfold** model.
  - The intro says "for upper bounds, we concentrate on the more-restrictive all-layers fold model, while for lower bounds, we use the more-flexible some-layers fold model."
  - **There is no polylog lower bound for pleats in the ISAAC or JCCGG 2009 versions.** The lg² n / lg lg n bound first appears in the journal version, and in Uehara's Aug 2010 ERATO seminar slides.

### Open problems stated
- **p. 4.** The exact computational complexity of folding complexity is open beyond a trivial EXPTIME bound; the ISAAC and JCCGG versions say "between P and EXPTIME". No explicit string with asymptotically maximal complexity is known. The pleat is "now known to be far from the worst case".
- **p. 9.** Whether the O(n/lg n) bound for **arbitrary** strings holds in the all-layers model. This concerns Theorem 4, not pleats.
- **No pleat-gap problem in the paper.** The paper never poses the gap between lg² n/lg lg n and lg² n as an open problem. That question is posed in the lecture notes listed in §2.

### Closest published relative of the pairing idea
- **GC p. 6, Theorem 2 proof.** When n/f(n) creases are folded at once, n/2f(n) of them come out valleys. This is a per-fold statement, made in the some-layers setting.
- **GC p. 8, Lemma 2 proof.** Chunks piled by a zig-zag are "mapped in alternating directions" and only half come out correct.
- **GC p. 6, Proposition 1.** Parity of piled creases.
- **Ito et al. 2009, Theorem 1 proof (Kôkyûroku p. 68).** Fold in half and fix the majority, because half the creases are turned over.
- None of these defines twins by a phase's first fold or keeps them paired across later folds. None uses a potential.

## 2. Citing and related works

Access levels: **full** = full text read or grepped; **abstract**; **title** = title or snippet only; **n/r** = not retrieved.

### Works citing the journal or ISAAC version (union of Google Scholar, OpenAlex, Semantic Scholar and OpenCitations)

| # | Work | Venue, year | URL | Relevance to uniform or pleat folding complexity, or precreasing with unfolding | Access |
|---|---|---|---|---|---|
| 1 | Allouche, *Surveying some notions of complexity for finite and infinite sequences* | RIMS Kôkyûroku Bessatsu B34, 2012 | https://repository.kulib.kyoto-u.ac.jp/dspace/handle/2433/198090 | One bullet defining folding complexity; no new bound. (This is the "unretrieved survey" in `012/frontier.md`; now read.) | full |
| 2 | Asano, Demaine, Demaine, Uehara, *Kaboozle is NP-complete, even in a strip* | FUN 2010, LNCS 6099 | https://doi.org/10.1007/978-3-642-13122-6_5 | Background citation only. | title |
| 3 | Asano, Demaine, Demaine, Uehara, *NP-completeness of generalized Kaboozle* | JIP 20:713, 2012 | https://doi.org/10.2197/ipsjjip.20.713 | One sentence: pleats fold in polylog folds and unfolds. No new bound. | full |
| 4 | Uehara, *On stretch minimization problem on unit strip paper* | CCCG 2010 | (Google Scholar record; academia.edu copy) | Layers and stretch of folded states, not fold counts. | abstract (Scholar snippet) |
| 5 | Gu, Guibas, *Distance between folded objects* | EuroCG 2011 | https://geometry.stanford.edu/lgl_2024/papers/gg-dbfo-11/gg-dbfo-11.pdf | Uses the model as background for distances between 1D folded states. No bound. | full (grep) |
| 6 | Butler, Demaine, Graham, Tachi, *Constructing points through folding and intersection* | IJCGA 2013 | https://doi.org/10.1142/S0218195913500039 | Different problem (angle constructions). | abstract |
| 7 | An, Demaine, Demaine, Ku, *Computing 3SAT on a fold-and-cut machine* | CCCG 2017 | https://erikdemaine.org/papers/FoldCutMachine_CCCG2017/paper.pdf | Uses simple folds and unfolds as machine operations. No pleat bound. | full (grep) |
| 8 | Hu, Nakano, Uehara, Uno, *Simple fold and cut problem for line segments* | CCCG 2019 / IEICE TR | https://sites.ualberta.ca/~cccg2019/cccg2019_proceedings.pdf | Shortest fold sequences for alignment before a cut; no unfolding counts for pleats. | full (local dossier copy) |
| 9 | Özerol Özman, Arslan Selçuk, *Transformation of geometry from 2D to 3D* | Nexus Netw. J. 2023/24 | https://doi.org/10.1007/s00004-023-00745-w | Design education. | abstract |
| 10 | Diatom morphological complexity chapter | Wiley eBook 2023 | https://doi.org/10.1002/9781119750673.ch10 | Unrelated (OpenAlex/OpenCitations only). | title |
| 11 | Uehara, *Optimal simple fold-and-cut of a polygonal line* | Origami8 (LNME), 2026; IPSJ TR 2023 | https://doi.org/10.1007/978-981-96-6561-7_26 | Minimum folds before one cut; no unfolding counts for pleats. | full for IPSJ 2023; abstract for chapter |
| 12 | van der Heijden, Kostitsyna, Ku, *Equilateral triangle map folding* | Origami8, 2026 | https://doi.org/10.1007/978-981-96-6561-7_19 | Triangle-grid simple foldability. | abstract |
| 13 | Doan, Gibney, Huffstutler, *Inverse string folding with minimum crease complexity* | SPIRE 2026, LNCS | https://doi.org/10.1007/978-3-032-42866-0_7 | Different objective (creases in the final state). | abstract |
| 14 | Demaine, O'Rourke, *Open problems from CCCG 2008* | CCCG 2009 | https://erikdemaine.org/papers/CCCG2008Open/paper.pdf | Uehara's original problem (p. 3); its Update cites only the n/2 + lg n, Ω(n/lg n), O(n^ε) and O(polylog) results. | full |
| 15 | Tachi copy of item 6 | academia.edu | — | Duplicate record. | title |

Citation counts as indexed on 13–14 Dec 2026:

| Index | Journal version | ISAAC version |
|---|---|---|
| Google Scholar | 10 | 8 |
| OpenAlex (W2783369107 / W1498164696) | 8 | 6 |
| Semantic Scholar | 10 | API rate-limited |
| OpenCitations | 4 | 2 |

**No citing work states a new pleat or uniform bound.** None restates the lower bound in a sharper form or mentions the all-layers lower bound.

### Precursor and author follow-ups (not all are formal citers)

| Work | URL | Content on this question | Access |
|---|---|---|---|
| Ito, Kiyomi, Imahori, Uehara, *Complexity of pleat folding*, RIMS Kôkyûroku 1649:66–72 (2008 winter LA Symposium); also IPSJ SIG tech. rep. 2009-01-30 | https://www.kurims.kyoto-u.ac.jp/~kyodo/kokyuroku/contents/pdf/1649-10.pdf | Results listed below this table. | full |
| Same paper, EuroCG 2009 version, pp. 53–56 | listed in CiNii, https://cir.nii.ac.jp/crid/1010000782052435970 | Assumed to match the Kôkyûroku version; Google Scholar shows an academia.edu PDF I did not open. | n/r |
| Uehara, *じゃばら折りの一般化とその複雑さの研究* ("Generalisation of pleat folding and its complexity"), ERATO seminar, Aug 2010 (HUSCAP 2115/48475) | https://hdl.handle.net/2115/48475 | Slides: O(log² n) upper and Ω(log² n / log log n) lower for pleats. Final slide, "Open Problems": make these bounds closer. Also lists counting unfold cost. | full |
| Uehara, JAIST lecture slides 2017 (Kyushu B05, Nitech 05) | https://www.jaist.ac.jp/~uehara/course/2017/kyushu/B05pleats.pdf | Japanese. Same bounds; open problem: bring the O(log² n) upper bound and the Ω(log² n / log log n) lower bound closer. | full |
| Uehara, JAIST I470 2018 and I628 2020 slides | https://www.jaist.ac.jp/~uehara/course/2020/i628/05pleats.pdf | The lower bound is shown in parentheses as "(We stated Ω(log2 n/loglog n) …)". The "Open Problems" slide repeats: make the two bounds closer. **Latest dated statement found that the gap is open (Jan 2020).** | full |
| Uehara, *Introduction to Computational Origami*, Springer 2020, ch. 6, "Computational Complexity of Stamp Folding" (Japanese original: Kindai Kagaku 2018) | https://doi.org/10.1007/978-981-15-4470-5_6 | Abstract introduces "folding complexity". The Scholar snippet mentions counting folds and unfolds and pleats. Body not read. | abstract (paywall) |
| Uehara, publication lists (papers, conferences, tech reports, theses) | https://www.jaist.ac.jp/~uehara/pub/index.html | No post-2011 entry on folding complexity, pleat-fold counts or precreasing. The last related items are 2009–2010 talks. | full (grep) |
| Demaine, MIT 6.849 Fall 2012, Class 9 notes (handwritten), pp. 3–5 | https://courses.csail.mit.edu/6.849/fall12/lectures/C09.pdf | Notes listed below this table. | full |
| MIT 6.849 Fall 2012 class 9 description (OCW) | https://ocw.mit.edu/courses/6-849-geometric-folding-algorithms-linkages-origami-polyhedra-fall-2012/b057ffaaeabc8191fbd9324aeaa29e11_MIT6_849F12_desc09.pdf | Restates O(lg² n) and Ω(lg² n / lg lg n). | full |
| MIT 6.849 Fall 2010, Spring 2017, Fall 2020; 6.5310 Spring 2025 lecture indexes | https://courses.csail.mit.edu/6.849/ | No pleat-folding-complexity lecture found in the page text. 6.5310 S25 class 5 lists "pleat folding", but its notes are not posted. | full (index pages) |
| MIT 6.849 Fall 2012 PS1 solutions (already in dossier) | https://courses.csail.mit.edu/6.849/fall12/psets/ps1_solutions.pdf | No-unfolding map-folding DP; not this question. | full |

**Ito et al., Kôkyûroku results.**
- Theorem 1: ⌊n/2⌋ + ⌈lg(n+1)⌉ folds suffice for any string.
- Lemma 5: O(n^{log φ}) ≈ O(n^0.69) folds for the uniform string, **all-layers, all-unfold**.
- Lemma 6 and Theorem 2: O(n^ε) folds for pleats, some-layers, reverse-unfold.
- Lemma 7 and Theorem 3: almost all strings need Ω(n/lg n) folds, in all three fold models and both all-unfold and reverse-unfold.
- §5 (pp. 71–72) poses the open question of whether pleats have any nontrivial lower bound, and whether they can be folded in polylog folds.
- **No pleat-specific lower bound.**

**Demaine, MIT 6.849 class 9 notes.**
- The model is written as "some-layers simple folds, unfold previous fold (for free)".
- p. 3 gives the (3/2) lg² n construction; p. 4 sketches the Ω(lg² n / lg lg n) proof.
- p. 4 has a boxed "OPEN: Θ(lg² n / lg lg n) or Θ(lg² n) optimal?".
- p. 5 has two more open problems: explicit hard strings, and the complexity of the shortest sequence (in EXPTIME).

### Other related works screened

| Work | URL | Finding | Access |
|---|---|---|---|
| Ito et al., *Complexity of pleats folding*, IPSJ SIG report, 2009 | https://cir.nii.ac.jp/crid/1520853834449893888 | Same work as the Kôkyûroku item. | title |
| Tsuruta, Mitani, Kanamori, Fukui, *Simple flat origami exploration system with random folds* (6OSME 2014 / Origami⁶ II) | https://origami.jp/osmejpapers/v002-n001-Tsuruta.pdf | Interactive random generation of simple models; no fold-count lower bounds. | abstract |
| Demaine, Eppstein, Hesterberg, Ito, Lubiw, Uehara, Uno, *Folding a paper strip to minimize thickness* (WALCOM 2015 / JDA) | https://arxiv.org/abs/1411.6371 | Crease width; no fold sequences with unfolding. | abstract |
| Akitaya, Demaine, Ku, *Simple folding is really hard* (JIP 2017) | https://erikdemaine.org/papers/SimpleFolds_JIP/paper.pdf | MaxFold hardness; no unfolding. | full (dossier) |
| Horiyama et al., *Efficient segment folding is hard* | https://arxiv.org/abs/2012.11062 | NP-hard to decide whether n segments fold in n simple folds; different problem. | abstract |
| Hull et al., stamp folding from a mountain–valley perspective | https://arxiv.org/abs/2503.23661 | Counts foldings, not fold operations. | abstract |
| Uehara, *Stamp foldings with a given mountain-valley assignment* (Origami⁵) | Origami⁵, CRC 2011 | Counts folded states. | title |
| Origami⁶ table of contents | https://origami.c.u-tokyo.ac.jp/origami6/Origami6_toc.pdf | No fold-count or pleat-complexity paper. | full |
| 6OSME abstracts | https://origami.jp/archives/6osme/program/6OSME-Abstracts2014.pdf | Same: none. | full (grep) |
| *Geometric Folding Algorithms* errata and updates; TOPP | https://gfalop.org/errata.html, https://topp.openproblem.net/ | No entry on pleat or folding complexity. TOPP has no folding-count problem. | full |
| CiNii Research searches ("じゃばら折り", "pleat folding", "folding complexity", "蛇腹折り", "折り回数", "単位長折り") | https://cir.nii.ac.jp/ | Only the 2009–2011 items above. Nothing later on fold counts. | metadata |
| arXiv full-text searches ("folding complexity", "pleat folds", "simple folds", "mountain-valley strip folds unfold") | https://arxiv.org/search/ | No relevant preprint. | metadata |
| zbMATH Open API: records 1234.68131 (GC) and 1273.52016 (ISAAC), plus keyword searches | https://api.zbmath.org/ | Reviews are hidden for licence reasons. The citing-documents query returned nothing usable. Keyword searches found no later pleat paper. | metadata |

## 3. Searches for the pairing idea under other names
- **Queries run** on web search and Google Scholar:
  - symmetric or mirror creases folded in opposite directions;
  - paired creases in opposite directions;
  - parity of simultaneous folds;
  - potential-function lower bounds on fold counts;
  - "half valley" arguments.
- **What came back.** Only the Cardinal et al. per-fold "half become valleys" and alternate-layer-reversal facts, Proposition 1's parity lemma, and the Ito et al. majority argument (see §1). These are classical consequences of layer reversal under simple folds.
- **What did not come back.** Nothing defines a pairing that persists across a phase, and nothing gives an amortised potential over all-unfold phases.

## 4. Where a prior result would most plausibly hide, and whether I reached it

| Place | Reached? |
|---|---|
| Later papers by the nine authors on folding complexity | Yes for Uehara (full publication list) and Demaine (paper pages, course notes). Cardinal, Langerman, Ito, Kiyomi, Imahori and Uno were not checked list by list; covered only through citation indexes. |
| Uehara's JAIST lecture slides (most current statement of the problem) | Yes: 2010, 2017, 2018, 2020. Gap stated open, latest 2020. |
| MIT 6.849 / 6.5310 lectures | Yes for 2012 (gap OPEN). Indexes for 2010, 2017, 2020, 2025 read. 6.5310 S25 class 5 notes not posted. Videos not watched. |
| Uehara's 2020 Springer book (ch. 6) and its 2018 Japanese original | **No.** Paywalled; the Google Books search hit a CAPTCHA and was not pursued. **This is the single most plausible unread location.** Last page of ch. 6 would carry an updated open-problem list. |
| EuroCG 2009 abstract (Ito et al.) | No, but it predates the 2011 bound, so it cannot contain an improvement. |
| Forward citations | Yes: Google Scholar (both versions), OpenAlex, OpenCitations, Semantic Scholar (journal only). |
| Japanese venues (IPSJ SIG-AL, IEICE COMP, RIMS Kôkyûroku, JCDCG³, EATCS-JP / LA Symposium) | Partly: CiNii keyword searches, the RIMS repository, HUSCAP. I did not browse IPSJ-ixsq or IEICE ken lists directly, nor LA Symposium proceedings after 2010. |
| JAIST theses | Partly: web search of dspace.jaist.ac.jp found no thesis on folding counts. The repository was not browsed. |
| OSME proceedings | Origami⁶ table of contents read. Origami⁵, ⁷ and ⁸: no full table of contents obtained; only known chapters checked. |
| DBLP | **No.** Bot-protection page; not bypassed. |
| zbMATH web interface | **No.** Cloudflare check; the API was used instead. |

## 5. Limits of this search
- **Paywalls.**
  - Uehara 2020 book chapter: body unread.
  - Springer chapters (Origami8 fold-and-cut and triangle maps; SPIRE 2026): abstracts only.
- **Rate limits and bot checks.**
  - The Semantic Scholar API mostly returned 429, so citations of the ISAAC version there are missing.
  - The arXiv API returned 429; the arxiv.org search page was used instead.
  - DBLP and zbMATH web gave bot checks, and Google Books gave a CAPTCHA. None were bypassed.
- **Languages.** Japanese sources were searched with Japanese keywords via CiNii and web search, and the Japanese slides were read. Japanese journals were not browsed issue by issue.
- **Unwatched sources.** Recorded lectures (MIT videos) were not watched, and conference talks without written records cannot be checked.
- **Scope of "no".** "No prior result found" covers what is indexed or posted. It does not show that the question was never settled informally, for example by personal communication or an unpublished note.

## Files
- `raw/`: OpenAlex and Semantic Scholar JSON responses, and the arXiv API script with its rate-limited output.
- Downloaded third-party PDFs were kept out of this public repository, in the session scratchpad only.
