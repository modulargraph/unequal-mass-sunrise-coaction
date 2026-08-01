#!/usr/bin/env wolframscript

(* Direct closed-path transport of the p^2 discontinuity.

   This script is deliberately independent of the Cutkosky replacement used
   in verify_discontinuity_cut_relations.wls.  It reconstructs regular anchor
   values from the certified p^2=0 Frobenius data, splits the equal masses,
   and transports the uncut column around a based lollipop enclosing only the
   physical threshold.  The same mass-splitting path transports XXX2 for a
   direct comparison with the monodromy difference.

   Environment overrides:
     SUNRISE_MONODROMY_PRECISION       default 320
     SUNRISE_MONODROMY_EPS_ORDER       default 8
     SUNRISE_MONODROMY_DELTA_EXPONENT  default min(130,precision-25)
     SUNRISE_MONODROMY_EXPANSION_ORDER default 210
     SUNRISE_MONODROMY_ANCHOR_METHOD   asymptotic or endpoint-pilot
     SUNRISE_MONODROMY_STOP_AFTER_ANCHOR  1 for anchor-only validation
     SUNRISE_MONODROMY_RUN_CONTROL     1 for the all-same-rim return control
     SUNRISE_MONODROMY_REQUIRED_DIGITS minimum achieved material digits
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
anchorCacheFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "path_discontinuity_anchor_cache_v2.wl"
}];
stageCacheFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "path_discontinuity_stage_cache_v2.wl"
}];

Get[FileNameJoin[{diffExpDirectory, "DiffExp2.m"}]];
deData = Get[deFile];
periodData = Get[periodFile];
diffExpCommit = StringTrim @ RunProcess[
  {"git", "-C", diffExpDirectory, "rev-parse", "HEAD"}
]["StandardOutput"];
scriptHash = FileHash[ExpandFileName[$InputFileName], "SHA256"];
deHash = FileHash[deFile, "SHA256"];
periodHash = FileHash[periodFile, "SHA256"];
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
SetAttributes[withFileLock, HoldRest];
withFileLock[file_String, body_] := Module[
  {lock = file <> ".lock", acquired = False, started, result},
  started = AbsoluteTime[];
  While[
    ! acquired && AbsoluteTime[] - started < 60,
    acquired = Quiet @ Check[
      CreateDirectory[lock];
      True,
      False
    ];
    If[! acquired, Pause[0.1]]
  ];
  If[! acquired,
    Print["Could not acquire cache lock: ", lock];
    Exit[3]
  ];
  result = CheckAbort[
    body,
    Quiet @ DeleteDirectory[lock];
    Abort[]
  ];
  Quiet @ DeleteDirectory[lock];
  result
];
mergeStageEntry[file_String, key_String, entry_Association] :=
  withFileLock[
    file,
    Module[{latest},
      latest = If[
        FileExistsQ[file],
        Quiet @ Check[Get[file], <||>],
        <||>
      ];
      If[! AssociationQ[latest], latest = <||>];
      AssociateTo[latest, key -> entry];
      atomicPut[latest, file];
      latest
    ]
  ];

environmentInteger[name_String, default_Integer] := Module[{raw},
  raw = Environment[name];
  If[
    StringQ[raw] && StringLength[StringTrim[raw]] > 0,
    ToExpression[raw],
    default
  ]
];
environmentString[name_String, default_String] := Module[{raw},
  raw = Environment[name];
  If[
    StringQ[raw] && StringLength[StringTrim[raw]] > 0,
    StringTrim[raw],
    default
  ]
];

workingPrecision =
  environmentInteger["SUNRISE_MONODROMY_PRECISION", 320];
transportEpsilonOrder =
  environmentInteger["SUNRISE_MONODROMY_EPS_ORDER", 8];
reportedEpsilonOrder = 4;
deltaExponent = environmentInteger[
  "SUNRISE_MONODROMY_DELTA_EXPONENT",
  Min[130, workingPrecision - 25]
];
expansionOrder = environmentInteger[
  "SUNRISE_MONODROMY_EXPANSION_ORDER",
  210
];
anchorMethod = ToLowerCase @ environmentString[
  "SUNRISE_MONODROMY_ANCHOR_METHOD",
  "asymptotic"
];
stopAfterAnchor =
  environmentString["SUNRISE_MONODROMY_STOP_AFTER_ANCHOR", "0"] === "1";
runSameRimControl =
  environmentString["SUNRISE_MONODROMY_RUN_CONTROL", "1"] === "1";
requiredMaterialDigits =
  environmentInteger["SUNRISE_MONODROMY_REQUIRED_DIGITS", 100];
spatialOrder =
  environmentInteger["SUNRISE_MONODROMY_SPATIAL_ORDER", 42];
largeX =
  environmentInteger["SUNRISE_MONODROMY_LARGE_X", 10000];
If[
  ! MemberQ[{"asymptotic", "endpoint-pilot"}, anchorMethod],
  Print["Unknown SUNRISE_MONODROMY_ANCHOR_METHOD: ", anchorMethod];
  Exit[2]
];
outputFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "path_discontinuity_transport.wl"
}];
divisionOrder = 4;

If[
  workingPrecision < 60 ||
    transportEpsilonOrder < reportedEpsilonOrder + 2 ||
    deltaExponent < Max[8, requiredMaterialDigits + 25] ||
    spatialOrder < 1 ||
    largeX < 1000,
  Print["Insufficient monodromy transport settings."];
  Exit[2]
];

{x, t, eps} = {Global`x, Global`t, Global`eps};
variables = {psq, m1sq, m2sq, m3sq};
connectionMatrices =
  (deData["Matrices"][#] /. d -> 2 - 2 eps) & /@ variables;

DiffExp2`LoadConfiguration[
  "RecurrenceBackend" -> "Cpp",
  "WorkingPrecision" -> workingPrecision,
  "ExpansionOrder" -> expansionOrder,
  "EpsilonOrder" -> transportEpsilonOrder,
  "DivisionOrder" -> divisionOrder,
  "UsePade" -> True,
  "Verbosity" -> 0
];

catchTransport[expression_] := Catch[expression, "DiffExp2Error"];

plainValue[result_] :=
  DiffExp2`EpsilonExpression[result["Value"], eps];
valueWindowRecord[record_Association] :=
  KeyTake[record, {"Value", "Window"}];
validVectorRecordQ[record_, minimumCompleteMax_Integer] :=
  AssociationQ[record] &&
    ListQ[Lookup[record, "Value", None]] &&
    Length[record["Value"]] === 7 &&
    AssociationQ[Lookup[record, "Window", None]] &&
    IntegerQ[Lookup[record["Window"], "Min", None]] &&
    IntegerQ[Lookup[record["Window"], "CompleteMax", None]] &&
    record["Window", "CompleteMax"] >= minimumCompleteMax;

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
  ] := Module[
  {boundary, result, seconds, inputWindow, outputWindow},
  inputWindow = inputRecord["Window"];
  boundary = DiffExp2`PrepareBoundary[
    inputRecord["Value"],
    "EpsilonOrder" -> inputWindow["CompleteMax"]
  ];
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
    outputWindow["CompleteMax"] < inputWindow["CompleteMax"],
    Print[
      "FAIL ", label, ": epsilon window shrank from ",
      InputForm[inputWindow], " to ", InputForm[outputWindow]
    ];
    Exit[3]
  ];
  Print[
    "LEG ", label,
    " seconds=", N[seconds, 7],
    " segments=", result["SegmentCount"],
    " window=", InputForm[DiffExp2`EpsilonWindow[result]]
  ];
  <|
    "Value" -> plainValue[result],
    "Window" -> outputWindow,
    "Seconds" -> seconds,
    "SegmentCount" -> result["SegmentCount"]
  |>
];

transportLinear[
    matrix_, inputRecord_Association, from_, to_, label_String
  ] := Module[{line, pulled, system},
  line = from (1 - t) + to t;
  pulled = Map[
    Cancel,
    (matrix /. x -> line) D[line, t],
    {2}
  ];
  system = DiffExp2`LoadSystem[
    <|"Matrix" -> pulled, "Variable" -> t|>
  ];
  transportSystem[system, inputRecord, 0, 1, label]
];

transportParametric[
    matrix_, inputRecord_Association, path_, label_String
  ] := Module[{pulled, system},
  pulled = Map[
    Cancel,
    (matrix /. x -> path) D[path, t],
    {2}
  ];
  system = DiffExp2`LoadSystem[
    <|"Matrix" -> pulled, "Variable" -> t|>
  ];
  transportSystem[system, inputRecord, 0, 1, label]
];

(* The saved Q-boundary expressions contain every a=0 Frobenius sector.
   Evaluating them at a tiny positive x omits O(x) spatial terms.  The chosen
   x=10^-deltaExponent makes that independent initialization error smaller
   than the reported precision. *)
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
equalBlockSystems = DiffExp2`LoadSystem[
  <|
    "Matrix" -> decomposedEqualMatrix[[#, #]],
    "Variable" -> x
  |>
] & /@ equalBlockIndices;
tinyX = 10^(-deltaExponent);
anchorX = 1/10;
boundaryLog = periodData["BoundaryLogVariable"];

regularizeEndpointColumn[name_String] := Module[
  {
    asymptotic, decomposed, blockRecords, blockValues, activeRecords,
    indices, result, inputWindow
  },
  asymptotic = Chop[
    N[
      periodData["Results"][name]["QBoundaryExpression"] /.
        boundaryLog -> Log[tinyX],
      workingPrecision
    ],
    10^(-Floor[2 workingPrecision/3])
  ] /. (number_?InexactNumberQ /; TrueQ[number == 0]) :> 0;
  decomposed = Chop[
    equalDecomposition . asymptotic,
    10^(-Floor[2 workingPrecision/3])
  ] /. (number_?InexactNumberQ /; TrueQ[number == 0]) :> 0;
  inputWindow = <|
    "Min" -> 0,
    "CompleteMax" -> periodData["ReportedEpsilonOrder"]
  |>;
  blockRecords = Table[
    indices = equalBlockIndices[[block]];
    If[
      And @@ (PossibleZeroQ /@ decomposed[[indices]]),
      <|
        "Zero" -> True,
        "Value" -> ConstantArray[0, Length[indices]]
      |>,
      result = transportSystem[
        equalBlockSystems[[block]],
        <|
          "Value" -> decomposed[[indices]],
          "Window" -> inputWindow
        |>,
        tinyX,
        anchorX,
        "endpoint-" <> name <> "-block-" <> ToString[block]
      ];
      Join[<|"Zero" -> False|>, valueWindowRecord[result]]
    ],
    {block, Length[equalBlockIndices]}
  ];
  blockValues = Lookup[blockRecords, "Value"];
  activeRecords = Select[blockRecords, ! TrueQ[#["Zero"]] &];
  <|
    "Value" -> inverseEqualDecomposition . Join @@ blockValues,
    "Window" -> <|
      "Min" -> Min[
        Lookup[Lookup[activeRecords, "Window"], "Min"]
      ],
      "CompleteMax" ->
        Min[
          Lookup[Lookup[activeRecords, "Window"], "CompleteMax"]
        ]
    |>
  |>
];

(* For the reported precision, reconstruct ordinary anchor values directly
   from the known large-momentum and threshold Frobenius boundaries.  This
   retains the positive spatial sectors which vanish in the saved exact
   p^2=0 endpoint expression.  The endpoint-pilot method below is useful for
   rapid path debugging only. *)
normalization = Exp[2 EulerGamma eps];
nearNine = 1/1000;
uncutSpatialRatio = 9/largeX;
uncutFirstOmittedPower =
  uncutSpatialRatio^(spatialOrder + 1);
If[
  anchorMethod === "asymptotic" &&
    N[uncutFirstOmittedPower, 50] >=
      10^(-(requiredMaterialDigits + 20)),
  Print[
    "FAIL uncut large-momentum seed is too close to its nearest ",
    "singularity: first omitted power proxy = ",
    InputForm[N[uncutFirstOmittedPower, 30]]
  ];
  Exit[2]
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
      "CompleteMax" ->
        Min[
          Lookup[Lookup[activeRecords, "Window"], "CompleteMax"]
        ]
    |>
  |>
];

constructAsymptoticAnchors[] := Module[
  {
    yNegativeInfinity = Global`yNegativeInfinity,
    yNine = Global`yNine,
    uncutTadpole, uncutFirstHard, uncutSecondHard,
    uncutBoundary, maximalTwoS111, maximalTwoBoundary
  },
  Print["STAGE asymptotic regular anchors"];
  uncutTadpole = localFrobeniusVector[
    -1/yNegativeInfinity,
    yNegativeInfinity,
    0,
    {1, 1, 1, 0, 0, 0, 0},
    normalization eps^2 Gamma[eps]^2,
    spatialOrder
  ];
  uncutFirstHard = localFrobeniusVector[
    -1/yNegativeInfinity,
    yNegativeInfinity,
    1 + eps,
    {0, 0, 0, 1, eps/3, eps/3, eps/3},
    3 normalization eps^3 Gamma[-eps]^2 Gamma[eps]^2/
      Gamma[-2 eps],
    spatialOrder
  ];
  uncutSecondHard = localFrobeniusVector[
    -1/yNegativeInfinity,
    yNegativeInfinity,
    1 + 2 eps,
    {0, 0, 0, 1, 0, 0, 0},
    2 normalization eps^3 Gamma[-eps]^3 Gamma[2 eps]/
      Gamma[-3 eps],
    spatialOrder
  ];
  uncutBoundary =
    (uncutTadpole + uncutFirstHard + uncutSecondHard) /.
      yNegativeInfinity -> 1/largeX;
  DiffExp2`UpdateConfiguration[
    "DeltaPrescriptions" -> {{x, 1}, {x - 1, 1}, {x - 9, 1}}
  ];
  uncutEqualAnchorRecord = transportEqualColumn[
    "asymptotic-000",
    seriesRecord[uncutBoundary, 0, transportEpsilonOrder],
    -largeX,
    anchorX
  ];

  maximalTwoS111 =
    normalization 3^(3 eps - 1/2)/
      (8 Pi eps Gamma[-2 eps]);
  maximalTwoBoundary = localFrobeniusVector[
    9 - yNine,
    yNine,
    -1 - 2 eps,
    {0, 0, 0, 0, 1, 1, 1},
    6 eps^3 maximalTwoS111,
    spatialOrder
  ] /. yNine -> nearNine;
  xxx2EqualAnchorRecord = transportEqualColumn[
    "asymptotic-XXX2",
    seriesRecord[maximalTwoBoundary, 0, transportEpsilonOrder],
    9 - nearNine,
    anchorX
  ];
  {uncutEqualAnchorRecord, xxx2EqualAnchorRecord}
];

Print[
  "STAGE regular anchors precision=", workingPrecision,
  " method=", anchorMethod,
  If[anchorMethod === "endpoint-pilot", " tinyX=10^-" <> ToString[deltaExponent], ""]
];
anchorProvenance = <|
  "Schema" -> "sunrise-path-anchor/v2",
  "ScriptHash" -> scriptHash,
  "KernelVersion" -> $Version,
  "DiffExpCommit" -> diffExpCommit,
  "DEHash" -> deHash,
  "PeriodHash" -> periodHash,
  "WorkingPrecision" -> workingPrecision,
  "TransportEpsilonOrder" -> transportEpsilonOrder,
  "DeltaExponent" -> deltaExponent,
  "ExpansionOrder" -> expansionOrder,
  "DivisionOrder" -> divisionOrder,
  "UsePade" -> True,
  "AnchorMethod" -> anchorMethod,
  "SpatialOrder" -> spatialOrder,
  "LargeX" -> largeX,
  "UncutSpatialRatio" -> uncutSpatialRatio,
  "UncutFirstOmittedPower" -> uncutFirstOmittedPower,
  "NearNine" -> nearNine,
  "AnchorX" -> anchorX
|>;
anchorProvenanceDigest = digest[anchorProvenance];
anchorCache = If[
  FileExistsQ[anchorCacheFile],
  Quiet @ Check[Get[anchorCacheFile], <||>],
  <||>
];
reuseAnchorCache =
  AssociationQ[anchorCache] &&
  Lookup[anchorCache, "ProvenanceDigest", None] ===
    anchorProvenanceDigest &&
  Lookup[anchorCache, "PayloadDigest", None] ===
    digest[{
      Lookup[anchorCache, "UncutEqualAnchorRecord", None],
      Lookup[anchorCache, "XXX2EqualAnchorRecord", None]
    }] &&
  validVectorRecordQ[
    Lookup[anchorCache, "UncutEqualAnchorRecord", None],
    reportedEpsilonOrder + 2
  ] &&
  validVectorRecordQ[
    Lookup[anchorCache, "XXX2EqualAnchorRecord", None],
    reportedEpsilonOrder + 2
  ] &&
  KeyExistsQ[anchorCache, "UncutEqualAnchorRecord"] &&
  KeyExistsQ[anchorCache, "XXX2EqualAnchorRecord"];
If[
  reuseAnchorCache,
  Print["REUSING REGULAR ANCHOR CACHE"];
  uncutEqualAnchorRecord = anchorCache["UncutEqualAnchorRecord"];
  xxx2EqualAnchorRecord = anchorCache["XXX2EqualAnchorRecord"],
  If[
    anchorMethod === "asymptotic",
    constructAsymptoticAnchors[],
    uncutEqualAnchorRecord = regularizeEndpointColumn["000"];
    xxx2EqualAnchorRecord = regularizeEndpointColumn["XXX2"]
  ];
  anchorPayloadDigest = digest[{
    uncutEqualAnchorRecord,
    xxx2EqualAnchorRecord
  }];
  withFileLock[
    anchorCacheFile,
    atomicPut[
      <|
      "Schema" -> "sunrise-path-anchor/v2",
      "Provenance" -> anchorProvenance,
      "ProvenanceDigest" -> anchorProvenanceDigest,
      "PayloadDigest" -> anchorPayloadDigest,
      "AnchorMethod" -> anchorMethod,
      "WorkingPrecision" -> workingPrecision,
      "TransportEpsilonOrder" -> transportEpsilonOrder,
      "DeltaExponent" -> deltaExponent,
      "ExpansionOrder" -> expansionOrder,
      "TinyX" -> tinyX,
      "AnchorX" -> anchorX,
      "UncutEqualAnchorRecord" -> uncutEqualAnchorRecord,
      "XXX2EqualAnchorRecord" -> xxx2EqualAnchorRecord
      |>,
      anchorCacheFile
    ]
  ];
  Print["WROTE ", anchorCacheFile]
];
anchorPrecisionReport = requireMaterialPrecision[
  "regular-equal-anchors",
  {
    uncutEqualAnchorRecord["Value"],
    xxx2EqualAnchorRecord["Value"]
  }
];
If[
  stopAfterAnchor,
  Print["STOPPED after regular-anchor construction"];
  Exit[0]
];

(* Split the masses along a rational-square deformation.  Taking the masses
   themselves to be 1.01 and 0.99 makes all four p^2 thresholds rational,
   avoiding gratuitous
   algebraic Root objects in the one-variable chart planner.  The pulled-back
   connection has a removable singularity at t=0 in this basis.  Starting at
   tinyMassT with the equal-mass value changes the result only by
   O(tinyMassT), below the initialization error above. *)
unequalPoint = <|
  psq -> anchorX,
  m1sq -> (101/100)^2,
  m2sq -> (99/100)^2,
  m3sq -> 1
|>;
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
tinyMassT = tinyX;
stageCache = If[
  FileExistsQ[stageCacheFile],
  Quiet @ Check[Get[stageCacheFile], <||>],
  <||>
];
stageSettings = Join[
  <|
  "Schema" -> "sunrise-path-stage/v2",
  "ScriptHash" -> scriptHash,
  "KernelVersion" -> $Version,
  "DiffExpCommit" -> diffExpCommit,
  "DEHash" -> deHash,
  "PeriodHash" -> periodHash,
  "AnchorProvenanceDigest" -> anchorProvenanceDigest,
  "UncutEqualAnchorDigest" -> digest[uncutEqualAnchorRecord],
  "XXX2EqualAnchorDigest" -> digest[xxx2EqualAnchorRecord],
  "WorkingPrecision" -> workingPrecision,
  "TransportEpsilonOrder" -> transportEpsilonOrder,
  "DeltaExponent" -> deltaExponent,
  "ExpansionOrder" -> expansionOrder,
  "DivisionOrder" -> divisionOrder,
  "UsePade" -> True,
  "UnequalPoint" -> unequalPoint
  |>,
  If[
    anchorMethod === "asymptotic",
    <|
      "AnchorMethod" -> anchorMethod,
      "SpatialOrder" -> spatialOrder
    |>,
    <||>
  ]
];
stageKey = IntegerString[
  Hash[stageSettings, "SHA256"],
  16,
  64
];
stageEntry = If[
  AssociationQ[stageCache],
  Lookup[stageCache, stageKey, <||>],
  <||>
];
reuseMassSplit =
  AssociationQ[stageEntry] &&
  Lookup[stageEntry, "Settings", None] === stageSettings &&
    Lookup[stageEntry, "PayloadDigest", None] ===
      digest[KeyDrop[stageEntry, "PayloadDigest"]] &&
    validVectorRecordQ[
      Lookup[stageEntry, "UncutUnequalAnchorRecord", None],
      reportedEpsilonOrder + 2
    ] &&
    validVectorRecordQ[
      Lookup[stageEntry, "XXX2UnequalAnchorRecord", None],
      reportedEpsilonOrder + 2
    ] &&
    KeyExistsQ[stageEntry, "UncutUnequalAnchorRecord"] &&
    KeyExistsQ[stageEntry, "XXX2UnequalAnchorRecord"];
If[
  reuseMassSplit,
  Print["REUSING MASS-SPLIT CACHE"];
  uncutUnequalAnchorRecord =
    stageEntry["UncutUnequalAnchorRecord"];
  xxx2UnequalAnchorRecord =
    stageEntry["XXX2UnequalAnchorRecord"],
  uncutUnequalRecord = transportSystem[
    massSplitSystem,
    uncutEqualAnchorRecord,
    tinyMassT,
    1,
    "mass-split-000"
  ];
  xxx2UnequalRecord = transportSystem[
    massSplitSystem,
    xxx2EqualAnchorRecord,
    tinyMassT,
    1,
    "mass-split-XXX2"
  ];
  uncutUnequalAnchorRecord = valueWindowRecord[uncutUnequalRecord];
  xxx2UnequalAnchorRecord = valueWindowRecord[xxx2UnequalRecord];
  If[! AssociationQ[stageCache], stageCache = <||>];
  stageEntry = <|
    "Settings" -> stageSettings,
    "UncutUnequalAnchorRecord" -> uncutUnequalAnchorRecord,
    "XXX2UnequalAnchorRecord" -> xxx2UnequalAnchorRecord
  |>;
  AssociateTo[
    stageEntry,
    "PayloadDigest" -> digest[stageEntry]
  ];
  stageCache = mergeStageEntry[
    stageCacheFile,
    stageKey,
    stageEntry
  ];
  Print["WROTE ", stageCacheFile]
];
unequalAnchorPrecisionReport = requireMaterialPrecision[
  "regular-unequal-anchors",
  {
    uncutUnequalAnchorRecord["Value"],
    xxx2UnequalAnchorRecord["Value"]
  }
];

(* Build a based lollipop on the real p^2 line.  The three pseudothresholds
   are crossed on the same rim in the outgoing and returning legs, so those
   stem pieces cancel.  The physical threshold is crossed on opposite rims,
   producing one based clockwise monodromy.  Keeping p^2 itself as the system
   variable lets DiffExp2 reuse a single rational singularity atlas; pulling
   a long complex bow back to a new rational t-system is needlessly costly
   for this noncanonical connection. *)
pMatrixUnequal = Map[
  Cancel,
  connectionMatrices[[1]] /. Normal[KeyDrop[unequalPoint, psq]] /.
    psq -> x,
  {2}
];
pSystemUnequal = DiffExp2`LoadSystem[
  <|"Matrix" -> pMatrixUnequal, "Variable" -> x|>
];
physicalThreshold =
  (Sqrt[unequalPoint[m1sq]] + Sqrt[unequalPoint[m2sq]] +
    Sqrt[unequalPoint[m3sq]])^2;
thresholds = {
  (101/100 - 99/100 - 1)^2,
  (101/100 - 99/100 + 1)^2,
  (101/100 + 99/100 - 1)^2,
  physicalThreshold
};
thresholds = Sort[DeleteDuplicates[thresholds]];
pseudothresholds = DeleteCases[thresholds, physicalThreshold];
farPoint = 10;
outgoingPrescriptions =
  ({x - #, 1} & /@ thresholds);
returningPrescriptions = Join[
  ({x - #, 1} & /@ pseudothresholds),
  {{x - physicalThreshold, -1}}
];
expectedCutCoefficient = -4;

DiffExp2`UpdateConfiguration[
  "DeltaPrescriptions" -> outgoingPrescriptions
];
legKey = IntegerString[
  Hash[
    {
      "outgoing",
      "physical",
      outgoingPrescriptions,
      anchorX,
      farPoint,
      digest[uncutUnequalAnchorRecord],
      stageKey
    },
    "SHA256"
  ],
  16,
  64
];
reuseOutgoing =
  AssociationQ[stageEntry] &&
  Lookup[stageEntry, "PayloadDigest", None] ===
    digest[KeyDrop[stageEntry, "PayloadDigest"]] &&
  AssociationQ[Lookup[stageEntry, "OutgoingValues", <||>]] &&
  KeyExistsQ[
    Lookup[stageEntry, "OutgoingValues", <||>],
    legKey
  ] &&
  validVectorRecordQ[
    Lookup[Lookup[stageEntry, "OutgoingValues", <||>], legKey, None],
    reportedEpsilonOrder + 2
  ];
If[
  reuseOutgoing,
  Print["REUSING OUTGOING-LEG CACHE"];
  outgoingRecord = Join[
    Lookup[stageEntry["OutgoingValues"], legKey],
    <|
    "Seconds" -> 0,
    "SegmentCount" -> Missing["Cached"]
    |>
  ],
  outgoingRecord = transportSystem[
    pSystemUnequal,
    uncutUnequalAnchorRecord,
    anchorX,
    farPoint,
    "p-loop-outgoing"
  ];
  outgoingValues =
    Lookup[stageEntry, "OutgoingValues", <||>];
  AssociateTo[
    outgoingValues,
    legKey -> valueWindowRecord[outgoingRecord]
  ];
  AssociateTo[
    stageEntry,
    "OutgoingValues" -> outgoingValues
  ];
  AssociateTo[
    stageEntry,
    "PayloadDigest" -> digest[KeyDrop[stageEntry, "PayloadDigest"]]
  ];
  stageCache = mergeStageEntry[
    stageCacheFile,
    stageKey,
    stageEntry
  ];
  Print["WROTE ", stageCacheFile]
];
sameRimControlRecord = Missing["NotRun"];
sameRimControlResidual = Missing["NotRun"];
maximumSameRimControlResidual = Missing["NotRun"];
If[
  runSameRimControl,
  DiffExp2`UpdateConfiguration[
    "DeltaPrescriptions" -> outgoingPrescriptions
  ];
  sameRimControlRecord = transportSystem[
    pSystemUnequal,
    valueWindowRecord[outgoingRecord],
    farPoint,
    anchorX,
    "p-loop-same-rim-control-return"
  ];
  sameRimControlCompleteMax = Min[
    sameRimControlRecord["Window", "CompleteMax"],
    uncutUnequalAnchorRecord["Window", "CompleteMax"],
    reportedEpsilonOrder
  ];
  sameRimControlResidual = Normal @ Series[
    sameRimControlRecord["Value"] -
      uncutUnequalAnchorRecord["Value"],
    {eps, 0, sameRimControlCompleteMax}
  ];
  maximumSameRimControlResidual = Max[
    Abs @ N[
      Flatten @ Table[
        Coefficient[sameRimControlResidual, eps, order],
        {order, 0, sameRimControlCompleteMax}
      ],
      Max[30, workingPrecision - 40]
    ]
  ];
  sameRimControlNumbers = Cases[
    sameRimControlResidual,
    number_?InexactNumberQ,
    Infinity
  ];
  minimumSameRimControlAccuracy = If[
    sameRimControlNumbers === {},
    Infinity,
    Min[Accuracy /@ sameRimControlNumbers]
  ];
  sameRimControlTolerance =
    10^-Floor[7 requiredMaterialDigits/10];
  Print[
    "SAME-RIM CONTROL RESIDUAL MAX = ",
    InputForm[maximumSameRimControlResidual],
    " minimum accuracy = ",
    InputForm[minimumSameRimControlAccuracy]
  ];
  If[
    maximumSameRimControlResidual >= sameRimControlTolerance ||
      minimumSameRimControlAccuracy < requiredMaterialDigits - 10,
    Print["FAIL same-rim lollipop cancellation"];
    Exit[4]
  ]
];
DiffExp2`UpdateConfiguration[
  "DeltaPrescriptions" -> returningPrescriptions
];
returningRecord = transportSystem[
  pSystemUnequal,
  valueWindowRecord[outgoingRecord],
  farPoint,
  anchorX,
  "p-loop-returning"
];
loopValue = returningRecord["Value"];
loopRecords = {
  Join[
    <|
      "Name" -> "outgoing",
      "Prescriptions" -> outgoingPrescriptions
    |>,
    KeyDrop[outgoingRecord, "Value"]
  ],
  Join[
    <|
      "Name" -> "returning",
      "Prescriptions" -> returningPrescriptions
    |>,
    KeyDrop[returningRecord, "Value"]
  ]
};

comparisonEpsilonOrder = Min[
  returningRecord["Window", "CompleteMax"] - 1,
  uncutUnequalAnchorRecord["Window", "CompleteMax"] - 1,
  xxx2UnequalAnchorRecord["Window", "CompleteMax"] - 1,
  reportedEpsilonOrder + 2
];
If[
  comparisonEpsilonOrder < reportedEpsilonOrder,
  Print[
    "FAIL comparison epsilon window ends at ",
    comparisonEpsilonOrder,
    " but the reported order is ",
    reportedEpsilonOrder,
    ".  Endpoint-pilot data do not meet the certification criterion."
  ];
  Exit[4]
];
normalizedDiscontinuityFull = Normal @ Series[
  (loopValue - uncutUnequalAnchorRecord["Value"])/(2 Pi I eps),
  {eps, 0, comparisonEpsilonOrder}
];
(* xxx2UnequalAnchorRecord is the raw canonical Q-column eps^2 S111.
   The normalized contour used in the paper is
     gammaTilde_XXX2 = (Pi^2/eps) Q_XXX2.
   Restoring this factor is essential before comparing with the physical
   Cutkosky coefficient -4. *)
expectedPhysicalDiscontinuityFull = Normal @ Series[
  expectedCutCoefficient Pi^2/eps xxx2UnequalAnchorRecord["Value"],
  {eps, 0, comparisonEpsilonOrder}
];
physicalResidualFull = Normal @ Series[
  normalizedDiscontinuityFull - expectedPhysicalDiscontinuityFull,
  {eps, 0, comparisonEpsilonOrder}
];
normalizedDiscontinuity = Normal @ Series[
  normalizedDiscontinuityFull,
  {eps, 0, reportedEpsilonOrder}
];
expectedPhysicalDiscontinuity = Normal @ Series[
  expectedPhysicalDiscontinuityFull,
  {eps, 0, reportedEpsilonOrder}
];
physicalResidual = Normal @ Series[
  physicalResidualFull,
  {eps, 0, reportedEpsilonOrder}
];
residualCoefficients = Flatten @ Table[
  Coefficient[physicalResidual, eps, order],
  {order, 0, reportedEpsilonOrder}
];
maximumPhysicalResidual = Max[Abs @ N[
  residualCoefficients,
  Max[30, workingPrecision - 30]
]];
leadingPhysicalOrder = First @ Select[
  Range[0, reportedEpsilonOrder],
  Not @ AllTrue[
    Coefficient[expectedPhysicalDiscontinuity, eps, #],
    PossibleZeroQ
  ] &
];
leadingPhysicalResidual =
  Coefficient[physicalResidual, eps, leadingPhysicalOrder];
maximumLeadingPhysicalResidual = Max[
  Abs @ N[
    leadingPhysicalResidual,
    Max[30, workingPrecision - 30]
  ]
];
pathCoefficientPrecisionReport = requireMaterialPrecision[
  "direct-path-coefficients",
  {
    normalizedDiscontinuity,
    expectedPhysicalDiscontinuity
  }
];

summary = <|
  "KernelVersion" -> $Version,
  "Schema" -> "sunrise-path-discontinuity/v2",
  "ScriptHash" -> scriptHash,
  "DEHash" -> deHash,
  "PeriodHash" -> periodHash,
  "DiffExp2Commit" -> diffExpCommit,
  "Provenance" -> stageSettings,
  "ProvenanceDigest" -> stageKey,
  "WorkingPrecision" -> workingPrecision,
  "TransportEpsilonOrder" -> transportEpsilonOrder,
  "ReportedEpsilonOrder" -> reportedEpsilonOrder,
  "ComparisonEpsilonOrder" -> comparisonEpsilonOrder,
  "DeltaExponent" -> deltaExponent,
  "ExpansionOrder" -> expansionOrder,
  "SpatialOrder" -> spatialOrder,
  "LargeX" -> largeX,
  "UncutSpatialRatio" -> uncutSpatialRatio,
  "UncutFirstOmittedPower" -> uncutFirstOmittedPower,
  "RequiredMaterialDigits" -> requiredMaterialDigits,
  "AnchorPrecision" -> anchorPrecisionReport,
  "UnequalAnchorPrecision" -> unequalAnchorPrecisionReport,
  "PathCoefficientPrecision" -> pathCoefficientPrecisionReport,
  "EqualAnchor" -> anchorX,
  "UnequalPoint" -> unequalPoint,
  "PhysicalThreshold" -> physicalThreshold,
  "Thresholds" -> thresholds,
  "ExpectedCutCoefficient" -> expectedCutCoefficient,
  "LoopOrientation" -> "clockwise",
  "OutgoingPrescriptions" -> outgoingPrescriptions,
  "ReturningPrescriptions" -> returningPrescriptions,
  "UncutUnequalAnchorRecord" -> uncutUnequalAnchorRecord,
  "XXX2UnequalAnchorRecord" -> xxx2UnequalAnchorRecord,
  "LoopValue" -> loopValue,
  "LoopWindow" -> returningRecord["Window"],
  "SameRimControlRun" -> runSameRimControl,
  "SameRimControlResidual" -> sameRimControlResidual,
  "MaximumSameRimControlResidual" -> maximumSameRimControlResidual,
  "MinimumSameRimControlAccuracy" ->
    If[
      runSameRimControl,
      minimumSameRimControlAccuracy,
      Missing["NotRun"]
    ],
  "SameRimControlTolerance" ->
    If[
      runSameRimControl,
      sameRimControlTolerance,
      Missing["NotRun"]
    ],
  "NormalizedPhysicalDiscontinuityFull" ->
    normalizedDiscontinuityFull,
  "NormalizedPhysicalDiscontinuity" -> normalizedDiscontinuity,
  "ExpectedNormalizedXXX2MultipleFull" ->
    expectedPhysicalDiscontinuityFull,
  "ExpectedNormalizedXXX2Multiple" -> expectedPhysicalDiscontinuity,
  "LiteralPhysicalResidualFull" -> physicalResidualFull,
  "LiteralPhysicalResidual" -> physicalResidual,
  "MaximumLiteralPhysicalResidual" -> maximumPhysicalResidual,
  "LeadingPhysicalOrder" -> leadingPhysicalOrder,
  "LeadingPhysicalResidual" -> leadingPhysicalResidual,
  "MaximumLeadingPhysicalResidual" -> maximumLeadingPhysicalResidual,
  "LiteralComparisonStatus" ->
    "Diagnostic only.  Higher-order agreement in A/(i Pi A) is asserted " <>
    "only by a separate exact endpoint reconstruction and full-ideal check.",
  "LoopRecords" -> loopRecords
|>;

atomicPut[summary, outputFile];
Print[
  "LEADING PHYSICAL RESIDUAL MAX = ",
  InputForm[maximumLeadingPhysicalResidual]
];
Print[
  "LITERAL PHYSICAL RESIDUAL MAX (diagnostic only) = ",
  InputForm[maximumPhysicalResidual]
];
Print["WROTE ", outputFile];

If[maximumLeadingPhysicalResidual < 10^(-Max[5, Floor[workingPrecision/8]]),
  Print["PASS direct physical p^2 leading normalization"],
  Print["FAIL direct physical p^2 leading normalization"];
  Exit[4]
];

Exit[0];
