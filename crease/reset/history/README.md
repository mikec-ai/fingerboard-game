# What can a historical diagram teach a folding solver?

Open [The slanted ruler](guide.html). Set the number of preparation folds to three, then try dividing an edge into five or eight parts. Only the folds made on the guide cost anything here. The second edge is measured against it. Making signed creases on that edge would be a different problem.

## What to look for in the archive

The evidence below concerns particular editions. None dates the invention of origami. We used public scans and reproductions. No translation of a complete historical work is claimed.

| Edition | What the evidence preserves | A useful test |
| --- | --- | --- |
| [Mattia Giegher, 1629](https://doi.org/10.3931/e-rara-16355) | The first treatise concerns linen folding. [Reproduced plates](https://www.origamiheaven.com/historytrattatodellepiegature.htm) show short pleated sections, intermediate forms and elaborate table figures. | A fan of folds meeting at one point requires angle information that parallel crease positions cannot express. The textile plates alone cannot specify a paper program. |
| [Ranma Zushiki, 1734](https://doi.org/10.20730/100414422) | A [decorative panel](https://kokusho.nijl.ac.jp/api/iiif/100414422/v4/EDOM/EDOM-10515/EDOM-10515-00050.tif/full/1450,/0/default.jpg) depicts folded shapes. | Keep a finished image distinct from a sequence. |
| [Hiden Senbazuru Orikata, 1797](https://doi.org/10.20730/200018418) | A [layout and connected cranes](https://kokusho.nijl.ac.jp/api/iiif/200018418/v4/NIAC/MIT-Y01472-001/MIT-Y01472-001-00031.tif/full/1250,/0/default.jpg) show how a sheet with slits can supply multiple linked modules. | Can a compiler preserve the little uncut bridges between repeated modules? Cuts would need their own operator. |
| [Ise Sadatake, 1840 copy](https://doi.org/10.20730/100369593) | A wrapping sequence shows states [1–2](https://kokusho.nijl.ac.jp/api/iiif/100369593/v4/TOKY/TOKY-01501/TOKY-01501-00027.tif/full/1040,/0/default.jpg), [3–6](https://kokusho.nijl.ac.jp/api/iiif/100369593/v4/TOKY/TOKY-01501/TOKY-01501-00028.tif/full/1195,/0/default.jpg) and [7–11](https://kokusho.nijl.ac.jp/api/iiif/100369593/v4/TOKY/TOKY-01501/TOKY-01501-00029.tif/full/1195,/0/default.jpg). Each drawing may span several actions. | Hide state five. Infer possible transformations from four to six. Reveal five and compare edges and overlaps. Report ambiguity and consult a reader of the captions before labeling a solution. |
| [T. Sundara Row, Madras, 1893, p. 71 §30](https://archive.org/download/geometricexerci00raogoog/geometricexerci00raogoog.pdf#page=87) | A second edge laid across a rectangle with parallel guides is divided by its intersections. Compare the [revised 1901 edition, p. 95 §173](https://archive.org/download/tsundararowsgeo00raogoog/tsundararowsgeo00raogoog.pdf#page=120). | Count guide preparation once and reuse it. The interactive diagram tests this proposal. |

## Our variant of Row's construction

Row supplies the initial equal divisions. We ask how cheaply one finite guide can handle every division count q from 2 to Q = 2^k. The template and the edge to divide each have width or length one. The only preparation operation is a straight, all-layer fold parallel to the future guides. We allow unfolding. Both outside edges are usable. All division points including the endpoints must lie on guide lines. We allow horizontal placement as a limiting case.

A turn can at most double the number of layers at one coordinate. Thus k turns write at most 1 + 2 + … + 2^(k−1) interior marks, even with resets. Making Q parts requires Q−1 interior lines. Repeatedly halving the whole stack achieves this number. At equality all Q+1 lines must be used for the Q-part job, forcing an evenly spaced grid.

For q parts, equal divisions along a straight edge require an arithmetic progression of grid indices. The largest integer step is floor(Q/q). Thus the largest horizontal span is q floor(Q/q) / Q. The smallest span among these best placements is (Q/2+1)/Q. For q>Q/2 the step must be one. For q≤Q/2 the remainder after division by q is strictly smaller than Q/2. So a reusable guide of minimal height needs height sqrt(1−((Q/2+1)/Q)²). For eight intervals the limiting case is five parts, at sqrt(39)/8. A three-quarter-height sheet fails there.

Run `python3 -E ruler.py`. Integer enumeration tests the optimum span through Q=256 and a separate finite search checks grid-aligned preparation through four turns. Alignment precision, paper thickness, making the marks permanent, and the cost of using the guide are outside this ideal model.

[Japanese archive notes](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/013/japan.md) · [Geometry sources and experiments](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/013/geometry-history.md)
