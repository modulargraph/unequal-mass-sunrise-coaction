#!/usr/bin/env wolframscript

ClearAll["Global`*"];

scriptDirectory = DirectoryName[ExpandFileName[$InputFileName]];
paperDirectory = ParentDirectory[scriptDirectory];
projectDirectory = paperDirectory;
diffExpDirectory = FileNameJoin[{projectDirectory, "vendor", "diffexp_refactored"}];
dataFile = FileNameJoin[{
  paperDirectory, "output", "fire", "unequal_sunrise",
  "unequal_sunrise_de.wl"
}];
outputFile = FileNameJoin[{
  paperDirectory, "output", "transport", "equal_mass_period_data.wl"
}];

Get[FileNameJoin[{diffExpDirectory, "DiffExp2.m"}]];
data = Get[dataFile];

{x, eps} = {Global`x, Global`eps};
normalization = Exp[2 EulerGamma eps];

(* FIRE orders the masters as
   {S011,S101,S110,S111,S112,S121,S211}.  Multiplying the whole vector by
   eps^2 makes every boundary family finite without changing its connection. *)
equalMatrix = Together[
  data["Matrices"][psq] /.
    {psq -> x, m1sq -> 1, m2sq -> 1, m3sq -> 1, d -> 2 - 2 eps}
];
Print["STAGE equal matrix loaded"];

workingPrecision = 320;
transportEpsilonOrder = 10;
reportedEpsilonOrder = 4;
reportedDigits = 100;
(* Order 210 makes the radius-1/3 Taylor tail smaller than 10^-100 while the
   320-digit arithmetic budget protects the cancellations in the material
   weight-four coefficients. *)
expansionOrder = 210;
spatialOrder = 42;
largeX = 1000;
nearNine = 1/1000;
boundaryLog = Global`L;

DiffExp2`LoadConfiguration[
  "RecurrenceBackend" -> "Cpp",
  "WorkingPrecision" -> workingPrecision,
  "ExpansionOrder" -> expansionOrder,
  "EpsilonOrder" -> transportEpsilonOrder,
  "DivisionOrder" -> 3,
  (* In DiffExp2 a +1 prescription is the upper rim: Log[-r]=Log[r]+i Pi.
     This is the physical p^2+i0 sheet implied by F-i0. *)
  "DeltaPrescriptions" -> {{x, 1}, {x - 1, 1}, {x - 9, 1}},
  "UsePade" -> True,
  "Verbosity" -> 0
];

decomposition = {
  {1/3, 1/3, 1/3, 0, 0, 0, 0},
  {0, 0, 0, 1, 0, 0, 0},
  {0, 0, 0, 0, 1/3, 1/3, 1/3},
  {1, -1, 0, 0, 0, 0, 0},
  {0, 0, 0, 0, 1, -1, 0},
  {1, 1, -2, 0, 0, 0, 0},
  {0, 0, 0, 0, 1, 1, -2}
};
inverseDecomposition = Inverse[decomposition];
decomposedMatrix = Map[Together,
  decomposition . equalMatrix . inverseDecomposition,
  {2}
];
blockIndices = {{1, 2, 3}, {4, 5, 6, 7}};
offBlockEntries = Flatten@Table[
  If[
    AnyTrue[blockIndices, MemberQ[#, i] && MemberQ[#, j] &],
    Nothing,
    decomposedMatrix[[i, j]]
  ],
  {i, 7}, {j, 7}
];
If[!And @@ (PossibleZeroQ /@ offBlockEntries),
  Print["Equal-mass connection did not block diagonalize."];
  Exit[3]
];
blockMatrices = decomposedMatrix[[#, #]] & /@ blockIndices;
blockSystems = DiffExp2`LoadSystem[
  <|"Matrix" -> #, "Variable" -> x|>
] & /@ blockMatrices;
Print["STAGE DiffExp2 block systems loaded"];

frobeniusData[xOfY_, y_, order_Integer] :=
  frobeniusData[xOfY, y, order] = Module[{matrixY, yMatrix},
  matrixY = Together[(equalMatrix /. x -> xOfY) D[xOfY, y]];
  yMatrix = Map[
    Normal@Series[#, {y, 0, order}] &,
    y matrixY,
    {2}
  ];
  Table[
    Map[Coefficient[#, y, n] &, yMatrix, {2}],
    {n, 0, order}
  ]
];

frobeniusVector[xOfY_, y_, lambda_, leadingVector_, amplitude_,
    order_Integer] := Module[
  {
    bCoefficients, coefficients, n, rhs, next, amplitudeSeries,
    spatialSeries, localEpsilonOrder
  },
  bCoefficients = frobeniusData[xOfY, y, order];
  coefficients = {leadingVector};
  Do[
    rhs = Sum[
      bCoefficients[[k + 1]] . coefficients[[n - k + 1]],
      {k, 1, n}
    ];
    next = Together@LinearSolve[
      (lambda + n) IdentityMatrix[7] - bCoefficients[[1]],
      rhs
    ];
    AppendTo[coefficients, next],
    {n, 1, order}
  ];
  (* Expanding each spatial coefficient before summing prevents a large
     rational 42-term expression from reaching PrepareBoundary, whose
     generic epsilon expander correctly refuses that pathological form. *)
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

epsilonCoefficients[expr_] := Table[
  N[
    Coefficient[
      Normal@Series[#, {eps, 0, reportedEpsilonOrder}],
      eps,
      k
    ],
    reportedDigits
  ] & /@ expr,
  {k, 0, reportedEpsilonOrder}
];

evaluateFamily[name_, qValue_, contourScale_, metadata_:<||>] :=
  Module[{canonical, coefficients, seconds, segments},
    seconds = Lookup[metadata, "Seconds", 0];
    segments = Lookup[metadata, "SegmentCount", 0];
    canonical = Normal@Series[
      contourScale canonicalBasis[qValue],
      {eps, 0, reportedEpsilonOrder}
    ];
    coefficients = epsilonCoefficients[canonical];
    Print[
      "FAMILY ", name,
      " seconds=", N[seconds, 8],
      " segments=", segments,
      " leading=", InputForm[Chop[First[coefficients], 10^-25]]
    ];
    Join[
      <|
        "Name" -> name,
        "Seconds" -> seconds,
        "SegmentCount" -> segments,
        "ContourScale" -> contourScale,
        "QBoundaryExpression" -> qValue,
        "CanonicalBoundarySeries" -> canonical,
        "Coefficients" -> coefficients
      |>,
      (* Exact endpoint sectors contain the full internal DiffExp2 chart
         history and can exceed 100 MB.  The reported Frobenius coefficients
         and the compact boundary expressions above are the auditable result;
         retaining the chart cache would only duplicate reconstructible
         solver state in the ancillary file. *)
      KeyDrop[metadata, {"Blocks"}]
    ]
  ];

embedBlockVector[vector_, indices_] :=
  inverseDecomposition .
    ReplacePart[ConstantArray[0, 7], Thread[indices -> vector]];

sectorQExpression[record_, logShift_] := Module[
  {
    result, indices, window, minimum, sectors, terms = {}, array,
    blockSeries, fullSeries, exponentA, exponentB, logPower
  },
  If[TrueQ[record["Zero"]], Return[ConstantArray[0, 7]]];
  result = record["Result"];
  indices = record["Indices"];
  window = DiffExp2`EpsilonWindow[result];
  If[window["CompleteMax"] < reportedEpsilonOrder + 1,
    Print[
      "Insufficient exact-endpoint epsilon window: ",
      InputForm[window]
    ];
    Exit[4]
  ];
  minimum = window["Min"];
  sectors = DiffExp2`ExactSectors[result];
  Do[
    exponentA = sector["a"];
    exponentB = sector["b"];
    logPower = sector["p"];
    If[TrueQ[exponentA < 0],
      Print[
        "Unexpected negative spatial exponent in endpoint sector: ",
        InputForm[KeyTake[sector, {"a", "b", "p"}]]
      ];
      Exit[4]
    ];
    If[TrueQ[exponentA == 0],
      array = sector["Coefficients"][[All, 1, All]];
      blockSeries = Sum[
        array[[k]] eps^(minimum + k - 1),
        {k, Length[array]}
      ];
      fullSeries = embedBlockVector[blockSeries, indices];
      AppendTo[
        terms,
        fullSeries *
          Exp[exponentB eps (boundaryLog + logShift)] *
          eps^logPower (boundaryLog + logShift)^logPower/
            Factorial[logPower]
      ]
    ],
    {sector, sectors}
  ];
  If[terms === {}, ConstantArray[0, 7], Total[terms]]
];

transportDecomposed[name_, boundaryExpressions_, from_, logShift_] := Module[
  {
    decomposedBoundary, blockRecords, totalSeconds = 0,
    totalSegments = 0, indices, expressions, boundary, result, seconds,
    qValue
  },
  decomposedBoundary = decomposition . boundaryExpressions;
  blockRecords = Table[
    indices = blockIndices[[block]];
    expressions = decomposedBoundary[[indices]];
    If[And @@ (PossibleZeroQ /@ expressions),
      <|"Indices" -> indices, "Zero" -> True|>,
      boundary = DiffExp2`PrepareBoundary[
        expressions,
        "EpsilonOrder" -> transportEpsilonOrder
      ];
      seconds = AbsoluteTiming[
        result = Catch[
          DiffExp2`TransportEndpoint[
            blockSystems[[block]], boundary, from, 0
          ],
          "DiffExp2Error"
        ];
      ][[1]];
      If[FailureQ[result],
        Print["Transport failed for ", name, " block ", block, ": ",
          InputForm[result]];
        Exit[4]
      ];
      If[! TrueQ[result["EndpointIsSingular"]],
        Print["Expected a singular endpoint for ", name, " block ", block];
        Exit[4]
      ];
      totalSeconds += seconds;
      totalSegments += result["SegmentCount"];
      <|
        "Indices" -> indices,
        "Zero" -> False,
        "Result" -> result,
        "EpsilonWindow" -> DiffExp2`EpsilonWindow[result],
        "ExactSectors" -> DiffExp2`ExactSectors[result]
      |>
    ],
    {block, Length[blockIndices]}
  ];
  qValue = Total[sectorQExpression[#, logShift] & /@ blockRecords];
  <|
    "Name" -> name,
    "Seconds" -> totalSeconds,
    "SegmentCount" -> totalSegments,
    "LogShift" -> logShift,
    "QBoundaryExpression" -> qValue,
    "Blocks" -> blockRecords
  |>
];

yNegativeInfinity = Global`yNegativeInfinity;
yPositiveInfinity = Global`yPositiveInfinity;
yZero = Global`yZero;
yNine = Global`yNine;

(* Uncut: one factorized tadpole sector and two hard regions. *)
uncutTadpole = frobeniusVector[
  -1/yNegativeInfinity, yNegativeInfinity, 0,
  {1, 1, 1, 0, 0, 0, 0},
  normalization eps^2 Gamma[eps]^2,
  spatialOrder
];
Print["STAGE uncut tadpole series"];
uncutFirstHard = frobeniusVector[
  -1/yNegativeInfinity, yNegativeInfinity, 1 + eps,
  {0, 0, 0, 1, eps/3, eps/3, eps/3},
  3 normalization eps^3 Gamma[-eps]^2 Gamma[eps]^2/Gamma[-2 eps],
  spatialOrder
];
Print["STAGE uncut first hard series"];
uncutSecondHard = frobeniusVector[
  -1/yNegativeInfinity, yNegativeInfinity, 1 + 2 eps,
  {0, 0, 0, 1, 0, 0, 0},
  2 normalization eps^3 Gamma[-eps]^3 Gamma[2 eps]/Gamma[-3 eps],
  spatialOrder
];
Print["STAGE uncut second hard series"];
uncutTransport = transportDecomposed[
  "000",
  (uncutTadpole + uncutFirstHard + uncutSecondHard) /.
    yNegativeInfinity -> 1/largeX,
  -largeX,
  I Pi
];
uncutResult = evaluateFamily[
  "000",
  uncutTransport["QBoundaryExpression"],
  1,
  uncutTransport
];

(* A cut of propagator i leaves the two tadpoles containing that propagator.
   The homogeneous vector selects the corresponding dotted top integral. *)
oneTadpoleAmplitude =
  -normalization Exp[I Pi eps] eps Gamma[eps]/Gamma[-eps];
oneHardAmplitude =
  -normalization Exp[I Pi eps] eps^2 Gamma[eps] Gamma[-eps]/
    Gamma[-2 eps];
oneX00Series =
  frobeniusVector[
    -1/yNegativeInfinity, yNegativeInfinity, 0,
    {0, 1, 1, 0, 0, 0, 0}, oneTadpoleAmplitude, spatialOrder
  ] +
  frobeniusVector[
    -1/yNegativeInfinity, yNegativeInfinity, 1 + eps,
    {0, 0, 0, 1, 0, 0, eps}, oneHardAmplitude, spatialOrder
  ];
oneX00Transport = transportDecomposed[
  "X00",
  oneX00Series /. yNegativeInfinity -> 1/largeX,
  -largeX,
  I Pi
];
oneX00Result = evaluateFamily[
  "X00",
  oneX00Transport["QBoundaryExpression"],
  1/eps,
  oneX00Transport
];
oneX00Q = oneX00Result["QBoundaryExpression"];
one0X0Result = evaluateFamily[
  "0X0",
  oneX00Q[[{2, 1, 3, 4, 5, 7, 6}]],
  1/eps
];
one00XResult = evaluateFamily[
  "00X",
  oneX00Q[[{3, 2, 1, 4, 7, 6, 5}]],
  1/eps
];
oneLineResults = <|
  "X00" -> oneX00Result,
  "0X0" -> one0X0Result,
  "00X" -> one00XResult
|>;

(* A double cut has only the tadpole made from the two cut propagators at
   leading order.  The Frobenius recurrence reconstructs its top sector. *)
twoXX0Series = frobeniusVector[
  1/yPositiveInfinity, yPositiveInfinity, 0,
  {0, 0, 1, 0, 0, 0, 0},
  normalization/Gamma[-eps]^2,
  spatialOrder
];
twoXX0Transport = transportDecomposed[
  "XX0",
  twoXX0Series /. yPositiveInfinity -> 1/largeX,
  largeX,
  0
];
twoXX0Result = evaluateFamily[
  "XX0",
  twoXX0Transport["QBoundaryExpression"],
  I Pi/eps,
  twoXX0Transport
];
twoXX0Q = twoXX0Result["QBoundaryExpression"];
twoX0XResult = evaluateFamily[
  "X0X",
  twoXX0Q[[{1, 3, 2, 4, 6, 5, 7}]],
  I Pi/eps
];
two0XXResult = evaluateFamily[
  "0XX",
  twoXX0Q[[{3, 2, 1, 4, 7, 6, 5}]],
  I Pi/eps
];
twoLineResults = <|
  "XX0" -> twoXX0Result,
  "X0X" -> twoX0XResult,
  "0XX" -> two0XXResult
|>;

(* The first physical maximal contour is already based at x=0. *)
maximalOneS111 =
  normalization 3^(-eps - 1/2)/(2 Pi eps Gamma[-2 eps]);
maximalOneBoundary =
  eps^2 maximalOneS111 *
    {0, 0, 0, 1, (1 + 2 eps)/3, (1 + 2 eps)/3,
      (1 + 2 eps)/3};
maximalOneResult = evaluateFamily[
  "XXX1",
  maximalOneBoundary,
  I Pi/eps^2
];

(* At threshold the dotted masters start one spatial power before S111.
   With the leading dotted vector normalized to one, the recurrence gives
   q4 at the next order with coefficient 1/(6 eps). *)
maximalTwoS111 =
  normalization 3^(3 eps - 1/2)/
    (8 Pi eps Gamma[-2 eps]);
maximalTwoSeries = frobeniusVector[
  9 - yNine, yNine, -1 - 2 eps,
  {0, 0, 0, 0, 1, 1, 1},
  6 eps^3 maximalTwoS111,
  spatialOrder
];
maximalTwoTransport = transportDecomposed[
  "XXX2",
  maximalTwoSeries /. yNine -> nearNine,
  9 - nearNine,
  0
];
maximalTwoResult = evaluateFamily[
  "XXX2",
  maximalTwoTransport["QBoundaryExpression"],
  Pi^2/eps,
  maximalTwoTransport
];

(* The degenerating interval 0<a1 gives the third independent maximal
   contour.  Its orientation is fixed by the period convention. *)
maximalThreeAmplitude =
  Exp[-2 Pi I eps] normalization eps^3 Gamma[-eps] Gamma[eps]/
    (4 Pi^2 Gamma[-2 eps]);
maximalThreeBoundary =
  maximalThreeAmplitude Exp[eps boundaryLog] *
    {0, 0, 0, 0, 0, -1, 1};
maximalThreeResult = evaluateFamily[
  "XXX3",
  maximalThreeBoundary,
  Pi^2/eps
];

results = Join[
  <|"000" -> uncutResult|>,
  oneLineResults,
  twoLineResults,
  <|
    "XXX1" -> maximalOneResult,
    "XXX2" -> maximalTwoResult,
    "XXX3" -> maximalThreeResult
  |>
];
columnOrder = {
  "000", "X00", "0X0", "00X", "XX0", "X0X", "0XX",
  "XXX1", "XXX2", "XXX3"
};
computedLeading = Transpose[
  First[results[#]["Coefficients"]] & /@ columnOrder
];
expectedLeading = {
  {1, 1, 0, 1, 0, 0, 0, 0, 0, 0},
  {1, 0, 1, 1, 0, 0, 0, 0, 0, 0},
  {1, 1, 1, 0, 0, 0, 0, 0, 0, 0},
  {0, 0, 0, 0, 0, 0, 0, -I/2, 0, 0},
  {0, 1, 1, -2, 0, 0, 0, 0, 0, 0},
  {0, 1, -1, 0, 0, 0, 0, 0, 0, -1},
  {0, 0, 0, 0, -I/2, -I/2, -I/2, I/4, -3 I/4, 0}
};
leadingResidual = computedLeading - N[expectedLeading, reportedDigits];
leadingError = Max[
  Abs @ Flatten[
    CoefficientList[#, boundaryLog] & /@ Flatten[leadingResidual]
  ]
];
materialCoefficientPrecisions = Cases[
  CoefficientList[#, boundaryLog] & /@
    Flatten[
      results[#]["Coefficients"] & /@ columnOrder
    ],
  number_?InexactNumberQ /;
      !PossibleZeroQ[number] &&
      TrueQ[Abs[N[number, 30]] > 10^-60] :>
    Precision[number],
  Infinity
];
minimumMaterialCoefficientPrecision = If[
  materialCoefficientPrecisions === {},
  Infinity,
  Min[materialCoefficientPrecisions]
];

(* Undeformed-leading relation diagnostics.  Their fixed coefficient vectors
   are not literal relations beyond leading order.  The properly deformed
   relations are constructed in verify_period_coaction.wls, while
   verify_discontinuity_cut_relations.wls separately proves that the fixed
   residuals vanish through epsilon^4 in A/(i Pi A). *)
uncutRelation = Table[
  results["000"]["Coefficients"][[k]] -
    (
      results["X00"]["Coefficients"][[k]] +
      results["0X0"]["Coefficients"][[k]] +
      results["00X"]["Coefficients"][[k]]
    )/2,
  {k, 1, reportedEpsilonOrder + 1}
];
doubleCutDifferences = Table[
  {
    results["XX0"]["Coefficients"][[k]] -
      results["X0X"]["Coefficients"][[k]],
    results["XX0"]["Coefficients"][[k]] -
      results["0XX"]["Coefficients"][[k]]
  },
  {k, 1, reportedEpsilonOrder + 1}
];

polynomialNorm[expressions_] := Max[
  Abs @ Flatten[
    CoefficientList[#, boundaryLog] & /@ Flatten[{expressions}]
  ]
];
uncutRelationNorm = polynomialNorm[uncutRelation];
doubleCutDifferenceNorm = polynomialNorm[doubleCutDifferences];

summary = <|
  "KernelVersion" -> $Version,
  "DiffExp2Commit" -> StringTrim@RunProcess[
    {"git", "-C", diffExpDirectory, "rev-parse", "HEAD"}
  ]["StandardOutput"],
  "FIREBasis" -> data["Basis"],
  "CanonicalBasisOrder" -> {
    "eps^2 S101", "eps^2 S011", "eps^2 S110",
    "sqrt(3) eps^2 S111/2",
    "eps (2 S112-S121-S211)",
    "eps (S121-S211)",
    "sqrt(3) eps (2(S112+S121+S211)-(5eps+2)S111)/4"
  },
  "WorkingPrecision" -> workingPrecision,
  "TransportEpsilonOrder" -> transportEpsilonOrder,
  "ReportedEpsilonOrder" -> reportedEpsilonOrder,
  "ReportedDigits" -> reportedDigits,
  "ExpansionOrder" -> expansionOrder,
  "SpatialBoundaryOrder" -> spatialOrder,
  "BoundaryLogVariable" -> boundaryLog,
  "Target" -> "exact singular endpoint p^2=0",
  "Prescription" ->
    "physical upper rim p^2+i0; Log[-r+i0]=Log[r]+i Pi",
  "ColumnOrder" -> columnOrder,
  "Results" -> results,
  "ComputedLeadingMatrix" -> computedLeading,
  "ExpectedLeadingMatrix" -> expectedLeading,
  "LeadingMatrixMaxError" -> leadingError,
  "MaterialCoefficientPrecisions" -> materialCoefficientPrecisions,
  "MinimumMaterialCoefficientPrecision" ->
    minimumMaterialCoefficientPrecision,
  "UncutRelationCoefficients" -> uncutRelation,
  "DoubleCutDifferenceCoefficients" -> doubleCutDifferences,
  "UncutRelationMaxCoefficientNorm" -> uncutRelationNorm,
  "DoubleCutDifferenceMaxCoefficientNorm" -> doubleCutDifferenceNorm,
  "FixedRelationDiagnosticScope" ->
    "Undeformed leading vectors: nonzero literally beyond leading order; " <>
    "verified separately through epsilon^4 modulo the full i Pi ideal."
|>;

If[!DirectoryQ[DirectoryName[outputFile]],
  CreateDirectory[
    DirectoryName[outputFile],
    CreateIntermediateDirectories -> True
  ]
];
Put[summary, outputFile];

Print["LEADING MATRIX = ", InputForm[Chop[computedLeading, 10^-80]]];
Print["LEADING MATRIX MAX ERROR = ", InputForm[leadingError]];
Print[
  "MINIMUM MATERIAL COEFFICIENT PRECISION = ",
  InputForm[minimumMaterialCoefficientPrecision]
];
Print["UNCUT RELATION = ", InputForm[Chop[uncutRelation, 10^-80]]];
Print[
  "DOUBLE-CUT DIFFERENCES = ",
  InputForm[Chop[doubleCutDifferences, 10^-80]]
];
Print["UNCUT RELATION MAX COEFFICIENT NORM = ", InputForm[uncutRelationNorm]];
Print[
  "DOUBLE-CUT DIFFERENCE MAX COEFFICIENT NORM = ",
  InputForm[doubleCutDifferenceNorm]
];

If[
  leadingError < 10^-80 &&
    minimumMaterialCoefficientPrecision >= 90,
  Exit[0],
  Exit[1]
];
