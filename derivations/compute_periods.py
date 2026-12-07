#!/usr/bin/env python3
"""Transport the eleven sunrise contours to the boundary point p^2 -> 0+,
m_i^2 = 1 and store the normalised periods of the canonical basis there.

Output: output/results/period_columns.json
"""
import os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "py"))
from mpmath import mp, pi, nstr
mp.dps = 200
import sunrise as su, boundary_point as bp, diffexp as dx, results
from epsseries import Ser

# rescalings of the contours (see the paper): gamma~ = NORM * gamma
NORM = {"000": Ser.const(1),
        "X00": Ser([1], -1), "0X0": Ser([1], -1), "00X": Ser([1], -1),
        "XX0": Ser([1j * pi], -1), "X0X": Ser([1j * pi], -1), "0XX": Ser([1j * pi], -1),
        "XXX1": Ser([1j * pi], -2), "XXX2": Ser([pi**2], -1),
        "XXX3": Ser([pi**2], -1), "XXX4": Ser([pi**2], -1)}
PARENT = {"0X0": "X00", "00X": "X00", "X0X": "XX0", "0XX": "XX0"}


def main():
    E = dx.SETTINGS["eps_order"]
    raw = {}
    for cut in su.CUTS:
        t = time.time()
        if cut in PARENT:
            values, pp = su.permute(raw[PARENT[cut]][0], cut), raw[PARENT[cut]][1]
        elif cut == "XXX4":
            values, pp = su.column_max4()
        else:
            values, pp = su.column(cut)
        raw[cut] = (values, pp)
        col = bp.canonical(bp.leading_coefficients(values), NORM[cut], pp)
        results.check_no_poles(col, cut)
        order = (su.MAX4_ORDER if cut == "XXX4" else E) - 1
        results.save(cut, col, order)
        print("%-5s %5.1fs  leading: %s" % (cut, time.time() - t,
              "  ".join(nstr(s.coeff(0), 5) for s in col)), flush=True)


if __name__ == "__main__":
    main()
