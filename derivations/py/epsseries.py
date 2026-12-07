"""Truncated Laurent series in eps with mpmath coefficients."""
from mpmath import mp, mpf, mpc, zeta, euler, pi, log, factorial

N = 12  # number of retained coefficients


class Ser:
    def __init__(self, coeffs, val=0):
        c = [mpc(x) for x in coeffs][:N]
        c += [mpc(0)] * (N - len(c))
        self.c, self.val = c, val

    @staticmethod
    def const(x):
        return Ser([x])

    @staticmethod
    def eps(power=1):
        return Ser([1], power)

    def _norm(self):
        k = 0
        while k < N - 1 and self.c[k] == 0:
            k += 1
        if self.c[k] == 0:
            return Ser([0], 0)
        return Ser(self.c[k:], self.val + k)

    def __add__(self, o):
        o = o if isinstance(o, Ser) else Ser.const(o)
        v = min(self.val, o.val)
        out = [mpc(0)] * N
        for s in (self, o):
            for i, x in enumerate(s.c):
                if i + s.val - v < N:
                    out[i + s.val - v] += x
        return Ser(out, v)
    __radd__ = __add__

    def __neg__(self):
        return Ser([-x for x in self.c], self.val)

    def __sub__(self, o):
        return self + (-(o if isinstance(o, Ser) else Ser.const(o)))

    def __rsub__(self, o):
        return (-self) + o

    def __mul__(self, o):
        if not isinstance(o, Ser):
            return Ser([x * o for x in self.c], self.val)
        out = [mpc(0)] * N
        for i, x in enumerate(self.c):
            if x != 0:
                for j in range(N - i):
                    out[i + j] += x * o.c[j]
        return Ser(out, self.val + o.val)
    __rmul__ = __mul__

    def inv(self):
        s = self._norm()
        a0 = s.c[0]
        out = [mpc(0)] * N
        out[0] = 1 / a0
        for n in range(1, N):
            out[n] = -sum(s.c[k] * out[n - k] for k in range(1, n + 1)) / a0
        return Ser(out, -s.val)

    def __truediv__(self, o):
        return self * (o.inv() if isinstance(o, Ser) else mpc(1) / o)

    def __rtruediv__(self, o):
        return self.inv() * o

    def __pow__(self, n):
        out = Ser.const(1)
        base = self if n >= 0 else self.inv()
        for _ in range(abs(n)):
            out = out * base
        return out

    def coeff(self, n):
        i = n - self.val
        return self.c[i] if 0 <= i < N else mpc(0)

    def taylor(self, n):
        """Coefficients of eps^0..eps^n; the series must have no pole."""
        assert all(self.coeff(k) == 0 for k in range(self.val, 0)), "pole in eps"
        return [self.coeff(k) for k in range(n + 1)]


def exp_lin(a):
    """exp(a*eps)."""
    return Ser([mpc(a) ** k / factorial(k) for k in range(N)])


def exp_ser(s):
    """exp of a series without constant term."""
    assert s.coeff(0) == 0 and s.val >= 0
    out, term = Ser.const(1), Ser.const(1)
    for k in range(1, N):
        term = term * s * (mpf(1) / k)
        out = out + term
    return out


def gamma1(a):
    """Gamma(1 + a*eps)."""
    c = [mpc(0)] * N
    c[1] = -euler * a
    for k in range(2, N):
        c[k] = zeta(k) * (-mpf(a)) ** k / k
    return exp_ser(Ser(c))


def gamma(a):
    """Gamma(a*eps) = Gamma(1 + a*eps)/(a*eps)."""
    return gamma1(a) * Ser([mpf(1) / a], -1)


def power(base, a):
    """base^(a*eps) for a positive real base."""
    return exp_lin(a * log(base))


def cos_pi():
    """cos(pi*eps)."""
    return (exp_lin(1j * pi) + exp_lin(-1j * pi)) * mpf("0.5")
