"""Expansion of a solution around the boundary point p^2 = x -> 0+, m_i^2 = 1.

Near x = 0 every solution of the differential equations has the form

    f(x) = (1 + O(x)) exp(log(x) R(eps)) c(eps),

with R the residue matrix of the connection at p^2 = 0.  The vector c collects
the coefficients of x^0 log(x)^0 and is what we call the value at the boundary
point.  It is obtained from the numerical value of f at p^2 = 1/10 by solving
a linear system against seven solutions with c = unit vectors.
"""
from fractions import Fraction as F
from mpmath import mp, mpf, mpc, matrix, log, sqrt, pi, lu_solve
import de_system as ds
import diffexp as dx
import epsseries as es
from epsseries import Ser

X0 = F(1, 10)
_cache = {}


def to_mp(q):
    q = F(q)
    return mpf(q.numerator) / q.denominator


def residue():
    """Exact residue matrices (R0, R1) at p^2 = 0, with R = R0 + eps R1."""
    if "res" not in _cache:
        xi = F(1, 10**60)
        pt = {"psq": xi, "m1sq": F(1), "m2sq": F(1), "m3sq": F(1)}
        s = dx.system()
        out = []
        for k in ("0", "1"):
            out.append([[(ds.evaluate(s["psq"][k][i][j], pt) * xi).limit_denominator(10**6)
                         for j in range(7)] for i in range(7)])
        _cache["res"] = out
    return _cache["res"]


def fundamental():
    """Phi[k][i][j]: eps^k coefficient of component i of the solution whose
    x^0 log^0 coefficient is the unit vector e_j (x = 10 p^2)."""
    if "phi" not in _cache:
        E = dx.SETTINGS["eps_order"]
        paths = {"psq": "x/10", "m1sq": "1", "m2sq": "1", "m3sq": "1"}
        phi = [matrix(7, 7) for _ in range(E + 1)]
        for j in range(7):
            cons = [(i, e, 0, 0, mpf(int(i == j and e == 0))) for i in range(7) for e in range(E + 1)]
            v = dx.from_asymptotics(cons, {i: 0 for i in range(7)}, paths, "unit %d" % j,
                                    constants={"m1sq": 1, "m2sq": 1, "m3sq": 1})
            for k in range(E + 1):
                for i in range(7):
                    phi[k][i, j] = v[i][k]
        _cache["phi"] = phi
    return _cache["phi"]


def _exp_log10_residue():
    """exp(log(10) R(eps))^{-1}-free conversion matrix as a list over eps orders.

    The solutions above are normalised with respect to x = 10 p^2; this
    converts the x^0 log(x)^0 coefficients to those of log(p^2)^0."""
    if "conv" not in _cache:
        E = dx.SETTINGS["eps_order"]
        r0, r1 = residue()
        R = [matrix([[to_mp(q) for q in row] for row in r0]),
             matrix([[to_mp(q) for q in row] for row in r1])]
        a = -log(mpf(10))  # log(p^2) = log(x) - log(10)
        term = [mp.eye(7)] + [matrix(7, 7) for _ in range(E)]
        total = [m.copy() for m in term]
        for n in range(1, 400):
            new = [matrix(7, 7) for _ in range(E + 1)]
            for k in range(E + 1):
                new[k] = term[k] * R[0]
                if k >= 1:
                    new[k] += term[k - 1] * R[1]
                new[k] *= a / n
            term = new
            for k in range(E + 1):
                total[k] += term[k]
            if max(mp.norm(m, 1) for m in term) < mpf(10) ** (-mp.dps):
                break
        _cache["conv"] = total
    return _cache["conv"]


def leading_coefficients(values):
    """c(eps): x^0 log(p^2)^0 coefficients of the solution with the given
    values f[component][eps order] at p^2 = 1/10, m_i^2 = 1."""
    E = dx.SETTINGS["eps_order"]
    phi = fundamental()
    cx = []
    for k in range(E + 1):
        rhs = matrix([values[i][k] for i in range(7)])
        for l in range(k):
            rhs -= phi[k - l] * cx[l]
        cx.append(lu_solve(phi[0], rhs))
    conv = _exp_log10_residue()
    # f|_{x^0} = exp(log(x) R) cx = exp(log(p^2) R) exp(log(10) R) cx
    inv = _series_inverse(conv)
    cy = []
    for k in range(E + 1):
        cy.append(sum((inv[k - l] * cx[l] for l in range(k + 1)), matrix(7, 1)))
    return [[cy[k][i] for k in range(E + 1)] for i in range(7)]


def _series_inverse(ms):
    inv = [ms[0] ** -1]
    for k in range(1, len(ms)):
        acc = matrix(7, 7)
        for l in range(1, k + 1):
            acc += ms[l] * inv[k - l]
        inv.append(-inv[0] * acc)
    return inv


def canonical(c, normalisation, prefactor_power=0):
    """Canonical basis B_1..B_7 at the boundary point, times a normalisation.

    c: f-basis coefficients [component][eps order] (possibly carrying an
    overall eps^prefactor_power); normalisation: an eps series.  Returns a
    list of seven Ser objects.
    """
    E = len(c[0])
    f = [Ser(row + [0] * (es.N - E), -prefactor_power) for row in c]
    eps = Ser.eps()
    s111 = f[3] * (1 + 2 * eps).inv()
    r3 = sqrt(mpf(3))
    b = [eps * f[5], eps * f[6], eps * f[4],
         (r3 / 2) * eps**2 * s111,
         eps * (2 * f[2] - f[1] - f[0]),
         eps * (f[1] - f[0]),
         (r3 / 4) * eps * (2 * (f[0] + f[1] + f[2]) - (5 * eps + 2) * s111)]
    return [x * normalisation for x in b]
