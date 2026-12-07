"""Thin Python driver for the DiffExp 2.2 command-line program.

Everything goes through `diffexp transport` and its JSON protocol
(vendor/diffexp_refactored/docs/transport-protocol.md).
"""
import json, os, subprocess, hashlib
from fractions import Fraction as F
from mpmath import mp, mpf, mpc
import de_system

ROOT = de_system.ROOT
EXECUTABLE = os.environ.get(
    "DIFFEXP_EXECUTABLE",
    os.path.join(ROOT, "vendor", "diffexp_refactored", "build", "diffexp"))
VARIABLES = de_system.VARIABLES
SETTINGS = dict(digits=160, eps_order=7, taylor_order=200, goal=90)
CACHE_DIR = os.environ.get("SUNRISE_CACHE_DIR", os.path.join(ROOT, "output", "cache"))
_system = None


def system():
    global _system
    if _system is None:
        _system = de_system.load()
    return _system


def num(z, digits=None):
    """mpmath number -> decimal string with a precision annotation.

    The annotation (Mathematica backtick syntax) tells diffexp that the
    number is known to `digits` digits rather than being an exact rational.
    """
    digits = digits or SETTINGS["digits"]
    z = mpc(z)
    def one(x):
        if x == 0:
            return "0"
        return "%s`%d" % (mp.nstr(x, digits + 5, min_fixed=-10**9, max_fixed=10**9), digits)
    if z.imag == 0:
        return one(z.real)
    if z.real == 0:
        return "(%s)*I" % one(z.imag)
    return "(%s)+(%s)*I" % (one(z.real), one(z.imag))


def frac(q):
    q = F(q)
    return "(%d/%d)" % (q.numerator, q.denominator)


def _complex(q):
    """Fraction or (re, im) pair -> exact expression string."""
    if isinstance(q, tuple):
        return "(%s+I*%s)" % (frac(q[0]), frac(q[1]))
    return frac(q)


def _diff(a, b):
    a = a if isinstance(a, tuple) else (F(a), F(0))
    b = b if isinstance(b, tuple) else (F(b), F(0))
    return (F(b[0]) - F(a[0]), F(b[1]) - F(a[1]))


def line(start, end, bumps=None):
    """Straight path from `start` to `end`.

    Points are dicts variable -> Fraction, or -> (re, im) for complex values.
    bumps: {variable: h} adds  i*h*x*(1-x)  to that variable, so that the
    path leaves the real axis into the upper (h>0) or lower (h<0) half plane.
    """
    paths = {}
    for v in VARIABLES:
        expr = "%s+%s*x" % (_complex(start[v]), _complex(_diff(start[v], end[v])))
        if bumps and v in bumps:
            expr += "+I*%s*x*(1-x)" % frac(bumps[v])
        paths[v] = expr
    return paths


def entries_for(paths, matrix=None, constants=None):
    """Connection entries for the variables that move along `paths`.

    matrix: optional pair (M, Minv) of rational 7x7 matrices; the system is
    then written for g = M f.  constants: variables to substitute by exact
    values in the expressions (used on lines where they do not move).
    """
    out = []
    sysm = system()
    for v in VARIABLES:
        if constants and v in constants:
            continue
        for k in ("0", "1"):
            a = sysm[v][k]
            if constants:
                a = [[e if e == "0" else _subs(e, constants) for e in r] for r in a]
            if matrix is not None:
                a = _transform(a, *matrix)
            for i in range(7):
                for j in range(7):
                    if a[i][j] != "0":
                        out.append({"row": i, "column": j, "epsilon": int(k),
                                    "variable": v, "expression": a[i][j]})
    return out


def _subs(expr, constants):
    for v, q in constants.items():
        expr = expr.replace(v, frac(q))
    return expr


def _transform(a, m, minv):
    out = [["0"] * 7 for _ in range(7)]
    for i in range(7):
        for j in range(7):
            terms = []
            for k in range(7):
                if m[i][k] == 0:
                    continue
                for l in range(7):
                    if minv[l][j] == 0 or a[k][l] == "0":
                        continue
                    terms.append("%s*(%s)" % (frac(F(m[i][k]) * F(minv[l][j])), a[k][l]))
            if terms:
                out[i][j] = "+".join(terms)
    return out


def inverse(m):
    n = len(m)
    a = [[F(x) for x in row] + [F(int(i == j)) for j in range(n)] for i, row in enumerate(m)]
    for c in range(n):
        p = next(r for r in range(c, n) if a[r][c] != 0)
        a[c], a[p] = a[p], a[c]
        a[c] = [x / a[c][c] for x in a[c]]
        for r in range(n):
            if r != c and a[r][c] != 0:
                a[r] = [x - a[r][c] * y for x, y in zip(a[r], a[c])]
    return [row[n:] for row in a]


def run(request, label=""):
    """Run one transport; returns (values, errors) as lists [component][eps]."""
    request = dict(request)
    request.setdefault("schema", "DiffExp.Transport/v1")
    request.setdefault("dimension", 7)
    request.setdefault("epsilon_order", SETTINGS["eps_order"])
    request.setdefault("taylor_order", SETTINGS["taylor_order"])
    request.setdefault("working_bits", int(SETTINGS["digits"] * 3.33) + 64)
    request.setdefault("accuracy_goal", SETTINGS["goal"])
    request.setdefault("recurrence", "taylor")
    text = json.dumps(request, sort_keys=True)
    key = hashlib.sha256(text.encode()).hexdigest()[:24]
    os.makedirs(CACHE_DIR, exist_ok=True)
    cached = os.path.join(CACHE_DIR, key + ".json")
    if os.path.exists(cached):
        data = json.load(open(cached))
    else:
        proc = subprocess.run([EXECUTABLE, "transport", "-"], input=text,
                              capture_output=True, text=True)
        if proc.returncode != 0 or not proc.stdout.strip().startswith("{"):
            raise RuntimeError("diffexp failed (%s): %s %s" % (label, proc.stdout[-600:], proc.stderr[-1200:]))
        data = json.loads(proc.stdout)
        if "values" not in data:
            raise RuntimeError("diffexp error (%s): %s" % (label, proc.stdout[:1500]))
        json.dump(data, open(cached, "w"))
    def conv(block, key="real_midpoint"):
        return [[mpc(mpf(e["real_midpoint"]), mpf(e["imaginary_midpoint"])) for e in row] for row in block]
    values = conv(data["values"])
    errors = [[mpf(e["real_midpoint"]) for e in row] for row in data["errors"]]
    return values, errors


def transport(values, paths, label="", matrix=None, constants=None, **options):
    """Transport numerical boundary values [component][eps] along `paths`."""
    request = dict(paths=paths, entries=entries_for(paths, matrix, constants),
                   boundary=[[num(z) for z in row] for row in values], **options)
    return run(request, label)[0]


def from_asymptotics(constraints, cutoffs, paths, label="", matrix=None, constants=None, **options):
    """Start from power/log asymptotics at x=0 and transport to x=1.

    constraints: list of (row, eps_order, power, log_degree, value)
    cutoffs: {row: power}
    """
    asym = {"constraints": [{"row": r, "epsilon": e, "power": str(F(p)), "log_degree": l,
                             "value": num(v)} for (r, e, p, l, v) in constraints],
            "cutoffs": [{"row": r, "power": str(F(p))} for r, p in sorted(cutoffs.items())]}
    request = dict(paths=paths, entries=entries_for(paths, matrix, constants),
                   asymptotic=asym, **options)
    return run(request, label)[0]


def apply(m, values):
    """Multiply the component index of values[component][eps] by a matrix."""
    n = len(values[0])
    return [[sum(mpf(F(m[i][k]).numerator) / F(m[i][k]).denominator * values[k][e]
                 for k in range(len(values)) if m[i][k] != 0) for e in range(n)]
            for i in range(len(m))]
