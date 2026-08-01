#!/usr/bin/env wolframscript

ClearAll["Global`*"];

assert[label_String, condition_] := Module[{ok = TrueQ[condition]},
  Print[If[ok, "PASS ", "FAIL "], label];
  If[!ok, $assertionFailures++]
];

$assertionFailures = 0;

(* Gamma identities used in the uncut boundary. *)
uncutClosedFormCoefficient =
  12 Pi eps Gamma[-eps] Gamma[eps] Gamma[2 eps]/
    (Gamma[1/2 - eps] Gamma[1/2 + eps]);
uncutRegionCoefficient =
  3 eps Gamma[-eps]^2 Gamma[eps]^2/Gamma[-2 eps];
assert[
  "uncut x^(1+eps) gamma identity",
  FullSimplify[
    uncutClosedFormCoefficient == uncutRegionCoefficient,
    Assumptions -> -1/4 < eps < 0
  ]
];

(* The equal-mass dotted integral follows by differentiating in X. *)
s111 =
  a x^(1 + eps) + b x^(1 + 2 eps) + c x;
xFromXRule = x -> -1/X;
s211FromDE = FullSimplify[
  (X D[s111 /. xFromXRule, X] +
      (1 + 2 eps) (s111 /. xFromXRule))/3 /. X -> -1/x
];
assert[
  "uncut x^(1+2eps) region drops from S211",
  FullSimplify[Coefficient[s211FromDE, b] == 0]
];
assert[
  "uncut dotted-region coefficients",
  FullSimplify[
    s211FromDE == eps a x^(1 + eps)/3 + 2 eps c x/3
  ]
];

(* The one-line sign fixes the normalized subtopology period to +1.  The
   opposite overall sign would give -1. *)
oneLineSubtopologyAmplitude =
  -Exp[2 EulerGamma eps + I Pi eps] eps Gamma[eps]/Gamma[-eps];
assert[
  "one-line subtopology sign",
  Limit[oneLineSubtopologyAmplitude/eps, eps -> 0] == 1
];

(* The two-line formulas have a common sign fixed by the two beta integrals. *)
twoLineS111 =
  -Exp[2 EulerGamma eps] x/(eps^2 Gamma[-eps]^2);
twoLineS211 =
  Exp[2 EulerGamma eps] x/(eps Gamma[-eps]^2);
assert[
  "two-line beta-integral signs in the convergence strip",
  And[
    (twoLineS111 /. {eps -> -1/10, x -> 1}) < 0,
    (twoLineS211 /. {eps -> -1/10, x -> 1}) < 0
  ]
];

(* Maximal-cut beta integral and sign. *)
maximalBeta = Beta[1/2 - eps, 1/2 - eps];
maximal1FromIntegral =
  -3^(-eps - 1/2) Exp[2 EulerGamma eps]/
    (Pi Gamma[1/2 - eps]^2) maximalBeta;
maximal1Closed =
  3^(-eps - 1/2) Exp[2 EulerGamma eps]/
    (2 Pi eps Gamma[-2 eps]);
assert[
  "first maximal beta integral",
  FullSimplify[
    maximal1FromIntegral == maximal1Closed,
    Assumptions -> -1/2 < eps < 0
  ]
];
assert[
  "first maximal sign in Gamma[1-2eps] form",
  FullSimplify[
    (1 + 2 eps) maximal1Closed ==
      -3^(-eps - 1/2) Exp[2 EulerGamma eps] (1 + 2 eps)/
        (Pi Gamma[1 - 2 eps]),
    Assumptions -> -1/2 < eps < 0
  ]
];

(* The second physical component has the same directed beta integral, with
   the threshold scaling supplying the remaining factor. *)
maximal2Closed =
  3^(3 eps - 1/2) Exp[2 EulerGamma eps]/
    (8 Pi eps Gamma[-2 eps]);
maximal2GammaOne =
  -3^(3 eps - 1/2) Exp[2 EulerGamma eps]/
    (4 Pi Gamma[1 - 2 eps]);
assert[
  "second maximal threshold-seed sign",
  FullSimplify[
    maximal2Closed == maximal2GammaOne,
    Assumptions -> -1/2 < eps < 0
  ]
];

(* A direct numerical check of the common maximal-cut representation. *)
epsNum = -1/10;
xNum = 10^-8;
a3Num = (1 - Sqrt[xNum])^2;
a4Num = (1 + Sqrt[xNum])^2;
b1Num[s_?NumericQ] := s - s^2/4;
b2Num[s_?NumericQ] := xNum s - (s + xNum - 1)^2/4;
normalizationNum =
  -Exp[2 EulerGamma epsNum] xNum^epsNum/
    (4 Pi Gamma[1/2 - epsNum]^2);
maximal1Quadrature = normalizationNum NIntegrate[
  s^epsNum b1Num[s]^(-1/2 - epsNum)
    b2Num[s]^(-1/2 - epsNum),
  {s, a3Num, a4Num},
  WorkingPrecision -> 50,
  AccuracyGoal -> 35,
  PrecisionGoal -> 35,
  Method -> {"GlobalAdaptive", "SymbolicProcessing" -> 0}
];
maximal1Oracle = maximal1Closed /. eps -> epsNum;
assert[
  "first maximal direct Baikov quadrature",
  Abs[N[maximal1Quadrature/maximal1Oracle - 1, 30]] < 10^-7
];

(* The degenerating third contour. *)
maximal3BetaCoefficient =
  2^(-1 + 2 eps) (1/2 + eps) *
    Beta[1 + eps, -1/2 - eps]/
    (Pi Gamma[1/2 - eps]^2);
maximal3ClosedCoefficient =
  eps Gamma[-eps] Gamma[eps]/(4 Pi^2 Gamma[-2 eps]);
maximal3Ratio = FullSimplify[
  (maximal3BetaCoefficient/maximal3ClosedCoefficient) /. eps -> e,
  Assumptions -> -1/2 < e < 0
];
assert[
  "third maximal beta magnitude (orientation apart)",
  maximal3Ratio == -1
];
assert[
  "third maximal directed contour sign (s: 0 -> a1)",
  FullSimplify[
    ((-maximal3BetaCoefficient)/maximal3ClosedCoefficient) /. eps -> e,
    Assumptions -> -1/2 < e < 0
  ] == 1
];

(* The leading period matrix and its proposed dual contours. *)
p0 = {
  {1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0},
  {1, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0},
  {1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0},
  {0, 0, 0, 0, 0, 0, 0, -I/2, 0, 0, 0},
  {0, 1, 1, -2, 0, 0, 0, 0, 0, 0, -1},
  {0, 1, -1, 0, 0, 0, 0, 0, 0, -1, 0},
  {0, 0, 0, 0, -I/2, -I/2, -I/2, I/4, -3 I/4, 0, -I/4}
};

contourDual = Transpose[{
  {0, 1/2, -1/2, 1/2, 0, 0, 0, 0, 1/3, 1, -1},
  {0, -1/2, 1/2, 1/2, 0, 0, 0, 0, 1/3, -1, -1},
  {0, 1/2, 1/2, -1/2, 0, 0, 0, 0, -2/3, 0, 2},
  {0, 0, 0, 0, 0, 0, 0, 2 I, 2 I/3, 0, 0},
  {0, 0, 0, 0, 0, 0, 0, 0, 1/3, 0, -1},
  {0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0},
  {0, 0, 0, 0, 0, 0, 0, 0, 4 I/3, 0, 0}
}];

assert["period matrix has rank seven", MatrixRank[p0] == 7];
assert[
  "listed contour combinations are dual to canonical masters",
  Simplify[p0 . contourDual] == IdentityMatrix[7]
];

(* The first maximal sign follows without transport, since an epsilon-form
   has constant leading periods. *)
b4PositiveOrientationLeading = Limit[
  (Sqrt[3]/2 eps^2) *
    (3^(-eps - 1/2) Exp[2 EulerGamma eps]/
      (Pi Gamma[1 - 2 eps])) *
    (I Pi/eps^2),
  eps -> 0
];
b4PaperOrientationLeading = -b4PositiveOrientationLeading;
assert[
  "opposite first-maximal orientation gives +i/2",
  b4PositiveOrientationLeading == I/2
];
assert[
  "paper first-maximal orientation gives period entry -i/2",
  b4PaperOrientationLeading == -I/2
];

Print["Assertions failed: ", $assertionFailures];
If[$assertionFailures == 0, Exit[0], Exit[1]];
