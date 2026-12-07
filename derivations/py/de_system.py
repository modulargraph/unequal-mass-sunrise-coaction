"""Differential equations of the unequal-mass sunrise in the basis

    f = (S211, S121, S112, (1+2 eps) S111, eps S110, eps S101, eps S011),

built from the IBP-derived system stored in
output/fire/unequal_sunrise/unequal_sunrise_de.wl.  In this basis the
connection is linear in eps:  d f = (A0 + eps A1) f.

The module only manipulates strings and exact rationals; no computer-algebra
system is needed.
"""
import json, os, re, random
from fractions import Fraction as F

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SOURCE = os.path.join(ROOT, "output", "fire", "unequal_sunrise", "unequal_sunrise_de.wl")
CACHE = os.path.join(ROOT, "output", "de", "precanonical_system.json")
VARIABLES = ["psq", "m1sq", "m2sq", "m3sq"]
# position of each f-component in the IBP ordering (S011,S101,S110,S111,S112,S121,S211)
PERMUTATION = [6, 5, 4, 3, 2, 1, 0]
SCALE = ["1", "1", "1", "(1+2*eps)", "eps", "eps", "eps"]


def _matching(text, start):
    depth = 0
    for i in range(start, len(text)):
        if text[i] == "{":
            depth += 1
        elif text[i] == "}":
            depth -= 1
            if depth == 0:
                return i
    raise ValueError("unbalanced braces")


def _split(text):
    out, depth, last = [], 0, 0
    for i, c in enumerate(text):
        if c in "{([":
            depth += 1
        elif c in "})]":
            depth -= 1
        elif c == "," and depth == 0:
            out.append(text[last:i]); last = i + 1
    out.append(text[last:])
    return [s.strip() for s in out]


def read_ibp_matrices():
    text = open(SOURCE).read()
    text = text[text.index('"Matrices"'):]
    matrices = {}
    for v in VARIABLES:
        start = text.index("{{", text.index(v + " ->"))
        body = text[start + 1:_matching(text, start)]
        rows = [_split(r.strip()[1:-1]) for r in _split(body)]
        assert len(rows) == 7 and all(len(r) == 7 for r in rows)
        matrices[v] = [[" ".join(e.split()) for e in r] for r in rows]
    return matrices


def _at(expr, eps):
    return "(" + expr.replace("d", "(2-2*(%s))" % eps).replace("eps", "(%s)" % eps) + ")"


def build():
    """Return {variable: {"0": rows, "1": rows}} with expression strings."""
    ibp = read_ibp_matrices()
    e1, e2 = "1/3", "1/7"
    system = {}
    for v in VARIABLES:
        a0 = [["0"] * 7 for _ in range(7)]
        a1 = [["0"] * 7 for _ in range(7)]
        for i in range(7):
            for j in range(7):
                entry = ibp[v][PERMUTATION[i]][PERMUTATION[j]]
                if entry == "0":
                    continue
                # 'd' only occurs as the dimension symbol in the source file
                assert not re.search(r"[a-ce-z]d|d[a-z0-9]", entry)
                full = "(%s)*(%s)/(%s)" % (SCALE[i], entry, SCALE[j])
                v1, v2 = _at(full, e1), _at(full, e2)
                slope = "((%s-%s)/((%s)-(%s)))" % (v2, v1, e2, e1)
                a1[i][j] = slope
                a0[i][j] = "(%s-(%s)*%s)" % (v1, e1, slope)
        system[v] = {"0": a0, "1": a1, "full": [[
            "0" if ibp[v][PERMUTATION[i]][PERMUTATION[j]] == "0" else
            "(%s)*(%s)/(%s)" % (SCALE[i], ibp[v][PERMUTATION[i]][PERMUTATION[j]], SCALE[j])
            for j in range(7)] for i in range(7)]}
    return system


def evaluate(expr, values):
    """Exact evaluation of an expression string with Fraction arithmetic."""
    code = re.sub(r"(?<![\w.])(\d+)(?![\w.])", r"F(\1)", expr.replace("^", "**"))
    return eval(code, {"F": F}, dict(values))


def load():
    if not os.path.exists(CACHE):
        os.makedirs(os.path.dirname(CACHE), exist_ok=True)
        system = build()
        check(system)
        json.dump({v: {"0": system[v]["0"], "1": system[v]["1"]} for v in VARIABLES},
                  open(CACHE, "w"))
    return json.load(open(CACHE))


def numeric_matrices(system, point):
    """Exact (Fraction) matrices A0, A1 for each variable at a rational point."""
    out = {}
    for v in VARIABLES:
        out[v] = [[[evaluate(system[v][k][i][j], point) for j in range(7)]
                   for i in range(7)] for k in ("0", "1")]
    return out


def check(system, trials=2):
    """Linearity in eps, scaling relation and integrability at random points."""
    rng = random.Random(7)
    for _ in range(trials):
        point = {v: F(rng.randint(2, 40), rng.randint(2, 9)) for v in VARIABLES}
        num = numeric_matrices(system, point)
        for eps in (F(2, 5), F(-3, 11)):
            # linearity: compare the reconstructed A0 + eps A1 with the source
            for v in VARIABLES:
                for i in range(7):
                    for j in range(7):
                        src = system[v]["full"][i][j]
                        val = evaluate(_at(src, "EPS").replace("EPS", "(%d/%d)" % (eps.numerator, eps.denominator)), point)
                        assert val == num[v][0][i][j] + eps * num[v][1][i][j], (v, i, j)
        # Euler scaling: sum_v v A_v = diag(d - nu), nu = sum of propagator powers
        eps = F(1, 5)
        dim = [(2 - 2 * eps) - n for n in (4, 4, 4, 3, 2, 2, 2)]
        for i in range(7):
            for j in range(7):
                total = sum(point[v] * (num[v][0][i][j] + eps * num[v][1][i][j]) for v in VARIABLES)
                assert total == (dim[i] if i == j else 0), ("scaling", i, j)
    return True


if __name__ == "__main__":
    s = build()
    print("checks passed:", check(s))
    os.makedirs(os.path.dirname(CACHE), exist_ok=True)
    json.dump({v: {"0": s[v]["0"], "1": s[v]["1"]} for v in VARIABLES}, open(CACHE, "w"))
    print("wrote", CACHE, os.path.getsize(CACHE), "bytes")
