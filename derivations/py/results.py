"""Storage of period columns: seven eps-series per contour, kept as strings."""
import json, os
from mpmath import mp, mpf, mpc
import diffexp as dx
from epsseries import Ser

FILE = os.path.join(dx.ROOT, "output", "results", "period_columns.json")
DIGITS = 110


def save(name, column, max_order):
    data = load_raw()
    data[name] = {"max_order": max_order, "coefficients": [
        [[mp.nstr(s.coeff(e).real, DIGITS), mp.nstr(s.coeff(e).imag, DIGITS)]
         for e in range(max_order + 1)] for s in column]}
    os.makedirs(os.path.dirname(FILE), exist_ok=True)
    json.dump(data, open(FILE, "w"), indent=0, sort_keys=True)


def load_raw():
    return json.load(open(FILE)) if os.path.exists(FILE) else {}


def load(name):
    """Returns (list of seven coefficient lists, max_order)."""
    d = load_raw()[name]
    return [[mpc(mpf(a), mpf(b)) for a, b in row] for row in d["coefficients"]], d["max_order"]


def check_no_poles(column, name):
    worst = max(abs(s.coeff(e)) for s in column for e in range(-4, 0))
    assert worst < mpf(10) ** -80, "%s: pole in eps (%s)" % (name, mp.nstr(worst, 3))
