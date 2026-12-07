#!/usr/bin/env python3
"""Direct numerical integration against the transported boundary conditions.

The closed-form boundary conditions are derived in the paper.  Here the
solutions that DiffExp builds from them are compared, at unequal-mass points,
with integral representations that do not use the differential equations:

  uncut         Feynman-parameter integral
  XX0           Baikov representation with propagators 1 and 2 cut
  XXX3          Baikov representation on the interval (0, a1)

(Contours 1 and 2 are covered by check_baikov.py, and the one-propagator cuts
by the discontinuity in a mass, compute_discontinuities.py.)
Each comparison is made for the eps^0 and eps^1 coefficients.
"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "py"))
from fractions import Fraction as F
from mpmath import mp, mpf, mpc, quad, sqrt, pi, log, sin, cos, nstr
mp.dps = 200
import sunrise as su

WORST = [mpf(0)]


def report(name, direct, transported):
    dev = abs(direct - transported)
    WORST[0] = max(WORST[0], dev)
    print("  %-22s direct %-34s DiffExp %-34s" % (name, nstr(direct, 12), nstr(transported, 12)))


def uncut():
    """S111 = N Gamma(1+2 eps) int U^(3 eps) F^(-1-2 eps), with x3 = 1."""
    target = su.point(F(-1, 2), 1, 2, 3)
    p0, v = su.start_uncut()
    s = su.to_default(su.move(v, p0, target, None, "sample 000"), 1)[3]
    mp.dps = 15
    X, m1, m2, m3 = mpf(1) / 2, mpf(1), mpf(2), mpf(3)

    def integrand(order):
        def f(t1, t2):
            x1, x2 = t1 / (1 - t1), t2 / (1 - t2)
            U = x1 * x2 + x1 + x2
            Fp = X * x1 * x2 + U * (m1 * x1 + m2 * x2 + m3)
            w = 1 / Fp / ((1 - t1) * (1 - t2)) ** 2
            return w if order == 0 else w * (3 * log(U) - 2 * log(Fp))
        return f
    print("uncut, m_i^2 = (1,2,3), p^2 = -1/2")
    for k in (0, 1):      # N Gamma(1+2 eps) = 1 + O(eps^2)
        report("S111 eps^%d" % k, quad(integrand(k), [0, 1], [0, 1]), s[k])
    mp.dps = 200


def two_line():
    """Residues at D1 = D2 = 0; the third propagator is integrated over the
    region where both Baikov polynomials are positive."""
    target = su.point(-20, F(-5, 2), F(-4, 3), F(-5, 4))
    p0, v = su.start_two_line()
    s = su.to_default(su.move(v, p0, target, None, "sample XX0"), 0)[3]
    mp.dps = 15
    M1, M2, M3, X = mpf(5) / 2, mpf(4) / 3, mpf(5) / 4, mpf(20)
    a1, a2 = (sqrt(M1) - sqrt(M2)) ** 2, (sqrt(M1) + sqrt(M2)) ** 2
    assert a2 < (sqrt(X) - sqrt(M3)) ** 2

    def f(order):
        def g(phi, theta):
            sv = a1 + (a2 - a1) * sin(phi) ** 2
            B1 = ((a2 - a1) * sin(phi) * cos(phi)) ** 2 / 4
            w = 1 / (sv + X - M3 - 2 * sqrt(sv * X) * cos(theta))
            return w if order == 0 else w * (-log(B1) - 2 * log(sin(theta)))
        return g
    pre = 4 / (2 * pi ** 2)
    c0 = pre * quad(f(0), [0, pi / 2], [0, pi])
    c1 = pre * quad(f(1), [0, pi / 2], [0, pi]) - 4 * log(2) * c0
    print("cut XX0, m_i^2 = (-5/2,-4/3,-5/4), p^2 = -20")
    report("S111 eps^0", c0, s[0])
    report("S111 eps^1", c1, s[1])
    mp.dps = 200


def contour3():
    """Interval (0, a1), where B1 < 0 and B2 < 0.  Each factor
    B_i^(-1/2-eps) is taken on the principal branch, which gives the overall
    factor (-1)^(-1-2 eps) = -exp(-2 pi i eps)."""
    target = su.point(F(-1, 5), -1, -2, F(-3, 2))
    p0, v = su.start_max3()
    s = su.to_default(su.move(v, p0, target, None, "bc check XXX3"), 0)
    mp.dps = 20
    M1, M2, M3, X = mpf(1), mpf(2), mpf(3) / 2, mpf(1) / 5
    a1, a2 = (sqrt(M1) - sqrt(M2)) ** 2, (sqrt(M1) + sqrt(M2)) ** 2
    a3, a4 = (sqrt(M3) - sqrt(X)) ** 2, (sqrt(M3) + sqrt(X)) ** 2
    assert 0 < a1 < a3 < a4 < a2
    absB = lambda sv: (a1 - sv) * (a2 - sv) * (a3 - sv) * (a4 - sv) / 16
    B2 = lambda sv: -(a3 - sv) * (a4 - sv) / 4
    dot3 = lambda sv: -(sv + X - M3) / (2 * B2(sv))      # times (1/2 + eps)
    L = lambda sv: log(sv) - log(absB(sv))
    pts = [0, a1 / 2, a1]
    I0 = quad(lambda sv: absB(sv) ** -0.5, pts)
    I1 = quad(lambda sv: absB(sv) ** -0.5 * L(sv), pts)
    J0 = quad(lambda sv: absB(sv) ** -0.5 * dot3(sv), pts)
    J1 = quad(lambda sv: absB(sv) ** -0.5 * dot3(sv) * L(sv), pts)
    # -exp(-2 pi i eps) N X^eps / (4 pi Gamma(1/2-eps)^2)
    #    = -(1/(4 pi^2)) (1 + eps (log X - 4 log 2 - 2 pi i) + ...)
    k1 = log(X) - 4 * log(2) - 2j * pi
    pre = -1 / (4 * pi ** 2)
    print("contour 3, m_i^2 = (-1,-2,-3/2), p^2 = -1/5")
    report("S111 eps^0", pre * I0, s[3][0])
    report("S111 eps^1", pre * (I1 + k1 * I0), s[3][1])
    report("S112 eps^0", pre * J0 / 2, s[2][0])
    report("S112 eps^1", pre * (J1 / 2 + k1 * J0 / 2 + J0), s[2][1])
    mp.dps = 200


def main():
    uncut()
    two_line()
    contour3()
    print("largest deviation:", nstr(WORST[0], 3))
    return 0 if WORST[0] < mpf(10) ** -9 else 1


if __name__ == "__main__":
    sys.exit(main())
