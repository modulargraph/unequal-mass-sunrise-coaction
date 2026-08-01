#!/usr/bin/env wolframscript

(* Certify the opposite-rim return of the direct p^2 lollipop.

   The full anchor/outgoing/return chain uses a large-momentum seed whose
   first-omitted-power proxy is below 10^-120.  When that path passes the
   105-digit cancellation gate, this script records the certification
   directly.  Otherwise it repeats only the return at higher expansion
   order. *)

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
pathFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "path_discontinuity_transport.wl"
}];
stageCacheFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "path_discontinuity_stage_cache_v2.wl"
}];
outputFile = FileNameJoin[{
  paperDirectory, "output", "transport",
  "path_discontinuity_return_refinement.wl"
}];

Scan[
  If[! FileExistsQ[#],
    Print["Missing required input: ", #];
    Exit[2]
  ] &,
  {deFile, pathFile, stageCacheFile}
];

Get[FileNameJoin[{diffExpDirectory, "DiffExp2.m"}]];
deData = Quiet @ Check[Get[deFile], $Failed];
pathData = Quiet @ Check[Get[pathFile], $Failed];
stageCache = Quiet @ Check[Get[stageCacheFile], $Failed];
If[
  ! AssociationQ[deData] ||
    ! AssociationQ[pathData] ||
    ! AssociationQ[stageCache],
  Print["A required input artifact is malformed."];
  Exit[2]
];

diffExpCommit = StringTrim @ RunProcess[
  {"git", "-C", diffExpDirectory, "rev-parse", "HEAD"}
]["StandardOutput"];
deHash = FileHash[deFile, "SHA256"];
pathHash = FileHash[pathFile, "SHA256"];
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
  Lookup[pathData, "Schema", None] =!=
      "sunrise-path-discontinuity/v2" ||
    Lookup[pathData, "DiffExp2Commit", None] =!= diffExpCommit ||
    Lookup[pathData, "DEHash", None] =!= deHash ||
    Lookup[pathData, "WorkingPrecision", 0] < 400 ||
    Lookup[pathData, "TransportEpsilonOrder", -Infinity] < 8,
  Print["The direct-path artifact does not meet the required settings."];
  Exit[2]
];

stageKey = pathData["ProvenanceDigest"];
stageEntry = Lookup[stageCache, stageKey, Missing["NotFound"]];
If[
  ! AssociationQ[stageEntry] ||
    Lookup[stageEntry, "PayloadDigest", None] =!=
      digest[KeyDrop[stageEntry, "PayloadDigest"]] ||
    ! AssociationQ[Lookup[stageEntry, "OutgoingValues", None]],
  Print["The direct-path stage cache failed its integrity check."];
  Exit[2]
];
outgoingRecords = Values[stageEntry["OutgoingValues"]];
If[Length[outgoingRecords] =!= 1,
  Print["Expected exactly one cached physical outgoing leg, found ",
    Length[outgoingRecords], "."];
  Exit[2]
];
outgoingRecord = First[outgoingRecords];
If[
  ! AssociationQ[outgoingRecord] ||
    ! ListQ[Lookup[outgoingRecord, "Value", None]] ||
    Length[outgoingRecord["Value"]] =!= 7,
  Print["The cached outgoing record is malformed."];
  Exit[2]
];

requiredCancellationDigits = 105;
baselineCertifiedQ =
  Lookup[pathData, "MaximumLeadingPhysicalResidual", Infinity] <
      10^-requiredCancellationDigits &&
    Lookup[
      Lookup[pathData, "PathCoefficientPrecision", <||>],
      "MinimumComplexPrecision",
      0
    ] >= 110 &&
    Lookup[
      Lookup[pathData, "PathCoefficientPrecision", <||>],
      "MinimumComponentPrecision",
      0
    ] >= requiredCancellationDigits &&
    Lookup[pathData, "LargeX", 0] >= 10000 &&
    Lookup[pathData, "UncutFirstOmittedPower", Infinity] < 10^-120;
If[
  baselineCertifiedQ,
  baselineReturnRecord = Last[pathData["LoopRecords"]];
  summary = <|
    "Schema" -> "sunrise-path-return-refinement/v1",
    "Mode" -> "CertifiedCorrectedFullPath",
    "KernelVersion" -> $Version,
    "ScriptHash" -> FileHash[ExpandFileName[$InputFileName], "SHA256"],
    "DiffExp2Commit" -> diffExpCommit,
    "DEHash" -> deHash,
    "BaselinePathHash" -> pathHash,
    "BaselineStageKey" -> stageKey,
    "OutgoingRecordDigest" -> digest[outgoingRecord],
    "WorkingPrecision" -> pathData["WorkingPrecision"],
    "TransportEpsilonOrder" -> pathData["TransportEpsilonOrder"],
    "BaselineExpansionOrder" -> pathData["ExpansionOrder"],
    "RefinedExpansionOrder" -> pathData["ExpansionOrder"],
    "ReportedEpsilonOrder" -> pathData["ReportedEpsilonOrder"],
    "ComparisonEpsilonOrder" -> pathData["ComparisonEpsilonOrder"],
    "RequiredCancellationDigits" -> requiredCancellationDigits,
    "ReturningPrescriptions" -> pathData["ReturningPrescriptions"],
    "ReturningSeconds" -> baselineReturnRecord["Seconds"],
    "ReturningSegmentCount" -> baselineReturnRecord["SegmentCount"],
    "ReturningWindow" -> baselineReturnRecord["Window"],
    "NormalizedPhysicalDiscontinuityFull" ->
      pathData["NormalizedPhysicalDiscontinuityFull"],
    "ExpectedNormalizedXXX2MultipleFull" ->
      pathData["ExpectedNormalizedXXX2MultipleFull"],
    "LiteralPhysicalResidualFull" ->
      pathData["LiteralPhysicalResidualFull"],
    "LeadingPhysicalOrder" -> pathData["LeadingPhysicalOrder"],
    "LeadingPhysicalResidual" ->
      pathData["LeadingPhysicalResidual"],
    "MaximumLeadingPhysicalResidual" ->
      pathData["MaximumLeadingPhysicalResidual"],
    "PathCoefficientPrecision" ->
      pathData["PathCoefficientPrecision"],
    "LargeX" -> pathData["LargeX"],
    "SpatialOrder" -> pathData["SpatialOrder"],
    "UncutSpatialRatio" -> pathData["UncutSpatialRatio"],
    "UncutFirstOmittedPower" ->
      pathData["UncutFirstOmittedPower"]
  |>;
  AssociateTo[
    summary,
    "PayloadDigest" -> digest[KeyDrop[summary, "PayloadDigest"]]
  ];
  atomicPut[summary, outputFile];
  Print[
    "CERTIFIED corrected full-path leading residual = ",
    InputForm[pathData["MaximumLeadingPhysicalResidual"]]
  ];
  Print["WROTE ", outputFile];
  Exit[0]
];

workingPrecision = pathData["WorkingPrecision"];
transportEpsilonOrder = pathData["TransportEpsilonOrder"];
reportedEpsilonOrder = pathData["ReportedEpsilonOrder"];
comparisonEpsilonOrder = pathData["ComparisonEpsilonOrder"];
refinedExpansionOrder = 300;
{x, eps} = {Global`x, Global`eps};

DiffExp2`LoadConfiguration[
  "RecurrenceBackend" -> "Cpp",
  "WorkingPrecision" -> workingPrecision,
  "ExpansionOrder" -> refinedExpansionOrder,
  "EpsilonOrder" -> transportEpsilonOrder,
  "DivisionOrder" -> 4,
  "UsePade" -> True,
  "Verbosity" -> 0
];

variables = {psq, m1sq, m2sq, m3sq};
connectionMatrices =
  (deData["Matrices"][#] /. d -> 2 - 2 eps) & /@ variables;
unequalPoint = pathData["UnequalPoint"];
pMatrixUnequal = Map[
  Cancel,
  connectionMatrices[[1]] /.
      Normal[KeyDrop[unequalPoint, psq]] /. psq -> x,
  {2}
];
pSystemUnequal = DiffExp2`LoadSystem[
  <|"Matrix" -> pMatrixUnequal, "Variable" -> x|>
];
DiffExp2`UpdateConfiguration[
  "DeltaPrescriptions" -> pathData["ReturningPrescriptions"]
];

boundary = DiffExp2`PrepareBoundary[
  outgoingRecord["Value"],
  "EpsilonOrder" -> outgoingRecord["Window", "CompleteMax"]
];
seconds = AbsoluteTiming[
  returningResult = Catch[
    DiffExp2`TransportEndpoint[
      pSystemUnequal,
      boundary,
      10,
      pathData["EqualAnchor"]
    ],
    "DiffExp2Error"
  ];
][[1]];
If[FailureQ[returningResult],
  Print["FAIL refined physical return: ", InputForm[returningResult]];
  Exit[3]
];
If[TrueQ[returningResult["EndpointIsSingular"]],
  Print["FAIL refined physical return reached a singular endpoint."];
  Exit[3]
];
returningWindow = DiffExp2`EpsilonWindow[returningResult];
If[returningWindow["CompleteMax"] < comparisonEpsilonOrder + 1,
  Print["FAIL refined return epsilon window: ", InputForm[returningWindow]];
  Exit[3]
];
loopValue = DiffExp2`EpsilonExpression[returningResult["Value"], eps];

uncutRecord = pathData["UncutUnequalAnchorRecord"];
xxx2Record = pathData["XXX2UnequalAnchorRecord"];
normalizedDiscontinuityFull = Normal @ Series[
  (loopValue - uncutRecord["Value"])/(2 Pi I eps),
  {eps, 0, comparisonEpsilonOrder}
];
expectedPhysicalDiscontinuityFull = Normal @ Series[
  pathData["ExpectedCutCoefficient"] Pi^2/eps xxx2Record["Value"],
  {eps, 0, comparisonEpsilonOrder}
];
physicalResidualFull = Normal @ Series[
  normalizedDiscontinuityFull - expectedPhysicalDiscontinuityFull,
  {eps, 0, comparisonEpsilonOrder}
];
leadingOrder = pathData["LeadingPhysicalOrder"];
leadingResidual =
  Coefficient[physicalResidualFull, eps, leadingOrder];
maximumLeadingResidual = Max[
  Abs @ N[leadingResidual, workingPrecision - 30]
];
numbers = Cases[
  {
    normalizedDiscontinuityFull,
    expectedPhysicalDiscontinuityFull
  },
  number_?InexactNumberQ /;
    TrueQ[Abs[N[number, 40]] > 10^-80],
  Infinity
];
componentNumbers = Select[
  Flatten[({Re[#], Im[#]} & /@ numbers)],
  ! PossibleZeroQ[#] && TrueQ[Abs[N[#, 40]] > 10^-80] &
];
precisionReport = <|
  "MinimumComplexPrecision" ->
    If[numbers === {}, Infinity, Min[Precision /@ numbers]],
  "MinimumComponentPrecision" ->
    If[
      componentNumbers === {},
      Infinity,
      Min[Precision /@ componentNumbers]
    ]
|>;

Print[
  "REFINED RETURN seconds=", N[seconds, 8],
  " segments=", returningResult["SegmentCount"],
  " window=", InputForm[returningWindow]
];
Print[
  "REFINED LEADING PHYSICAL RESIDUAL MAX = ",
  InputForm[maximumLeadingResidual]
];
Print[
  "REFINED PATH PRECISION = ",
  InputForm[precisionReport]
];
If[
  maximumLeadingResidual >= 10^-requiredCancellationDigits ||
    precisionReport["MinimumComplexPrecision"] < 110 ||
    precisionReport["MinimumComponentPrecision"] < 105,
  Print[
    "FAIL refined return did not certify ",
    requiredCancellationDigits,
    " cancellation digits."
  ];
  Exit[4]
];

summary = <|
  "Schema" -> "sunrise-path-return-refinement/v1",
  "KernelVersion" -> $Version,
  "ScriptHash" -> FileHash[ExpandFileName[$InputFileName], "SHA256"],
  "DiffExp2Commit" -> diffExpCommit,
  "DEHash" -> deHash,
  "BaselinePathHash" -> pathHash,
  "BaselineStageKey" -> stageKey,
  "OutgoingRecordDigest" -> digest[outgoingRecord],
  "WorkingPrecision" -> workingPrecision,
  "TransportEpsilonOrder" -> transportEpsilonOrder,
  "BaselineExpansionOrder" -> pathData["ExpansionOrder"],
  "RefinedExpansionOrder" -> refinedExpansionOrder,
  "ReportedEpsilonOrder" -> reportedEpsilonOrder,
  "ComparisonEpsilonOrder" -> comparisonEpsilonOrder,
  "RequiredCancellationDigits" -> requiredCancellationDigits,
  "ReturningPrescriptions" -> pathData["ReturningPrescriptions"],
  "ReturningSeconds" -> seconds,
  "ReturningSegmentCount" -> returningResult["SegmentCount"],
  "ReturningWindow" -> returningWindow,
  "NormalizedPhysicalDiscontinuityFull" ->
    normalizedDiscontinuityFull,
  "ExpectedNormalizedXXX2MultipleFull" ->
    expectedPhysicalDiscontinuityFull,
  "LiteralPhysicalResidualFull" -> physicalResidualFull,
  "LeadingPhysicalOrder" -> leadingOrder,
  "LeadingPhysicalResidual" -> leadingResidual,
  "MaximumLeadingPhysicalResidual" -> maximumLeadingResidual,
  "PathCoefficientPrecision" -> precisionReport
|>;
AssociateTo[
  summary,
  "PayloadDigest" -> digest[KeyDrop[summary, "PayloadDigest"]]
];
atomicPut[summary, outputFile];
Print["WROTE ", outputFile];
Print["PASS refined direct physical return"];
Exit[0];
