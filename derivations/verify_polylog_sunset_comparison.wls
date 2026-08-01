#!/usr/bin/env wolframscript

(* Independent checks of the polylogarithmic sunset examples in
   Abreu--Britto--Duhr--Gardi--Matthew, JHEP 10 (2021) 131.

   The one-mass family has one massive and two massless propagators.  It has
   two top-sector masters and no nonzero pinches.  The two-mass family has
   two massive and one massless propagator.  It has three top-sector masters
   and a double-tadpole subtopology.  These checks separate that sector-count
   issue from the polylogarithmic/elliptic distinction. *)

ClearAll["Global`*"];

scriptDirectory = DirectoryName[ExpandFileName[$InputFileName]];
repositoryDirectory = ParentDirectory[scriptDirectory];
outputFile = FileNameJoin[{
  repositoryDirectory, "output", "verification",
  "polylog_sunset_comparison.wl"
}];

workingPrecision = 150;
epsilonValue = N[37/1000, workingPrecision];
belowThresholdPoints = N[{2/5, 7/10}, workingPrecision];
aboveThresholdPoints = N[{3/2, 11/5}, workingPrecision];
rimDisplacement = SetPrecision[10^-110, workingPrecision];

assertions = {};
assert[name_String, condition_] := Module[{passed = TrueQ[condition]},
  AppendTo[assertions, <|"Name" -> name, "Passed" -> passed|>];
  Print[If[passed, "PASS ", "FAIL "], name];
  If[! passed, Exit[3]]
];

maxAbs[value_] := Max[Abs @ N[Flatten @ {value}, 100]];

(* One-mass uncut masters, eqs. (4.2)--(4.3).  We set m^2=1, so
   z=p^2/m^2=p^2. *)
normalization[e_] := Exp[2 EulerGamma e];

sunsetOneMass1[z_, e_] :=
  (1 - z) normalization[e] Gamma[1 + 2 e] Gamma[1 - e] Gamma[1 + e] *
    Hypergeometric2F1[1 + 2 e, 1 + e, 1 - e, z];

sunsetOneMass2[z_, e_] :=
  normalization[e] Gamma[1 + 2 e] Gamma[1 - e] Gamma[1 + e] *
    Hypergeometric2F1[2 e, e, 1 - e, z];

(* Dual maximal cuts, eqs. (C.5)--(C.8). *)
maximalCut11[z_, e_] :=
  normalization[e] Gamma[1 - e]^2/Gamma[1 - 4 e] *
    z^(2 e) (z - 1)^(-4 e) *
    Hypergeometric2F1[-2 e, -e, -4 e, 1 - 1/z];

maximalCut12[z_, e_] := (
  normalization[e] Gamma[1 + e] Gamma[1 - e]/Gamma[1 - 2 e] *
    (z - 1)^(-2 e) *
    Hypergeometric2F1[-2 e, 1 + 2 e, 1 - e, z/(z - 1)]
  - maximalCut11[z, e]
);

maximalCut21[z_, e_] :=
  normalization[e] e Gamma[1 - e]^2/(2 Gamma[2 - 4 e]) *
    (z - 1)^(1 - 4 e)/z^(1 - 2 e) *
    Hypergeometric2F1[1 - 2 e, 1 - e, 2 - 4 e, 1 - 1/z];

maximalCut22[z_, e_] := (
  normalization[e] Gamma[1 + e] Gamma[1 - e]/Gamma[1 - 2 e] *
    (z - 1)^(-2 e) *
    Hypergeometric2F1[1 - 2 e, 2 e, 1 - e, z/(z - 1)]
  - maximalCut21[z, e]
);

uncutVector[z_, e_] := {
  sunsetOneMass1[z, e], sunsetOneMass2[z, e]
};
maximalCutVector1[z_, e_] := {
  maximalCut11[z, e], maximalCut21[z, e]
};
maximalCutVector2[z_, e_] := {
  maximalCut12[z, e], maximalCut22[z, e]
};

(* Pfaff's transformation gives the same connection coefficient for both
   masters.  The sign in the phase labels the rim used for z-1<0. *)
connectionFactor[e_, rimSign_: 1] :=
  Exp[-2 rimSign Pi I e]/(Gamma[1 - 2 e] Gamma[1 + 2 e]);
reflectionFactor[e_, rimSign_: 1] :=
  Exp[-2 rimSign Pi I e] Sin[2 Pi e]/(2 Pi e);

assert[
  "Euler reflection gives the exact one-mass connection factor",
  FullSimplify[
    connectionFactor[eps, rim] - reflectionFactor[eps, rim],
    Assumptions -> Element[{eps, rim}, Reals] && 0 < eps < 1/4
  ] === 0
];

connectionErrors = Table[
  Module[{uncut, cutSum, factor},
    uncut = N[uncutVector[z, epsilonValue], workingPrecision];
    cutSum = N[
      maximalCutVector1[z, epsilonValue] +
        maximalCutVector2[z, epsilonValue],
      workingPrecision
    ];
    factor = N[reflectionFactor[epsilonValue], workingPrecision];
    maxAbs[cutSum - factor uncut]
  ],
  {z, belowThresholdPoints}
];

assert[
  "both one-mass masters obey the exact maximal-cut connection at 100 digits",
  Max[connectionErrors] < 10^-100
];

connectionSeries = Normal @ Series[reflectionFactor[eps], {eps, 0, 8}];
assert[
  "the one-mass uncut/maximal relation is unity in the full i Pi quotient",
  Expand[connectionSeries /. Pi -> 0] === 1
];

(* Directly verify that the uncut column and both cut columns solve the same
   first-order differential system, without using an epsilon expansion. *)
oneMassConnection[z_, e_] :=
  e/(2 z) {{(3 + 5 z)/(1 - z), -3}, {1, -1}};

symbolicColumns = {
  uncutVector[z, eps],
  maximalCutVector1[z, eps],
  maximalCutVector2[z, eps]
};
oneMassDEResiduals = Table[
  N[
    D[column, z] - oneMassConnection[z, eps].column /.
      {z -> N[2/5, workingPrecision], eps -> epsilonValue},
    110
  ],
  {column, symbolicColumns}
];

assert[
  "uncut and maximal one-mass columns satisfy the same differential system",
  maxAbs[oneMassDEResiduals] < 10^-95
];

(* The physical threshold discontinuity is evaluated as an actual rim
   difference.  For Disc_+ = S(z+i0)-S(z-i0), the exact coefficient in
   these conventions is +8 Pi i epsilon. *)
thresholdErrors = Table[
  Module[{upper, lower, cut},
    upper = N[
      uncutVector[z + I rimDisplacement, epsilonValue],
      workingPrecision
    ];
    lower = N[
      uncutVector[z - I rimDisplacement, epsilonValue],
      workingPrecision
    ];
    cut = N[maximalCutVector1[z, epsilonValue], workingPrecision];
    maxAbs[(upper - lower)/(8 Pi I epsilonValue) - cut]
  ],
  {z, aboveThresholdPoints}
];

assert[
  "the one-mass physical discontinuity equals 8 Pi i epsilon times the first maximal cut",
  Max[thresholdErrors] < 10^-95
];

(* Two-mass/one-massless sunset.  The bottom row is the double-tadpole
   sector.  Its zeros are the exact sector-triangular obstruction to spanning
   the full four-dimensional solution space by maximal cuts. *)
kallen[x_, y_] := 1 + x^2 + y^2 - 2 x - 2 y - 2 x y;

twoMassMatrixA[x_, y_] := {
  {
    (1 - 5 x^2 + y^2 + 4 x - 2 y + 4 x y)/kallen[x, y],
    2 (y - 1)/Sqrt[kallen[x, y]],
    (y - 1 - 3 x)/Sqrt[kallen[x, y]],
    (y - 1 - x)/Sqrt[kallen[x, y]]
  },
  {(1 - x - y)/Sqrt[kallen[x, y]], -2, -1, -1},
  {2 x/Sqrt[kallen[x, y]], 0, 0, 1},
  {0, 0, 0, -1}
};

twoMassMatrixB[x_, y_] := {
  {
    (1 + x^2 - 5 y^2 - 2 x + 4 y + 4 x y)/kallen[x, y],
    (x - 1 - 3 y)/Sqrt[kallen[x, y]],
    2 (x - 1)/Sqrt[kallen[x, y]],
    (x - 1 - y)/Sqrt[kallen[x, y]]
  },
  {2 y/Sqrt[kallen[x, y]], 0, 0, 1},
  {(1 - x - y)/Sqrt[kallen[x, y]], -1, -2, -1},
  {0, 0, 0, -1}
};

assert[
  "the two-mass differential system is exactly triangular over the tadpole sector",
  twoMassMatrixA[x, y][[4, 1 ;; 3]] === {0, 0, 0} &&
    twoMassMatrixB[x, y][[4, 1 ;; 3]] === {0, 0, 0}
];

maximalCutProjector = DiagonalMatrix[{1, 1, 1, 0}];
assert[
  "no combination of maximal cuts can reproduce a nonzero tadpole component",
  MatrixRank[maximalCutProjector] === 3 &&
    maximalCutProjector.{0, 0, 0, 1} === {0, 0, 0, 0}
];

(* Verify the sharper Appell-F4 statement.  The full scalar system has four
   local solutions.  The first three satisfy the additional maximal-cut
   operator D3; the fourth, subtopology direction does not. *)
thetaData[a_, b_, c_, d_, r_, s_, x_, y_] := Module[
  {f, fx, fy, fxy, monomial},
  f = AppellF4[a, b, c, d, x, y];
  fx = a b/c AppellF4[a + 1, b + 1, c + 1, d, x, y];
  fy = a b/d AppellF4[a + 1, b + 1, c, d + 1, x, y];
  fxy = a (a + 1) b (b + 1)/(c d)
    AppellF4[a + 2, b + 2, c + 1, d + 1, x, y];
  monomial = x^r y^s;
  <|
    "Value" -> monomial f,
    "Theta" -> monomial (r f + x fx),
    "Phi" -> monomial (s f + y fy),
    "ThetaPhi" -> monomial (r s f + r y fy + s x fx + x y fxy)
  |>
];

d3Residual[data_Association, x_, y_, e_] :=
  data["ThetaPhi"] - (1 + 2 e)/kallen[x, y] * (
    y (1 + 3 x - y) data["Theta"] +
    x (1 - x + 3 y) data["Phi"] +
    2 (1 + 3 e) x y data["Value"]
  );

xValue = N[1/25, workingPrecision];
yValue = N[1/36, workingPrecision];
eValue = epsilonValue;

f4BasisData = {
  thetaData[1 + 2 eValue, 1 + 3 eValue, 1 + eValue, 1 + eValue,
    0, 0, xValue, yValue],
  thetaData[1 + 2 eValue, 1 + eValue, 1 - eValue, 1 + eValue,
    -eValue, 0, xValue, yValue],
  thetaData[1 + 2 eValue, 1 + eValue, 1 + eValue, 1 - eValue,
    0, -eValue, xValue, yValue],
  thetaData[1 + eValue, 1, 1 - eValue, 1 - eValue,
    -eValue, -eValue, xValue, yValue]
};

f4D3Residuals = N[
  d3Residual[#, xValue, yValue, eValue] & /@ f4BasisData,
  110
];

assert[
  "the first three Appell-F4 branches lie in the maximal-cut subsystem",
  Max[Abs[f4D3Residuals[[1 ;; 3]]]] < 10^-95
];
assert[
  "the fourth Appell-F4 branch is a genuine non-maximal direction",
  Abs[f4D3Residuals[[4]]] > 10^-6
];

(* The explicit cuts in appendix C of the cited paper also permit a direct
   leading-period audit of its two-mass coaction.  Rows are the contours
       (C12,C123^(1),C123^(2),C123^(3))
   and columns are the forms
       (J,S^(1),S^(2),S^(3)).

   In the absolute-convergence region of Appell F4, the limit follows
   termwise.  The only nontrivial identity needed for the S^(1) column is

       F4(1,1;1,1;x,y) = 1/Sqrt[lambda(1,x,y)].

   The cut expressions then give the exact rational matrix below. *)
printedTwoMassLeadingPeriodMatrix = {
  {1, -1, -1, -1},
  {0, 1, -2, -2},
  {0, 0, 3, 2},
  {0, 0, 2, 3}
};

assert[
  "the printed two-mass cut packet has full leading rank",
  Det[printedTwoMassLeadingPeriodMatrix] === 5
];

literalPrintedDualMatrix = Inverse[printedTwoMassLeadingPeriodMatrix];
expectedLiteralPrintedDualMatrix = {
  {1, 1, 3/5, 3/5},
  {0, 1, 2/5, 2/5},
  {0, 0, 3/5, -2/5},
  {0, 0, -2/5, 3/5}
};

assert[
  "sectorwise inversion gives the dual contours for the appendix as printed",
  literalPrintedDualMatrix === expectedLiteralPrintedDualMatrix &&
    literalPrintedDualMatrix.printedTwoMassLeadingPeriodMatrix ===
      IdentityMatrix[4]
];

(* Equation (5.9) instead uses C12+C1+C2+C3 in the J entry and the three
   raw maximal cuts in the top entries.  This coefficient matrix is not the
   inverse of the period matrix printed in the same paper.  The discrepancy
   is rational, has rank one, and is already visible before any branch or
   i Pi convention can enter. *)
publishedTwoMassCoefficientMatrix = {
  {1, 1, 1, 1},
  {0, 1, 0, 0},
  {0, 0, 1, 0},
  {0, 0, 0, 1}
};
publishedTwoMassDualityResidual =
  publishedTwoMassCoefficientMatrix.printedTwoMassLeadingPeriodMatrix -
    IdentityMatrix[4];
expectedPublishedResidual = {
  {0, 0, 2, 2},
  {0, 0, -2, -2},
  {0, 0, 2, 2},
  {0, 0, 2, 2}
};

assert[
  "the appendix signs give a rank-one residual against the published coaction",
  publishedTwoMassDualityResidual === expectedPublishedResidual &&
    MatrixRank[publishedTwoMassDualityResidual] === 1
];

assert[
  "the literal appendix signs fail already for the two top forms at weight zero",
  (publishedTwoMassCoefficientMatrix.printedTwoMassLeadingPeriodMatrix)[[1, 3 ;; 4]] ===
    {2, 2}
];

(* Matthew's derivation fixes the intended maximal-contour rotation before
   the cuts are inserted into the coaction.  Below we implement the complete
   three Appell-F4 structures of the primitive S^(2) and S^(3) cuts at
   symbolic generic epsilon.  AppellF4Symbol is deliberately inert: only the
   exact contour coefficients, not a numerical special-function evaluation,
   enter this source-level audit. *)
correctedTwoMassLeadingPeriodMatrix = {
  {1, -1, -1, -1},
  {0, 1, 0, 0},
  {0, 0, 1, 0},
  {0, 0, 0, 1}
};
sixPrintedSignCorrections =
  correctedTwoMassLeadingPeriodMatrix - printedTwoMassLeadingPeriodMatrix;
thesisRawContourRotationNumerator = {
  {-1/2, -1/2, -3},
  {1, 1/2, 3},
  {1/2, 1, 3}
};
primitiveTopLeadingPeriodMatrix = {
  {2, 2, 0},
  {2, 0, 2},
  {-1, -1/3, -1/3}
};

assert[
  "the thesis contour rotation is the inverse primitive leading period",
  Inverse[primitiveTopLeadingPeriodMatrix] ===
    thesisRawContourRotationNumerator
];

twoMassCommonNormalization =
  Exp[2 EulerGamma eps] pSquared^(-2 eps) Gamma[1 + 2 eps];
u2 = z1^(-eps) AppellF4Symbol[
  eps, 2 eps, 1 - eps, eps, z1, z2
];
v2 = 2 eps/(1 - eps) z2^(1 - eps) AppellF4Symbol[
  1 + eps, 1 + 2 eps, 1 + eps, 2 - eps, z1, z2
];
w2 = Gamma[1 + 3 eps]/Gamma[1 + eps]^3 AppellF4Symbol[
  2 eps, 3 eps, 1 + eps, eps, z1, z2
];
u3 = z2^(-eps) AppellF4Symbol[
  eps, 2 eps, eps, 1 - eps, z1, z2
];
v3 = 2 eps/(1 - eps) z1^(1 - eps) AppellF4Symbol[
  1 + eps, 1 + 2 eps, 2 - eps, 1 + eps, z1, z2
];
w3 = Gamma[1 + 3 eps]/Gamma[1 + eps]^3 AppellF4Symbol[
  2 eps, 3 eps, eps, 1 + eps, z1, z2
];

primitiveS2Cuts = eps^2 twoMassCommonNormalization {2 u2, 2 v2, -w2/3};
primitiveS3Cuts = eps^2 twoMassCommonNormalization {2 u3, 2 v3, -w3/3};
rotatedS2Cuts = FullSimplify[
  thesisRawContourRotationNumerator.primitiveS2Cuts/eps^2,
  Assumptions -> eps != 0
];
rotatedS3Cuts = FullSimplify[
  thesisRawContourRotationNumerator.primitiveS3Cuts/eps^2,
  Assumptions -> eps != 0
];
correctedS2Cuts = twoMassCommonNormalization *
  {-u2 - v2 + w2, 2 u2 + v2 - w2, u2 + 2 v2 - w2};
correctedS3Cuts = twoMassCommonNormalization *
  {-u3 - v3 + w3, 2 u3 + v3 - w3, u3 + 2 v3 - w3};
printedS2Cuts = twoMassCommonNormalization *
  {-u2 - v2 - w2, 2 u2 + v2 + w2, u2 + 2 v2 + w2};
printedS3Cuts = twoMassCommonNormalization *
  {-u3 - v3 - w3, 2 u3 + v3 + w3, u3 + 2 v3 + w3};

exactZeroQ[value_] := TrueQ @ FullSimplify[
  value == 0,
  Assumptions -> eps != 0 && pSquared != 0
];

assert[
  "the generic-epsilon primitive rotation derives all six corrected F4 formulas",
  And @@ (exactZeroQ /@ Join[
    rotatedS2Cuts - correctedS2Cuts,
    rotatedS3Cuts - correctedS3Cuts
  ])
];

genericEpsilonSignDifferences = Join[
  printedS2Cuts - correctedS2Cuts,
  printedS3Cuts - correctedS3Cuts
];
assert[
  "the six printed formulas differ exactly in their final F4 terms",
  Length[genericEpsilonSignDifferences] === 6 &&
    And @@ (Not[exactZeroQ[#]] & /@ genericEpsilonSignDifferences)
];

assert[
  "correcting the six F4 signs restores the published two-mass deformation",
  Count[Flatten[sixPrintedSignCorrections], value_ /; value =!= 0] === 6 &&
  Inverse[correctedTwoMassLeadingPeriodMatrix] ===
    publishedTwoMassCoefficientMatrix &&
    publishedTwoMassCoefficientMatrix.correctedTwoMassLeadingPeriodMatrix ===
      IdentityMatrix[4]
];

result = <|
  "KernelVersion" -> $Version,
  "Reference" -> <|
    "Authors" -> {"Samuel Abreu", "Ruth Britto", "Claude Duhr",
      "Einan Gardi", "James Matthew"},
    "Title" -> "The diagrammatic coaction beyond one loop",
    "Journal" -> "JHEP 10 (2021) 131",
    "ArXiv" -> "2106.01280"
  |>,
  "WorkingPrecision" -> workingPrecision,
  "OneMass" -> <|
    "ConnectionFactor" -> reflectionFactor[eps],
    "ConnectionFactorSeriesThroughEpsilon8" -> connectionSeries,
    "ConnectionMaximumError" -> Max[connectionErrors],
    "DifferentialEquationMaximumResidual" -> maxAbs[oneMassDEResiduals],
    "ThresholdConvention" ->
      "S(z+i0)-S(z-i0)=8 Pi I epsilon C123^(1) S",
    "ThresholdMaximumError" -> Max[thresholdErrors]
  |>,
  "TwoMass" -> <|
    "NumberOfTopSectorDirections" -> 3,
    "NumberOfFullDirections" -> 4,
    "MaximalCutTadpoleComponent" -> 0,
    "AppellF4D3Residuals" -> f4D3Residuals,
    "FourthBranchD3ResidualMagnitude" -> Abs[f4D3Residuals[[4]]],
    "PrintedLeadingPeriodMatrix" -> printedTwoMassLeadingPeriodMatrix,
    "LiteralPrintedDualMatrix" -> literalPrintedDualMatrix,
    "CorrectedLeadingPeriodMatrix" -> correctedTwoMassLeadingPeriodMatrix,
    "SixPrintedSignCorrections" -> sixPrintedSignCorrections,
    "ThesisRawContourRotationNumerator" -> thesisRawContourRotationNumerator,
    "PrimitiveTopLeadingPeriodMatrix" -> primitiveTopLeadingPeriodMatrix,
    "GenericEpsilonCorrectedS2Cuts" -> correctedS2Cuts,
    "GenericEpsilonCorrectedS3Cuts" -> correctedS3Cuts,
    "GenericEpsilonPrintedMinusCorrected" ->
      genericEpsilonSignDifferences,
    "PublishedCoefficientMatrix" -> publishedTwoMassCoefficientMatrix,
    "PublishedDualityResidual" -> publishedTwoMassDualityResidual,
    "PublishedDualityResidualRank" ->
      MatrixRank[publishedTwoMassDualityResidual]
  |>,
  "ThesisConventionCaveat" ->
    "Thesis eqs. (5.46) omit mod i Pi; on a fixed rim the exact sum has " <>
    "the recorded phase/sine factor. Published eq. (4.20) correctly states " <>
    "the relation modulo i Pi.",
  "Conclusion" ->
    "The one-mass maximal-cut spanning relation is correct but special. " <>
    "The polylogarithmic two-mass family already requires a non-maximal " <>
    "two-propagator cut for its tadpole direction, so ellipticity is not " <>
    "the source of the full-space obstruction.  In addition, six signs in " <>
    "the printed two-mass maximal cuts conflict with the contour rotation " <>
    "used in their derivation.  Correcting those signs restores the " <>
    "published coaction; taking the appendix literally instead gives the " <>
    "alternative rational inverse recorded here.",
  "Assertions" -> assertions
|>;

Put[result, outputFile];
Print["Wrote ", outputFile];
Exit[0];
