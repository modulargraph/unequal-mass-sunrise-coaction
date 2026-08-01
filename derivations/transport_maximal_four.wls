#!/usr/bin/env wolframscript

ClearAll["Global`*"];

scriptDirectory = DirectoryName[ExpandFileName[$InputFileName]];
paperDirectory = ParentDirectory[scriptDirectory];
projectDirectory = paperDirectory;
diffExpDirectory = FileNameJoin[{projectDirectory, "vendor", "diffexp_refactored"}];
deFile = FileNameJoin[{
  paperDirectory, "output", "fire", "unequal_sunrise",
  "unequal_sunrise_de.wl"
}];
boundaryFile = FileNameJoin[{
  paperDirectory, "output", "boundaries", "maximal_four_boundary.wl"
}];
outputFile = FileNameJoin[{
  paperDirectory, "output", "transport", "maximal_four_transport.wl"
}];

Get[FileNameJoin[{diffExpDirectory, "DiffExp2.m"}]];
deData = Get[deFile];
boundaryData = Get[boundaryFile];

{t, x, eps} = {Global`t, Global`x, Global`eps};
anchorX = 1/10;
workingPrecision = 400;
transportEpsilonOrder = 8;
reportedEpsilonOrder = 4;
reportedDigits = 130;
regularExpansionOrder = 180;
endpointExpansionOrder = 1000;
regularDivisionOrder = 4;
endpointDivisionOrder = 6;
variables = {psq, m1sq, m2sq, m3sq};

(* A maximal cut has no subtopologies.  The common q=eps^2 S rescaling leaves
   the connection unchanged and turns the high-order boundary into regular
   epsilon-valued Cauchy data. *)
topConnection = deData["Matrices"][#][[4 ;; 7, 4 ;; 7]] & /@ variables;

DiffExp2`LoadConfiguration[
  "RecurrenceBackend" -> "Cpp",
  "WorkingPrecision" -> workingPrecision,
  "ExpansionOrder" -> regularExpansionOrder,
  "EpsilonOrder" -> transportEpsilonOrder,
  "DivisionOrder" -> regularDivisionOrder,
  "DeltaPrescriptions" -> {{x, 1}, {x - 1, 1}, {x - 9, 1}},
  "UsePade" -> True,
  "Verbosity" -> 0
];

(* FIRE top-sector order: {S111,S112,S121,S211}. *)
boundaryEpsilonOrder = boundaryData["BoundaryEpsilonOrder"];
If[boundaryEpsilonOrder < 5,
  Print[
    "The maximal-four boundary must contain epsilon coefficients through ",
    "order five; found order ", boundaryEpsilonOrder, "."
  ];
  Exit[3]
];
boundaryCoefficients = boundaryData["MinkowskiSeriesCoefficients"];
boundaryCoefficientPrecision = Min[
  Cases[
    boundaryCoefficients,
    number_?InexactNumberQ :> Precision[number],
    Infinity
  ]
];
boundaryConvergence = Lookup[
  boundaryData, "IndependentConvergence", <||>
];
boundaryCertifiedDigits = Lookup[
  boundaryConvergence, "CertifiedDecimalDigits", 0
];
If[
  boundaryCoefficientPrecision < reportedDigits + 20 ||
    boundaryCertifiedDigits < reportedDigits + 20,
  Print[
    "The maximal-four boundary has insufficient certified precision: ",
    "coefficient precision ", InputForm[boundaryCoefficientPrecision],
    ", independent agreement ", InputForm[boundaryCertifiedDigits],
    " digits."
  ];
  Exit[3]
];
boundaryCoefficients = PadRight[#, 7, 0] & /@ boundaryCoefficients;
boundarySource =
  "independent endpoint-subtracted quadrature through order 5 at " <>
  ToString[Floor[boundaryCoefficientPrecision]] <>
  " digits; exact-zero recurrence buffer at order 6 (irrelevant through " <>
  "reported order 4 by epsilon triangularity)";
boundaryValues = eps^2 Table[
  Sum[
    boundaryCoefficients[[integral, k + 1]] eps^k,
    {k, 0, 6}
  ],
  {integral, 4}
];
startPoint = <|
  psq -> -256, m1sq -> -1, m2sq -> -64, m3sq -> -16
|>;
targetPoint = <|
  psq -> anchorX, m1sq -> 1, m2sq -> 1, m3sq -> 1
|>;
(* The homotopy uses a finite infinitesimal deformation: the masses pass
   below their cuts and p^2 passes above. *)
pathBows = <|psq -> I, m1sq -> -I, m2sq -> -I, m3sq -> -I|>;
pathValues = Association @ KeyValueMap[
  Function[{variable, start},
    variable -> (
      start (1 - t) + targetPoint[variable] t +
      pathBows[variable] t (1 - t)
    )
  ],
  startPoint
];
rules = Normal[pathValues];
stageMatrix = Total @ MapThread[
  Map[
    Together,
    (#1 /. d -> 2 - 2 eps /. rules) D[pathValues[#2], t],
    {2}
  ] &,
  {topConnection, variables}
];
Print[
  "STAGE simultaneous physical homotopy ",
  InputForm[startPoint], " -> ", InputForm[targetPoint]
];
existingData = If[
  FileExistsQ[outputFile],
  Quiet @ Check[Get[outputFile], <||>],
  <||>
];
reuseRegularAnchor =
  Environment["SUNRISE_REUSE_ANCHOR"] === "1" &&
  AssociationQ[existingData] &&
  Lookup[existingData, "WorkingPrecision", 0] == workingPrecision &&
  Lookup[existingData, "BoundaryCoefficientPrecision", 0] >= 240 &&
  KeyExistsQ[existingData, "RegularAnchorTopSectorQSeries"];
If[reuseRegularAnchor,
  Print[
    "REUSING CERTIFIED REGULAR ANCHOR AT p^2=", anchorX,
    " FROM THE CACHED TRANSPORT"
  ];
  regularAnchorValues =
    existingData["RegularAnchorTopSectorQSeries"];
  stageSeconds = 0;
  stageSegmentCount = 0,
  system = DiffExp2`LoadSystem[
    <|"Matrix" -> stageMatrix, "Variable" -> t|>
  ];
  boundary = DiffExp2`PrepareBoundary[
    boundaryValues,
    "EpsilonOrder" -> transportEpsilonOrder
  ];
  stageSeconds = AbsoluteTiming[
    result = Catch[
      DiffExp2`TransportEndpoint[system, boundary, 0, 1],
      "DiffExp2Error"
    ];
  ][[1]];
  If[FailureQ[result],
    Print[
      "Simultaneous regular transport failed: ",
      InputForm[result]
    ];
    Exit[4]
  ];
  regularAnchorValues = DiffExp2`EpsilonExpression[result, eps];
  stageSegmentCount = result["SegmentCount"]
];
seconds = stageSeconds;
segmentCount = stageSegmentCount;
stages = {
  <|
    "Variables" -> variables,
    "Start" -> startPoint,
    "Target" -> targetPoint,
    "Bows" -> pathBows
  |>
};
stageResults = {
  <|
    "Path" -> First[stages],
    "Seconds" -> stageSeconds,
    "SegmentCount" -> stageSegmentCount,
    "Reused" -> reuseRegularAnchor,
    "Endpoint" -> regularAnchorValues
  |>
};

(* Finish on the equal-mass real line.  Targeting x=0 exactly retains the
   Frobenius sectors and their logarithms instead of introducing a finite-x
   power correction. *)
DiffExp2`LoadConfiguration[
  "RecurrenceBackend" -> "Cpp",
  "WorkingPrecision" -> workingPrecision,
  "ExpansionOrder" -> endpointExpansionOrder,
  "EpsilonOrder" -> transportEpsilonOrder,
  "DivisionOrder" -> endpointDivisionOrder,
  "DeltaPrescriptions" -> {{x, 1}, {x - 1, 1}, {x - 9, 1}},
  "UsePade" -> False,
  "Verbosity" -> 0
];
equalTopMatrix = Map[
  Together,
  topConnection[[1]] /.
    {psq -> x, m1sq -> 1, m2sq -> 1, m3sq -> 1, d -> 2 - 2 eps},
  {2}
];
equalTopSystem = DiffExp2`LoadSystem[
  <|"Matrix" -> equalTopMatrix, "Variable" -> x|>
];
equalTopBoundary = DiffExp2`PrepareBoundary[
  regularAnchorValues,
  "EpsilonOrder" -> transportEpsilonOrder
];
finalSeconds = AbsoluteTiming[
  endpointResult = Catch[
    DiffExp2`TransportEndpoint[
      equalTopSystem, equalTopBoundary, anchorX, 0
    ],
    "DiffExp2Error"
  ];
][[1]];
If[FailureQ[endpointResult],
  Print["Final exact-endpoint transport failed: ", InputForm[endpointResult]];
  Exit[4]
];
seconds += finalSeconds;
segmentCount += endpointResult["SegmentCount"];

endpointWindow = DiffExp2`EpsilonWindow[endpointResult];
If[endpointWindow["CompleteMax"] < reportedEpsilonOrder + 2,
  Print[
    "Final endpoint epsilon window is insufficient: ",
    InputForm[endpointWindow]
  ];
  Exit[4]
];
endpointSectors = DiffExp2`ExactSectors[endpointResult];
minimumEpsilonPower = endpointWindow["Min"];
boundaryLog = Global`L;
topBoundaryTerms = {};
Do[
  If[TrueQ[sector["a"] < 0],
    Print[
      "Unexpected negative endpoint exponent: ",
      InputForm[KeyTake[sector, {"a", "b", "p"}]]
    ];
    Exit[4]
  ];
  If[TrueQ[sector["a"] == 0],
    coefficientArray = sector["Coefficients"][[All, 1, All]];
    topSeries = Sum[
      coefficientArray[[k]] eps^(minimumEpsilonPower + k - 1),
      {k, Length[coefficientArray]}
    ];
    AppendTo[
      topBoundaryTerms,
      topSeries Exp[sector["b"] eps boundaryLog] *
        eps^sector["p"] boundaryLog^sector["p"]/Factorial[sector["p"]]
    ]
  ],
  {sector, endpointSectors}
];
topBoundaryExpression = Total[topBoundaryTerms];
If[topBoundaryTerms === {},
  Print["No non-vanishing a=0 sector survived at the exact endpoint."];
  Exit[4]
];
qBoundaryExpression = Join[ConstantArray[0, 3], topBoundaryExpression];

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
canonicalBoundarySeries = Normal @ Series[
  Pi^2/eps canonicalBasis[qBoundaryExpression],
  {eps, 0, reportedEpsilonOrder}
];
coefficients = Table[
  N[
    Coefficient[canonicalBoundarySeries, eps, k],
    reportedDigits
  ],
  {k, 0, reportedEpsilonOrder}
];
nonzeroCoefficientPrecisions = Cases[
  CoefficientList[#, boundaryLog] & /@ Flatten[coefficients],
  number_?InexactNumberQ /;
      !PossibleZeroQ[number] &&
      TrueQ[Abs[N[number, 30]] > 10^-80] :>
    Precision[number],
  Infinity
];
minimumNonzeroCoefficientPrecision = If[
  nonzeroCoefficientPrecisions === {},
  Infinity,
  Min[nonzeroCoefficientPrecisions]
];
leadingColumn = First[coefficients];
expectedColumn = {0, 0, 0, 0, -1, 0, -I/4};
error = Max[
  Abs @ Flatten[
    CoefficientList[#, boundaryLog] & /@
      Flatten[leadingColumn - N[expectedColumn, reportedDigits]]
  ]
];
midpointLeadingColumn = leadingColumn /.
  number_?InexactNumberQ :>
    Rationalize[Re[number], 0] + I Rationalize[Im[number], 0];
midpointCoefficients = Flatten[
  CoefficientList[#, boundaryLog] & /@
    Flatten[midpointLeadingColumn - expectedColumn]
];
midpointError = If[
  midpointCoefficients === {},
  0,
  N[Max[Abs[midpointCoefficients]], reportedDigits]
];

Print["MAXIMAL FOUR ENDPOINT WINDOW = ", InputForm[endpointWindow]];
Print[
  "MAXIMAL FOUR ENDPOINT SECTORS = ",
  InputForm[KeyTake[#, {"a", "b", "p"}] & /@ endpointSectors]
];
Print["MAXIMAL FOUR LEADING COLUMN = ", InputForm[leadingColumn]];
Print["MAXIMAL FOUR EXPECTED COLUMN = ", InputForm[expectedColumn]];
Print["MAXIMAL FOUR MAX ERROR = ", InputForm[error]];
Print[
  "MAXIMAL FOUR MIDPOINT MAX ERROR = ",
  InputForm[midpointError]
];
Print[
  "MAXIMAL FOUR MINIMUM NONZERO COEFFICIENT PRECISION = ",
  InputForm[minimumNonzeroCoefficientPrecision]
];
Print[
  "seconds=", N[seconds, 8],
  " segments=", segmentCount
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
    "DiffExp2Commit" -> StringTrim@RunProcess[
      {"git", "-C", diffExpDirectory, "rev-parse", "HEAD"}
    ]["StandardOutput"],
    "WorkingPrecision" -> workingPrecision,
    "RegularExpansionOrder" -> regularExpansionOrder,
    "EndpointExpansionOrder" -> endpointExpansionOrder,
    "RegularDivisionOrder" -> regularDivisionOrder,
    "EndpointDivisionOrder" -> endpointDivisionOrder,
    "TransportEpsilonOrder" -> transportEpsilonOrder,
    "ReportedEpsilonOrder" -> reportedEpsilonOrder,
    "ReportedDigits" -> reportedDigits,
    "Stages" -> stages,
    "Prescription" -> "p^2+i0, masses-i0",
    "BoundarySource" -> boundarySource,
    "BoundaryCoefficientPrecision" -> boundaryCoefficientPrecision,
    "BoundaryCertifiedDigits" -> boundaryCertifiedDigits,
    "BoundaryTopSectorQSeries" -> boundaryValues,
    "RegularAnchor" -> anchorX,
    "RegularAnchorTopSectorQSeries" -> regularAnchorValues,
    "BoundaryLogVariable" -> boundaryLog,
    "EndpointEpsilonWindow" -> endpointWindow,
    "EndpointExactSectors" -> endpointSectors,
    "EndpointTopSectorQBoundaryExpression" -> topBoundaryExpression,
    "CanonicalBoundarySeries" -> canonicalBoundarySeries,
    "Coefficients" -> coefficients,
    "NonzeroCoefficientPrecisions" -> nonzeroCoefficientPrecisions,
    "MinimumNonzeroCoefficientPrecision" ->
      minimumNonzeroCoefficientPrecision,
    "LeadingCanonicalColumn" -> leadingColumn,
    "ExpectedLeadingCanonicalColumn" -> expectedColumn,
    "MaxError" -> error,
    "MidpointMaxError" -> midpointError,
    "Seconds" -> seconds,
    "SegmentCount" -> segmentCount,
    "StageResults" -> stageResults,
    "FinalEndpointSeconds" -> finalSeconds
  |>,
  outputFile
];

If[
  error < 10^-105 && minimumNonzeroCoefficientPrecision >= 110,
  Exit[0],
  Exit[1]
];
