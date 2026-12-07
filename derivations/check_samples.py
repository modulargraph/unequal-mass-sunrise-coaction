#!/usr/bin/env python3
"""Numerical values of the cut integrals at generic points.

Reproduces the tables of sample values in the paper (and in the original
2021 notes) by transporting the boundary conditions with DiffExp.
"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "py"))
from fractions import Fraction as F
from mpmath import mp, nstr
mp.dps = 200
import sunrise as su

NAMES = ["S211", "S121", "S112", "S111", "S110", "S101", "S011"]
# first eps coefficients quoted in the 2021 notes, used as a regression check
REFERENCE = {
    "000": {"S211": [0.344046, -0.251313, 0.626155], "S111": [1.23829, -3.67432, 9.96739]},
    "X00": {"S211": [-0.0265524, 0.4182 - 0.0834168j, -0.216041 + 1.31381j],
            "S111": [-0.417213, 0.365541 - 1.31071j, 1.90333 + 1.14838j]},
    "XX0": {"S211": [0.00986788, -0.00958171, 0.0317403], "S111": [0.0747367, -0.0341737, -0.0449166]},
    "XXX1": {"S211": [-0.0358587, 0.0274906, 0.202006], "S111": [0.097838, -0.241355, -0.0553656]},
    "XXX2": {"S211": [-0.0045356, -0.173499, -0.327872], "S111": [0.0490867, 0.0998171, -0.05978]},
}
CASES = [
    ("000", su.start_uncut, su.point(F(-1, 2), 1, 2, 3), 1),
    ("X00", su.start_one_line, su.point(F(1, 2), -1, -2, -3), 0),
    ("XX0", su.start_two_line, su.point(-20, F(-5, 2), F(-4, 3), F(-5, 4)), 0),
    ("XXX1", su.start_max1, su.point(F(1, 2), -1, -2, -3), 0),
    ("XXX2", su.start_max2, su.point(-8, -1, F(-11, 10), F(-12, 10)), 0),
]


def main():
    ok = True
    for cut, start, target, power in CASES:
        p0, v = start()
        w = su.to_default(su.move(v, p0, target, None, "sample " + cut), power)
        print("\n%s at p^2 = %s, m_i^2 = (%s, %s, %s)" % (
            cut, target["psq"], target["m1sq"], target["m2sq"], target["m3sq"]))
        for name, series in zip(NAMES, w):
            lowest = min(series)
            keys = [k for k in sorted(series) if k <= lowest + 2 + (2 if lowest < 0 else 0)]
            if all(abs(series[k]) < 1e-60 for k in keys):
                print("  %s = 0" % name); continue
            print("  %s = %s" % (name, "  ".join("[eps^%d] %s" % (k, nstr(series[k], 8)) for k in keys)))
            for k, ref in enumerate(REFERENCE.get(cut, {}).get(name, [])):
                if abs(series[k] - ref) > 2e-5 * max(1, abs(ref)):
                    ok = False
                    print("     MISMATCH with the 2021 value", ref)
    print("\nAll sample values agree with the 2021 notes." if ok else "\nMISMATCHES FOUND")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
