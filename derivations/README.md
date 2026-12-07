# Derivation scripts

Run through the Makefile in the repository root (`make check`).

- `check_samples.py` — numerical values of the uncut and cut integrals at
  generic points (the tables in Section 4.5 of the paper).
- `check_baikov.py` — maximal cuts against direct Baikov integration.
- `check_boundary_conditions.py` — the uncut integral, the two-propagator
  cut and the third maximal cut against direct numerical integration.
- `compute_periods.py` — the eleven contours at the boundary point.
- `compute_discontinuities.py` — discontinuities, double discontinuities and
  the directly continued second maximal cut.
- `check_relations.py` — everything that is read off from the stored
  periods: leading matrix, rank, relations, dual contours, exact identities
  and relations modulo iπ.  `SUNRISE_PSLQ_ORDER` (default 4) sets the highest
  order in ε for the PSLQ fits.
- `maximal_four_boundary_mpmath.py` — numerical integration for the fourth
  maximal-cut contour.
- `generate_unequal_de.wls`, `verify_unequal_de.wls` — optional Wolfram
  Language scripts that derive and check the differential equations with
  FIRE 7.  The derived system is committed, so these are not needed.
- `py/` — the modules used by the scripts above.
