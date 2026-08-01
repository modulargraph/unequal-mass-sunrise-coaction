# Reproducibility guide

The repository separates immediate verification of the archived result from
a complete high-precision rerun. All paths are resolved relative to the
repository root.

Initialize the submodule and build the compiled recurrence backend before the
first transport:

```sh
git submodule update --init --recursive
make diffexp2
```

## Archived-result verification

Run:

```sh
make verify-results
```

[`derivations/verify_saved_results.wls`](derivations/verify_saved_results.wls)
checks that:

- the maximal-four boundary contains coefficients through order five and
  has more than 300 independently stable decimal digits;
- the transported period data reach \(\epsilon^4\) with about 100 useful
  digits;
- the equal-mass period matrix and the additional \(XXX_4\) column reproduce
  their leading boundary data;
- all PSLQ reconstructions succeed and meet their residual thresholds;
- duality and contour-relation residuals vanish through \(\epsilon^4\);
- the sectorwise Schur inverse, \(\epsilon\)-saturated double-cut frame,
  covariance, and null-gauge identities hold exactly;
- the weighted sector inverse algebraically reduces the cited one-loop
  leading pairing to the \(0,1/2\) rule;
- the direct physical monodromy has the Cutkosky leading value;
- the regular seven-period basis has rank seven;
- the sequential transports retain at least 100 useful digits; and
- every assertion recorded by the cut, one-loop, polylogarithmic-sunset, and
  transported-quotient verifiers passes.

This check is designed to finish quickly and does not load DiffExp2.

## Complete computation

The complete calculation proceeds in the following order.

| Stage | Script | Main output |
|---|---|---|
| Symbolic boundaries | `verify_boundaries.wls` | terminal assertions |
| Exact differential system | `generate_unequal_de.wls` | `output/fire/unequal_sunrise/unequal_sunrise_de.wl` |
| Differential-system checks | `verify_unequal_de.wls` | terminal assertions |
| Branch prescription test | `verify_branch_prescription.wls` | terminal assertions |
| \(XXX_4\) boundary | `maximal_four_boundary_mpmath.py` | `output/boundaries/maximal_four_boundary.wl` |
| Equal-mass periods | `transport_period_matrix.wls` | `output/transport/equal_mass_period_data.wl` |
| Unequal \(XXX_4\) transport | `transport_maximal_four.wls` | `output/transport/maximal_four_transport.wl` |
| Constant reconstruction | `reconstruct_period_constants.wls` | `output/verification/period_constants_pslq.wl` |
| Coaction check | `verify_period_coaction.wls` | `output/verification/period_coaction_epsilon4.wl` |
| Sectorwise deformation | `verify_sectorwise_deformation.wls` | `output/verification/sectorwise_deformation.wl` |
| One-loop reduction | `verify_one_loop_deformation.wls` | `output/verification/one_loop_deformation.wl` |
| Cut/discontinuity identities | `verify_discontinuity_cut_relations.wls` | `output/verification/discontinuity_cut_relations.wl` |
| One-loop comparison | `verify_one_loop_comparison.wls` | `output/verification/one_loop_comparison.wl` |
| Polylog sunset control and sign audit | `verify_polylog_sunset_comparison.wls` | `output/verification/polylog_sunset_comparison.wl` |
| Direct physical loop | `transport_path_discontinuities.wls` | `output/transport/path_discontinuity_transport.wl` |
| Return certification | `refine_direct_physical_return.wls` | `output/transport/path_discontinuity_return_refinement.wl` |
| Regular period basis | `build_regular_period_basis.wls` | `output/transport/equal_mass_regular_period_basis.wl` |
| Sequential loops | `transport_sequential_discontinuities.wls` | `output/transport/sequential_discontinuity_transport.wl` |
| Quotient reconstruction | `verify_transported_discontinuity_quotient.wls` | `output/verification/transported_discontinuity_quotient.wl` |

The exact differential system is already committed. Consequently, a normal
rerun starts with the boundary stage. Regenerating the differential equation
requires FIRE 7 and is an optional, separate target.

The structural claims developed in the paper can be checked without DiffExp2
or a numerical transport:

```sh
make verify-new-claims
```

This target verifies the sector filtration of the exact connection, the
matrix-valued sector inverse and its sunrise realization, the one-loop
specialization, and the one-/two-mass polylogarithmic controls.

### Period and coaction stages

```sh
make reproduce-periods
```

The fourth maximal contour is evaluated twice, at 360 and 400 digits. The
400-digit run writes the Wolfram boundary artifact only after checking its
agreement with the 360-digit run. DiffExp2 then transports all columns to the
common equal-mass point. The reconstruction uses separate real and imaginary
PSLQ problems and retains an epsilon buffer above the reported order.

### Direct and sequential monodromies

```sh
make reproduce-monodromies
```

This target uses 400-digit arithmetic, carries terms through
\(\epsilon^8\), and constructs based loops with explicit rim prescriptions.
The direct physical return, regular-period solve, two pseudothreshold loops,
and mass loop are kept as separate artifacts. Intermediate cache files are
untracked and may be reused when their provenance digests agree.

### Full run

```sh
make reproduce
```

This is a long-running calculation. `DE2_CPP_THREADS` defaults to 2 and may
be overridden. The scripts use atomic writes for long-stage artifacts so an
interrupted run does not replace a completed result with a partial file.

## Kernel selection

The Makefile detects Mathematica and Wolfram Engine installations and chooses
the candidate with fewer active kernel processes. Override the result with
`WOLFRAM_KERNEL=/absolute/path/to/WolframKernel` when license allocation or
local scheduling requires a specific installation.

## Paper

Compile and render the paper with:

```sh
make paper
make render
```

The final PDF is written to
`output/pdf/unequal_mass_sunrise_coaction.pdf`. Rendered page images are
temporary files under `tmp/pdf-pages/`.
