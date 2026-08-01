#!/usr/bin/env wolframscript

(* High-precision sequential discontinuities after the physical p^2 cut.

   The first discontinuity is represented by its normalized exact Cutkosky
   column
     DiscHat_p^2 = -4 (Pi^2/eps) Q_XXX2.
   We split the masses to the rational-square point
     (m1,m2,m3) = (1,4/5,7/10),
   whose four p^2 thresholds are rational.  Two independent second
   discontinuities cross the pseudothresholds 121/100 and 81/100 on
   opposite rims.  Their differences are returned to the equal-mass
   p^2=1/10 anchor and decomposed in a certified seven-period basis there;
   the same coordinates then combine the known p^2=0 Frobenius columns.

   Internally the second branch difference is divided by 2 Pi I eps for
   numerical conditioning.  Before endpoint reconstruction we multiply that
   factor back.  Thus the saved sequential convention is
     (M_b-I) DiscHat_p^2 =
       (M_b-I)(M_p-I) F/(2 Pi I eps).
   The saved result contains enough epsilon buffer to form the canonical
   basis through epsilon^4.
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
pathScriptFile = FileNameJoin[{
  scriptDirectory, "transport_path_discontinuities.wls"
}];
anchorFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "path_discontinuity_anchor_cache_v2.wl"
}];
regularBasisFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "equal_mass_regular_period_basis.wl"
}];
maximalFourFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "maximal_four_transport.wl"
}];
outputFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "sequential_discontinuity_transport.wl"
}];
stageCacheBaseFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "sequential_discontinuity_stage_cache_v2.wl"
}];

Scan[
  If[! FileExistsQ[#],
    Print[
      "Missing prerequisite ", #,
      ".  Generate the certified v2 path anchor first."
    ];
    Exit[2]
  ] &,
  {
    deFile, periodFile, pathScriptFile, anchorFile,
    regularBasisFile, maximalFourFile
  }
];
Get[FileNameJoin[{diffExpDirectory, "DiffExp2.m"}]];
deData = Get[deFile];
periodData = Get[periodFile];
regularBasisData = Get[regularBasisFile];
maximalFourData = Get[maximalFourFile];
anchorHashBefore = FileHash[anchorFile, "SHA256"];
anchorData = Quiet @ Check[Get[anchorFile], $Failed];
anchorHashAfter = FileHash[anchorFile, "SHA256"];
If[
  anchorData === $Failed ||
    ! AssociationQ[anchorData] ||
    anchorHashBefore =!= anchorHashAfter,
  Print["The path anchor is unreadable or changed while loading."];
  Exit[2]
];
diffExpCommit = StringTrim @ RunProcess[
  {"git", "-C", diffExpDirectory, "rev-parse", "HEAD"}
]["StandardOutput"];
scriptHash = FileHash[ExpandFileName[$InputFileName], "SHA256"];
deHash = FileHash[deFile, "SHA256"];
periodHash = FileHash[periodFile, "SHA256"];
regularBasisHash = FileHash[regularBasisFile, "SHA256"];
maximalFourHash = FileHash[maximalFourFile, "SHA256"];
pathScriptHash = FileHash[pathScriptFile, "SHA256"];
anchorFileHash = anchorHashAfter;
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
validAnchorRecordQ[record_] := validVectorRecordQ[record, 7];

If[
  Lookup[anchorData, "Schema", None] =!=
      "sunrise-path-anchor/v2" ||
    Lookup[anchorData, "AnchorMethod", None] =!= "asymptotic" ||
    ! AssociationQ[Lookup[anchorData, "Provenance", None]] ||
    Lookup[anchorData, "ProvenanceDigest", None] =!=
      digest[anchorData["Provenance"]] ||
    Lookup[anchorData, "PayloadDigest", None] =!=
      digest[{
        Lookup[anchorData, "UncutEqualAnchorRecord", None],
        Lookup[anchorData, "XXX2EqualAnchorRecord", None]
      }] ||
    Lookup[anchorData["Provenance"], "KernelVersion", None] =!=
      $Version ||
    Lookup[anchorData["Provenance"], "DiffExpCommit", None] =!=
      diffExpCommit ||
    Lookup[anchorData["Provenance"], "DEHash", None] =!= deHash ||
    Lookup[anchorData["Provenance"], "PeriodHash", None] =!=
      periodHash ||
    Lookup[anchorData["Provenance"], "ScriptHash", None] =!=
      pathScriptHash ||
    ! validAnchorRecordQ[
      Lookup[anchorData, "UncutEqualAnchorRecord", None]
    ] ||
    ! validAnchorRecordQ[
      Lookup[anchorData, "XXX2EqualAnchorRecord", None]
    ],
  Print[
    "Sequential transport requires an intact v2 asymptotic " <>
    "anchor built by the current path script, DE, DiffExp commit, and kernel."
  ];
  Exit[2]
];

workingPrecision = anchorData["WorkingPrecision"];
transportEpsilonOrder = anchorData["TransportEpsilonOrder"];
deltaExponent = anchorData["DeltaExponent"];
expansionOrder = anchorData["ExpansionOrder"];
reportedEpsilonOrder = 4;
anchorX = anchorData["AnchorX"];
requiredMaterialDigits = 100;

If[
  workingPrecision < 120 ||
    transportEpsilonOrder < reportedEpsilonOrder + 3 ||
    deltaExponent < requiredMaterialDigits + 25,
  Print["Anchor precision or epsilon window is insufficient."];
  Exit[2]
];
If[
  Lookup[regularBasisData, "Schema", None] =!=
      "sunrise-equal-regular-period-basis/v1" ||
    ! AssociationQ[Lookup[regularBasisData, "Provenance", None]] ||
    Lookup[regularBasisData["Provenance"], "KernelVersion", None] =!=
      $Version ||
    Lookup[regularBasisData["Provenance"], "DiffExpCommit", None] =!=
      diffExpCommit ||
    Lookup[regularBasisData["Provenance"], "DEHash", None] =!= deHash ||
    Lookup[regularBasisData["Provenance"], "PeriodHash", None] =!=
      periodHash ||
    Lookup[regularBasisData["Provenance"], "AnchorFileHash", None] =!=
      anchorFileHash ||
    Lookup[regularBasisData["Provenance"], "MaximalFourHash", None] =!=
      maximalFourHash ||
    Lookup[regularBasisData["Provenance"], "WorkingPrecision", None] =!=
      workingPrecision ||
    Lookup[regularBasisData["Provenance"], "AnchorX", None] =!=
      anchorX ||
    Lookup[regularBasisData, "LeadingRank", None] =!= 7,
  Print["The regular equal-mass period basis failed provenance checks."];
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
    " seconds=", N[seconds, 8],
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

transportEndpointLimitSystem[
    system_, inputRecord_Association, from_, to_, label_String
  ] := Module[
  {
    boundary, result, seconds, endpointValue, endpointWindows,
    outputWindow
  },
  boundary = DiffExp2`PrepareBoundary[
    inputRecord["Value"],
    "EpsilonOrder" -> inputRecord["Window", "CompleteMax"]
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

(* Equal-mass block systems used both for the cached anchor convention and
   for the final exact Frobenius endpoint. *)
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

uncutEqualAnchorRecord = anchorData["UncutEqualAnchorRecord"];
xxx2EqualAnchorRecord = anchorData["XXX2EqualAnchorRecord"];
equalAnchorPrecision = requireMaterialPrecision[
  "sequential-equal-anchor",
  {
    uncutEqualAnchorRecord["Value"],
    xxx2EqualAnchorRecord["Value"]
  }
];

(* Rational-square deformation to a point with rational thresholds. *)
targetPoint = <|
  psq -> anchorX,
  m1sq -> 1,
  m2sq -> (4/5)^2,
  m3sq -> (7/10)^2
|>;
massPath = <|
  psq -> anchorX,
  m1sq -> 1,
  m2sq -> (1 - t/5)^2,
  m3sq -> (1 - 3 t/10)^2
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
tinyMassT = 10^(-deltaExponent);

(* Transport checkpoints are keyed by the numerical core, rather than the
   whole script hash, so changes to reporting diagnostics cannot invalidate
   several hours of independently checksummed transport data. *)
stageSettings = <|
  "Schema" -> "sunrise-sequential-stage/v2",
  "TransportCoreVersion" -> "2026-07-31-v1",
  "KernelVersion" -> $Version,
  "DiffExpCommit" -> diffExpCommit,
  "DEHash" -> deHash,
  "AnchorFileHash" -> anchorFileHash,
  "AnchorProvenanceDigest" ->
    Lookup[anchorData, "ProvenanceDigest", Missing["Absent"]],
  "XXX2EqualAnchorDigest" -> digest[xxx2EqualAnchorRecord],
  "WorkingPrecision" -> workingPrecision,
  "TransportEpsilonOrder" -> transportEpsilonOrder,
  "DeltaExponent" -> deltaExponent,
  "ExpansionOrder" -> expansionOrder,
  "DivisionOrder" -> 4,
  "UsePade" -> True,
  "TargetPoint" -> targetPoint
|>;
stageKey = digest[stageSettings];
stageCacheFile = FileNameJoin[{
  DirectoryName[stageCacheBaseFile],
  FileBaseName[stageCacheBaseFile] <> "-" <> stageKey <> ".wl"
}];
stageCache = If[
  FileExistsQ[stageCacheFile],
  Quiet @ Check[Get[stageCacheFile], <||>],
  <||>
];
saveSequentialStage[label_String] := (
  stageCache = KeyDrop[stageCache, "PayloadDigest"];
  AssociateTo[
    stageCache,
    "PayloadDigest" -> digest[stageCache]
  ];
  atomicPut[stageCache, stageCacheFile];
  Print["WROTE ", stageCacheFile, " (", label, ")"]
);
reuseTargetAnchor =
  AssociationQ[stageCache] &&
  Lookup[stageCache, "Settings", None] === stageSettings &&
  Lookup[stageCache, "PayloadDigest", None] ===
    digest[KeyDrop[stageCache, "PayloadDigest"]] &&
  validAnchorRecordQ[
    Lookup[stageCache, "XXX2TargetAnchorRecord", None]
  ];
If[
  reuseTargetAnchor,
  Print["REUSING SEQUENTIAL TARGET-ANCHOR CACHE"];
  xxx2TargetAnchorRecord = stageCache["XXX2TargetAnchorRecord"],
  xxx2TargetRecord = transportSystem[
    massSplitSystem,
    xxx2EqualAnchorRecord,
    tinyMassT,
    1,
    "sequential-mass-split-XXX2"
  ];
  xxx2TargetAnchorRecord = valueWindowRecord[xxx2TargetRecord];
  stageCache = <|
    "Settings" -> stageSettings,
    "XXX2TargetAnchorRecord" -> xxx2TargetAnchorRecord
  |>;
  AssociateTo[
    stageCache,
    "PayloadDigest" -> digest[stageCache]
  ];
  atomicPut[stageCache, stageCacheFile];
  Print["WROTE ", stageCacheFile]
];

(* The thresholds are exactly {1/4,81/100,121/100,25/4}. *)
targetMassRules = Normal[KeyDrop[targetPoint, psq]];
pMatrixTarget = Map[
  Cancel,
  connectionMatrices[[1]] /. targetMassRules /. psq -> x,
  {2}
];
pSystemTarget = DiffExp2`LoadSystem[
  <|"Matrix" -> pMatrixTarget, "Variable" -> x|>
];
thresholds = {1/4, 81/100, 121/100, 25/4};
defaultPrescriptions = ({x - #, 1} & /@ thresholds);

DiffExp2`UpdateConfiguration[
  "DeltaPrescriptions" -> defaultPrescriptions
];
reusePseudothresholdResults =
  AssociationQ[stageCache] &&
    Lookup[stageCache, "Settings", None] === stageSettings &&
    Lookup[stageCache, "PayloadDigest", None] ===
      digest[KeyDrop[stageCache, "PayloadDigest"]] &&
    validVectorRecordQ[
      Lookup[stageCache, "Disc14EqualAnchorRecord", None],
      reportedEpsilonOrder + 1
    ] &&
    validVectorRecordQ[
      Lookup[stageCache, "Disc13EqualAnchorRecord", None],
      reportedEpsilonOrder + 1
    ];
If[
  reusePseudothresholdResults,
  Print["REUSING PSEUDOTHRESHOLD RESULT CACHE"];
  disc14EqualAnchorRecord =
    stageCache["Disc14EqualAnchorRecord"];
  disc13EqualAnchorRecord =
    stageCache["Disc13EqualAnchorRecord"],

If[
  validVectorRecordQ[
    Lookup[stageCache, "XXX2AtFourRecord", None],
    reportedEpsilonOrder + 3
  ],
  Print["REUSING XXX2 AT p^2=4 CACHE"];
  xxx2AtFourRecord = stageCache["XXX2AtFourRecord"],
  xxx2AtFourRecord = valueWindowRecord @ transportSystem[
    pSystemTarget,
    xxx2TargetAnchorRecord,
    anchorX,
    4,
    "XXX2-target-anchor-to-p4"
  ];
  stageCache = KeyDrop[stageCache, "PayloadDigest"];
  AssociateTo[
    stageCache,
    "XXX2AtFourRecord" -> xxx2AtFourRecord
  ];
  saveSequentialStage["XXX2 at p^2=4"]
];
physicalAtFourRecord = seriesRecord[
  -4 Pi^2/eps xxx2AtFourRecord["Value"],
  xxx2AtFourRecord["Window", "Min"] - 1,
  xxx2AtFourRecord["Window", "CompleteMax"] - 1
];

branchDifference[
    startRecord_Association, from_, to_, selectedThreshold_, label_String
  ] := Module[{defaultRecord, alternateRecord, alternatePrescriptions},
  DiffExp2`UpdateConfiguration[
    "DeltaPrescriptions" -> defaultPrescriptions
  ];
  defaultRecord = transportSystem[
    pSystemTarget,
    startRecord,
    from,
    to,
    label <> "-default"
  ];
  alternatePrescriptions = defaultPrescriptions /.
    {x - selectedThreshold, 1} -> {x - selectedThreshold, -1};
  DiffExp2`UpdateConfiguration[
    "DeltaPrescriptions" -> alternatePrescriptions
  ];
  alternateRecord = transportSystem[
    pSystemTarget,
    startRecord,
    from,
    to,
    label <> "-opposite"
  ];
  <|
    "DefaultValueRecord" -> valueWindowRecord[defaultRecord],
    "OppositeValueRecord" -> valueWindowRecord[alternateRecord],
    "NormalizedDifferenceRecord" -> seriesRecord[
      (alternateRecord["Value"] - defaultRecord["Value"])/(2 Pi I eps),
      Min[
        alternateRecord["Window", "Min"],
        defaultRecord["Window", "Min"]
      ] - 1,
      Min[
        alternateRecord["Window", "CompleteMax"],
        defaultRecord["Window", "CompleteMax"]
      ] - 1
    ],
    "DefaultRecord" -> KeyDrop[defaultRecord, "Value"],
    "OppositeRecord" -> KeyDrop[alternateRecord, "Value"],
    "SelectedThreshold" -> selectedThreshold
  |>
];

(* Cross (m1+m2-m3)^2=121/100 between p^2=4 and 1. *)
If[
  validVectorRecordQ[
    Lookup[stageCache, "Disc14AtTargetAnchorRecord", None],
    reportedEpsilonOrder + 1
  ] &&
    validVectorRecordQ[
      Lookup[stageCache, "PhysicalAtOneRecord", None],
      reportedEpsilonOrder + 2
    ],
  Print["REUSING SEQUENTIAL-14 p^2 PATH CACHE"];
  disc14AtTargetAnchorRecord =
    stageCache["Disc14AtTargetAnchorRecord"];
  physicalAtOneRecord = stageCache["PhysicalAtOneRecord"],
  disc14Branch = branchDifference[
    physicalAtFourRecord,
    4,
    1,
    121/100,
    "sequential-14"
  ];
  DiffExp2`UpdateConfiguration[
    "DeltaPrescriptions" -> defaultPrescriptions
  ];
  disc14AtTargetAnchorRecord = valueWindowRecord @ transportSystem[
    pSystemTarget,
    disc14Branch["NormalizedDifferenceRecord"],
    1,
    anchorX,
    "sequential-14-return-anchor"
  ];
  physicalAtOneRecord = disc14Branch["DefaultValueRecord"];
  stageCache = KeyDrop[stageCache, "PayloadDigest"];
  AssociateTo[
    stageCache,
    "Disc14AtTargetAnchorRecord" ->
      disc14AtTargetAnchorRecord
  ];
  AssociateTo[
    stageCache,
    "PhysicalAtOneRecord" -> physicalAtOneRecord
  ];
  saveSequentialStage["sequential-14 p^2 path"]
];

(* First move to p^2=1 on the default sheet, then cross
   (m1-m2+m3)^2=81/100 between p^2=1 and 1/2. *)
If[
  validVectorRecordQ[
    Lookup[stageCache, "Disc13AtTargetAnchorRecord", None],
    reportedEpsilonOrder + 1
  ],
  Print["REUSING SEQUENTIAL-13 p^2 PATH CACHE"];
  disc13AtTargetAnchorRecord =
    stageCache["Disc13AtTargetAnchorRecord"],
  disc13Branch = branchDifference[
    physicalAtOneRecord,
    1,
    1/2,
    81/100,
    "sequential-13"
  ];
  DiffExp2`UpdateConfiguration[
    "DeltaPrescriptions" -> defaultPrescriptions
  ];
  disc13AtTargetAnchorRecord = valueWindowRecord @ transportSystem[
    pSystemTarget,
    disc13Branch["NormalizedDifferenceRecord"],
    1/2,
    anchorX,
    "sequential-13-return-anchor"
  ];
  stageCache = KeyDrop[stageCache, "PayloadDigest"];
  AssociateTo[
    stageCache,
    "Disc13AtTargetAnchorRecord" ->
      disc13AtTargetAnchorRecord
  ];
  saveSequentialStage["sequential-13 p^2 path"]
];

(* Return both second discontinuities through the inverse mass deformation.
   DiffExp2's endpoint-limit API takes the removable equal-mass limit at
   t=0 exactly; no nearby unequal-mass value is substituted into the
   equal-mass system. *)
disc14EqualRecord = transportEndpointLimitSystem[
  massSplitSystem,
  valueWindowRecord[disc14AtTargetAnchorRecord],
  1,
  0,
  "sequential-14-mass-merge"
];
disc13EqualRecord = transportEndpointLimitSystem[
  massSplitSystem,
  valueWindowRecord[disc13AtTargetAnchorRecord],
  1,
  0,
  "sequential-13-mass-merge"
];
disc14EqualAnchorRecord = valueWindowRecord[disc14EqualRecord];
disc13EqualAnchorRecord = valueWindowRecord[disc13EqualRecord];
stageCache = KeyDrop[stageCache, "PayloadDigest"];
AssociateTo[
  stageCache,
  "Disc14EqualAnchorRecord" -> disc14EqualAnchorRecord
];
AssociateTo[
  stageCache,
  "Disc13EqualAnchorRecord" -> disc13EqualAnchorRecord
];
AssociateTo[
  stageCache,
  "PayloadDigest" -> digest[stageCache]
];
atomicPut[stageCache, stageCacheFile];
Print["WROTE ", stageCacheFile, " (pseudothreshold checkpoints)"]
];

(* A representative mass sequential discontinuity.
   Keep p^2=1/9, m2=1 and m3=3/2, cross every real Landau point on the same
   rim in both legs, and reverse only the m1^2=0 rim.  This isolates the
   mass monodromy with a one-dimensional piecewise path. *)
reuseMassLoopResult =
  AssociationQ[stageCache] &&
    Lookup[stageCache, "Settings", None] === stageSettings &&
    Lookup[stageCache, "PayloadDigest", None] ===
      digest[KeyDrop[stageCache, "PayloadDigest"]] &&
    validVectorRecordQ[
      Lookup[stageCache, "DiscM1EqualAnchorRecord", None],
      reportedEpsilonOrder + 1
    ];
If[
  reuseMassLoopResult,
  Print["REUSING MASS-LOOP RESULT CACHE"];
  discM1EqualAnchorRecord =
    stageCache["DiscM1EqualAnchorRecord"];
  m1RealRoots = Lookup[
    stageCache,
    "M1RealSingularities",
    {0, 1/36, 25/36, 169/36, 289/36}
  ],

equalFullSystem = DiffExp2`LoadSystem[
  <|"Matrix" -> equalMatrix, "Variable" -> x|>
];
physicalEqualAnchorRecord = seriesRecord[
  -4 Pi^2/eps xxx2EqualAnchorRecord["Value"],
  xxx2EqualAnchorRecord["Window", "Min"] - 1,
  xxx2EqualAnchorRecord["Window", "CompleteMax"] - 1
];
DiffExp2`UpdateConfiguration[
  "DeltaPrescriptions" -> {{x, 1}, {x - 1, 1}, {x - 9, 1}}
];
physicalAtMassLoopPRecord = transportSystem[
  equalFullSystem,
  physicalEqualAnchorRecord,
  anchorX,
  1/9,
  "sequential-mm1-p-anchor"
];

m3Path = <|
  psq -> 1/9,
  m1sq -> 1,
  m2sq -> 1,
  m3sq -> (1 + t/2)^2
|>;
m3Rules = Normal[m3Path];
m3SplitMatrix = Total @ MapThread[
  Map[
    Cancel,
    (#1 /. m3Rules) D[#2, t],
    {2}
  ] &,
  {connectionMatrices, Lookup[m3Path, variables]}
];
m3SplitSystem = DiffExp2`LoadSystem[
  <|"Matrix" -> m3SplitMatrix, "Variable" -> t|>
];
physicalAtM3SplitRecord = transportSystem[
  m3SplitSystem,
  valueWindowRecord[physicalAtMassLoopPRecord],
  tinyMassT,
  1,
  "sequential-mm1-m3-split"
];
stageCache = KeyDrop[stageCache, "PayloadDigest"];
AssociateTo[
  stageCache,
  "PhysicalAtM3SplitRecord" ->
    valueWindowRecord[physicalAtM3SplitRecord]
];
AssociateTo[
  stageCache,
  "PayloadDigest" -> digest[stageCache]
];
atomicPut[stageCache, stageCacheFile];
Print["WROTE ", stageCacheFile, " (mass-loop checkpoint)"];

m1Matrix = Map[
  Cancel,
  connectionMatrices[[2]] /. {
    psq -> 1/9,
    m1sq -> x,
    m2sq -> 1,
    m3sq -> 9/4
  },
  {2}
];
m1System = DiffExp2`LoadSystem[
  <|"Matrix" -> m1Matrix, "Variable" -> x|>
];
m1Denominators = DeleteDuplicates @ DeleteCases[
  Factor[Denominator[Together[#]]] & /@ Flatten[m1Matrix],
  1
];
m1Denominator = Factor @ Apply[PolynomialLCM, m1Denominators];
m1Roots = DeleteDuplicates[
  x /. Solve[m1Denominator == 0, x, Reals]
];
m1RealRoots = Sort @ Select[
  m1Roots,
  PossibleZeroQ[Im[N[#, 80]]] &
];
m1OutgoingPrescriptions =
  ({x - #, -1} & /@ m1RealRoots);
m1ReturningPrescriptions =
  m1OutgoingPrescriptions /. {x, -1} -> {x, 1};
If[
  ! MemberQ[m1RealRoots, 0],
  Print["FAIL m1^2=0 is absent from the mass-loop singularities."];
  Exit[3]
];

DiffExp2`UpdateConfiguration[
  "DeltaPrescriptions" -> m1OutgoingPrescriptions
];
m1OutgoingRecord = transportSystem[
  m1System,
  valueWindowRecord[physicalAtM3SplitRecord],
  1,
  -1/10,
  "sequential-mm1-outgoing"
];
DiffExp2`UpdateConfiguration[
  "DeltaPrescriptions" -> m1ReturningPrescriptions
];
m1ReturningRecord = transportSystem[
  m1System,
  valueWindowRecord[m1OutgoingRecord],
  -1/10,
  1,
  "sequential-mm1-returning"
];
discM1AtSplitRecord = seriesRecord[
  (
    m1ReturningRecord["Value"] -
      physicalAtM3SplitRecord["Value"]
  )/(2 Pi I eps),
  Min[
    m1ReturningRecord["Window", "Min"],
    physicalAtM3SplitRecord["Window", "Min"]
  ] - 1,
  Min[
    m1ReturningRecord["Window", "CompleteMax"],
    physicalAtM3SplitRecord["Window", "CompleteMax"]
  ] - 1
];
discM1AfterMergeRecord = transportEndpointLimitSystem[
  m3SplitSystem,
  discM1AtSplitRecord,
  1,
  0,
  "sequential-mm1-m3-merge"
];
DiffExp2`UpdateConfiguration[
  "DeltaPrescriptions" -> {{x, 1}, {x - 1, 1}, {x - 9, 1}}
];
discM1EqualRecord = transportSystem[
  equalFullSystem,
  valueWindowRecord[discM1AfterMergeRecord],
  1/9,
  anchorX,
  "sequential-mm1-p-return"
];
discM1EqualAnchorRecord = valueWindowRecord[discM1EqualRecord];
stageCache = KeyDrop[stageCache, "PayloadDigest"];
AssociateTo[
  stageCache,
  "DiscM1EqualAnchorRecord" -> discM1EqualAnchorRecord
];
AssociateTo[
  stageCache,
  "M1RealSingularities" -> m1RealRoots
];
AssociateTo[
  stageCache,
  "PayloadDigest" -> digest[stageCache]
];
atomicPut[stageCache, stageCacheFile];
Print["WROTE ", stageCacheFile, " (mass-loop result)"]
];

(* The cache stores a second normalized branch difference.  The thesis used
   one normalization for the complete iterated monodromy, not one per
   monodromy.  Restore that convention without repeating any transport. *)
originalSequentialConvention[record_Association] := <|
  "Value" -> Normal @ Series[
    2 Pi I eps record["Value"],
    {
      eps,
      0,
      record["Window", "CompleteMax"] + 1
    }
  ],
  "Window" -> <|
    "Min" -> record["Window", "Min"] + 1,
    "CompleteMax" -> record["Window", "CompleteMax"] + 1
  |>
|>;
disc14EqualAnchorRecord = originalSequentialConvention[
  disc14EqualAnchorRecord
];
disc13EqualAnchorRecord = originalSequentialConvention[
  disc13EqualAnchorRecord
];
discM1EqualAnchorRecord = originalSequentialConvention[
  discM1EqualAnchorRecord
];

boundaryLog = Global`L;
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

basisColumnOrder = regularBasisData["ColumnOrder"];
basisContourScales = regularBasisData["ContourScales"];

(* The seventh canonical component has a rank-one epsilon^-1 residue at a
   regular point.  Its residue lies in the span of the first six rows of the
   epsilon^0 matrix.  An elementary Laurent row shear removes that residue
   without changing period coordinates.  Unlike multiplying the seventh row
   by epsilon, this keeps the leading matrix nonsingular. *)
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
If[
  Select[
    Range[7],
    Max[
      Join[
        {0},
        Abs @ N[regularMaterialPoleMatrix[[#]], 80]
      ]
    ] > 10^-75 &
  ] =!= {7},
  Print["FAIL unexpected Laurent structure in regular period basis."];
  Exit[4]
];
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
regularPoleResidual = Max[
  Join[
    {0},
    Abs @ N[
      Flatten @ Map[
        Coefficient[#, eps, -1] &,
        regularCanonicalMatrix,
        {2}
      ],
      100
    ]
  ]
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
regularizedLeadingSingularValues = SingularValueList[
  N[First[basisCoefficientMatrices], 100]
];
regularizedLeadingRank = MatrixRank[
  N[First[basisCoefficientMatrices], 100],
  Tolerance -> 10^-80
];
regularizedLeadingConditionNumber =
  First[regularizedLeadingSingularValues]/
    Last[regularizedLeadingSingularValues];
If[
  regularPoleResidual >= 10^-75 ||
    regularizedLeadingRank =!= 7 ||
    regularizedLeadingConditionNumber >= 10^6,
  Print[
    "FAIL regular period Laurent shear: pole=",
    InputForm[regularPoleResidual],
    " rank=", regularizedLeadingRank,
    " condition=", InputForm[regularizedLeadingConditionNumber]
  ];
  Exit[4]
];

maximumCoefficientNorm[expression_] := Max[
  Join[
    {0},
    Abs @ N[Flatten @ {expression}, 80]
  ]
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
    (* The recurrence contains exact physical cancellations.  Restore guard
       digits after each subtraction so Mathematica's significance tracking
       does not discard the trustworthy central digits of the independently
       certified input data. *)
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

regularCoordinates[
    name_String, inputRecord_Association
  ] := Module[
  {
    targetSeries, coefficientRange, targetCoefficients,
    materialOrders, minimumOrder, primarySolve, crossCheckSolve,
    coordinateStability, coordinateCoefficients, coordinateSeries,
    regularReconstruction, residualCoefficients, maximumResidual
  },
  targetSeries = Normal @ Series[
    regularizationMatrix . canonicalBasis[inputRecord["Value"]],
    {eps, 0, coordinateMaximumOrder}
  ];
  coefficientRange = Range[-1, coordinateMaximumOrder];
  targetCoefficients = Association @ Table[
    order -> (Coefficient[targetSeries, eps, order]),
    {order, coefficientRange}
  ];
  materialOrders = Select[
    coefficientRange,
    maximumCoefficientNorm[targetCoefficients[#]] > 10^-120 &
  ];
  If[materialOrders === {},
    Print["FAIL ", name, ": zero regular-anchor target."];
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
  regularReconstruction = Normal @ Series[
    padNumerics[
      regularCanonicalMatrix,
      coordinateSolvePrecision
    ] . primarySolve["Series"] -
      padNumerics[targetSeries, coordinateSolvePrecision],
    {eps, 0, coordinateMaximumOrder}
  ];
  residualCoefficients = Flatten @ Table[
    Coefficient[regularReconstruction, eps, order],
    {order, minimumOrder, coordinateMaximumOrder}
  ];
  maximumResidual = Max[
    Join[{0}, Abs @ N[residualCoefficients, 140]]
  ];
  Print[
    "REGULAR-BASIS ", name,
    " minimum-order=", minimumOrder,
    " residual=", InputForm[maximumResidual],
    " solve-stability=", InputForm[coordinateStability]
  ];
  If[
    maximumResidual >= 10^-100 ||
      coordinateStability >= 10^-120,
    Print[
      "FAIL ", name, ": regular-basis reconstruction by order ",
      InputForm @ Table[
        order -> maximumCoefficientNorm[
          Coefficient[regularReconstruction, eps, order]
        ],
        {order, minimumOrder, coordinateMaximumOrder}
      ]
    ];
    Exit[4]
  ];
  <|
    "MinimumOrder" -> minimumOrder,
    "CoordinateCoefficients" -> coordinateCoefficients,
    "CoordinateSeries" -> coordinateSeries,
    "TargetCanonicalSeries" -> targetSeries,
    "RegularReconstructionResidual" -> regularReconstruction,
    "MaximumRegularReconstructionResidual" -> maximumResidual,
    "SolvePrecision" -> coordinateSolvePrecision,
    "CrossCheckPrecision" -> coordinateCrossCheckPrecision,
    "SolveStability" -> coordinateStability,
    "ReportedDigits" -> coordinateReportedDigits
  |>
];

(* Convert the regular-anchor coordinates with the independently known
   Frobenius columns.  This is algebraically the same transport to p^2=0,
   but avoids numerically inverting a singular endpoint connection. *)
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
endpointPeriodPrecision = requireMaterialPrecision[
  "endpoint-period-basis",
  Table[
    Coefficient[endpointCanonicalMatrix, eps, order],
    {order, 0, basisMaximumOrder}
  ]
];

disc14Coordinates = regularCoordinates[
  "Disc_psq_14",
  disc14EqualAnchorRecord
];
disc13Coordinates = regularCoordinates[
  "Disc_psq_13",
  disc13EqualAnchorRecord
];
discM1Coordinates = regularCoordinates[
  "Disc_psq_mm1",
  discM1EqualAnchorRecord
];
endpointCanonicalFromCoordinates[coordinates_] := padNumerics[
  Normal @ Series[
    padNumerics[
      endpointCanonicalMatrix,
      coordinateSolvePrecision
    ] . padNumerics[coordinates, coordinateSolvePrecision],
    {eps, 0, reportedEpsilonOrder}
  ],
  coordinateReportedDigits
];
disc14Canonical = endpointCanonicalFromCoordinates[
  disc14Coordinates["CoordinateSeries"]
];
disc13Canonical = endpointCanonicalFromCoordinates[
  disc13Coordinates["CoordinateSeries"]
];
discM1Canonical = endpointCanonicalFromCoordinates[
  discM1Coordinates["CoordinateSeries"]
];
disc14Coefficients = epsilonCoefficients[disc14Canonical];
disc13Coefficients = epsilonCoefficients[disc13Canonical];
discM1Coefficients = epsilonCoefficients[discM1Canonical];
sequentialPrecision = requireMaterialPrecision[
  "sequential-canonical-coefficients",
  {
    disc14Coefficients,
    disc13Coefficients,
    discM1Coefficients
  }
];

achievedSequentialDigits = Floor @ Min[
  sequentialPrecision["MinimumComplexPrecision"],
  sequentialPrecision["MinimumComponentPrecision"]
];
rankTolerance = 10^-Min[50, Max[30, achievedSequentialDigits - 40]];
offE7Tolerance = 10^-Min[50, Max[30, achievedSequentialDigits - 40]];
boundaryLogScalars[expressions_] := Flatten[
  CoefficientList[Expand[#], boundaryLog] & /@
    Flatten @ {expressions}
];
materialNorm[expressions_] := Max[
  Join[
    {0},
    Abs @ N[boundaryLogScalars[expressions], 80]
  ]
];
firstMaterialOrder[table_] := First @ Select[
  Range[0, reportedEpsilonOrder],
  materialNorm[table[[# + 1]]] > 10^-75 &
];
leadingOrders = <|
  "Disc_psq_14" -> firstMaterialOrder[disc14Coefficients],
  "Disc_psq_13" -> firstMaterialOrder[disc13Coefficients],
  "Disc_psq_mm1" -> firstMaterialOrder[discM1Coefficients]
|>;
leadingVectors = <|
  "Disc_psq_14" ->
    disc14Coefficients[[leadingOrders["Disc_psq_14"] + 1]],
  "Disc_psq_13" ->
    disc13Coefficients[[leadingOrders["Disc_psq_13"] + 1]],
  "Disc_psq_mm1" ->
    discM1Coefficients[[leadingOrders["Disc_psq_mm1"] + 1]]
|>;
leadingVectors = Map[
  Map[If[materialNorm[#] < 10^-75, 0, #] &, #] &,
  leadingVectors
];
leadingMatrix = Transpose[
  Lookup[
    leadingVectors,
    {"Disc_psq_14", "Disc_psq_13", "Disc_psq_mm1"}
  ]
];
leadingSingularValues = SingularValueList[
  N[leadingMatrix, Min[80, achievedSequentialDigits]]
];
leadingRank = MatrixRank[
  N[leadingMatrix, Min[80, achievedSequentialDigits]],
  Tolerance -> rankTolerance
];
offE7LeadingNorm = Max[
  Abs @ N[
    leadingMatrix[[1 ;; 6]],
    Min[80, achievedSequentialDigits]
  ]
];
expectedLeadingOrders = <|
  "Disc_psq_14" -> 0,
  "Disc_psq_13" -> 0,
  "Disc_psq_mm1" -> 1
|>;
expectedLeadingVectors = <|
  "Disc_psq_14" -> -2 I UnitVector[7, 7],
  "Disc_psq_13" -> -2 I UnitVector[7, 7],
  "Disc_psq_mm1" ->
    Pi {0, 0, 0, 6, 36 I, -12 I, 3}
|>;
leadingVectorResidual = Max[
  MapThread[
    materialNorm[#1 - #2] &,
    {
      Lookup[leadingVectors, Keys[expectedLeadingVectors]],
      Values[expectedLeadingVectors]
    }
  ]
];
If[
  leadingOrders =!= expectedLeadingOrders ||
    leadingRank =!= 2 ||
    leadingVectorResidual >= 10^-90,
  Print[
    "FAIL sequential leading diagnostics: orders=",
    InputForm[leadingOrders],
    " rank=", leadingRank,
    " residual=", InputForm[leadingVectorResidual]
  ];
  Exit[4]
];

summary = <|
  "Schema" -> "sunrise-sequential-discontinuity/v3",
  "KernelVersion" -> $Version,
  "DiffExp2Commit" -> diffExpCommit,
  "ScriptHash" -> scriptHash,
  "DEHash" -> deHash,
  "PeriodHash" -> periodHash,
  "PathScriptHash" -> pathScriptHash,
  "AnchorFileHash" -> anchorFileHash,
  "AnchorProvenanceDigest" -> anchorData["ProvenanceDigest"],
  "RegularBasisHash" -> regularBasisHash,
  "MaximalFourHash" -> maximalFourHash,
  "Provenance" -> stageSettings,
  "ProvenanceDigest" -> stageKey,
  "WorkingPrecision" -> workingPrecision,
  "TransportEpsilonOrder" -> transportEpsilonOrder,
  "ReportedEpsilonOrder" -> reportedEpsilonOrder,
  "ExpansionOrder" -> expansionOrder,
  "DeltaExponent" -> deltaExponent,
  "RequiredMaterialDigits" -> requiredMaterialDigits,
  "EqualAnchorPrecision" -> equalAnchorPrecision,
  "EndpointMethod" ->
    "full-rank regular-anchor period decomposition at p^2=1/10",
  "RegularBasisLaurentShear" -> <|
    "PoleOrder" -> -1,
    "PoleRow" -> 7,
    "Coefficients" -> regularizationCoefficients,
    "PoleResidual" -> regularPoleResidual,
    "CoordinateMaximumOrder" -> coordinateMaximumOrder,
    "MatrixMaximumOrder" -> basisMaximumOrder,
    "LeadingRank" -> regularizedLeadingRank,
    "LeadingConditionNumber" -> regularizedLeadingConditionNumber
  |>,
  "EndpointPeriodPrecision" -> endpointPeriodPrecision,
  "SequentialCoefficientPrecision" -> sequentialPrecision,
  "AchievedSequentialDigits" -> achievedSequentialDigits,
  "RankTolerance" -> rankTolerance,
  "OffE7Tolerance" -> offE7Tolerance,
  "TargetPoint" -> targetPoint,
  "Thresholds" -> thresholds,
  "FirstDiscontinuity" -> "-4 (Pi^2/eps) XXX2",
  "SequentialNormalization" ->
    "(M_b-I) DiscHat_p = (M_b-I)(M_p-I) F/(2 Pi I eps)",
  "SequentialColumns" -> <|
    "Disc_psq_14" -> <|
      "SelectedThreshold" -> 121/100,
      "EqualAnchorRecord" -> disc14EqualAnchorRecord,
      "RegularBasisCoordinates" -> disc14Coordinates,
      "CanonicalBoundaryExpression" -> disc14Canonical,
      "Coefficients" -> disc14Coefficients
    |>,
    "Disc_psq_13" -> <|
      "SelectedThreshold" -> 81/100,
      "EqualAnchorRecord" -> disc13EqualAnchorRecord,
      "RegularBasisCoordinates" -> disc13Coordinates,
      "CanonicalBoundaryExpression" -> disc13Canonical,
      "Coefficients" -> disc13Coefficients
    |>,
    "Disc_psq_mm1" -> <|
      "SelectedDivisor" -> m1sq,
      "MassLoopPoint" -> <|
        psq -> 1/9, m1sq -> 1, m2sq -> 1, m3sq -> 9/4
      |>,
      "M1RealSingularities" -> m1RealRoots,
      "EqualAnchorRecord" -> discM1EqualAnchorRecord,
      "RegularBasisCoordinates" -> discM1Coordinates,
      "CanonicalBoundaryExpression" -> discM1Canonical,
      "Coefficients" -> discM1Coefficients
    |>
  |>,
  "LeadingMatrix" -> leadingMatrix,
  "LeadingOrders" -> leadingOrders,
  "LeadingVectors" -> leadingVectors,
  "ExpectedLeadingVectors" -> expectedLeadingVectors,
  "LeadingVectorResidual" -> leadingVectorResidual,
  "LeadingSingularValues" -> leadingSingularValues,
  "LeadingRank" -> leadingRank,
  "OffE7LeadingNorm" -> offE7LeadingNorm
|>;

AssociateTo[
  summary,
  "PayloadDigest" -> digest[KeyDrop[summary, "PayloadDigest"]]
];
atomicPut[summary, outputFile];
Print["LEADING RANK = ", leadingRank];
Print["OFF-e7 LEADING NORM = ", InputForm[offE7LeadingNorm]];
Print["WROTE ", outputFile];
Print[
  "PASS sequential high-precision transport and regular-basis endpoint"
];

Exit[0];
