#!/usr/bin/env wolframscript

(* Independent high-precision quotient checks for the directly transported
   physical and sequential discontinuities.

   The direct based-loop residual is transported back from the unequal-mass
   anchor to the regular equal-mass point p^2=1/10.  It is decomposed in a
   certified seven-period basis there, and the same coordinates combine the
   known p^2=0 Frobenius columns.  Every coefficient of eps^n L^ell is then
   reconstructed against the certified equal-mass weight basis.
   Reduction modulo i Pi means the full ideal i Pi A and is implemented only
   after exact reconstruction by Pi -> 0.

   The already returned sequential columns are treated in exactly the same
   way.  The two pseudothreshold classes are required to agree
   coefficientwise through eps^4; their common class has genuine
   higher-order e4 support in addition to e7.  The mass loop is required to
   vanish altogether in A/(i Pi A).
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
regularBasisFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "equal_mass_regular_period_basis.wl"
}];
maximalFourFile = FileNameJoin[{
  paperDirectory, "output", "transport", "maximal_four_transport.wl"
}];
directFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "path_discontinuity_transport.wl"
}];
directRefinementFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "path_discontinuity_return_refinement.wl"
}];
sequentialFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "sequential_discontinuity_transport.wl"
}];
reconstructionFile = FileNameJoin[{
  paperDirectory, "output", "verification",
  "period_constants_pslq.wl"
}];
outputFile = FileNameJoin[{
  paperDirectory, "output", "verification",
  "transported_discontinuity_quotient.wl"
}];
directEqualCacheFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "direct_residual_equal_anchor_cache_v1.wl"
}];
directRefinementScriptFile = FileNameJoin[{
  scriptDirectory, "refine_direct_physical_return.wls"
}];
sequentialScriptFile = FileNameJoin[{
  scriptDirectory, "transport_sequential_discontinuities.wls"
}];

Scan[
  If[! FileExistsQ[#],
    Print["Missing required input: ", #];
    Exit[2]
  ] &,
  {
    deFile, periodFile, regularBasisFile, maximalFourFile,
    directFile, directRefinementFile, sequentialFile, reconstructionFile,
    directRefinementScriptFile, sequentialScriptFile
  }
];

Get[FileNameJoin[{diffExpDirectory, "DiffExp2.m"}]];
deData = Quiet @ Check[Get[deFile], $Failed];
periodData = Quiet @ Check[Get[periodFile], $Failed];
regularBasisData = Quiet @ Check[Get[regularBasisFile], $Failed];
maximalFourData = Quiet @ Check[Get[maximalFourFile], $Failed];
directData = Quiet @ Check[Get[directFile], $Failed];
directRefinementData =
  Quiet @ Check[Get[directRefinementFile], $Failed];
sequentialData = Quiet @ Check[Get[sequentialFile], $Failed];
reconstruction = Quiet @ Check[Get[reconstructionFile], $Failed];
If[
  ! AssociationQ[deData] ||
    ! AssociationQ[periodData] ||
    ! AssociationQ[regularBasisData] ||
    ! AssociationQ[maximalFourData] ||
    ! AssociationQ[directData] ||
    ! AssociationQ[directRefinementData] ||
    ! AssociationQ[sequentialData] ||
    ! AssociationQ[reconstruction],
  Print["A required transport or reconstruction artifact is malformed."];
  Exit[2]
];
currentDiffExpCommit = StringTrim @ RunProcess[
  {"git", "-C", diffExpDirectory, "rev-parse", "HEAD"}
]["StandardOutput"];
currentDEHash = FileHash[deFile, "SHA256"];
currentPeriodHash = FileHash[periodFile, "SHA256"];
currentRegularBasisHash = FileHash[regularBasisFile, "SHA256"];
currentMaximalFourHash = FileHash[maximalFourFile, "SHA256"];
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

If[
  Lookup[directData, "Schema", None] =!=
      "sunrise-path-discontinuity/v2" ||
    Lookup[directData, "DiffExp2Commit", None] =!=
      currentDiffExpCommit ||
    Lookup[directData, "DEHash", None] =!= currentDEHash ||
    Lookup[directData, "PeriodHash", None] =!= currentPeriodHash ||
    Lookup[directData, "WorkingPrecision", 0] < 200 ||
    Lookup[directData, "ComparisonEpsilonOrder", -Infinity] < 5 ||
    Lookup[directData, "DeltaExponent", 0] < 125 ||
    Lookup[
      Lookup[directData, "PathCoefficientPrecision", <||>],
      "MinimumComplexPrecision",
      0
    ] < 100 ||
    Lookup[
      Lookup[directData, "PathCoefficientPrecision", <||>],
      "MinimumComponentPrecision",
      0
    ] < 100,
  Print["Direct transport is not a v2 result with sufficient epsilon buffer."];
  Exit[2]
];
If[
    Lookup[directRefinementData, "Schema", None] =!=
      "sunrise-path-return-refinement/v1" ||
    Lookup[directRefinementData, "ScriptHash", None] =!=
      FileHash[directRefinementScriptFile, "SHA256"] ||
    Lookup[directRefinementData, "DiffExp2Commit", None] =!=
      currentDiffExpCommit ||
    Lookup[directRefinementData, "DEHash", None] =!= currentDEHash ||
    Lookup[directRefinementData, "BaselinePathHash", None] =!=
      FileHash[directFile, "SHA256"] ||
    Lookup[directRefinementData, "PayloadDigest", None] =!=
      digest[KeyDrop[directRefinementData, "PayloadDigest"]] ||
    ! MemberQ[
      {"CertifiedCorrectedFullPath", "ReturnOnlyRefinement"},
      Lookup[
        directRefinementData,
        "Mode",
        "ReturnOnlyRefinement"
      ]
    ] ||
    Lookup[directRefinementData, "RefinedExpansionOrder", 0] <
      If[
        Lookup[directRefinementData, "Mode", None] ===
          "CertifiedCorrectedFullPath",
        210,
        250
      ] ||
    Lookup[directRefinementData, "RequiredCancellationDigits", 0] < 100 ||
    Lookup[
      directRefinementData,
      "MaximumLeadingPhysicalResidual",
      Infinity
    ] >= 10^-100 ||
    Lookup[
      Lookup[directRefinementData, "PathCoefficientPrecision", <||>],
      "MinimumComponentPrecision",
      0
    ] < 100,
  Print["The refined direct return is not a certified 100-digit result."];
  Exit[2]
];
If[
  Lookup[regularBasisData, "Schema", None] =!=
      "sunrise-equal-regular-period-basis/v1" ||
    Lookup[regularBasisData, "LeadingRank", None] =!= 7 ||
    Lookup[regularBasisData["Provenance"], "DiffExpCommit", None] =!=
      currentDiffExpCommit ||
    Lookup[regularBasisData["Provenance"], "DEHash", None] =!=
      currentDEHash ||
    Lookup[regularBasisData["Provenance"], "PeriodHash", None] =!=
      currentPeriodHash ||
    Lookup[regularBasisData["Provenance"], "MaximalFourHash", None] =!=
      currentMaximalFourHash,
  Print["Regular period basis provenance check failed."];
  Exit[2]
];
If[
  Lookup[sequentialData, "Schema", None] =!=
      "sunrise-sequential-discontinuity/v3" ||
    Lookup[sequentialData, "ScriptHash", None] =!=
      FileHash[sequentialScriptFile, "SHA256"] ||
    Lookup[sequentialData, "DiffExp2Commit", None] =!=
      currentDiffExpCommit ||
    Lookup[sequentialData, "DEHash", None] =!= currentDEHash ||
    Lookup[sequentialData, "PeriodHash", None] =!= currentPeriodHash ||
    Lookup[sequentialData, "RegularBasisHash", None] =!=
      currentRegularBasisHash ||
    Lookup[sequentialData, "MaximalFourHash", None] =!=
      currentMaximalFourHash ||
    Lookup[sequentialData, "ReportedEpsilonOrder", -Infinity] < 4 ||
    Lookup[sequentialData, "LeadingRank", None] =!= 2 ||
    Lookup[sequentialData, "LeadingOrders", None] =!= <|
      "Disc_psq_14" -> 0,
      "Disc_psq_13" -> 0,
      "Disc_psq_mm1" -> 1
    |> ||
    Lookup[sequentialData, "WorkingPrecision", 0] < 200 ||
    Lookup[sequentialData, "DeltaExponent", 0] < 125 ||
    ! AssociationQ[Lookup[sequentialData, "SequentialColumns", None]] ||
    Lookup[
      Lookup[sequentialData, "SequentialCoefficientPrecision", <||>],
      "MinimumComplexPrecision",
      0
    ] < 100 ||
    Lookup[
      Lookup[sequentialData, "SequentialCoefficientPrecision", <||>],
      "MinimumComponentPrecision",
      0
    ] < 100,
  Print["Sequential transport is not certified through epsilon^4."];
  Exit[2]
];

workingPrecision = directData["WorkingPrecision"];
transportEpsilonOrder = directData["TransportEpsilonOrder"];
reportedEpsilonOrder = 4;
expansionOrder = directData["ExpansionOrder"];
deltaExponent = directData["DeltaExponent"];
anchorX = directData["EqualAnchor"];
requiredMaterialDigits = 100;
minimumPSLQLocalDigits = 90;
maximumPSLQLocalDigits = 95;
boundaryLog = Global`L;
{x, t, eps} = {Global`x, Global`t, Global`eps};
variables = {psq, m1sq, m2sq, m3sq};
connectionMatrices =
  (deData["Matrices"][#] /. d -> 2 - 2 eps) & /@ variables;

DiffExp2`LoadConfiguration[
  "RecurrenceBackend" -> "Cpp",
  "WorkingPrecision" -> workingPrecision,
  "ExpansionOrder" -> expansionOrder,
  "EpsilonOrder" -> transportEpsilonOrder,
  "DivisionOrder" -> 4,
  "UsePade" -> True,
  "Verbosity" -> 0
];

SetAttributes[catchTransport, HoldAll];
catchTransport[expression_] := Catch[expression, "DiffExp2Error"];
plainValue[result_] :=
  DiffExp2`EpsilonExpression[result["Value"], eps];
valueWindowRecord[record_Association] :=
  KeyTake[record, {"Value", "Window"}];
minimumEpsilonPower[expressions_List] := Min[
  DeleteCases[
    Exponent[#, eps, Min] & /@ expressions,
    Infinity
  ]
];
prepareRegularBoundary[
    inputRecord_Association, center_
  ] := If[
  minimumEpsilonPower[inputRecord["Value"]] < 0,
  DiffExp2`PrepareLaurentBoundary[
    inputRecord["Value"],
    center,
    "EpsilonOrder" -> inputRecord["Window", "CompleteMax"]
  ],
  DiffExp2`PrepareBoundary[
    inputRecord["Value"],
    "EpsilonOrder" -> inputRecord["Window", "CompleteMax"]
  ]
];

transportSystem[
    system_, inputRecord_Association, from_, to_, label_String
  ] := Module[
  {boundary, result, seconds, outputWindow},
  boundary = prepareRegularBoundary[inputRecord, from];
  seconds = AbsoluteTiming[
    result = catchTransport[
      DiffExp2`TransportEndpoint[system, boundary, from, to]
    ];
  ][[1]];
  If[FailureQ[result],
    Print["FAIL ", label, ": ", InputForm[result]];
    Exit[3]
  ];
  If[TrueQ[result["EndpointIsSingular"]],
    Print["FAIL ", label, ": unexpected singular endpoint"];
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

transportEndpointLimitSystem[
    system_, inputRecord_Association, from_, to_, label_String
  ] := Module[
  {
    boundary, result, seconds, endpointValue, endpointWindows,
    outputWindow
  },
  boundary = prepareRegularBoundary[inputRecord, from];
  seconds = AbsoluteTiming[
    result = catchTransport[
      DiffExp2`TransportEndpoint[system, boundary, from, to]
    ];
  ][[1]];
  If[FailureQ[result],
    Print["FAIL ", label, ": ", InputForm[result]];
    Exit[3]
  ];
  If[
    TrueQ[result["EndpointIsSingular"]],
    endpointValue = catchTransport[DiffExp2`EndpointLimit[result]];
    If[FailureQ[endpointValue],
      Print["FAIL ", label, " endpoint limit: ", InputForm[endpointValue]];
      Exit[3]
    ];
    endpointWindows = DiffExp2`EpsilonWindow[endpointValue];
    outputWindow = <|
      "Min" -> Min[Lookup[endpointWindows, "Min"]],
      "CompleteMax" -> Min[Lookup[endpointWindows, "CompleteMax"]]
    |>;
    endpointValue = DiffExp2`EpsilonExpression[endpointValue, eps],
    endpointValue = plainValue[result];
    outputWindow = DiffExp2`EpsilonWindow[result]
  ];
  If[
    outputWindow["CompleteMax"] <
      inputRecord["Window", "CompleteMax"],
    Print[
      "FAIL ", label, ": endpoint epsilon window shrank to ",
      InputForm[outputWindow]
    ];
    Exit[3]
  ];
  Print[
    "ENDPOINT-LIMIT ", label,
    " seconds=", N[seconds, 8],
    " segments=", result["SegmentCount"],
    " window=", InputForm[outputWindow]
  ];
  <|
    "Value" -> endpointValue,
    "Window" -> outputWindow,
    "Seconds" -> seconds,
    "SegmentCount" -> result["SegmentCount"],
    "EndpointWasSingular" -> result["EndpointIsSingular"]
  |>
];

(* Return the direct residual along the inverse rational-square mass path. *)
massPath = <|
  psq -> anchorX,
  m1sq -> (1 + t/100)^2,
  m2sq -> (1 - t/100)^2,
  m3sq -> 1
|>;
massRules = Normal[massPath];
massSplitMatrix = Total @ MapThread[
  Map[
    Cancel,
    (#1 /. massRules) D[#2, t],
    {2}
  ] &,
  {connectionMatrices, Lookup[massPath, variables]}
];
massSplitSystem = DiffExp2`LoadSystem[
  <|"Matrix" -> massSplitMatrix, "Variable" -> t|>
];
directResidualRecord = <|
  "Value" -> directRefinementData["LiteralPhysicalResidualFull"],
  "Window" -> <|
    "Min" -> minimumEpsilonPower[
      directRefinementData["LiteralPhysicalResidualFull"]
    ],
    "CompleteMax" ->
      directRefinementData["ComparisonEpsilonOrder"]
  |>
|>;
directEqualCacheSettings = <|
  "Schema" -> "sunrise-direct-residual-equal-anchor/v1",
  "KernelVersion" -> $Version,
  "DiffExpCommit" -> currentDiffExpCommit,
  "DEHash" -> currentDEHash,
  "DirectFileHash" -> FileHash[directFile, "SHA256"],
  "DirectRefinementFileHash" ->
    FileHash[directRefinementFile, "SHA256"],
  "WorkingPrecision" -> workingPrecision,
  "TransportEpsilonOrder" -> transportEpsilonOrder,
  "ExpansionOrder" -> expansionOrder,
  "DeltaExponent" -> deltaExponent,
  "AnchorX" -> anchorX,
  "MassPath" -> massPath,
  "InputDigest" -> digest[directResidualRecord]
|>;
directEqualCache = If[
  FileExistsQ[directEqualCacheFile],
  Quiet @ Check[Get[directEqualCacheFile], <||>],
  <||>
];
If[
  AssociationQ[directEqualCache] &&
    Lookup[directEqualCache, "Settings", None] ===
      directEqualCacheSettings &&
    Lookup[directEqualCache, "PayloadDigest", None] ===
      digest[KeyDrop[directEqualCache, "PayloadDigest"]] &&
    AssociationQ[
      Lookup[directEqualCache, "DirectEqualAnchorRecord", None]
    ],
  Print["REUSING DIRECT RESIDUAL EQUAL-ANCHOR CACHE"];
  directEqualAnchorRecord =
    directEqualCache["DirectEqualAnchorRecord"],
  directEqualAnchorRecord = transportEndpointLimitSystem[
    massSplitSystem,
    directResidualRecord,
    1,
    0,
    "direct-residual-mass-merge"
  ];
  directEqualCache = <|
    "Settings" -> directEqualCacheSettings,
    "DirectEqualAnchorRecord" ->
      valueWindowRecord[directEqualAnchorRecord]
  |>;
  AssociateTo[
    directEqualCache,
    "PayloadDigest" -> digest[directEqualCache]
  ];
  atomicPut[directEqualCache, directEqualCacheFile];
  Print["WROTE ", directEqualCacheFile]
];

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

epsilonCoefficients[expressions_] := Table[
  Coefficient[
    Normal @ Series[#, {eps, 0, reportedEpsilonOrder}],
    eps,
    order
  ] & /@ expressions,
  {order, 0, reportedEpsilonOrder}
];

(* Solve coordinates at the regular equal-mass anchor and combine the known
   Frobenius columns.  This avoids the ill-conditioned numerical inversion at
   the singular p^2=0 endpoint. *)
basisColumnOrder = regularBasisData["ColumnOrder"];
basisContourScales = regularBasisData["ContourScales"];
coordinateMaximumOrder = reportedEpsilonOrder + 1;
basisMaximumOrder = coordinateMaximumOrder + 1;
basisSourceMaximumOrder = basisMaximumOrder + 1;
regularCanonicalColumnsSource = AssociationMap[
  Normal @ Series[
    basisContourScales[#] canonicalBasis[
      regularBasisData["RegularQRecords", #, "Value"]
    ],
    {eps, 0, basisSourceMaximumOrder}
  ] &,
  basisColumnOrder
];
regularCanonicalMatrixSource =
  Transpose[
    Lookup[regularCanonicalColumnsSource, basisColumnOrder]
  ];
regularPoleMatrix = N[
  Map[
    Coefficient[#, eps, -1] &,
    regularCanonicalMatrixSource,
    {2}
  ],
  140
];
regularZeroMatrix = N[
  Map[
    Coefficient[#, eps, 0] &,
    regularCanonicalMatrixSource,
    {2}
  ],
  140
];
regularMaterialPoleMatrix = Chop[regularPoleMatrix, 10^-75];
regularizationCoefficients = Chop[
  LinearSolve[
    Transpose[regularZeroMatrix[[1 ;; 6]]],
    -regularMaterialPoleMatrix[[7]],
    Method -> "Direct"
  ],
  10^-75
];
regularizationMatrix = IdentityMatrix[7];
Do[
  regularizationMatrix[[7, row]] =
    regularizationCoefficients[[row]]/eps,
  {row, 1, 6}
];
regularCanonicalMatrix = Chop[
  Map[
    Normal @ Series[#, {eps, 0, basisMaximumOrder}] &,
    regularizationMatrix . regularCanonicalMatrixSource,
    {2}
  ],
  10^-75
];
basisCoefficientMatrices = Table[
  N[
    Map[
      Coefficient[#, eps, order] &,
      regularCanonicalMatrix,
      {2}
    ],
    140
  ],
  {order, 0, basisMaximumOrder}
];
endpointQColumns = Association @ Table[
  name -> If[
    name === "XXX4",
    Join[
      ConstantArray[0, 3],
      maximalFourData["EndpointTopSectorQBoundaryExpression"]
    ],
    periodData["Results", name, "QBoundaryExpression"]
  ],
  {name, basisColumnOrder}
];
endpointCanonicalColumns = AssociationMap[
  Normal @ Series[
    basisContourScales[#] canonicalBasis[endpointQColumns[#]],
    {eps, 0, basisMaximumOrder}
  ] &,
  basisColumnOrder
];
endpointCanonicalMatrix =
  Transpose[Lookup[endpointCanonicalColumns, basisColumnOrder]];

maximumCoefficientNorm[expression_] := Max[
  Join[{0}, Abs @ N[Flatten @ {expression}, 80]]
];

coordinateReportedDigits = 110;
coordinateSolvePrecision = 180;
coordinateCrossCheckPrecision = 165;
padNumerics[expression_, precision_Integer] :=
  expression /.
    number_?InexactNumberQ :> SetPrecision[number, precision];

solveRegularCoordinateSeries[
    targetSeries_, minimumOrder_Integer, solvePrecision_Integer
  ] := Module[
  {
    matrixWorking, targetWorking, targetCoefficients,
    coordinateCoefficients = <||>, rhs, coefficient
  },
  matrixWorking = padNumerics[
    basisCoefficientMatrices,
    solvePrecision
  ];
  targetWorking = padNumerics[targetSeries, solvePrecision];
  targetCoefficients = Association @ Table[
    order -> Coefficient[targetWorking, eps, order],
    {order, minimumOrder, coordinateMaximumOrder}
  ];
  Do[
    rhs = targetCoefficients[order] - Sum[
      If[
        KeyExistsQ[coordinateCoefficients, order - matrixOrder],
        matrixWorking[[matrixOrder + 1]] .
          coordinateCoefficients[order - matrixOrder],
        ConstantArray[0, 7]
      ],
      {
        matrixOrder,
        1,
        Min[basisMaximumOrder, order - minimumOrder]
      }
    ];
    rhs = padNumerics[rhs, solvePrecision];
    coefficient = padNumerics[
      LinearSolve[matrixWorking[[1]], rhs],
      solvePrecision
    ];
    AssociateTo[coordinateCoefficients, order -> coefficient],
    {order, minimumOrder, coordinateMaximumOrder}
  ];
  <|
    "Coefficients" -> coordinateCoefficients,
    "Series" -> Sum[
      coordinateCoefficients[order] eps^order,
      {order, minimumOrder, coordinateMaximumOrder}
    ]
  |>
];

regularEndpoint[
    name_String, inputRecord_Association
  ] := Module[
  {
    targetSeries, coefficientRange, targetCoefficients,
    materialOrders, minimumOrder, primarySolve, crossCheckSolve,
    coordinateStability, coordinateCoefficients, coordinateSeries,
    reconstruction, residualCoefficients, maximumResidual, canonical,
    coefficients
  },
  targetSeries = Normal @ Series[
    regularizationMatrix . canonicalBasis[inputRecord["Value"]],
    {eps, 0, coordinateMaximumOrder}
  ];
  coefficientRange = Range[-1, coordinateMaximumOrder];
  targetCoefficients = Association @ Table[
    order -> Coefficient[targetSeries, eps, order],
    {order, coefficientRange}
  ];
  materialOrders = Select[
    coefficientRange,
    maximumCoefficientNorm[targetCoefficients[#]] > 10^-120 &
  ];
  If[materialOrders === {},
    Print["FAIL ", name, ": zero regular target."];
    Exit[4]
  ];
  minimumOrder = First[materialOrders];
  primarySolve = solveRegularCoordinateSeries[
    targetSeries,
    minimumOrder,
    coordinateSolvePrecision
  ];
  crossCheckSolve = solveRegularCoordinateSeries[
    targetSeries,
    minimumOrder,
    coordinateCrossCheckPrecision
  ];
  coordinateStability = Max[
    Join[
      {0},
      Abs @ N[
        Flatten @ Table[
          Coefficient[
            primarySolve["Series"] - crossCheckSolve["Series"],
            eps,
            order
          ],
          {order, minimumOrder, coordinateMaximumOrder}
        ],
        120
      ]
    ]
  ];
  coordinateCoefficients = AssociationMap[
    N[
      primarySolve["Coefficients", #],
      coordinateReportedDigits
    ] &,
    Range[minimumOrder, coordinateMaximumOrder]
  ];
  coordinateSeries = Sum[
    coordinateCoefficients[order] eps^order,
    {order, minimumOrder, coordinateMaximumOrder}
  ];
  reconstruction = Normal @ Series[
    padNumerics[
      regularCanonicalMatrix,
      coordinateSolvePrecision
    ] . primarySolve["Series"] -
      padNumerics[targetSeries, coordinateSolvePrecision],
    {eps, 0, coordinateMaximumOrder}
  ];
  residualCoefficients = Flatten @ Table[
    Coefficient[reconstruction, eps, order],
    {order, minimumOrder, coordinateMaximumOrder}
  ];
  maximumResidual = Max[
    Join[{0}, Abs @ N[residualCoefficients, 140]]
  ];
  If[
    maximumResidual >= 10^-100 ||
      coordinateStability >= 10^-120,
    Print[
      "FAIL ", name, ": regular reconstruction residual ",
      InputForm[maximumResidual],
      " solve stability ", InputForm[coordinateStability]
    ];
    Exit[4]
  ];
  canonical = padNumerics[
    Normal @ Series[
      padNumerics[
        endpointCanonicalMatrix,
        coordinateSolvePrecision
      ] . padNumerics[coordinateSeries, coordinateSolvePrecision],
      {eps, 0, reportedEpsilonOrder}
    ],
    coordinateReportedDigits
  ];
  coefficients = epsilonCoefficients[canonical];
  Print[
    "REGULAR-ENDPOINT ", name,
    " minimum-order=", minimumOrder,
    " residual=", InputForm[maximumResidual],
    " solve-stability=", InputForm[coordinateStability]
  ];
  <|
    "MinimumOrder" -> minimumOrder,
    "CoordinateSeries" -> coordinateSeries,
    "RegularReconstructionResidual" -> reconstruction,
    "MaximumRegularReconstructionResidual" -> maximumResidual,
    "SolveStability" -> coordinateStability,
    "CanonicalBoundaryExpression" -> canonical,
    "Coefficients" -> coefficients
  |>
];

directEndpoint = regularEndpoint[
  "DirectPhysicalResidual",
  valueWindowRecord[directEqualAnchorRecord]
];
directCanonical = directEndpoint["CanonicalBoundaryExpression"];
directCoefficients = directEndpoint["Coefficients"];

sequentialNames = {
  "Disc_psq_14",
  "Disc_psq_13",
  "Disc_psq_mm1"
};
sequentialEndpointChecks = Association @ Table[
  name -> regularEndpoint[
    name,
    sequentialData["SequentialColumns", name, "EqualAnchorRecord"]
  ],
  {name, sequentialNames}
];
boundaryLogScalars[expressions_] := Flatten[
  CoefficientList[Expand[#], boundaryLog] & /@
    Flatten @ {expressions}
];
sequentialCoefficientAgreement = Max[
  Join[
    {0},
    Abs @ N[
      boundaryLogScalars @ Table[
        sequentialEndpointChecks[name, "Coefficients"] -
          sequentialData["SequentialColumns", name, "Coefficients"],
        {name, sequentialNames}
      ],
      140
    ]
  ]
];
If[sequentialCoefficientAgreement >= 10^-100,
  Print[
    "FAIL saved/recomputed sequential coefficient mismatch ",
    InputForm[sequentialCoefficientAgreement]
  ];
  Exit[4]
];

(* Stable exact reconstruction with the already certified equal-mass basis. *)
realWeightBases =
  reconstruction["ReducedRealWeightBasesByFamily", "UnequalMassXXX4"];
zeroTolerance = 10^-75;
coefficientBound = 10^8;
pslqRecords = {};
pslqFailures = {};

normalizeRelation[relation_List] := Module[{primitive, first},
  primitive = relation/Apply[GCD, Abs[relation]];
  first = First @ Select[primitive, # != 0 &];
  If[first < 0, -primitive, primitive]
];

stableRelation[values_List, digits_Integer] := Module[
  {attemptDigits, relations},
  attemptDigits = {
    minimumPSLQLocalDigits,
    Floor[(minimumPSLQLocalDigits + digits)/2],
    digits
  };
  If[
    Length[DeleteDuplicates[attemptDigits]] =!= 3 ||
      Min[attemptDigits] < minimumPSLQLocalDigits,
    Return[$Failed]
  ];
  relations = Quiet @ Check[
    normalizeRelation @ FindIntegerNullVector[N[values, #]],
    $Failed
  ] & /@ attemptDigits;
  If[
    relations === {} ||
      MemberQ[relations, $Failed] ||
      Length[DeleteDuplicates[relations]] =!= 1,
    $Failed,
    Last[relations]
  ]
];

reconstructReal[value_, weight_Integer, location_] := Module[
  {
    basis, availableDigits, localDigits, relation, exact, residual,
    height, record
  },
  If[
    PossibleZeroQ[value] ||
      TrueQ[Abs[N[value, 60]] < zeroTolerance],
    Return[0]
  ];
  If[weight < 0 || ! KeyExistsQ[realWeightBases, weight],
    AppendTo[
      pslqFailures,
      <|
        "Location" -> location,
        "Weight" -> weight,
        "Value" -> value,
        "Reason" -> "unsupported weight"
      |>
    ];
    Return[value]
  ];
  basis = realWeightBases[weight];
  availableDigits = Replace[Precision[value], Infinity -> 140];
  localDigits = Min[
    maximumPSLQLocalDigits,
    Floor[availableDigits] - 5
  ];
  If[
    availableDigits < requiredMaterialDigits ||
      localDigits < minimumPSLQLocalDigits,
    AppendTo[
      pslqFailures,
      <|
        "Location" -> location,
        "Weight" -> weight,
        "Value" -> value,
        "AvailableDigits" -> availableDigits,
        "Reason" -> "insufficient precision for stable PSLQ"
      |>
    ];
    Return[value]
  ];
  relation = stableRelation[Prepend[basis, value], localDigits];
  If[
    relation === $Failed ||
      First[relation] == 0,
    AppendTo[
      pslqFailures,
      <|
        "Location" -> location,
        "Weight" -> weight,
        "Value" -> value,
        "Basis" -> basis,
        "LocalDigits" -> localDigits,
        "Reason" -> "missing or unstable integer relation"
      |>
    ];
    Return[value]
  ];
  height = Max[Abs[relation]];
  exact = Together[-Rest[relation] . basis/First[relation]];
  residual = Abs[N[value, localDigits] - N[exact, localDigits]];
  record = <|
    "Location" -> location,
    "Weight" -> weight,
    "ExactValue" -> exact,
    "IntegerRelation" -> relation,
    "RelationHeight" -> height,
    "InputDigits" -> availableDigits,
    "LocalDigits" -> localDigits,
    "Residual" -> residual
  |>;
  AppendTo[pslqRecords, record];
  If[
    height > coefficientBound ||
      (! PossibleZeroQ[residual] &&
        residual >= 10^-Min[90, Max[70, localDigits - 5]]),
    AppendTo[
      pslqFailures,
      Append[record, "Reason" -> "height or residual bound failed"]
    ]
  ];
  exact
];

reconstructComplex[value_, weight_Integer, location_] :=
  reconstructReal[Re[value], weight, Append[location, "Re"]] +
    I reconstructReal[Im[value], weight, Append[location, "Im"]];

reconstructCoefficientTable[table_, family_String] := Table[
  MapIndexed[
    Function[{entry, index},
      Module[{degree},
        degree = Max[0, Exponent[entry, boundaryLog]];
        Sum[
          reconstructComplex[
            Coefficient[entry, boundaryLog, ell],
            order - ell,
            {family, order, First[index], ell}
          ] boundaryLog^ell,
          {ell, 0, degree}
        ]
      ]
    ],
    table[[order + 1]]
  ],
  {order, 0, reportedEpsilonOrder}
];

quotientRemainder[table_] :=
  Map[
    FullSimplify[Expand[#] /. Pi -> 0] &,
    table,
    {2}
  ];

directReconstructed = reconstructCoefficientTable[
  directCoefficients,
  "DirectPhysicalResidual"
];
directQuotientRemainder = quotientRemainder[directReconstructed];

sequentialReconstructed = Association @ Table[
  name -> reconstructCoefficientTable[
    sequentialEndpointChecks[name, "Coefficients"],
    name
  ],
  {name, sequentialNames}
];
sequentialQuotientRemainders =
  Map[quotientRemainder, sequentialReconstructed];
sequentialOffE7Remainders = Map[
  #[[All, 1 ;; 6]] &,
  sequentialQuotientRemainders
];
sequentialE7Quotients = Map[
  #[[All, 7]] &,
  sequentialQuotientRemainders
];

If[
  pslqFailures =!= {},
  Print[
    "PSLQ FAILURES = ",
    InputForm[
      KeyTake[
        #,
        {
          "Location", "Weight", "AvailableDigits", "LocalDigits",
          "Reason", "Value", "IntegerRelation", "RelationHeight",
          "Residual"
        }
      ] & /@ pslqFailures
    ]
  ]
];

assertions = {};
assert[name_String, condition_] := Module[{passed = TrueQ[condition]},
  AppendTo[assertions, <|"Name" -> name, "Passed" -> passed|>];
  Print[If[passed, "PASS ", "FAIL "], name];
  If[! passed, Exit[5]]
];

assert[
  "regular-anchor decompositions reconstruct every transported column to 100 digits",
  directEndpoint["MaximumRegularReconstructionResidual"] < 10^-100 &&
    Max[
      Lookup[
        Values[sequentialEndpointChecks],
        "MaximumRegularReconstructionResidual"
      ]
    ] < 10^-100
];
assert[
  "independent endpoint recomputation matches the saved sequential coefficients",
  sequentialCoefficientAgreement < 10^-100
];
assert[
  "all transported coefficients have stable PSLQ reconstructions",
  pslqFailures === {} &&
    Min[Lookup[pslqRecords, "InputDigits", {Infinity}]] >=
      requiredMaterialDigits &&
    Min[Lookup[pslqRecords, "LocalDigits", {Infinity}]] >=
      minimumPSLQLocalDigits
];
assert[
  "the direct higher-order residual is nonzero before quotienting",
  AnyTrue[
    Flatten[directReconstructed[[2 ;;]]],
    ! PossibleZeroQ[#] &
  ]
];
assert[
  "direct physical monodromy equals -4 XXX2 through epsilon^4 modulo the full i Pi ideal",
  And @@ (PossibleZeroQ /@ Flatten[directQuotientRemainder])
];
assert[
  "sequential off-e7 terms are nontrivial before quotienting",
  AnyTrue[
    Flatten[
      Values[
        Map[#[[All, 1 ;; 6]] &, sequentialReconstructed]
      ]
    ],
    ! PossibleZeroQ[#] &
  ]
];
nonzeroSequentialOffE7 = Map[
  Select[Flatten[#], ! PossibleZeroQ[#] &] &,
  sequentialOffE7Remainders
];
sequentialOffE7Survivors = Association @ Table[
  name -> Flatten @ Table[
    If[
      PossibleZeroQ[
        sequentialOffE7Remainders[name][[order + 1, component]]
      ],
      Nothing,
      <|
        "Order" -> order,
        "Component" -> component,
        "Value" ->
          sequentialOffE7Remainders[name][[
            order + 1,
            component
          ]]
      |>
    ],
    {order, 0, reportedEpsilonOrder},
    {component, 1, 6}
  ],
  {name, sequentialNames}
];
If[
  AnyTrue[Flatten[Values[nonzeroSequentialOffE7]], ! PossibleZeroQ[#] &],
  Print[
    "SEQUENTIAL OFF-e7 QUOTIENT SURVIVORS = ",
    InputForm[sequentialOffE7Survivors]
  ]
];
assert[
  "the two pseudothreshold quotient columns agree through epsilon^4",
  And @@ (
    PossibleZeroQ /@
      Flatten[
        sequentialQuotientRemainders["Disc_psq_14"] -
          sequentialQuotientRemainders["Disc_psq_13"]
      ]
  )
];
assert[
  "the common pseudothreshold quotient is nonzero and has genuine higher-order off-e7 support",
  AnyTrue[
    Flatten[sequentialQuotientRemainders["Disc_psq_14"]],
    ! PossibleZeroQ[#] &
  ] &&
    sequentialOffE7Survivors["Disc_psq_14"] =!= {} &&
    sequentialOffE7Survivors["Disc_psq_13"] =!= {}
];
assert[
  "the sequential m1=0 loop vanishes through epsilon^4 in the full i Pi quotient",
  And @@ (
    PossibleZeroQ /@
      Flatten[sequentialQuotientRemainders["Disc_psq_mm1"]]
  )
];

minimumInputDigits = Min[
  Lookup[pslqRecords, "InputDigits", {Infinity}]
];
minimumLocalDigits = Min[
  Lookup[pslqRecords, "LocalDigits", {Infinity}]
];
maximumReconstructionResidual = Max[
  Lookup[pslqRecords, "Residual", {0}]
];

summary = <|
  "Schema" -> "sunrise-transported-discontinuity-quotient/v1",
  "KernelVersion" -> $Version,
  "ScriptHash" -> FileHash[ExpandFileName[$InputFileName], "SHA256"],
  "DiffExp2Commit" -> StringTrim @ RunProcess[
    {"git", "-C", diffExpDirectory, "rev-parse", "HEAD"}
  ]["StandardOutput"],
  "ReportedEpsilonOrder" -> reportedEpsilonOrder,
  "ModuloIPiConvention" ->
    "A/(i Pi A): Pi is set to zero only after exact coefficient-wise PSLQ reconstruction.",
  "ConstantBasisFamily" -> "UnequalMassXXX4",
  "PSLQStabilityDigits" -> {
    minimumPSLQLocalDigits,
    Floor[
      (minimumPSLQLocalDigits + maximumPSLQLocalDigits)/2
    ],
    maximumPSLQLocalDigits
  },
  "RegularBasisHash" -> currentRegularBasisHash,
  "DirectEqualAnchorRecord" -> valueWindowRecord[directEqualAnchorRecord],
  "DirectRefinementFileHash" ->
    FileHash[directRefinementFile, "SHA256"],
  "DirectRegularEndpoint" -> directEndpoint,
  "DirectNumericalCoefficients" -> directCoefficients,
  "DirectReconstructedCoefficients" -> directReconstructed,
  "DirectQuotientRemainder" -> directQuotientRemainder,
  "SequentialEndpointChecks" -> sequentialEndpointChecks,
  "SequentialSavedCoefficientAgreement" ->
    sequentialCoefficientAgreement,
  "SequentialReconstructedCoefficients" -> sequentialReconstructed,
  "SequentialQuotientRemainders" ->
    sequentialQuotientRemainders,
  "SequentialOffE7Remainders" -> sequentialOffE7Remainders,
  "SequentialOffE7Survivors" -> sequentialOffE7Survivors,
  "SequentialE7Quotients" -> sequentialE7Quotients,
  "PSLQRecords" -> pslqRecords,
  "PSLQFailures" -> pslqFailures,
  "MinimumPSLQInputDigits" -> minimumInputDigits,
  "MinimumPSLQLocalDigits" -> minimumLocalDigits,
  "MaximumPSLQResidual" -> maximumReconstructionResidual,
  "Assertions" -> assertions
|>;

AssociateTo[
  summary,
  "PayloadDigest" -> digest[KeyDrop[summary, "PayloadDigest"]]
];
atomicPut[summary, outputFile];
Print[
  "PSLQ records=", Length[pslqRecords],
  " minimum input digits=", InputForm[minimumInputDigits],
  " maximum residual=", InputForm[maximumReconstructionResidual]
];
Print["WROTE ", outputFile];
Print["PASS transported discontinuity quotient checks"];
Exit[0];
