"""Boundary conditions and transport of the sunrise cuts.

Basis used for all transports (as in the original notes):

    f = (S211, S121, S112, (1+2 eps) S111, eps S110, eps S101, eps S011).

Kinematic variables: psq = p^2, m1sq, m2sq, m3sq (Minkowski conventions).
"""
from fractions import Fraction as F
from mpmath import mp, mpf, mpc, euler, pi, factorial, log
import epsseries as es
from epsseries import Ser, gamma, gamma1, exp_lin, power, cos_pi
import diffexp as dx

V = dx.VARIABLES
CUTS = ["000", "X00", "0X0", "00X", "XX0", "X0X", "0XX", "XXX1", "XXX2", "XXX3", "XXX4"]


def point(psq, m1, m2=None, m3=None):
    m2 = m1 if m2 is None else m2
    m3 = m1 if m3 is None else m3
    return {"psq": F(psq), "m1sq": F(m1), "m2sq": F(m2), "m3sq": F(m3)}


def expand(rows, kappa=1):
    """Asymptotic terms -> diffexp constraints.

    rows: {row: [(p, a, series), ...]} meaning  sum series * y^(p + a eps),
    where the path parameter x is related to y by y = kappa*x.
    """
    E = dx.SETTINGS["eps_order"]
    tiny = mpf(10) ** (-mp.dps + 20)
    kappa = mpf(F(kappa).numerator) / F(kappa).denominator
    out = []
    for r, terms in rows.items():
        acc = {}
        for p, a, ser in terms:
            ser = ser * (kappa ** p) * exp_lin(a * log(kappa))
            for k in range(E + 6):
                s = ser * Ser([mpf(a) ** k / factorial(k)], k)
                for e in range(s.val, E + 1):
                    val = s.coeff(e)
                    if val != 0:
                        acc[(e, p, k)] = acc.get((e, p, k), 0) + val
        for (e, p, k), val in sorted(acc.items()):
            if abs(val) > tiny:
                assert e >= 0, "uncancelled pole in eps: %r" % ((r, e, p, k),)
                out.append((r, e, p, k, val))
    return out


def norm():
    return exp_lin(2 * euler)          # e^{2 gamma_E eps}


EPS = Ser.eps()
IDENT = [[F(int(i == j)) for j in range(7)] for i in range(7)]


def _matrix(rows3):
    m = [row[:] for row in IDENT]
    for i, r in enumerate(rows3):
        m[i] = [F(x) for x in r]
    return m

# g = (S211+S121, S121-S112, S211, ...)
M_ONE_LINE = _matrix([[1, 1, 0, 0, 0, 0, 0], [0, 1, -1, 0, 0, 0, 0], [1, 0, 0, 0, 0, 0, 0]])
# g = (S211-S121, S211-S112, S211, ...)
M_SYMMETRIC = _matrix([[1, -1, 0, 0, 0, 0, 0], [1, 0, -1, 0, 0, 0, 0], [1, 0, 0, 0, 0, 0, 0]])

ZERO = 4  # cutoff used for components that vanish identically


def start_uncut():
    """eps*f for the uncut integral at p^2=-1, m_i^2=1 (from p^2 = -1/x)."""
    n = norm()
    dot = [(1, 1, n * EPS**3 * gamma(-1)**2 * gamma(1)**2 / gamma(-2)),
           (1, 0, 2 * n * EPS**2 * gamma(1)**2)]
    s111 = [(1, 1, 12 * n * EPS**2 * (1 + 2 * EPS) * gamma(-1) * gamma(1) * gamma(2) * cos_pi()),
            (1, 2, 2 * n * EPS**2 * (1 + 2 * EPS) * gamma(-1)**3 * gamma(2) / gamma(-3)),
            (1, 0, 3 * n * EPS * (1 + 2 * EPS) * gamma(1)**2)]
    tad = [(0, 0, n * EPS**2 * gamma(1)**2)]
    rows = {0: dot, 1: dot, 2: dot, 3: s111, 4: tad, 5: tad, 6: tad}
    cut = {0: F(3, 2), 1: F(3, 2), 2: F(3, 2), 3: F(3, 2), 4: F(1, 2), 5: F(1, 2), 6: F(1, 2)}
    paths = {"psq": "-1/x", "m1sq": "1", "m2sq": "1", "m3sq": "1"}
    v = dx.from_asymptotics(expand(rows), cut, paths, "000",
                            constants={"m1sq": 1, "m2sq": 1, "m3sq": 1})
    return point(-1, 1), v


def start_one_line():
    """f for the cut of propagator 1 at p^2=1, m_i^2=-1 (from p^2 = 1/x)."""
    n = norm() * exp_lin(1j * pi)
    hard = n * gamma(-1) * gamma(1) / gamma(-2)
    rows = {
        0: [(1, 1, -EPS * hard), (1, 0, -3 * n * gamma(1) / gamma(-1))],
        3: [(1, 1, (1 + 2 * EPS) * hard), (1, 0, (1 + 2 * EPS) * 2 * n * gamma(1) / (EPS * gamma(-1)))],
        4: [(0, 0, -n * gamma(1) / gamma(-1))],
        5: [(0, 0, -n * gamma(1) / gamma(-1))],
    }
    cut = {0: F(3, 2), 1: ZERO, 3: F(3, 2), 4: F(1, 2), 5: F(1, 2), 6: ZERO}
    paths = {"psq": "1/x", "m1sq": "-1", "m2sq": "-1", "m3sq": "-1"}
    g = dx.from_asymptotics(expand(rows), cut, paths, "X00",
                            matrix=(M_ONE_LINE, dx.inverse(M_ONE_LINE)),
                            constants={"m1sq": -1, "m2sq": -1, "m3sq": -1})
    return point(1, -1), dx.apply(dx.inverse(M_ONE_LINE), g)


def start_two_line():
    """f for the cut of propagators 1,2 at p^2=-30, m_i^2=-1 (from p^2=-1/x)."""
    n = norm()
    c = n / (EPS * gamma(-1)**2)
    rows = {0: [(1, 0, -c)], 1: [(1, 0, -c)],
            3: [(1, 0, (1 + 2 * EPS) * c / EPS)],
            4: [(0, 0, c)]}
    cut = {0: F(3, 2), 1: F(3, 2), 3: F(3, 2), 4: ZERO, 5: ZERO, 6: ZERO}
    paths = {"psq": "-30/x", "m1sq": "-1", "m2sq": "-1", "m3sq": "-1"}
    v = dx.from_asymptotics(expand(rows, kappa=F(1, 30)), cut, paths, "XX0",
                            constants={"m1sq": -1, "m2sq": -1, "m3sq": -1})
    return point(-30, -1), v


def start_max1():
    """First maximal cut at p^2=1/10, m_i^2=-1 (from p^2 = x -> 0+)."""
    n = norm()
    rows = {3: [(0, 0, (1 + 2 * EPS) * power(3, -1) * n / (mp.sqrt(3) * pi * gamma1(-2)))]}
    cut = {0: ZERO, 1: ZERO, 3: F(1, 2), 4: ZERO, 5: ZERO, 6: ZERO}
    paths = {"psq": "x/10", "m1sq": "-1", "m2sq": "-1", "m3sq": "-1"}
    g = dx.from_asymptotics(expand(rows, kappa=F(1, 10)), cut, paths, "XXX1",
                            matrix=(M_SYMMETRIC, dx.inverse(M_SYMMETRIC)),
                            constants={"m1sq": -1, "m2sq": -1, "m3sq": -1})
    return point(F(1, 10), -1), dx.apply(dx.inverse(M_SYMMETRIC), g)


def start_max2():
    """Second maximal cut at p^2=-8, m_i^2=-1 (from p^2 = x - 9, x -> 0+)."""
    n = norm()
    rows = {3: [(0, -2, -(1 + 2 * EPS) * power(3, 3) * n / (8 * mp.sqrt(3) * pi * EPS * gamma(-2)))]}
    cut = {0: ZERO, 1: ZERO, 3: F(1, 2), 4: ZERO, 5: ZERO, 6: ZERO}
    paths = {"psq": "x-9", "m1sq": "-1", "m2sq": "-1", "m3sq": "-1"}
    g = dx.from_asymptotics(expand(rows), cut, paths, "XXX2",
                            matrix=(M_SYMMETRIC, dx.inverse(M_SYMMETRIC)),
                            constants={"m1sq": -1, "m2sq": -1, "m3sq": -1})
    return point(-8, -1), dx.apply(dx.inverse(M_SYMMETRIC), g)


def start_max3():
    """Third maximal cut at p^2=-1/5, m_i^2=-1 (from p^2 = -x, x -> 0+)."""
    n = norm()
    c = exp_lin(-2j * pi) * n * EPS * gamma(-1) * gamma(1) / (4 * pi**2 * gamma(-2))
    rows = {0: [(0, 1, c)], 1: [(0, 1, -c)]}
    cut = {r: F(1, 2) for r in range(7)}
    paths = {"psq": "-x/5", "m1sq": "-1", "m2sq": "-1", "m3sq": "-1"}
    v = dx.from_asymptotics(expand(rows, kappa=F(1, 5)), cut, paths, "XXX3",
                            constants={"m1sq": -1, "m2sq": -1, "m3sq": -1})
    return point(F(-1, 5), -1), v


def move(values, start, end, bumps=None, label=""):
    return dx.transport(values, dx.line(start, end, bumps), label)


def to_default(values, prefactor_power=0):
    """f -> (S211,S121,S112,S111,S110,S101,S011) as Laurent series lists.

    Returns for each integral a dict {eps power: coefficient}.  The input may
    carry an overall factor eps^prefactor_power.
    """
    E = len(values[0])
    out = []
    one2 = (1 + 2 * EPS).inv()
    for i, row in enumerate(values):
        s = Ser(row + [0] * (es.N - E), -prefactor_power)
        if i == 3:
            s = s * one2
        if i >= 4:
            s = s * Ser([1], -1)
        out.append({e: s.coeff(e) for e in range(s.val, s.val + E - 1)})
    return out


# ---------------------------------------------------------------------------
# Transport of the ten equal-mass columns to p^2 = 1/10, m_i^2 = 1.
#
# A "bump" moves a variable off the real axis: psq into the upper half plane
# (p^2 + i delta), the masses into the lower half plane (m_i^2 - i delta).
# ---------------------------------------------------------------------------
TARGET = point(F(1, 10), 1)
MASSES_DOWN = {"m1sq": F(-2), "m2sq": F(-2), "m3sq": F(-2)}


def psq_over_zero(values, mass, label):
    """p^2 from -1/10 to +1/10, passing above p^2 = 0."""
    return move(values, point(F(-1, 10), mass), point(F(1, 10), mass), {"psq": F(4, 5)}, label)


def column(cut):
    """f-basis values at TARGET for one of the equal-mass contours.

    Returns (values, power of eps carried by the stored values)."""
    if cut == "000":
        p0, v = start_uncut()
        v = move(v, p0, point(F(-1, 10), 1), None, "000 a")
        return psq_over_zero(v, 1, "000 b"), 1
    if cut == "X00":
        p0, v = start_one_line()
        return move(v, p0, TARGET, MASSES_DOWN, "X00 a"), 0
    if cut == "XX0":
        p0, v = start_two_line()
        v = move(v, p0, point(-30, 1), MASSES_DOWN, "XX0 a")
        v = move(v, point(-30, 1), point(F(-1, 10), 1), None, "XX0 b")
        return psq_over_zero(v, 1, "XX0 c"), 0
    if cut == "XXX1":
        p0, v = start_max1()
        return move(v, p0, TARGET, MASSES_DOWN, "XXX1 a"), 0
    if cut == "XXX2":
        p0, v = start_max2()
        v = move(v, p0, point(F(-1, 2), -1), {"psq": F(4)}, "XXX2 a")
        v = move(v, point(F(-1, 2), -1), point(F(-1, 10), -1), None, "XXX2 b")
        v = psq_over_zero(v, -1, "XXX2 c")
        return move(v, point(F(1, 10), -1), TARGET, MASSES_DOWN, "XXX2 d"), 0
    if cut == "XXX3":
        p0, v = start_max3()
        v = move(v, p0, point(F(-1, 5), 1), MASSES_DOWN, "XXX3 a")
        v = move(v, point(F(-1, 5), 1), point(F(-1, 10), 1), None, "XXX3 b")
        return psq_over_zero(v, 1, "XXX3 c"), 0
    raise KeyError(cut)


def permute(values, cut):
    """Columns for the other one- and two-line cuts by relabelling the lines."""
    swap = {"0X0": (0, 1, 5, 6), "00X": (0, 2, 4, 6),      # lines 1<->2, 1<->3
            "0XX": (0, 2, 4, 6), "X0X": (1, 2, 4, 5)}[cut]  # lines 1<->3, 2<->3
    out = [row[:] for row in values]
    a, b, c, d = swap
    out[a], out[b] = values[b], values[a]
    out[c], out[d] = values[d], values[c]
    return out


# ---------------------------------------------------------------------------
# Fourth maximal cut: numerical boundary at an unequal-mass Euclidean point.
# ---------------------------------------------------------------------------
MAX4_START = point(-256, -1, -64, -16)
MAX4_ORDER = 5


def max4_boundary():
    """f at MAX4_START from output/boundaries/maximal_four_boundary.wl."""
    import os, re
    text = open(os.path.join(dx.ROOT, "output", "boundaries", "maximal_four_boundary.wl")).read()
    text = text[text.index('"MinkowskiSeriesCoefficients"'):]
    text = text[text.index("{"):]
    rows = re.findall(r"\{([^{}]*)\}", text)[:4]
    number = r"(-?\d+\.\d+)`\d+"
    table = []
    for row in rows:
        vals = []
        for item in dx.de_system._split(row):
            found = re.findall(number, item)
            vals.append(mpc(mpf(found[0]), mpf(found[1]) if len(found) > 1 else 0))
        assert len(vals) == MAX4_ORDER + 1
        table.append(vals)
    s111, s112, s121, s211 = table
    one2 = [1, 2] + [0] * (MAX4_ORDER - 1)       # (1 + 2 eps)
    f4 = [sum(one2[j] * s111[k - j] for j in range(k + 1)) for k in range(MAX4_ORDER + 1)]
    zero = [mpc(0)] * (MAX4_ORDER + 1)
    return [s211, s121, s112, f4, zero, zero, zero]


def column_max4():
    """Follow the straight line from MAX4_START to TARGET.  On it the real
    axis is crossed at m1^2=0, m3^2=0, m2^2=0 (each passed in the lower half
    plane) and finally at p^2=0 (passed in the upper half plane)."""
    def at(t):
        t = F(t)
        return {v: (1 - t) * MAX4_START[v] + t * TARGET[v] for v in V}
    stages = [(0, F(2, 5), None), (F(2, 5), F(3, 5), {"m1sq": F(-2, 5)}),
              (F(3, 5), F(93, 100), None), (F(93, 100), F(95, 100), {"m3sq": F(-3, 10)}),
              (F(95, 100), F(98, 100), None), (F(98, 100), F(99, 100), {"m2sq": F(-2, 5)}),
              (F(99, 100), F(9993, 10000), None), (F(9993, 10000), 1, {"psq": F(1, 2)})]
    v = max4_boundary()
    for k, (a, b, bump) in enumerate(stages):
        v = dx.transport(v, dx.line(at(a), at(b), bump), "XXX4 %d" % k, epsilon_order=MAX4_ORDER)
    pad = dx.SETTINGS["eps_order"] - MAX4_ORDER
    return [row + [mpc(0)] * pad for row in v], 0
