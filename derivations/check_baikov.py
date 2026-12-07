#!/usr/bin/env python3
"""Compare the first maximal cut, transported with DiffExp from its boundary
condition, with a direct numerical integration of the Baikov representation
at an unequal-mass point (eps^0 and eps^1 of all four top-sector integrals).
"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "py"))
from fractions import Fraction as F
from mpmath import mp, mpf, quad, sqrt, pi, gamma, euler, exp, diff, nstr
mp.dps = 200
import sunrise as su

# Minkowski point: p^2 = -1/10, m_i^2 = -(1, 6/5, 11/10)
POINT = su.point(F(-1, 10), -1, F(-6, 5), F(-11, 10))


def baikov(eps, which):
    """Minkowski maximal cut on the interval (a3, a4); M_i = -m_i^2 > 0 and
    x = -p^2 > 0.  `which` selects S111 or a dotted integral."""
    M1, M2, M3, x = mpf(1), mpf(6) / 5, mpf(11) / 10, mpf(1) / 10
    a1, a2 = (sqrt(M1) - sqrt(M2)) ** 2, (sqrt(M1) + sqrt(M2)) ** 2
    a3, a4 = (sqrt(M3) - sqrt(x)) ** 2, (sqrt(M3) + sqrt(x)) ** 2
    assert a1 < a3 < a4 < a2
    nu = mpf(1) / 2 + eps
    B1 = lambda s: (s - a1) * (a2 - s) / 4
    B2 = lambda s: (s - a3) * (a4 - s) / 4
    extra = {"S111": lambda s: 1,
             "S211": lambda s: -nu * (s - M1 + M2) / (2 * B1(s)),
             "S121": lambda s: -nu * (s + M1 - M2) / (2 * B1(s)),
             "S112": None}[which]
    pref = exp(2 * euler * eps) * x ** eps / (4 * pi * gamma(mpf(1) / 2 - eps) ** 2)
    if which == "S112":
        # d/dM3 acts on B2 only; integrate by differentiating numerically
        def undotted(m3):
            b3, b4 = (sqrt(m3) - sqrt(x)) ** 2, (sqrt(m3) + sqrt(x)) ** 2
            g = lambda t: ((b3 + (b4 - b3) * t) ** eps
                           * B1(b3 + (b4 - b3) * t) ** (-nu)
                           * ((b4 - b3) ** 2 * t * (1 - t) / 4) ** (-nu) * (b4 - b3))
            return pref * quad(g, [0, mpf(1) / 2, 1])
        return diff(undotted, M3)      # S112 = -d/dm3^2 S111 = +d/dM3 S111
    f = lambda s: s ** eps * B1(s) ** (-nu) * B2(s) ** (-nu) * extra(s)
    return pref * quad(f, [a3, (a3 + a4) / 2, a4])


def main():
    p0, v = su.start_max1()                       # p^2 = 1/10, m_i^2 = -1
    v = su.move(v, p0, su.point(F(-1, 10), -1), {"psq": F(4, 5)}, "baikov check a")
    v = su.move(v, su.point(F(-1, 10), -1), POINT, None, "baikov check b")
    s = su.to_default(v)
    transported = {"S211": s[0], "S121": s[1], "S112": s[2], "S111": s[3]}
    mp.dps = 30
    worst = 0
    for name in ("S111", "S211", "S121", "S112"):
        direct = [baikov(mpf(0), name), diff(lambda e: baikov(e, name), 0)]
        for k in (0, 1):
            dev = abs(direct[k] - transported[name][k])
            worst = max(worst, dev)
            print("%s eps^%d: Baikov %s   DiffExp %s" % (
                name, k, nstr(direct[k], 14), nstr(transported[name][k].real, 14)))
    # contour 2: S111 at eps^0, at m_i^2 = -(1, 11/10, 12/10), p^2 = -8
    mp.dps = 200
    p0, v = su.start_max2()
    v = su.move(v, p0, su.point(-8, -1, F(-11, 10), F(-12, 10)), None, "baikov check contour 2")
    mp.dps = 30
    M1, M2, M3, X = mpf(1), mpf(11) / 10, mpf(12) / 10, mpf(8)
    a1, a2 = (sqrt(M1) - sqrt(M2)) ** 2, (sqrt(M1) + sqrt(M2)) ** 2
    a3, a4 = (sqrt(M3) - sqrt(X)) ** 2, (sqrt(M3) + sqrt(X)) ** 2
    assert a1 < a3 < a2 < a4
    direct = quad(lambda s: 4 / sqrt((s - a1) * (a2 - s) * (s - a3) * (a4 - s)),
                  [a3, (a3 + a2) / 2, a2]) / (4 * pi ** 2)
    print("contour 2, S111 eps^0: Baikov %s   DiffExp %s" % (nstr(direct, 14), nstr(v[3][0].real, 14)))
    worst = max(worst, abs(direct - v[3][0]))
    print("largest deviation:", nstr(worst, 3))
    return 0 if worst < mpf(10) ** -10 else 1


if __name__ == "__main__":
    sys.exit(main())
