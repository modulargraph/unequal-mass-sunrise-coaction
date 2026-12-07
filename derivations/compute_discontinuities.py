#!/usr/bin/env python3
"""Discontinuities of the uncut sunrise, transported to the boundary point.

Each discontinuity is

    Disc F = (F - F continued once around a branch point) / (2 pi i eps),

with the loop taken counterclockwise:

  m1        m_1^2 around 0 (first above, then below the real axis), with
            p^2 = -1, m_2^2 = 1, m_3^2 = 9/10 kept fixed;
  m_equal   m_1^2 = m_2^2 = m_3^2 around 0 in the same sense, p^2 = -1 fixed;
  p_equal   p^2 around the threshold 9 m^2: out below it, back above it,
            passing the pseudo-threshold p^2 = m^2 above both times;
  p_unequal the same for m_i^2 = (101/100, 99/100, 1), where the
            pseudo-threshold is split into three nearby points.

Equivalently Disc_{m^2} F is the continuation of F(m^2 - i0) - F(m^2 + i0)
from negative m^2 back to positive m^2 through the lower half plane, and
Disc_{p^2} F is the continuation of F(p^2 + i0) - F(p^2 - i0) from above the
threshold back to small p^2 through the upper half plane.

Two double discontinuities are computed as well (second loop applied to the
p^2 discontinuity), and the second maximal cut continued directly from the
threshold region ("XXX2_direct") for the comparison with Disc_{p^2}.

Output: output/results/period_columns.json (keys "Disc_...", "XXX2_direct").
"""
import os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "py"))
from fractions import Fraction as F
from mpmath import mp, pi, nstr
mp.dps = 200
import sunrise as su, boundary_point as bp, diffexp as dx, results
from epsseries import Ser

NORMALISATION = Ser([1 / (2j * pi)], -1)


def minus(a, b):
    return [[x - y for x, y in zip(r, s)] for r, s in zip(a, b)]


def to_target_from_minus_one(v, label):
    v = su.move(v, su.point(-1, 1), su.point(F(-1, 10), 1), None, label + " in")
    return su.psq_over_zero(v, 1, label + " over 0")


def polygon_loop(v, base, variables, radius, label):
    """The listed mass variables go around 0 on a square with corners
    radius*(1, i, -1, -i): counterclockwise."""
    r = F(radius)
    corners = [r, (F(0), r), -r, (F(0), -r), r]
    for k in range(4):
        a, b = dict(base), dict(base)
        for var in variables:
            a[var], b[var] = corners[k], corners[k + 1]
        v = dx.transport(v, dx.line(a, b), "%s side %d" % (label, k))
    return v


def mass_loop(v0, small, variables, label):
    v = su.move(v0, su.point(-1, 1), small, None, label + " out")
    v = polygon_loop(v, small, variables, small[variables[0]], label)
    return su.move(v, small, su.point(-1, 1), None, label + " back")


def threshold_loop(v, masses, label):
    a = su.point(F(1, 10), *masses)
    far, mid = su.point(10, *masses), su.point(5, *masses)
    v = su.move(v, a, mid, {"psq": F(4)}, label + " out above pseudo-thresholds")
    v = su.move(v, mid, far, {"psq": F(-4)}, label + " out below threshold")
    return su.move(v, far, a, {"psq": F(8)}, label + " back above")


def pseudo_threshold_loop(v, label):
    """p^2 once counterclockwise around m^2 = 1 (equal masses)."""
    a, mid = su.TARGET, su.point(5, 1)
    v = su.move(v, a, mid, {"psq": F(-4)}, label + " out below")
    return su.move(v, mid, a, {"psq": F(4)}, label + " back above")


def max2_direct():
    """Second maximal cut continued from its boundary region without going
    around p^2 = 0: common rotation of p^2 and m_i^2 by e^{i pi} (masses
    through the lower half plane, p^2/m^2 = 8 fixed), then p^2 from 8 to 1/10
    above the pseudo-threshold."""
    p0, v = su.start_max2()
    lam = "(1-2*x+2*I*x*(1-x))"
    paths = {"psq": "-8*" + lam, "m1sq": "-" + lam, "m2sq": "-" + lam, "m3sq": "-" + lam}
    v = dx.transport(v, paths, "XXX2 direct rotation")
    return su.move(v, su.point(8, 1), su.TARGET, {"psq": F(6)}, "XXX2 direct in")


def main():
    E = dx.SETTINGS["eps_order"]
    p0, base = su.start_uncut()                      # eps*f at p^2=-1, m_i^2=1
    original = to_target_from_minus_one(base, "000")
    out = {}

    v = mass_loop(base, su.point(-1, F(1, 10), 1, F(9, 10)), ["m1sq"], "m1 loop")
    out["Disc_m1"] = minus(original, to_target_from_minus_one(v, "m1 loop"))

    small = su.point(-1, F(1, 20))
    v = mass_loop(base, small, ["m1sq", "m2sq", "m3sq"], "m loop")
    out["Disc_m_equal"] = minus(original, to_target_from_minus_one(v, "m loop"))

    out["Disc_p_equal"] = minus(original, threshold_loop(original, (1, 1, 1), "p loop"))

    masses = (F(101, 100), F(99, 100), 1)
    v = su.move(original, su.TARGET, su.point(F(1, 10), *masses), None, "split masses")
    w = threshold_loop(v, masses, "p loop unequal")
    out["Disc_p_unequal"] = su.move(minus(v, w), su.point(F(1, 10), *masses), su.TARGET, None, "merge masses")

    # double discontinuities: a second loop applied to Disc_p_equal
    d = out["Disc_p_equal"]
    out["Disc_pseudo_Disc_p"] = minus(d, pseudo_threshold_loop(d, "pseudo loop"))
    # the m_1^2 loop is done at p^2 = -1, away from the pseudo-thresholds
    w = su.move(d, su.TARGET, su.point(F(-1, 10), 1), {"psq": F(4, 5)}, "double m1: p^2 over 0")
    w = su.move(w, su.point(F(-1, 10), 1), su.point(-1, 1), None, "double m1: to p^2=-1")
    w = mass_loop(w, su.point(-1, F(1, 10), 1, F(9, 10)), ["m1sq"], "double m1 loop")
    out["Disc_m1_Disc_p"] = minus(d, to_target_from_minus_one(w, "double m1"))

    # double discontinuity in m_1^2 and m_2^2, for the two-propagator cut:
    # both loops at p^2 = -30, then the same way to the boundary point as XX0
    far = su.point(-30, 1)
    f0 = su.move(base, p0, far, None, "m1 m2: out")
    l1 = polygon_loop(f0, far, ["m1sq"], 1, "m1 m2: m1")
    l2 = polygon_loop(f0, far, ["m2sq"], 1, "m1 m2: m2")
    l12 = polygon_loop(l1, far, ["m2sq"], 1, "m1 m2: both")
    d = [[a - b - c + e for a, b, c, e in zip(*rows)] for rows in zip(f0, l1, l2, l12)]
    d = su.move(d, far, su.point(F(-1, 10), 1), None, "m1 m2: in")
    d = su.psq_over_zero(d, 1, "m1 m2: over 0")
    # eps^2 (1-M1)(1-M2)F/(2 pi i eps)^2, rescaled by i pi/eps like the XX0 column
    col = bp.canonical(bp.leading_coefficients(d), Ser([-1j / (4 * pi)], -1), 1)
    results.check_no_poles(col, "Disc_m1_Disc_m2")
    results.save("XX0_from_Disc_m1_Disc_m2", col, E - 1)
    print("%-20s leading: %s" % ("eps^2 Disc_m1 Disc_m2", "  ".join(nstr(s.coeff(0), 5) for s in col)), flush=True)

    for name, values in out.items():
        col = bp.canonical(bp.leading_coefficients(values), NORMALISATION, 1)
        results.check_no_poles(col, name)
        results.save(name, col, E - 1)
        print("%-20s leading: %s" % (name, "  ".join(nstr(s.coeff(0), 5) for s in col)), flush=True)
    # the other single-mass discontinuities follow by relabelling the lines
    for name, cut in (("Disc_m2", "0X0"), ("Disc_m3", "00X")):
        col = bp.canonical(bp.leading_coefficients(su.permute(out["Disc_m1"], cut)), NORMALISATION, 1)
        results.save(name, col, E - 1)
    col = bp.canonical(bp.leading_coefficients(max2_direct()), Ser([pi**2], -1))
    results.save("XXX2_direct", col, E - 1)
    print("%-20s leading: %s" % ("XXX2_direct", "  ".join(nstr(s.coeff(0), 5) for s in col)))


if __name__ == "__main__":
    main()
