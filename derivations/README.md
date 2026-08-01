# Derivation scripts

All Wolfram Language scripts are non-interactive and resolve inputs relative
to the repository root. Run them through the Makefile unless debugging a
single stage.

## Boundaries and differential equations

- `verify_boundaries.wls` derives and checks the uncut, one-line, two-line,
  and maximal-cut boundary formulae used in the paper.
- `maximal_four_boundary_mpmath.py` evaluates the endpoint-subtracted
  \(XXX_4\) boundary at independently chosen working precisions.
- `generate_unequal_de.wls` reconstructs the exact differential system with
  FIRE 7. This optional script is not needed when using the committed system.
- `verify_unequal_de.wls` checks the exact system and its equal-mass limit.
- `verify_branch_prescription.wls` tests the sign convention for an explicit
  one-dimensional model before applying it to the sunrise paths.

## Periods and coaction

- `transport_period_matrix.wls` transports the ten equal-mass boundary
  columns to the common regular point.
- `transport_maximal_four.wls` transports the independently evaluated
  unequal-mass \(XXX_4\) boundary to the same point.
- `reconstruct_period_constants.wls` performs coefficientwise PSLQ against
  weight-graded constant bases.
- `verify_period_coaction.wls` checks the dual cycles and all four contour
  relations through \(\epsilon^4\).
- `verify_sectorwise_deformation.wls` proves the \(3+4\) Schur inverse,
  constructs the \(\epsilon\)-saturated sector-maximal frame, and checks
  covariance and null-representative invariance through \(\epsilon^4\).
- `verify_one_loop_deformation.wls` specializes the cited one-loop leading
  pairing to Boolean sector lattices and verifies algebraically that weighted
  inversion gives the \(0,1/2\) contour rule; it does not rederive the
  one-loop residue pairing.
- `verify_discontinuity_cut_relations.wls` applies the exact Cutkosky and
  mass-phase normalizations and checks the full \(i\pi\mathcal A\) quotient.
- `verify_one_loop_comparison.wls` tests which one-loop cut relations persist
  in the sunrise family.
- `verify_polylog_sunset_comparison.wls` independently checks the one- and
  two-mass polylogarithmic sunset examples, including the exact Gauss
  connection factor, the physical discontinuity, the missing fourth
  Appell-\(F_4\) direction, and the generic-\(\epsilon\) contour rotation that
  diagnoses the common sign inconsistency in six printed formulas.  See
  `POLYLOG_SUNSET_COMPARISON.md` for the derivation.

## Direct monodromy transports

- `transport_path_discontinuities.wls` transports the uncut integral around
  a based physical-threshold loop and compares it directly with \(XXX_2\).
- `refine_direct_physical_return.wls` certifies the cancellation on the
  opposite-rim return, refining that leg only when necessary.
- `build_regular_period_basis.wls` constructs the full-rank seven-period
  basis used to decompose returned numerical columns.
- `transport_sequential_discontinuities.wls` computes two pseudothreshold
  loops and one mass loop after the physical discontinuity.
- `verify_transported_discontinuity_quotient.wls` reconstructs those returned
  columns and checks them in \(\mathcal A/(i\pi\mathcal A)\).

## Lightweight verification

- `verify_saved_results.wls` validates the committed artifacts without
  repeating any transport.
