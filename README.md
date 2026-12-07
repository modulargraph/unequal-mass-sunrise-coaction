# Notes on the diagrammatic coaction of the unequal-mass sunrise family

Current manuscript version: **Draft 2.1 (7 December 2026)**, on the branch
`notes-version`.

This version follows the original March 2021 notes: boundary conditions for
the uncut sunrise and its cuts, their transport to the point p² → 0 with
equal masses, the leading-order period matrix, the relations between cuts,
the contours dual to the canonical integrands, and the comparison of cuts
with discontinuities.  The previous manuscript (Draft 1.1, with the
sector-by-sector contour deformation, the one-loop comparison and the
polylogarithmic sunset checks) is on the branch `main`.

## Contents

- [`main.tex`](main.tex), [`output/pdf/unequal_mass_sunrise_coaction.pdf`](output/pdf/unequal_mass_sunrise_coaction.pdf): the paper.
- [`derivations/`](derivations/): the calculation, in Python, driving the
  DiffExp 2.2 command-line program.  No Mathematica is needed.
- [`output/fire/unequal_sunrise/unequal_sunrise_de.wl`](output/fire/unequal_sunrise/unequal_sunrise_de.wl):
  the differential equations (from IBP reduction).
- [`output/boundaries/maximal_four_boundary.wl`](output/boundaries/maximal_four_boundary.wl):
  numerical boundary values for the fourth maximal-cut contour (330 digits).
- [`output/results/period_columns.json`](output/results/period_columns.json):
  all cuts and discontinuities of the seven canonical integrals at the
  boundary point, as ε-expansions with 110 digits.
- [`output/results/relations.txt`](output/results/relations.txt): output of
  the relation checks.
- [`vendor/diffexp_refactored`](vendor/diffexp_refactored): DiffExp 2.2.1,
  as a Git submodule.

## Reproduce

Requirements: a C++20 compiler, CMake, Ninja, FLINT ≥ 3.4 and Boost (for
DiffExp), Python 3 with `mpmath`, and `tectonic` for the paper.

```sh
git clone --recurse-submodules https://github.com/modulargraph/unequal-mass-sunrise-coaction.git
cd unequal-mass-sunrise-coaction
make check
make paper
```

`make check` builds DiffExp, creates a Python environment and runs, in a few
minutes:

| Target | Script | What it does |
|---|---|---|
| `samples` | `check_samples.py` | transports the boundary conditions to generic points and compares with the values of the 2021 notes |
| `baikov` | `check_baikov.py` | compares maximal cuts with a direct integration of the Baikov representation |
| `boundary-conditions` | `check_boundary_conditions.py` | compares the uncut integral, the two-propagator cut and the third maximal cut with direct numerical integration |
| `periods` | `compute_periods.py` | transports the eleven contours to the boundary point |
| `discontinuities` | `compute_discontinuities.py` | mass and p² discontinuities of the uncut integral, and the iterated ones |
| `relations` | `check_relations.py` | leading period matrix, relations, dual contours, exact identities, and the relations modulo iπ through ε⁴ (PSLQ) |

Transports are cached in `output/cache/`.  To recompute everything, point
`SUNRISE_CACHE_DIR` to an empty directory.  `make boundary` recomputes the
numerical boundary values of the fourth contour (not needed otherwise).

## How the calculation is organised

- `derivations/py/de_system.py` reads the differential equations and writes
  them in the basis (S211, S121, S112, (1+2ε)S111, εS110, εS101, εS011), in
  which they are linear in ε.
- `derivations/py/diffexp.py` builds requests for `diffexp transport`
  (paths, boundary values, asymptotic boundary conditions).
- `derivations/py/sunrise.py` contains the boundary conditions of the paper
  and the path of each contour to p² = 1/10, m² = 1.
- `derivations/py/boundary_point.py` extracts the value at the boundary
  point and converts to the canonical basis.
- `derivations/py/epsseries.py` is a small Laurent-series class in ε.

## Differences from the March 2021 notes

The paper does not list these; they are recorded here.

- Two-propagator cut: the signs of S211, S121 and S111 in the boundary
  condition are opposite to those written in the notes.  The signs used
  here follow from the Baikov representation, agree with direct numerical
  integration, and are the ones the 2021 notebook actually used.
- Third maximal-cut contour: the phase e^{2πiε} written in the notes is
  kept (the 2021 notebook had dropped it).  It follows from taking both
  Baikov polynomials on the same branch as for the fourth contour, and is
  confirmed by direct numerical integration.
- Canonical basis: B2 is ε²S011 (the notes listed ε²S110 twice).
- The uncut contour is not rescaled by 1/ε.
- p² discontinuity: it is the same for equal and for slightly different
  masses (the notes had a factor 1/3 for different masses), and the scaling
  relation M_{m²} M_{p²} F = e^{-4πiε} F holds.
- Loop orientation: Disc = (F − continued F)/(2πiε) with counterclockwise
  loops.  With these the mass discontinuity equals the one-propagator cut at
  every order in ε; the clockwise loops of the 2021 notebook agree only at
  ε⁰.
- New: the two-propagator cut is an iterated discontinuity in two masses,
  and the p² discontinuity is −4 times the second maximal cut continued
  without encircling p² = 0.  The period matrix keeps the continuation of
  the notes (entry +3i/4).
- The collaborator's section of the notes is not included.

## Citation

The DiffExp method is described in M. Hidding, *DiffExp, a Mathematica
package for computing Feynman integrals in terms of one-dimensional series
expansions*, Comput. Phys. Commun. 269 (2021) 108125,
[arXiv:2006.05510](https://arxiv.org/abs/2006.05510).
