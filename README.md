# Boundary transport and a diagrammatic coaction for the unequal-mass sunrise family

Current manuscript version: **Draft 1.1 (1 August 2026)**.

This repository contains the paper source and the computations supporting
eleven uncut and cut boundary conditions, their high-precision transport to
a common equal-mass point, the resulting sectorwise contour deformation and
induced coaction, and cut/discontinuity relations through \(\epsilon^4\).

The computational record is self-contained. The Wolfram Language files in
[`derivations/`](derivations/) provide reproducible implementations of the
calculation.

## Contents

- [`main.tex`](main.tex): paper source.
- [`output/pdf/unequal_mass_sunrise_coaction.pdf`](output/pdf/unequal_mass_sunrise_coaction.pdf): compiled paper.
- [`derivations/`](derivations/): symbolic checks, high-precision boundary
  evaluation, DiffExp2 transports, PSLQ reconstruction, and coaction checks.
- [`output/fire/unequal_sunrise/unequal_sunrise_de.wl`](output/fire/unequal_sunrise/unequal_sunrise_de.wl): exact unequal-mass differential system.
- [`output/boundaries/`](output/boundaries/): independently computed maximal
  boundary data.
- [`output/transport/`](output/transport/): high-precision transported periods
  and monodromies.
- [`output/verification/`](output/verification/): reconstructed constants and
  verification artifacts.
- [`REPRODUCIBILITY.md`](REPRODUCIBILITY.md): execution order, precision
  settings, and output map.
- [`vendor/diffexp_refactored`](vendor/diffexp_refactored): DiffExp2, pinned as
  a Git submodule.

## Quick start

Clone with the submodule and verify the committed results:

```sh
git clone --recurse-submodules https://github.com/modulargraph/unequal-mass-sunrise-coaction.git
cd unequal-mass-sunrise-coaction
make verify-results
make paper
```

The result verifier loads the committed Wolfram artifacts, checks their
precision and residual thresholds, and confirms every recorded assertion.
It does not repeat the expensive transports.

## Requirements

- Mathematica 15 or Wolfram Engine 14
- Python 3 with `mpmath`
- CMake, Ninja, FLINT, Boost, and a C++20 compiler for DiffExp2's recurrence
  backend
- `tectonic` to compile the paper
- Poppler's `pdftoppm` for rendered-page checks

The Makefile uses [`tools/find-wolfram-kernel.sh`](tools/find-wolfram-kernel.sh)
to choose the less busy installed kernel. To select one explicitly:

```sh
make verify-results \
  WOLFRAM_KERNEL="/Applications/Wolfram.app/Contents/MacOS/WolframKernel"
```

The exact differential equation is committed, so FIRE 7 is not needed for
the standard reproduction. Set `FIRE7_ROOT` and run `make
differential-equation` only if the IBP derivation itself should be repeated.

Build the pinned DiffExp2 backend once before running a transport:

```sh
make diffexp2
```

The transport targets depend on this target and will build it automatically
when needed. On Apple Silicon the Makefile uses the installation selected by
`WOLFRAM_KERNEL` for the LibraryLink headers.

## Reproduce the calculation

```sh
# Fast symbolic and branch-convention checks
make verify-symbolic

# Exact sectorwise inversion, covariance, and one-loop reduction
make verify-new-claims

# Independent polylogarithmic sunset control and printed-sign audit
make polylog-comparison

# Boundaries, period matrix, PSLQ, coaction, and cut identities
make reproduce-periods

# Direct and sequential unequal-mass monodromy transports
make reproduce-monodromies

# Everything, followed by the paper and archived-result checks
make reproduce
```

The full reproduction uses 320--400 digit arithmetic, transport buffers up
to \(\epsilon^8\) or \(\epsilon^{10}\), and high spatial expansion orders.
It is intentionally much more expensive than `make verify-results`. See
[`REPRODUCIBILITY.md`](REPRODUCIBILITY.md) before starting it.

## DiffExp2

The submodule is pinned to commit
`32695898754538977d397b4aceb50aa52691f8ed` from
[`modulargraph/diffexp_refactored`](https://github.com/modulargraph/diffexp_refactored).
This revision supplies the endpoint-limit and Laurent-boundary support used
by the transport scripts.
