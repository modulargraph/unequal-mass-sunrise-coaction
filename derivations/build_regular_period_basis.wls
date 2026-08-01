#!/usr/bin/env wolframscript

(* Build a full-rank equal-mass period basis at the regular point p^2=1/10.

   The singular p^2=0 Frobenius conversion is poorly conditioned for generic
   numerical columns.  This script instead constructs seven certified period
   columns at a regular point.  X00 is initialized from its large-momentum
   Frobenius expansion; XXX1 and XXX3 are initialized from complete local
   Frobenius recurrences at p^2=0; 000 and XXX2 are imported from the
   certified asymptotic-anchor cache; and XXX4 is imported from its separate
   high-precision construction.  The resulting contour-scaled canonical
   matrix has an invertible epsilon^0 coefficient.
*)

ClearAll["Global`*"];
$RecursionLimit = 10000;
$MaxExtraPrecision = 10000;

scriptDirectory = DirectoryName[ExpandFileName[$InputFileName]];
paperDirectory = ParentDirectory[scriptDirectory];
projectDirectory = paperDirectory;
diffExpDirectory =
  FileNameJoin[{projectDirectory, "vendor", "diffexp_refactored"}];
deFile = FileNameJoin[{
  paperDirectory, "output", "fire", "unequal_sunrise",
  "unequal_sunrise_de.wl"
}];
periodFile = FileNameJoin[{
  paperDirectory, "output", "transport", "equal_mass_period_data.wl"
}];
anchorFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "path_discontinuity_anchor_cache_v2.wl"
}];
maximalFourFile = FileNameJoin[{
  paperDirectory, "output", "transport", "maximal_four_transport.wl"
}];
pathScriptFile = FileNameJoin[{
  scriptDirectory, "transport_path_discontinuities.wls"
}];
outputFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "equal_mass_regular_period_basis.wl"
}];
stageCacheFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "equal_mass_regular_period_basis_stage_cache_v1.wl"
}];

Scan[
  If[! FileExistsQ[#],
    Print["Missing prerequisite: ", #];
    Exit[2]
  ] &,
  {deFile, periodFile, anchorFile, maximalFourFile, pathScriptFile}
];

Get[FileNameJoin[{diffExpDirectory, "DiffExp2.m"}]];
deData = Get[deFile];
periodData = Get[periodFile];
anchorData = Get[anchorFile];
maximalFourData = Get[maximalFourFile];

diffExpCommit = StringTrim @ RunProcess[
  {"git", "-C", diffExpDirectory, "rev-parse", "HEAD"}
]["StandardOutput"];
scriptHash = FileHash[ExpandFileName[$InputFileName], "SHA256"];
deHash = FileHash[deFile, "SHA256"];
periodHash = FileHash[periodFile, "SHA256"];
anchorHash = FileHash[anchorFile, "SHA256"];
maximalFourHash = FileHash[maximalFourFile, "SHA256"];
pathScriptHash = FileHash[pathScriptFile, "SHA256"];
digest[expression_] := IntegerString[
  Hash[expression, "SHA256"],
  16,
  64
];
atomicPut[expression_, file_String] := Module[{temporary},
  temporary = FileNameJoin[{
    DirectoryName[file],
    "." <> FileNameTake[file] <> ".tmp-" <>
      ToString[$ProcessID] <> "-" <>
      StringReplace[CreateUUID[], "-" -> ""]
  }];
  Put[expression, temporary];
  RenameFile[temporary, file, OverwriteTarget -> True]
];

validVectorRecordQ[record_, minimumCompleteMax_Integer] :=
  AssociationQ[record] &&
    ListQ[Lookup[record, "Value", None]] &&
    Length[record["Value"]] === 7 &&
    AssociationQ[Lookup[record, "Window", None]] &&
    IntegerQ[Lookup[record["Window"], "Min", None]] &&
    IntegerQ[Lookup[record["Window"], "CompleteMax", None]] &&
    record["Window", "CompleteMax"] >= minimumCompleteMax;

If[
  Lookup[anchorData, "Schema", None] =!=
      "sunrise-path-anchor/v2" ||
    Lookup[anchorData, "AnchorMethod", None] =!= "asymptotic" ||
    Lookup[anchorData, "PayloadDigest", None] =!=
      digest[{
        Lookup[anchorData, "UncutEqualAnchorRecord", None],
        Lookup[anchorData, "XXX2EqualAnchorRecord", None]
      }] ||
    Lookup[anchorData, "ProvenanceDigest", None] =!=
      digest[anchorData["Provenance"]] ||
    Lookup[anchorData["Provenance"], "KernelVersion", None] =!=
      $Version ||
    Lookup[anchorData["Provenance"], "DiffExpCommit", None] =!=
      diffExpCommit ||
    Lookup[anchorData["Provenance"], "DEHash", None] =!= deHash ||
    Lookup[anchorData["Provenance"], "PeriodHash", None] =!=
      periodHash ||
    Lookup[anchorData["Provenance"], "ScriptHash", None] =!=
      pathScriptHash,
  Print["Asymptotic-anchor provenance check failed."];
  Exit[2]
];

workingPrecision = anchorData["WorkingPrecision"];
transportEpsilonOrder = anchorData["TransportEpsilonOrder"];
deltaExponent = anchorData["DeltaExponent"];
expansionOrder = anchorData["ExpansionOrder"];
anchorX = anchorData["AnchorX"];
reportedEpsilonOrder = 4;
basisEpsilonOrder = reportedEpsilonOrder + 1;
requiredMaterialDigits = 100;
spatialOrder =
  Lookup[anchorData["Provenance"], "SpatialOrder", Missing["Absent"]];
largeX =
  Lookup[anchorData["Provenance"], "LargeX", Missing["Absent"]];
tinyX = 10^(-deltaExponent);
nearZero = 1/1000;
normalization = Exp[2 EulerGamma eps];
uncutSpatialRatio = 9/largeX;
uncutFirstOmittedPower =
  uncutSpatialRatio^(spatialOrder + 1);

If[
  workingPrecision < 120 ||
    transportEpsilonOrder < basisEpsilonOrder + 3 ||
    deltaExponent < requiredMaterialDigits + 25 ||
    ! IntegerQ[spatialOrder] ||
    ! IntegerQ[largeX] ||
    N[uncutFirstOmittedPower, 50] >=
      10^(-(requiredMaterialDigits + 20)) ||
    maximalFourData["RegularAnchor"] =!= anchorX,
  Print["Insufficient or inconsistent transport settings."];
  Exit[2]
];

{x, eps} = {Global`x, Global`eps};
equalMatrix = Map[
  Cancel,
  deData["Matrices"][psq] /. {
    psq -> x, m1sq -> 1, m2sq -> 1, m3sq -> 1, d -> 2 - 2 eps
  },
  {2}
];
equalDecomposition = {
  {1/3, 1/3, 1/3, 0, 0, 0, 0},
  {0, 0, 0, 1, 0, 0, 0},
  {0, 0, 0, 0, 1/3, 1/3, 1/3},
  {1, -1, 0, 0, 0, 0, 0},
  {0, 0, 0, 0, 1, -1, 0},
  {1, 1, -2, 0, 0, 0, 0},
  {0, 0, 0, 0, 1, 1, -2}
};
inverseEqualDecomposition = Inverse[equalDecomposition];
equalBlockIndices = {{1, 2, 3}, {4, 5, 6, 7}};
decomposedEqualMatrix = Map[
  Cancel,
  equalDecomposition . equalMatrix . inverseEqualDecomposition,
  {2}
];

DiffExp2`LoadConfiguration[
  "RecurrenceBackend" -> "Cpp",
  "WorkingPrecision" -> workingPrecision,
  "ExpansionOrder" -> expansionOrder,
  "EpsilonOrder" -> transportEpsilonOrder,
  "DivisionOrder" -> 4,
  "DeltaPrescriptions" -> {{x, 1}, {x - 1, 1}, {x - 9, 1}},
  "UsePade" -> True,
  "Verbosity" -> 0
];
equalBlockSystems = DiffExp2`LoadSystem[
  <|
    "Matrix" -> decomposedEqualMatrix[[#, #]],
    "Variable" -> x
  |>
] & /@ equalBlockIndices;

SetAttributes[catchTransport, HoldAll];
catchTransport[expression_] := Catch[expression, "DiffExp2Error"];
plainValue[result_] :=
  DiffExp2`EpsilonExpression[result["Value"], eps];
valueWindowRecord[record_Association] :=
  KeyTake[record, {"Value", "Window"}];
seriesRecord[
    expression_, minimum_Integer, completeMaximum_Integer
  ] := <|
  "Value" -> Normal @ Series[
    expression,
    {eps, 0, completeMaximum}
  ],
  "Window" -> <|
    "Min" -> minimum,
    "CompleteMax" -> completeMaximum
  |>
|>;

materialPrecisionReport[expressions_] := Module[
  {numbers, components, materialThreshold},
  materialThreshold = 10^-Min[80, Floor[workingPrecision/3]];
  numbers = Cases[
    expressions,
    number_?InexactNumberQ /;
      TrueQ[Abs[N[number, 40]] > materialThreshold],
    Infinity
  ];
  components = Select[
    Flatten[({Re[#], Im[#]} & /@ numbers)],
    ! PossibleZeroQ[#] &&
      TrueQ[Abs[N[#, 40]] > materialThreshold] &
  ];
  <|
    "MaterialThreshold" -> materialThreshold,
    "Count" -> Length[numbers],
    "MinimumComplexPrecision" ->
      If[numbers === {}, Infinity, Min[Precision /@ numbers]],
    "MinimumComponentPrecision" ->
      If[components === {}, Infinity, Min[Precision /@ components]],
    "MinimumComplexAccuracy" ->
      If[numbers === {}, Infinity, Min[Accuracy /@ numbers]],
    "MinimumComponentAccuracy" ->
      If[components === {}, Infinity, Min[Accuracy /@ components]]
  |>
];

requireMaterialPrecision[label_String, expressions_] := Module[{report},
  report = materialPrecisionReport[expressions];
  Print[
    "PRECISION ", label,
    " complex=", InputForm[report["MinimumComplexPrecision"]],
    " components=", InputForm[report["MinimumComponentPrecision"]]
  ];
  If[
    report["MinimumComplexPrecision"] < requiredMaterialDigits ||
      report["MinimumComponentPrecision"] < requiredMaterialDigits,
    Print[
      "FAIL ", label, ": fewer than ", requiredMaterialDigits,
      " material digits."
    ];
    Exit[4]
  ];
  report
];

transportSystem[
    system_, inputRecord_Association, from_, to_, label_String
  ] := Module[{boundary, result, seconds, outputWindow},
  boundary = DiffExp2`PrepareBoundary[
    inputRecord["Value"],
    "EpsilonOrder" -> inputRecord["Window", "CompleteMax"]
  ];
  seconds = AbsoluteTiming[
    result = catchTransport[
      DiffExp2`TransportEndpoint[system, boundary, from, to]
    ];
  ][[1]];
  If[
    FailureQ[result] || TrueQ[result["EndpointIsSingular"]],
    Print["FAIL ", label, ": ", InputForm[result]];
    Exit[3]
  ];
  outputWindow = DiffExp2`EpsilonWindow[result];
  If[
    outputWindow["CompleteMax"] <
      inputRecord["Window", "CompleteMax"],
    Print[
      "FAIL ", label, ": epsilon window shrank to ",
      InputForm[outputWindow]
    ];
    Exit[3]
  ];
  Print[
    "LEG ", label,
    " seconds=", N[seconds, 8],
    " segments=", result["SegmentCount"],
    " window=", InputForm[outputWindow]
  ];
  <|
    "Value" -> plainValue[result],
    "Window" -> outputWindow,
    "Seconds" -> seconds,
    "SegmentCount" -> result["SegmentCount"]
  |>
];

transportEqualColumn[
    name_String, inputRecord_Association, from_, to_
  ] := Module[
  {decomposed, records, values, activeRecords, indices, record},
  decomposed = Chop[
    equalDecomposition . inputRecord["Value"],
    10^(-Floor[2 workingPrecision/3])
  ] /. (number_?InexactNumberQ /; TrueQ[number == 0]) :> 0;
  records = Table[
    indices = equalBlockIndices[[block]];
    If[
      And @@ (PossibleZeroQ /@ decomposed[[indices]]),
      <|
        "Zero" -> True,
        "Value" -> ConstantArray[0, Length[indices]]
      |>,
      record = transportSystem[
        equalBlockSystems[[block]],
        <|
          "Value" -> decomposed[[indices]],
          "Window" -> inputRecord["Window"]
        |>,
        from,
        to,
        name <> "-block-" <> ToString[block]
      ];
      Join[<|"Zero" -> False|>, valueWindowRecord[record]]
    ],
    {block, Length[equalBlockIndices]}
  ];
  values = Lookup[records, "Value"];
  activeRecords = Select[records, ! TrueQ[#["Zero"]] &];
  <|
    "Value" -> inverseEqualDecomposition . Join @@ values,
    "Window" -> <|
      "Min" -> Min[
        Lookup[Lookup[activeRecords, "Window"], "Min"]
      ],
      "CompleteMax" -> Min[
        Lookup[Lookup[activeRecords, "Window"], "CompleteMax"]
      ]
    |>
  |>
];

localFrobeniusData[xOfY_, y_, order_Integer] :=
  localFrobeniusData[xOfY, y, order] = Module[{matrixY, yMatrix},
    matrixY = Together[(equalMatrix /. x -> xOfY) D[xOfY, y]];
    yMatrix = Map[
      Normal @ Series[#, {y, 0, order}] &,
      y matrixY,
      {2}
    ];
    Table[
      Map[Coefficient[#, y, n] &, yMatrix, {2}],
      {n, 0, order}
    ]
  ];

localFrobeniusVector[
    xOfY_, y_, lambda_, leadingVector_, amplitude_, order_Integer
  ] := Module[
  {
    bCoefficients, coefficients, n, rhs, next, amplitudeSeries,
    spatialSeries, localEpsilonOrder
  },
  bCoefficients = localFrobeniusData[xOfY, y, order];
  coefficients = {leadingVector};
  Do[
    rhs = Sum[
      bCoefficients[[k + 1]] . coefficients[[n - k + 1]],
      {k, 1, n}
    ];
    next = Together @ LinearSolve[
      (lambda + n) IdentityMatrix[7] - bCoefficients[[1]],
      rhs
    ];
    AppendTo[coefficients, next],
    {n, 1, order}
  ];
  localEpsilonOrder = transportEpsilonOrder + 3;
  amplitudeSeries = Normal @ Series[
    amplitude y^lambda,
    {eps, 0, localEpsilonOrder}
  ];
  spatialSeries = Total @ Table[
    Map[
      Normal @ Series[#, {eps, 0, localEpsilonOrder}] &,
      coefficients[[n + 1]] y^n
    ],
    {n, 0, order}
  ];
  Map[
    Normal @ Series[
      amplitudeSeries #,
      {eps, 0, transportEpsilonOrder}
    ] &,
    spatialSeries
  ]
];

stageSettings = <|
  "Schema" -> "sunrise-equal-regular-period-basis-stage/v1",
  "ScriptHash" -> scriptHash,
  "KernelVersion" -> $Version,
  "DiffExpCommit" -> diffExpCommit,
  "DEHash" -> deHash,
  "PeriodHash" -> periodHash,
  "AnchorFileHash" -> anchorHash,
  "MaximalFourHash" -> maximalFourHash,
  "WorkingPrecision" -> workingPrecision,
  "TransportEpsilonOrder" -> transportEpsilonOrder,
  "ExpansionOrder" -> expansionOrder,
  "SpatialOrder" -> spatialOrder,
  "LargeX" -> largeX,
  "UncutSpatialRatio" -> uncutSpatialRatio,
  "UncutFirstOmittedPower" -> uncutFirstOmittedPower,
  "NearZero" -> nearZero,
  "AnchorX" -> anchorX
|>;
stageCache = If[
  FileExistsQ[stageCacheFile],
  Quiet @ Check[Get[stageCacheFile], <||>],
  <||>
];
validStageCache =
  AssociationQ[stageCache] &&
    Lookup[stageCache, "Settings", None] === stageSettings &&
    Lookup[stageCache, "PayloadDigest", None] ===
      digest[KeyDrop[stageCache, "PayloadDigest"]];
If[! validStageCache, stageCache = <|"Settings" -> stageSettings|>];
saveStageRecord[key_String, record_Association] := (
  stageCache = KeyDrop[stageCache, "PayloadDigest"];
  AssociateTo[stageCache, key -> record];
  AssociateTo[stageCache, "PayloadDigest" -> digest[stageCache]];
  atomicPut[stageCache, stageCacheFile];
  Print["WROTE ", stageCacheFile, " (", key, ")"]
);

(* Large-momentum construction of X00. *)
yNegativeInfinity = Global`yNegativeInfinity;
oneTadpoleAmplitude =
  -normalization Exp[I Pi eps] eps Gamma[eps]/Gamma[-eps];
oneHardAmplitude =
  -normalization Exp[I Pi eps] eps^2 Gamma[eps] Gamma[-eps]/
    Gamma[-2 eps];
oneX00Boundary =
  localFrobeniusVector[
    -1/yNegativeInfinity,
    yNegativeInfinity,
    0,
    {0, 1, 1, 0, 0, 0, 0},
    oneTadpoleAmplitude,
    spatialOrder
  ] +
  localFrobeniusVector[
    -1/yNegativeInfinity,
    yNegativeInfinity,
    1 + eps,
    {0, 0, 0, 1, 0, 0, eps},
    oneHardAmplitude,
    spatialOrder
  ];
If[
  validStageCache &&
    validVectorRecordQ[
      Lookup[stageCache, "X00AnchorRecord", None],
      transportEpsilonOrder
    ],
  Print["REUSING REGULAR-BASIS X00 CACHE"];
  x00AnchorRecord = stageCache["X00AnchorRecord"],
  x00AnchorRecord = transportEqualColumn[
    "regular-basis-X00",
    seriesRecord[
      oneX00Boundary /. yNegativeInfinity -> 1/largeX,
      0,
      transportEpsilonOrder
    ],
    -largeX,
    anchorX
  ];
  saveStageRecord["X00AnchorRecord", x00AnchorRecord]
];
zeroX0Permutation = {2, 1, 3, 4, 5, 7, 6};
zeroX0AnchorRecord = <|
  "Value" -> x00AnchorRecord["Value"][[zeroX0Permutation]],
  "Window" -> x00AnchorRecord["Window"]
|>;

(* Complete local recurrences for the two p^2=0 maximal sectors. *)
yZero = Global`yZero;
maximalOneS111 =
  normalization 3^(-eps - 1/2)/(2 Pi eps Gamma[-2 eps]);
maximalOneBoundary = localFrobeniusVector[
  yZero,
  yZero,
  0,
  {0, 0, 0, 1, (1 + 2 eps)/3, (1 + 2 eps)/3,
    (1 + 2 eps)/3},
  eps^2 maximalOneS111,
  spatialOrder
] /. yZero -> nearZero;
If[
  validStageCache &&
    validVectorRecordQ[
      Lookup[stageCache, "XXX1AnchorRecord", None],
      transportEpsilonOrder
    ],
  Print["REUSING REGULAR-BASIS XXX1 CACHE"];
  xxx1AnchorRecord = stageCache["XXX1AnchorRecord"],
  xxx1AnchorRecord = transportEqualColumn[
    "regular-basis-XXX1",
    seriesRecord[maximalOneBoundary, 0, transportEpsilonOrder],
    nearZero,
    anchorX
  ];
  saveStageRecord["XXX1AnchorRecord", xxx1AnchorRecord]
];

maximalThreeAmplitude =
  Exp[-2 Pi I eps] normalization eps^3 Gamma[-eps] Gamma[eps]/
    (4 Pi^2 Gamma[-2 eps]);
maximalThreeBoundary = localFrobeniusVector[
  yZero,
  yZero,
  eps,
  {0, 0, 0, 0, 0, -1, 1},
  maximalThreeAmplitude,
  spatialOrder
] /. yZero -> nearZero;
If[
  validStageCache &&
    validVectorRecordQ[
      Lookup[stageCache, "XXX3AnchorRecord", None],
      transportEpsilonOrder
    ],
  Print["REUSING REGULAR-BASIS XXX3 CACHE"];
  xxx3AnchorRecord = stageCache["XXX3AnchorRecord"],
  xxx3AnchorRecord = transportEqualColumn[
    "regular-basis-XXX3",
    seriesRecord[maximalThreeBoundary, 0, transportEpsilonOrder],
    nearZero,
    anchorX
  ];
  saveStageRecord["XXX3AnchorRecord", xxx3AnchorRecord]
];

uncutAnchorRecord = anchorData["UncutEqualAnchorRecord"];
xxx2AnchorRecord = anchorData["XXX2EqualAnchorRecord"];
xxx4AnchorRecord = <|
  "Value" -> Join[
    ConstantArray[0, 3],
    maximalFourData["RegularAnchorTopSectorQSeries"]
  ],
  "Window" -> <|"Min" -> 0, "CompleteMax" -> 8|>
|>;

regularQRecords = <|
  "000" -> uncutAnchorRecord,
  "X00" -> x00AnchorRecord,
  "0X0" -> zeroX0AnchorRecord,
  "XXX1" -> xxx1AnchorRecord,
  "XXX2" -> xxx2AnchorRecord,
  "XXX3" -> xxx3AnchorRecord,
  "XXX4" -> xxx4AnchorRecord
|>;
If[
  ! And @@ (
    validVectorRecordQ[#, transportEpsilonOrder] & /@
      Values[regularQRecords]
  ),
  Print["FAIL malformed regular period record."];
  Exit[3]
];

columnOrder = {"000", "X00", "0X0", "XXX1", "XXX2", "XXX3", "XXX4"};
contourScales = <|
  "000" -> 1,
  "X00" -> 1/eps,
  "0X0" -> 1/eps,
  "XXX1" -> I Pi/eps^2,
  "XXX2" -> Pi^2/eps,
  "XXX3" -> Pi^2/eps,
  "XXX4" -> Pi^2/eps
|>;
canonicalBasis[q_] := {
  q[[2]],
  q[[1]],
  q[[3]],
  Sqrt[3] q[[4]]/2,
  (2 q[[5]] - q[[6]] - q[[7]])/eps,
  (q[[6]] - q[[7]])/eps,
  Sqrt[3] (
    2 (q[[5]] + q[[6]] + q[[7]]) - (5 eps + 2) q[[4]]
  )/(4 eps)
};
canonicalColumns = AssociationMap[
  Normal @ Series[
    contourScales[#] canonicalBasis[regularQRecords[#]["Value"]],
    {eps, 0, basisEpsilonOrder}
  ] &,
  columnOrder
];
canonicalMatrix = Transpose[Lookup[canonicalColumns, columnOrder]];
canonicalCoefficients = Table[
  N[
    Map[
      Coefficient[#, eps, order] &,
      canonicalMatrix,
      {2}
    ],
    140
  ],
  {order, 0, basisEpsilonOrder}
];
basisPrecision = requireMaterialPrecision[
  "regular-period-basis",
  canonicalCoefficients
];
leadingMatrix = First[canonicalCoefficients];
leadingRank = MatrixRank[N[leadingMatrix, 100], Tolerance -> 10^-80];
leadingDeterminant = Det[leadingMatrix];
leadingSingularValues = SingularValueList[N[leadingMatrix, 100]];
leadingConditionNumber =
  First[leadingSingularValues]/Last[leadingSingularValues];
boundaryExpectedLeadingMatrix = {
  {1, 1, 0, 0, 0, 0, 0},
  {1, 0, 1, 0, 0, 0, 0},
  {1, 1, 1, 0, 0, 0, 0},
  {0, 0, 0, -I/2, 0, 0, 0},
  {0, 1, 1, 0, 0, 0, -1},
  {0, 1, -1, 0, 0, -1, 0},
  {0, 0, 0, I/4, -3 I/4, 0, -I/4}
};
regularVsBoundaryLeadingDifference =
  leadingMatrix - N[boundaryExpectedLeadingMatrix, 120];
regularVsBoundaryLeadingDifferenceNorm =
  Max[Abs @ Flatten[regularVsBoundaryLeadingDifference]];
If[
  leadingRank =!= 7 || leadingConditionNumber > 10^6,
  Print[
    "FAIL regular basis leading matrix: rank=", leadingRank,
    " condition=", InputForm[leadingConditionNumber]
  ];
  Exit[4]
];

provenance = <|
  "Schema" -> "sunrise-equal-regular-period-basis/v1",
  "ScriptHash" -> scriptHash,
  "KernelVersion" -> $Version,
  "DiffExpCommit" -> diffExpCommit,
  "DEHash" -> deHash,
  "PeriodHash" -> periodHash,
  "AnchorFileHash" -> anchorHash,
  "AnchorProvenanceDigest" -> anchorData["ProvenanceDigest"],
  "PathScriptHash" -> pathScriptHash,
  "MaximalFourHash" -> maximalFourHash,
  "WorkingPrecision" -> workingPrecision,
  "TransportEpsilonOrder" -> transportEpsilonOrder,
  "BasisEpsilonOrder" -> basisEpsilonOrder,
  "ExpansionOrder" -> expansionOrder,
  "DeltaExponent" -> deltaExponent,
  "SpatialOrder" -> spatialOrder,
  "LargeX" -> largeX,
  "UncutSpatialRatio" -> uncutSpatialRatio,
  "UncutFirstOmittedPower" -> uncutFirstOmittedPower,
  "NearZero" -> nearZero,
  "AnchorX" -> anchorX
|>;
summary = <|
  "Schema" -> "sunrise-equal-regular-period-basis/v1",
  "Provenance" -> provenance,
  "ProvenanceDigest" -> digest[provenance],
  "ColumnOrder" -> columnOrder,
  "ContourScales" -> contourScales,
  "RegularQRecords" -> regularQRecords,
  "CanonicalColumns" -> canonicalColumns,
  "CanonicalMatrix" -> canonicalMatrix,
  "CanonicalCoefficientMatrices" -> canonicalCoefficients,
  "LeadingMatrix" -> leadingMatrix,
  "BoundaryExpectedLeadingMatrix" -> boundaryExpectedLeadingMatrix,
  "LeadingRank" -> leadingRank,
  "LeadingDeterminant" -> leadingDeterminant,
  "LeadingSingularValues" -> leadingSingularValues,
  "LeadingConditionNumber" -> leadingConditionNumber,
  "RegularVsBoundaryLeadingDifference" ->
    regularVsBoundaryLeadingDifference,
  "RegularVsBoundaryLeadingDifferenceNorm" ->
    regularVsBoundaryLeadingDifferenceNorm,
  "PrecisionReport" -> basisPrecision
|>;
AssociateTo[
  summary,
  "PayloadDigest" -> digest[KeyDrop[summary, "PayloadDigest"]]
];
atomicPut[summary, outputFile];
Print["LEADING RANK = ", leadingRank];
Print[
  "LEADING CONDITION NUMBER = ",
  InputForm[leadingConditionNumber]
];
Print[
  "REGULAR-vs-BOUNDARY LEADING DIFFERENCE (diagnostic) = ",
  InputForm[regularVsBoundaryLeadingDifferenceNorm]
];
Print["WROTE ", outputFile];
