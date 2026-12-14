---
type: Project Plan
title: Study 013 · Illustrated folding in Edo-period Japan
generated:
  by: openai/codex
  at: '2026-12-14T04:15:34.060Z'
superbee_updated_by: openai/codex
---
# What early Japanese books actually show

[Study 013](../study-013.md) · [Exploration queue](../exploration.md) · [Folding models](../papers/precrease.md)

## Why check the pictures?

One drawing can show what to make. Another can show how to divide a sheet. A sequence can tell you which intermediate states matter. Mixing up those kinds of evidence could give the solver knowledge that a reader of the source would never have had.

I examined scans from Japan’s National Institute of Japanese Literature (NIJL), available through the Union Catalogue Database of Japanese Texts. Dates here are Edo period, long after antiquity. They date particular sources or editions. They cannot date the invention or oral transmission of a technique. The scan numbers below count IIIF canvases from one, including covers. The direct image links request reduced-size scans. The descriptions are visual readings and a few labels, without a full transcription of the cursive Japanese.

## Three primary sources

**1734 · Ōoka Hayato, 欄間圖式, Ranma Zushiki.** [NIJL record](https://doi.org/10.20730/100414422) · [Manifest](https://kokusho.nijl.ac.jp/biblio/100414422/manifest) · [Plate headed 折形, canvas 51](https://kokusho.nijl.ac.jp/api/iiif/100414422/v4/EDOM/EDOM-10515/EDOM-10515-00050.tif/full/1450,/0/default.jpg). The catalog gives Kyōhō 19. This is a design book for architectural transoms. The panel assembles angular folded forms including a crane and boats. They appear together as motifs without a visible series of steps. [Canvas 15](https://kokusho.nijl.ac.jp/api/iiif/100414422/v4/EDOM/EDOM-10515/EDOM-10515-00014.tif/full/1050,/0/default.jpg) shows open and closed parasols. Radial marks alone tell us little about the order or sign of the folds.

**1797 · 秘傳千羽鶴折形, Hiden Senbazuru Orikata.** [NIJL record](https://doi.org/10.20730/200018418) · [Manifest](https://kokusho.nijl.ac.jp/biblio/200018418/manifest) · [Kuwana municipal account](https://www.city.kuwana.lg.jp/brand/bunka/rekishibunkazai/24-11161-234-642.html). Kuwana dates publication to Kansei 9 and describes 49 designs, two to 97 cranes, made by slitting a single sheet while leaving connections. The municipal description supplies the counts. I did not recount every model. [Canvas 5](https://kokusho.nijl.ac.jp/api/iiif/200018418/v4/NIAC/MIT-Y01472-001/MIT-Y01472-001-00005.tif/full/1350,/0/default.jpg) shows a square with a dashed pattern of lines. [Canvas 31](https://kokusho.nijl.ac.jp/api/iiif/200018418/v4/NIAC/MIT-Y01472-001/MIT-Y01472-001-00031.tif/full/1250,/0/default.jpg) places an illustration of linked cranes opposite a cutting plan marked 切かた. Short repeated divisions ring a large central square. [Canvas 32](https://kokusho.nijl.ac.jp/api/iiif/200018418/v4/NIAC/MIT-Y01472-001/MIT-Y01472-001-00032.tif/full/1250,/0/default.jpg) pairs a dense flock with a triangular subdivided layout. A cut must be distinguished from a crease. The divisions cannot simply be imported as a sequence of mountain and valley folds.

**1840 edition · Ise Sadatake, 包結記, title page 包結圖説.** [University of Tokyo copy via NIJL](https://doi.org/10.20730/100369593) · [Manifest](https://kokusho.nijl.ac.jp/biblio/100369593/manifest) · [Title page](https://kokusho.nijl.ac.jp/api/iiif/100369593/v4/TOKY/TOKY-01501/TOKY-01501-00002.tif/full/1100,/0/default.jpg). The manifest dates this edition to Tenpō 11, consistent with 天保庚子 on its title page. A [separate CiNii record](https://cir.nii.ac.jp/crid/1970304959960576537) carries the date 1764, but identifies one surviving volume, 結記. I have no basis for backdating the diagrams examined here to 1764.

- [Canvas 19](https://kokusho.nijl.ac.jp/api/iiif/100369593/v4/TOKY/TOKY-01501/TOKY-01501-00018.tif/full/1195,/0/default.jpg) and [canvas 20](https://kokusho.nijl.ac.jp/api/iiif/100369593/v4/TOKY/TOKY-01501/TOKY-01501-00019.tif/full/1195,/0/default.jpg) show fan-like pleating, radiating lines and tied wrapping. Those changing angles differ from the equally spaced parallel marks studied in the current strip problem.
- **A numbered sequence survives.** [Canvas 28, states 1–2](https://kokusho.nijl.ac.jp/api/iiif/100369593/v4/TOKY/TOKY-01501/TOKY-01501-00027.tif/full/1040,/0/default.jpg), [canvas 29, states 3–6](https://kokusho.nijl.ac.jp/api/iiif/100369593/v4/TOKY/TOKY-01501/TOKY-01501-00028.tif/full/1195,/0/default.jpg) and [canvas 30, states 7–11](https://kokusho.nijl.ac.jp/api/iiif/100369593/v4/TOKY/TOKY-01501/TOKY-01501-00029.tif/full/1195,/0/default.jpg) trace a wrapper through intermediate shapes. Count illustrated states separately from individual moves. An illustration can span several manipulations or a viewpoint change.

## Testable modern hypotheses

1. Hide state 5 of the wrapper. Recover the possible intermediate fold geometry from 4 and 6. Keep the original text hidden for a geometry-only trial. Score visible edges and overlap constraints separately from outer shape. Restore the caption and compare the surviving candidates to 5. If several agree, report the ambiguity. A reconstruction needs a separate two-dimensional model and a reader capable of validating the historical instructions.
2. Trace one linked-crane cutting plan as a graph of paper regions joined by uncut bridges. Test whether identifying repeated regions and their orientations predicts the connections in the finished illustration. Reject any reconstruction that detaches a region. Treat uncertain line endings as uncertain. The strongest possible result from connectivity alone is a necessary condition for a one-sheet design.

The inspected diagrams do not establish a signed strip algorithm, an efficiency bound, or deliberate use of the all-unfold symmetry argument. The experiment ideas are modern questions prompted by the books.
