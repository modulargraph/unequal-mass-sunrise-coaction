#!/usr/bin/env python3
"""Checks on the stored period columns (output/results/period_columns.json).

1. The leading period matrix, its rank, the relations between the contours
   and the contours dual to the canonical integrands.
2. Identities between cuts and discontinuities that hold exactly, order by
   order in eps.
3. Relations that hold only modulo i*pi: every coefficient of the residual
   is fitted by PSLQ to products of pi, log 3, Cl_2(pi/3), zeta(3), ... and
   it is checked that all terms without a factor of pi are absent.
"""
import itertools, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "py"))
from fractions import Fraction as F
from mpmath import mp, mpf, mpc, pi, log, zeta, polylog, sqrt, nstr, pslq, identify
mp.dps = 105
import results

CUTS = ["000", "X00", "0X0", "00X", "XX0", "X0X", "0XX", "XXX1", "XXX2", "XXX3", "XXX4"]
C = {k: results.load(k) for k in results.load_raw()}
MAX_PSLQ_ORDER = int(os.environ.get("SUNRISE_PSLQ_ORDER", "4"))


def combination(terms):
    n = min(C[k][1] for k, _ in terms) + 1
    return [[sum(mpf(F(c).numerator) / F(c).denominator * C[k][0][i][e] for k, c in terms)
             for e in range(n)] for i in range(7)]


def rational(z, tol=mpf(10) ** -90):
    """Complex number -> (Fraction re, Fraction im)."""
    out = []
    for x in (z.real, z.imag):
        q = F(int(mp.nint(x * 720)), 720)
        assert abs(x - mpf(q.numerator) / q.denominator) < tol, x
        out.append(q)
    return tuple(out)


def show(q):
    re, im = q
    if im == 0:
        return str(re)
    if re == 0:
        return {1: "i", -1: "-i"}.get(im, "%s i" % im)
    return "%s%+s i" % (re, im)


# ---------------------------------------------------------------- part 1
def leading_matrix():
    return [[rational(C[c][0][i][0]) for c in CUTS] for i in range(7)]


def cmul(a, b):
    return (a[0] * b[0] - a[1] * b[1], a[0] * b[1] + a[1] * b[0])


def csub(a, b):
    return (a[0] - b[0], a[1] - b[1])


def cinv(a):
    n = a[0] ** 2 + a[1] ** 2
    return (a[0] / n, -a[1] / n)


ZERO, ONE = (F(0), F(0)), (F(1), F(0))


def rref(m):
    m = [row[:] for row in m]
    pivots, r = [], 0
    for c in range(len(m[0])):
        p = next((i for i in range(r, len(m)) if m[i][c] != ZERO), None)
        if p is None:
            continue
        m[r], m[p] = m[p], m[r]
        inv = cinv(m[r][c])
        m[r] = [cmul(inv, x) for x in m[r]]
        for i in range(len(m)):
            if i != r and m[i][c] != ZERO:
                m[i] = [csub(x, cmul(m[i][c], y)) for x, y in zip(m[i], m[r])]
        pivots.append(c)
        r += 1
    return m, pivots


def part1(out):
    P = leading_matrix()
    out("Leading period matrix P^(0) (rows omega_1..omega_7, columns %s):" % " ".join(CUTS))
    for row in P:
        out("   " + "  ".join("%6s" % show(q) for q in row))
    red, pivots = rref(P)
    out("rank = %d;  pivot columns: %s" % (len(pivots), " ".join(CUTS[c] for c in pivots)))
    free = [c for c in range(len(CUTS)) if c not in pivots]
    out("Relations between the columns at leading order:")
    for c in free:
        terms = ["%s" % CUTS[c]] + ["%s (%s)" % ("-" , show(red[r][c]) + " " + CUTS[p])
                                     for r, p in enumerate(pivots) if red[r][c] != ZERO]
        out("   " + " ".join(terms) + " = 0")
    # dual contours from the independent set used in the paper
    sel = ["X00", "0X0", "00X", "XXX1", "XXX2", "XXX3", "XXX4"]
    sub = [[P[i][CUTS.index(c)] for c in sel] + [ONE if i == j else ZERO for j in range(7)] for i in range(7)]
    red, pivots = rref(sub)
    assert pivots == list(range(7))
    inverse = [row[7:] for row in red]          # inverse[a][i]
    out("Dual contours (Gamma_i with  int_{Gamma_i} omega_j = delta_ij + O(eps)):")
    for i in range(7):
        terms = ["(%s) %s" % (show(inverse[a][i]), sel[a]) for a in range(7) if inverse[a][i] != ZERO]
        out("   Gamma_%d = %s" % (i + 1, " + ".join(terms)))
    out("Dual integrands (Omega_a with int_{gamma_a} Omega_b = delta_ab + O(eps), a in %s):" % " ".join(sel))
    for a in range(7):
        terms = ["(%s) omega_%d" % (show(inverse[a][i]), i + 1) for i in range(7) if inverse[a][i] != ZERO]
        out("   Omega_%s = %s" % (sel[a], " + ".join(terms)))


# ---------------------------------------------------------------- part 2
EXACT = [
    ("Disc_m1 = X00", [("Disc_m1", 1), ("X00", -1)]),
    ("Disc_m2 = 0X0", [("Disc_m2", 1), ("0X0", -1)]),
    ("Disc_m3 = 00X", [("Disc_m3", 1), ("00X", -1)]),
    ("i pi eps Disc_m1 Disc_m2 = XX0", [("XX0_from_Disc_m1_Disc_m2", 1), ("XX0", -1)]),
    ("Disc_p (unequal masses) = Disc_p (equal masses)", [("Disc_p_unequal", 1), ("Disc_p_equal", -1)]),
    ("Disc_p = -4 XXX2_direct", [("Disc_p_equal", 1), ("XXX2_direct", 4)]),
]


def part2(out):
    out("\nIdentities that hold exactly (largest deviation per order eps^0, eps^1, ...):")
    for name, terms in EXACT:
        r = combination(terms)
        dev = [max(abs(r[i][e]) for i in range(7)) for e in range(len(r[0]))]
        assert max(dev) < mpf(10) ** -90, name
        out("   %-48s %s" % (name, " ".join(nstr(d, 2) for d in dev)))


# ---------------------------------------------------------------- part 3
def generators():
    z = mp.exp(1j * pi / 3)
    li3, li4 = polylog(3, 1j * sqrt(3)), polylog(4, 1j * sqrt(3))
    return {  # name: (weight, value)
        "pi": (1, pi), "log3": (1, log(3)),
        "Cl2": (2, polylog(2, z).imag),
        "zeta3": (3, zeta(3)), "ReLi3": (3, li3.real), "ImLi3": (3, li3.imag),
        "Cl4": (4, polylog(4, z).imag), "ReLi4": (4, li4.real), "ImLi4": (4, li4.imag)}


def monomials(weight, gens):
    names = sorted(gens)
    found = []

    def rec(start, left, current):
        if left == 0:
            found.append(tuple(current)); return
        for k in range(start, len(names)):
            w = gens[names[k]][0]
            if w <= left:
                rec(k, left - w, current + [names[k]])
    rec(0, weight, [])
    return found


def fit(x, weight, gens):
    """Write the real number x as a rational combination of weight-`weight`
    monomials.  Returns {monomial: Fraction}."""
    if abs(x) < mpf(10) ** -85:
        return {}
    basis = monomials(weight, gens)
    vals = [mp.fprod(gens[g][1] for g in mono) for mono in basis]
    rel = pslq([x] + vals, tol=mpf(10) ** -80, maxcoeff=10**7, maxsteps=10**6)
    if rel is None or rel[0] == 0:
        raise ArithmeticError("no relation found at weight %d for %s" % (weight, nstr(x, 20)))
    return {mono: F(-c, rel[0]) for mono, c in zip(basis, rel[1:]) if c != 0}


MOD_I_PI = [
    ("2*000 - X00 - 0X0 - 00X", [("000", 2), ("X00", -1), ("0X0", -1), ("00X", -1)]),
    ("XX0 - X0X", [("XX0", 1), ("X0X", -1)]),
    ("XX0 - 0XX", [("XX0", 1), ("0XX", -1)]),
    ("3*XX0 + 2*XXX2", [("XX0", 3), ("XXX2", 2)]),
    ("XXX2 + XXX2_direct", [("XXX2", 1), ("XXX2_direct", 1)]),
    ("Disc_p - 4*XXX2", [("Disc_p_equal", 1), ("XXX2", -4)]),
    ("2*000 - Disc_m_equal + Disc_p", [("000", 2), ("Disc_m_equal", -1), ("Disc_p_equal", 1)]),
]


def part3(out):
    gens = generators()
    out("\nRelations modulo i*pi, through eps^%d." % MAX_PSLQ_ORDER)
    out("For each relation: number of non-zero coefficients fitted, and whether")
    out("any term without a factor of pi survives.")
    for name, terms in MOD_I_PI:
        r = combination(terms)
        fitted, bad, first = 0, [], None
        for e in range(0, MAX_PSLQ_ORDER + 1):
            for i in range(7):
                for part, x in (("Re", r[i][e].real), ("Im", r[i][e].imag)):
                    try:
                        sol = fit(x, e, gens) if e > 0 else ({} if abs(x) < mpf(10) ** -85 else {(): F(1)})
                    except ArithmeticError as err:
                        bad.append("eps^%d omega_%d %s: %s" % (e, i + 1, part, err)); continue
                    if sol:
                        fitted += 1
                        if first is None:
                            first = "eps^%d omega_%d %s = %s" % (e, i + 1, part, " ".join(
                                "%+s %s" % (c, "*".join(m)) for m, c in sorted(sol.items())))
                    for mono in sol:
                        if "pi" not in mono:
                            bad.append("eps^%d omega_%d %s contains %s" % (e, i + 1, part, "*".join(mono) or "1"))
        status = "holds modulo i*pi" if not bad else "FAILS: " + "; ".join(bad[:3])
        out("   %-32s %3d coefficients; %s" % (name, fitted, status))
        if first:
            out("        first non-zero term: " + first)


def main():
    lines = []

    def out(text):
        print(text, flush=True)
        lines.append(text)
    part1(out)
    part2(out)
    part3(out)
    path = os.path.join(os.path.dirname(results.FILE), "relations.txt")
    open(path, "w").write("\n".join(lines) + "\n")


if __name__ == "__main__":
    main()
