#!/usr/bin/env python3
"""High-precision maximal-four boundary by coefficientwise tanh--sinh.

The endpoint-subtracted S112 integrand is evaluated through a stable divided
difference.  A lower-precision JSON result can be supplied to certify the
digits common to two independent quadrature runs before a Wolfram-language
boundary artifact is written.
"""

from __future__ import annotations

import argparse
import json
import time
from pathlib import Path

import mpmath as mp


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("--digits", type=int, default=320)
    parser.add_argument("--order", type=int, default=5)
    parser.add_argument("--reported-digits", type=int, default=250)
    parser.add_argument("--json-output", type=Path)
    parser.add_argument("--input-json", type=Path)
    parser.add_argument("--comparison-json", type=Path)
    parser.add_argument("--boundary-output", type=Path)
    return parser.parse_args()


def compute_rows(digits: int, max_order: int) -> list[list[mp.mpc]]:
    mp.mp.dps = digits
    roots = (mp.mpf(49), mp.mpf(81), mp.mpf(144))
    c0 = 1 / (400 * mp.pi**2)

    # log(C(eps)/C(0)) = sum_n log_ratio[n] eps^n.
    log_ratio = [mp.mpc(0)] * (max_order + 1)
    if max_order >= 1:
        log_ratio[1] = -4 * mp.log(2) - 6 * mp.log(5) - 2j * mp.pi
    for n in range(2, max_order + 1):
        log_ratio[n] = (
            -2
            * (-1) ** n
            * mp.polygamma(n - 1, mp.mpf("0.5"))
            / mp.factorial(n)
        )

    def root_weight(z: mp.mpf) -> mp.mpf:
        value = mp.mpf(1)
        for rho in roots:
            value *= (1 - rho * z / 400) ** (-mp.mpf("0.5"))
        return value

    def log_kernel(z: mp.mpf) -> mp.mpf:
        value = 3 * mp.log(z)
        for rho in roots:
            value -= mp.log(1 - rho * z / 400)
        return value

    def epsilon_kernels(g: mp.mpf) -> list[mp.mpc]:
        exponent = list(log_ratio)
        if max_order >= 1:
            exponent[1] += g
        result = [mp.mpc(0)] * (max_order + 1)
        result[0] = 1
        for k in range(1, max_order + 1):
            result[k] = sum(
                j * exponent[j] * result[k - j]
                for j in range(1, k + 1)
            ) / k
        return result

    rw1 = root_weight(mp.mpf(1))
    kernels1 = epsilon_kernels(log_kernel(mp.mpf(1)))
    h112_at_one = [
        c0 * rw1 / 160
        * (kernels1[k] + (2 * kernels1[k - 1] if k else 0))
        for k in range(max_order + 1)
    ]

    def coefficient_vector(u: mp.mpf) -> list[mp.mpc]:
        if u == 0 or u == 1:
            return [mp.mpc(0)] * (4 * (max_order + 1))
        u2 = u * u
        z = 1 - u2
        logu = mp.log(u)
        g_without = log_kernel(z)
        kernels_full = epsilon_kernels(g_without - 2 * logu)
        rw = root_weight(z)
        base = 2 * c0 * rw
        denominator = (400 - 49 * z) * (400 - 81 * z)

        # H(z,eps)-H(1,eps) is formed with log1p/expm1.  Direct
        # subtraction loses the digits needed after division by u^2.
        log_r0 = (
            -mp.mpf("0.5")
            * sum(mp.log1p(rho * u2 / (400 - rho)) for rho in roots)
            + mp.log1p(-u2)
            + mp.log1p(-3 * u2 / 8)
            - mp.log1p(9 * u2 / 16)
        )
        r0_minus_one = mp.expm1(log_r0)
        r0 = 1 + r0_minus_one
        delta_g = (
            3 * mp.log1p(-u2)
            - sum(mp.log1p(rho * u2 / (400 - rho)) for rho in roots)
        )
        h_difference = []
        for k in range(max_order + 1):
            difference = h112_at_one[k] * r0_minus_one
            difference += sum(
                h112_at_one[k - j]
                * r0
                * delta_g**j
                / mp.factorial(j)
                for j in range(1, k + 1)
            )
            h_difference.append(difference)

        values: list[mp.mpc] = []
        for k in range(max_order + 1):
            s111 = base * kernels_full[k]
            s112 = (2 / u2) * sum(
                h_difference[k - j]
                * (-2 * logu) ** j
                / mp.factorial(j)
                for j in range(k + 1)
            )
            common_dot = (
                base
                * z
                / denominator
                * (
                    kernels_full[k]
                    + (2 * kernels_full[k - 1] if k else 0)
                )
            )
            values.extend(
                (
                    s111,
                    s112,
                    common_dot * (400 - 63 * z),
                    common_dot * (400 + 63 * z),
                )
            )
        return values

    integrated = [
        mp.quadts(
            lambda u, index=index: coefficient_vector(u)[index],
            [0, 1],
        )
        for index in range(4 * (max_order + 1))
    ]
    rows = []
    for k in range(max_order + 1):
        row = [integrated[4 * k + j] for j in range(4)]
        row[1] -= c0 * rw1 * kernels1[k] / 80
        rows.append(row)
    return rows


def rows_to_json(
    rows: list[list[mp.mpc]], digits: int, max_order: int
) -> dict:
    return {
        "mpmath_version": mp.__version__,
        "working_digits": digits,
        "epsilon_order": max_order,
        "euclidean_rows": [
            [
                [mp.nstr(mp.re(value), digits), mp.nstr(mp.im(value), digits)]
                for value in row
            ]
            for row in rows
        ],
    }


def rows_from_json(data: dict) -> list[list[mp.mpc]]:
    return [
        [mp.mpc(mp.mpf(real), mp.mpf(imag)) for real, imag in row]
        for row in data["euclidean_rows"]
    ]


def scaled_difference(
    first: list[list[mp.mpc]], second: list[list[mp.mpc]]
) -> mp.mpf:
    return max(
        abs(a - b) / max(mp.mpf(1), abs(b))
        for row_a, row_b in zip(first, second)
        for a, b in zip(row_a, row_b)
    )


def wl_real(value: mp.mpf, digits: int) -> str:
    text = mp.nstr(value, digits, min_fixed=-100000, max_fixed=100000)
    return f"{text}`{digits}"


def wl_number(value: mp.mpc, digits: int) -> str:
    real = wl_real(mp.re(value), digits)
    imag = wl_real(mp.im(value), digits)
    if mp.im(value) == 0:
        return real
    return f"({real} + ({imag})*I)"


def wl_matrix(matrix: list[list[mp.mpc]], digits: int) -> str:
    return "{\n" + ",\n".join(
        "  {" + ", ".join(wl_number(value, digits) for value in row) + "}"
        for row in matrix
    ) + "\n }"


def wl_vector(vector: list[mp.mpc], digits: int) -> str:
    return "{" + ", ".join(wl_number(value, digits) for value in vector) + "}"


def write_boundary(
    path: Path,
    rows: list[list[mp.mpc]],
    working_digits: int,
    reported_digits: int,
    comparison_digits: int | None,
    comparison_error: mp.mpf | None,
) -> None:
    euclidean = [
        [rows[k][integral] for k in range(len(rows))]
        for integral in range(4)
    ]
    minkowski = [[-value for value in row] for row in euclidean]
    euclidean_values = [row[0] for row in euclidean]
    minkowski_values = [row[0] for row in minkowski]
    comparison = (
        "<||>"
        if comparison_error is None
        else (
            "<|\"LowerWorkingDigits\" -> "
            f"{comparison_digits}, \"MaximumScaledDifference\" -> "
            f"{wl_real(comparison_error, 50)}, "
            "\"CertifiedDecimalDigits\" -> "
            f"{wl_real(-mp.log10(comparison_error), 30)}|>"
        )
    )
    content = (
        "<|\"Kinematics\" -> <|psq -> -256, m1sq -> -1, "
        "m2sq -> -64, m3sq -> -16|>,\n"
        ' \"Roots\" -> {49, 81, 144, 400},\n'
        ' \"Contour\" -> \"s from 400 to infinity\",\n'
        ' \"BranchChoice\" -> \"principal powers above the real cut\",\n'
        ' \"Method\" -> \"coefficientwise tanh-sinh after t=1-u^2; '
        "stable endpoint divided difference for S112\",\n"
        f' \"BoundaryEpsilonOrder\" -> {len(rows) - 1},\n'
        f' \"WorkingPrecision\" -> {working_digits},\n'
        f' \"ReportedDigits\" -> {reported_digits},\n'
        f' \"MpmathVersion\" -> \"{mp.__version__}\",\n'
        f' \"IndependentConvergence\" -> {comparison},\n'
        ' \"EuclideanValuesAtEpsilonZero\" -> '
        f"{wl_vector(euclidean_values, reported_digits)},\n"
        ' \"MinkowskiValuesAtEpsilonZero\" -> '
        f"{wl_vector(minkowski_values, reported_digits)},\n"
        ' \"EuclideanSeriesCoefficients\" -> '
        f"{wl_matrix(euclidean, reported_digits)},\n"
        ' \"MinkowskiSeriesCoefficients\" -> '
        f"{wl_matrix(minkowski, reported_digits)},\n"
        ' \"Regularization\" -> \"Endpoint subtraction plus analytic '
        "continuation of (1-t)^(-nu-1).\"|>\n"
    )
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")


def main() -> None:
    args = parse_args()
    started = time.time()
    if args.input_json:
        data = json.loads(args.input_json.read_text(encoding="utf-8"))
        args.digits = int(data["working_digits"])
        args.order = int(data["epsilon_order"])
        mp.mp.dps = args.digits + 20
        rows = rows_from_json(data)
    else:
        rows = compute_rows(args.digits, args.order)
        data = rows_to_json(rows, args.digits, args.order)
    data["mpmath_version"] = mp.__version__
    if args.json_output:
        args.json_output.parent.mkdir(parents=True, exist_ok=True)
        args.json_output.write_text(
            json.dumps(data, indent=2) + "\n",
            encoding="utf-8",
        )

    comparison_error = None
    comparison_digits = None
    if args.comparison_json:
        lower_data = json.loads(
            args.comparison_json.read_text(encoding="utf-8")
        )
        comparison_digits = int(lower_data["working_digits"])
        lower_rows = rows_from_json(lower_data)
        comparison_error = scaled_difference(lower_rows, rows)
        print(
            "MAXIMUM SCALED CONVERGENCE DIFFERENCE =",
            mp.nstr(comparison_error, 40),
        )
        print(
            "CERTIFIED DECIMAL DIGITS =",
            mp.nstr(-mp.log10(comparison_error), 30),
        )
    if args.boundary_output:
        if comparison_error is None:
            raise SystemExit(
                "--boundary-output requires --comparison-json"
            )
        write_boundary(
            args.boundary_output,
            rows,
            args.digits,
            args.reported_digits,
            comparison_digits,
            comparison_error,
        )
    print("SECONDS =", time.time() - started)


if __name__ == "__main__":
    main()
