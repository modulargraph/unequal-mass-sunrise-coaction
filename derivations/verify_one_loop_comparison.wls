#!/usr/bin/env wolframscript

(* Compare the unequal-mass sunrise cut space with the one-loop homology
   relations of Abreu, Britto, Duhr and Gardi and with their one-mass
   two-loop sunset example.  The comparison uses only the exact PSLQ
   reconstruction of the transported period matrix. *)

ClearAll["Global`*"];

scriptDirectory = DirectoryName[ExpandFileName[$InputFileName]];
paperDirectory = ParentDirectory[scriptDirectory];
inputFile = FileNameJoin[{
  paperDirectory, "output", "verification", "period_constants_pslq.wl"
}];
outputFile = FileNameJoin[{
  paperDirectory, "output", "verification", "one_loop_comparison.wl"
}];
precisionAuditFile = FileNameJoin[{
  paperDirectory, "output", "verification", "one_loop_precision_audit.wl"
}];

If[! FileExistsQ[inputFile],
  Print["Missing reconstructed period matrix: ", inputFile];
  Exit[2]
];

data = Get[inputFile];
numericalCoefficients = data["NumericalPeriodMatrixCoefficients"];
coefficients = data["ReconstructedPeriodMatrixCoefficients"];
reportedOrder = data["ReportedEpsilonOrder"];
columnOrder = data["ColumnOrder"];
columnIndex = AssociationThread[columnOrder, Range[Length[columnOrder]]];

assertions = {};
assert[name_String, condition_] := Module[{passed = TrueQ[condition]},
  AppendTo[assertions, <|"Name" -> name, "Passed" -> passed|>];
  Print[If[passed, "PASS ", "FAIL "], name];
  If[! passed, Exit[3]]
];
auditAssertions = {};
auditAssert[name_String, condition_] := Module[{passed = TrueQ[condition]},
  AppendTo[auditAssertions, <|"Name" -> name, "Passed" -> passed|>];
  Print[If[passed, "PASS ", "FAIL "], name];
  If[! passed, Exit[3]]
];

leading = First[coefficients];
subtopologyRows = 1 ;; 3;
topSectorRows = 4 ;; 7;
maximalNames = {"XXX1", "XXX2", "XXX3", "XXX4"};
oneLineNames = {"X00", "0X0", "00X"};

maximalLeading = leading[[All, columnIndex /@ maximalNames]];
uncutLeading = leading[[All, columnIndex["000"]]];
oneLineLeading = leading[[All, columnIndex /@ oneLineNames]];

assert[
  "all maximal cuts vanish on the leading subtopology projection",
  maximalLeading[[subtopologyRows, All]] === ConstantArray[0, {3, 4}]
];
assert[
  "the uncut cycle has a nonzero leading subtopology projection",
  uncutLeading[[subtopologyRows]] === {1, 1, 1}
];
assert[
  "the one-line cycles have nonzero leading subtopology projections",
  MatrixRank[oneLineLeading[[subtopologyRows, All]]] === 3
];

(* These leading top-sector decompositions follow from the full rank-four
   maximal-cut block.  They are the closest analogue in this basis of the
   one-mass sunset relation that expresses a mass cut through maximal cuts. *)
topSectorRelations = <|
  "X00" -> <|"XXX2" -> 1/3, "XXX3" -> -1, "XXX4" -> -1|>,
  "0X0" -> <|"XXX2" -> 1/3, "XXX3" -> 1, "XXX4" -> -1|>,
  "00X" -> <|"XXX2" -> -2/3, "XXX4" -> 2|>
|>;

relationResidual[name_String, weights_Association] := Table[
  coefficients[[order, topSectorRows, columnIndex[name]]] -
    Total[
      KeyValueMap[
        #2 coefficients[[order, topSectorRows, columnIndex[#1]]] &,
        weights
      ]
    ],
  {order, reportedOrder + 1}
];
numericalRelationResidual[name_String, weights_Association] := Table[
  numericalCoefficients[[order, topSectorRows, columnIndex[name]]] -
    Total[
      KeyValueMap[
        #2 numericalCoefficients[[order, topSectorRows, columnIndex[#1]]] &,
        weights
      ]
    ],
  {order, reportedOrder + 1}
];
polynomialCoefficientNorm[expressions_] := Module[{numbers},
  numbers = Flatten[
    CoefficientList[Expand[#], Global`L] & /@
      Flatten @ N[expressions, 100]
  ];
  If[numbers === {}, 0, Max[Abs[numbers]]]
];

topSectorResiduals = Association @ KeyValueMap[
  #1 -> relationResidual[#1, #2] &,
  topSectorRelations
];
numericalTopSectorResiduals = Association @ KeyValueMap[
  #1 -> numericalRelationResidual[#1, #2] &,
  topSectorRelations
];
topSectorQuotientRemainders =
  Map[FullSimplify[Expand[#] /. Pi -> 0] &, topSectorResiduals, {3}];

rawVsReconstructedEpsilonOneMaximumError = Max[
  polynomialCoefficientNorm /@ KeyValueMap[
    numericalTopSectorResiduals[#1][[2]] - #2[[2]] &,
    topSectorResiduals
  ]
];
quotientEpsilonOneSignalAtLZero = AssociationMap[
  Max[Abs[N[topSectorQuotientRemainders[#][[2]] /. Global`L -> 0, 100]]] &,
  Keys[topSectorQuotientRemainders]
];

auditAssert[
  "the raw 100-digit epsilon^1 residuals agree with their exact reconstructions",
  rawVsReconstructedEpsilonOneMaximumError < 10^-80
];
auditAssert[
  "the epsilon^1 quotient failures are order one rather than numerical noise",
  Min[Values[quotientEpsilonOneSignalAtLZero]] > 1/10
];

assert[
  "the three one-line cuts have the stated leading top-sector decompositions",
  And @@ (PossibleZeroQ /@ Flatten[Values[topSectorResiduals][[All, 1]]])
];

topSectorQuotientStatus = AssociationMap[
  And @@ (PossibleZeroQ /@ Flatten[topSectorQuotientRemainders[#]]) &,
  Keys[topSectorQuotientRemainders]
];
topSectorQuotientZeroByOrder = AssociationMap[
  (And @@ (PossibleZeroQ /@ Flatten[#])) & /@
    topSectorQuotientRemainders[#] &,
  Keys[topSectorQuotientRemainders]
];
topSectorFirstFailureOrder = AssociationMap[
  First @ FirstPosition[topSectorQuotientZeroByOrder[#], False] - 1 &,
  Keys[topSectorQuotientZeroByOrder]
];
assert[
  "the fixed leading top-sector decompositions fail at epsilon^1 in the full i Pi quotient",
  Values[topSectorFirstFailureOrder] === {1, 1, 1}
];

maximalCoefficientMatrices = Table[
  coefficients[[order, topSectorRows, columnIndex /@ maximalNames]],
  {order, reportedOrder + 1}
];
formalDecomposition[vectorCoefficients_List] := Module[{solution},
  solution = ConstantArray[0, {reportedOrder + 1, Length[maximalNames]}];
  solution[[1]] = LinearSolve[
    maximalCoefficientMatrices[[1]],
    vectorCoefficients[[1]]
  ];
  Do[
    solution[[order]] = Expand @ LinearSolve[
      maximalCoefficientMatrices[[1]],
      vectorCoefficients[[order]] -
        Sum[
          maximalCoefficientMatrices[[r]] . solution[[order - r + 1]],
          {r, 2, order}
        ]
    ],
    {order, 2, reportedOrder + 1}
  ];
  solution
];
formalTopSectorDecompositions = AssociationMap[
  formalDecomposition @ Table[
    coefficients[[order, topSectorRows, columnIndex[#]]],
    {order, reportedOrder + 1}
  ] &,
  oneLineNames
];
formalReconstructionResidual[name_String] := Table[
  coefficients[[order, topSectorRows, columnIndex[name]]] -
    Sum[
      maximalCoefficientMatrices[[r]] .
        formalTopSectorDecompositions[name][[order - r + 1]],
      {r, 1, order}
    ],
  {order, reportedOrder + 1}
];
formalReconstructionResiduals = AssociationMap[
  formalReconstructionResidual,
  oneLineNames
];
formalReconstructionMaximumResidual = Max[
  polynomialCoefficientNorm /@ Values[formalReconstructionResiduals]
];
assert[
  "epsilon-dependent maximal-cut coefficients reconstruct every one-line top-sector projection through epsilon^4",
  formalReconstructionMaximumResidual < 10^-80
];

result = <|
  "KernelVersion" -> $Version,
  "SourceReconstructionFile" ->
    "output/verification/period_constants_pslq.wl",
  "ReportedEpsilonOrder" -> reportedOrder,
  "ColumnOrder" -> columnOrder,
  "OneLoopRelationsCompared" -> <|
    "SinglePlusDouble" ->
      "Sum_i C_i I + Sum_{i<j} C_{ij} I = -epsilon I mod i Pi",
    "DiscontinuityCut" -> "Disc_C I = -N_C C_C I mod i Pi",
    "IteratedDiscontinuity" ->
      "At one loop, successive first-type discontinuities are proportional to the cut on the union of the cut sets",
    "DualContourDeformation" ->
      "gamma_C = Gamma_C + a_C Sum_{e notin C} Gamma_{C union {e}}, with a_C=1/2 for odd |C| and zero otherwise"
  |>,
  "SubtopologyNoGo" -> <|
    "MaximalLeadingProjection" -> maximalLeading[[subtopologyRows, All]],
    "UncutLeadingProjection" -> uncutLeading[[subtopologyRows]],
    "OneLineLeadingProjection" -> oneLineLeading[[subtopologyRows, All]]
  |>,
  "TopSectorRelations" -> topSectorRelations,
  "TopSectorResiduals" -> topSectorResiduals,
  "TopSectorQuotientRemainders" -> topSectorQuotientRemainders,
  "TopSectorQuotientStatusThroughEpsilonOrder" ->
    topSectorQuotientStatus,
  "TopSectorQuotientZeroByOrder" -> topSectorQuotientZeroByOrder,
  "TopSectorFirstFailureOrder" -> topSectorFirstFailureOrder,
  "FormalTopSectorDecompositionColumnOrder" -> maximalNames,
  "FormalTopSectorDecompositionCoefficients" ->
    formalTopSectorDecompositions,
  "FormalTopSectorReconstructionResiduals" ->
    formalReconstructionResiduals,
  "FormalTopSectorReconstructionMaximumResidual" ->
    formalReconstructionMaximumResidual,
  "Assertions" -> assertions
|>;

Put[result, outputFile];
precisionAudit = <|
  "KernelVersion" -> $Version,
  "SourceReconstructionFile" ->
    "output/verification/period_constants_pslq.wl",
  "NumericalTopSectorEpsilonOneResidualsAtLZero" -> AssociationMap[
    N[numericalTopSectorResiduals[#][[2]] /. Global`L -> 0, 100] &,
    Keys[numericalTopSectorResiduals]
  ],
  "ExactTopSectorEpsilonOneResiduals" -> AssociationMap[
    FullSimplify[Expand[topSectorResiduals[#][[2]]]] &,
    Keys[topSectorResiduals]
  ],
  "QuotientTopSectorEpsilonOneResiduals" -> AssociationMap[
    topSectorQuotientRemainders[#][[2]] &,
    Keys[topSectorQuotientRemainders]
  ],
  "RawVsReconstructedMaximumCoefficientError" ->
    rawVsReconstructedEpsilonOneMaximumError,
  "QuotientSignalAtLZero" -> quotientEpsilonOneSignalAtLZero,
  "Assertions" -> auditAssertions
|>;
Put[precisionAudit, precisionAuditFile];
Print["Top-sector quotient status: ", topSectorQuotientStatus];
Print["Wrote ", outputFile];
Print["Wrote ", precisionAuditFile];
