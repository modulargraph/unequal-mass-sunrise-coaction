#!/usr/bin/env wolframscript

ClearAll["Global`*"];

scriptDirectory = DirectoryName[ExpandFileName[$InputFileName]];
paperDirectory = ParentDirectory[scriptDirectory];
equalData = Get[FileNameJoin[{
  paperDirectory, "output", "transport", "equal_mass_period_data.wl"
}]];
maximalFourData = Get[FileNameJoin[{
  paperDirectory, "output", "transport", "maximal_four_transport.wl"
}]];
outputFile = FileNameJoin[{
  paperDirectory, "output", "verification",
  "period_coaction_epsilon4.wl"
}];

reportedEpsilonOrder = Min[
  equalData["ReportedEpsilonOrder"],
  maximalFourData["ReportedEpsilonOrder"],
  4
];
boundaryLog = equalData["BoundaryLogVariable"];
columnOrder = Append[equalData["ColumnOrder"], "XXX4"];

$assertionFailures = 0;
assert[label_String, condition_] := Module[{ok = TrueQ[condition]},
  Print[If[ok, "PASS ", "FAIL "], label];
  If[!ok, $assertionFailures++]
];

(* P_n is the coefficient of eps^n in the 7 by 11 period matrix. *)
periodCoefficients = Table[
  Transpose @ Append[
    equalData["Results"][#]["Coefficients"][[n + 1]] & /@
      equalData["ColumnOrder"],
    maximalFourData["Coefficients"][[n + 1]]
  ],
  {n, 0, reportedEpsilonOrder}
];
p0 = First[periodCoefficients];
expected = {
  {1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0},
  {1, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0},
  {1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0},
  {0, 0, 0, 0, 0, 0, 0, -I/2, 0, 0, 0},
  {0, 1, 1, -2, 0, 0, 0, 0, 0, 0, -1},
  {0, 1, -1, 0, 0, 0, 0, 0, 0, -1, 0},
  {0, 0, 0, 0, -I/2, -I/2, -I/2, I/4, -3 I/4, 0, -I/4}
};
matrixError = Max[
  Abs @ Flatten[
    CoefficientList[#, boundaryLog] & /@
      Flatten[p0 - N[expected, 100]]
  ]
];
polynomialNorm[expressions_] := Module[{coefficients},
  coefficients = Flatten[
    CoefficientList[#, boundaryLog] & /@ Flatten[{expressions}]
  ];
  If[coefficients === {}, 0, Max[Abs[coefficients]]]
];
assert["all eleven leading contour columns", matrixError < 10^-80];
assert[
  "leading period matrix has rank seven",
  MatrixRank[Chop[p0, 10^-80]] == 7
];

leadingRelations = Transpose[{
  {2, -1, -1, -1, 0, 0, 0, 0, 0, 0, 0},
  {0, 0, 0, 0, 1, -1, 0, 0, 0, 0, 0},
  {0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0},
  {0, 0, 0, 0, 3, 0, 0, 0, -2, 0, 0}
}];
leadingRelationError = polynomialNorm[p0 . leadingRelations];
assert["four displayed leading cut relations",
  leadingRelationError < 10^-80];
assert[
  "the displayed leading relations span the full nullspace",
  MatrixRank[Transpose[leadingRelations]] == 4 &&
    11 - MatrixRank[Chop[p0, 10^-80]] == 4
];

leadingDual = Transpose[{
  {0, 1/2, -1/2, 1/2, 0, 0, 0, 0, 1/3, 1, -1},
  {0, -1/2, 1/2, 1/2, 0, 0, 0, 0, 1/3, -1, -1},
  {0, 1/2, 1/2, -1/2, 0, 0, 0, 0, -2/3, 0, 2},
  {0, 0, 0, 0, 0, 0, 0, 2 I, 2 I/3, 0, 0},
  {0, 0, 0, 0, 0, 0, 0, 0, 1/3, 0, -1},
  {0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0},
  {0, 0, 0, 0, 0, 0, 0, 0, 4 I/3, 0, 0}
}];
leadingDualityError = polynomialNorm[
  p0 . leadingDual - IdentityMatrix[7]
];
assert[
  "seven contour combinations are dual at leading order",
  leadingDualityError < 10^-80
];

(* L=0 is the tangential base point.  Starting with the displayed leading
   right inverse C_0, solve
      Sum_{r=0}^n P_r(0) C_{n-r} = delta_{n0}
   recursively.  The choice C_n=-C_0 rhs fixes the null-space ambiguity. *)
tangentialPeriodCoefficients = periodCoefficients /. boundaryLog -> 0;
dualCoefficients = {leadingDual};
Do[
  rhs = Sum[
    tangentialPeriodCoefficients[[r + 1]] .
      dualCoefficients[[n - r + 1]],
    {r, 1, n}
  ];
  AppendTo[dualCoefficients, -leadingDual . rhs],
  {n, 1, reportedEpsilonOrder}
];
dualityResiduals = Table[
  Sum[
    tangentialPeriodCoefficients[[r + 1]] .
      dualCoefficients[[n - r + 1]],
    {r, 0, n}
  ] - If[n == 0, IdentityMatrix[7], ConstantArray[0, {7, 7}]],
  {n, 0, reportedEpsilonOrder}
];

(* The same recursion deforms a basis R_0 of leading contour relations.
   Unlike duality, a contour relation must hold for the complete Frobenius
   polynomial.  We therefore construct R_n at L=0 and test P(L)R=0 before
   setting L to zero. *)
relationCoefficients = {leadingRelations};
Do[
  rhs = Sum[
    tangentialPeriodCoefficients[[r + 1]] .
      relationCoefficients[[n - r + 1]],
    {r, 1, n}
  ];
  AppendTo[relationCoefficients, -leadingDual . rhs],
  {n, 1, reportedEpsilonOrder}
];
relationResiduals = Table[
  Sum[
    periodCoefficients[[r + 1]] .
      relationCoefficients[[n - r + 1]],
    {r, 0, n}
  ],
  {n, 0, reportedEpsilonOrder}
];

dualityError = polynomialNorm[dualityResiduals];
relationError = polynomialNorm[relationResiduals];
assert[
  "tangential duality through epsilon order four",
  dualityError < 10^-75
];
assert[
  "four deformed relation coefficient vectors through epsilon order four",
  relationError < 10^-75
];

(* Record the index ordering of the induced matrix/deconcatenation coaction.
   This symbolic tensor is a convention check, not a numerical coproduct
   evaluation.  The numerical assertions above concern only right-inverse
   normalization and relation vectors. *)
symbolicPeriod = Array[p, {7, 7}];
coactionEntries = Table[
  Sum[
    Inactive[CircleTimes][symbolicPeriod[[i, k]], symbolicPeriod[[k, j]]],
    {k, 7}
  ],
  {i, 7}, {j, 7}
];
assert[
  "recorded coaction convention has the matrix-product index shape",
  Dimensions[coactionEntries] == {7, 7}
];

If[!DirectoryQ[DirectoryName[outputFile]],
  CreateDirectory[
    DirectoryName[outputFile],
    CreateIntermediateDirectories -> True
  ]
];
Put[
  <|
    "KernelVersion" -> $Version,
    "ReportedEpsilonOrder" -> reportedEpsilonOrder,
    "BoundaryLogVariable" -> boundaryLog,
    "TangentialBasePoint" -> (boundaryLog -> 0),
    "ColumnOrder" -> columnOrder,
    "PeriodMatrixCoefficients" -> periodCoefficients,
    "LeadingExpectedMatrix" -> expected,
    "LeadingMatrixMaxError" -> matrixError,
    "DualContourCoefficients" -> dualCoefficients,
    "DualityResidualCoefficients" -> dualityResiduals,
    "DualityMaxCoefficientNorm" -> dualityError,
    "ContourRelationCoefficients" -> relationCoefficients,
    "ContourRelationResidualCoefficients" -> relationResiduals,
    "ContourRelationMaxCoefficientNorm" -> relationError,
    "CoactionConvention" ->
      "Delta Pi_ai = Sum_k Pi_ak tensor Pi_ki",
    "CoactionVerificationScope" ->
      "The epsilon^4 numerical checks cover right-inverse normalization " <>
      "and deformed relation vectors, not an explicit coproduct."
  |>,
  outputFile
];

Print["FULL LEADING MATRIX = ", InputForm[Chop[p0, 10^-80]]];
Print["MATRIX MAX ERROR = ", InputForm[matrixError]];
Print["LEADING RELATION MAX ERROR = ", InputForm[leadingRelationError]];
Print["LEADING DUALITY MAX ERROR = ", InputForm[leadingDualityError]];
Print["EPSILON^4 RELATION MAX ERROR = ", InputForm[relationError]];
Print["EPSILON^4 DUALITY MAX ERROR = ", InputForm[dualityError]];
Print["Assertions failed: ", $assertionFailures];

If[$assertionFailures == 0, Exit[0], Exit[1]];
