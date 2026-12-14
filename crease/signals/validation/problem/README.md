# Extremal Salem sets avoiding approximate progressions

[StudyFSY.tex](StudyFSY.tex) is an anonymous mathematical draft for review. It proposes an affirmative answer to [Fraser, Shmerkin and Yavicoli, Question 4.2](https://arxiv.org/pdf/1910.10074#page=12). A compact set attains both extremal dimensions at the same tolerance, even with a strict inequality for every individual copy. No uniform increase in the tolerance is asserted for the limiting set.

## The transfer

The origami problem led us to ask which exact properties survive perturbations of a finite configuration. The [reflection argument](../../midpoint/Patterns.tex) depends on lattice structure and cannot simply be transported to the real line. The present proof does **not** invoke that theorem. The key here is to place representatives between two witnesses. An open interval much wider than their spacing cannot reach the representative after a small perturbation without reaching one of the original points. This replaces a generic rounding step that fails at boundary equality.

**What was already known.** [Fraser, Shmerkin and Yavicoli](https://doi.org/10.1007/s00041-020-09807-w) established equality for several geometric dimensions and used random cyclic shifts to give a Fourier lower bound. The random measure theorem is [Shmerkin, Theorem 2.1](https://arxiv.org/pdf/1510.07596#page=5). We use its independent node choices, deterministic branching counts, uniform one-digit marginals and slow growth of bases. The added ingredient is a deterministic transfer from nearly extremal finite packings with one fixed tolerance, including a margin for each chosen base. Repetition slows down changes in the bases. A smooth cutoff converts integer Fourier decay to decay on the real line.

**Related questions.** [Fraser, Saito and Yu, §6](https://arxiv.org/pdf/1705.03335#page=8) ask for sharp bounds on the discrete extremal function. The paper relates its exponent to the dimension for fixed tolerance below one half. It leaves the small-tolerance asymptotic in [Question 4.1](https://arxiv.org/pdf/1910.10074#page=12) aside. The appendix concerns the opposite endpoint. Above half a gap, several windows may use a shared point under the distance definition. The high-tolerance result should not be transferred to a distinct-representatives definition.

**Literature check, 14 December 2026.** We searched the authors, question number, Fourier and Salem terminology, Hausdorff dimension, uniform avoidance, exact title and later arXiv work. The [OpenAlex forward query](https://api.openalex.org/works?filter=cites:W2981947137) returned two records in this check. [Saito](https://arxiv.org/abs/1910.13071) concerns bounds and multidimensional arithmetic progressions. [Tian and Shang](https://doi.org/10.1017/S0004972725100336) describe bounds on Hausdorff dimension for a family of linear equations. We found no resolution of Question 4.2 in the material searched. The citation index is sparse, and the comparison with Tian and Shang rests on the abstract. Publication priority and expert review remain open.

## Reproduction

Run from this directory with Python 3.10 or newer and a TeX installation with the Palatino fonts.

```sh
python3 check.py
mkdir -p /tmp/crease-fsy
pdflatex -halt-on-error -interaction=nonstopmode -output-directory=/tmp/crease-fsy StudyFSY.tex
pdflatex -halt-on-error -interaction=nonstopmode -output-directory=/tmp/crease-fsy StudyFSY.tex
```

The independent [finite checker](check.py) eliminates the translation and intersects exact rational constraints on the positive scale. It enumerates all target assignments to the selected closed child intervals, including nonmonotone assignments and repetitions. Shifts giving the same wrap split differ by a common translation. The checker verifies both endpoints of every range of such shifts. It uses no floating point tolerance.

* Five positive examples cover 1,482,752 cyclic shifts by equivalence, through 4,362 nonconstant assignments counted across classes. They include overlapping target windows.
* The endpoint example at tolerance 1/6 distinguishes an open hit from a closed one. Moving the middle point breaks avoidance. Dropping the empty arc in the digit construction permits a crossing progression after rotation.
* At tolerance 3/5 the local triple 1, 2, 4 already hits five windows with repeats. This rejected an early test input. The positive example uses 1, 2, 5 and its translate instead.
* Appendix checks evaluate 1,440 odd configurations directly and eliminate 4,344 nonconstant assignments in two even examples with four geometric children.

These controls test finite statements. They do not prove the limit theorem, certify Fourier decay, or verify historical priority. The manuscript supplies the mathematical argument.

## Exact exponents and coloring

The integrated paper also gives a finite procedure to bound the exponent to arbitrary precision for rational data. For triples, with $(\sqrt5-2)/2\le\varepsilon<1/2$, the exponent is $\log 2/\log(2+(1+2\varepsilon)/(1-2\varepsilon))$. At $\varepsilon=1/6$ it is $1/2$. The largest avoiding subset of the first $N$ integers then has order $\sqrt N$, while the [Rödl–Sales coloring threshold](https://arxiv.org/pdf/2102.04651#page=2) grows quadratically in the number of colors. This fixes the tolerance and length while varying the number of colors.

The upper construction for coloring has two independent checks. Looking at the highest differing bit shows that three points cannot have comparable enough gaps. Looking at the lowest differing bit gives a complete residue system, so its translates partition the integers. Run `python3 -B colors.py` from this directory to compare 7,840 gap decisions against real-scale interval elimination with rational data, test 13,392 translated triple types and check mutations of the two conditions. The [Lean supplement](../transfer/README.md) identifies which steps are formal.

The claims remain subject to outside scrutiny. Searches on the approximate progression, coloring, Cantor construction and dimension terminology did not identify the same formula or coloring result. Comparable results under another parameterization could be missed.
