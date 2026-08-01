#!/usr/bin/env wolframscript

(* Validate the committed computational artifacts without rerunning DiffExp2. *)

ClearAll["Global`*"];

scriptDirectory = DirectoryName[ExpandFileName[$InputFileName]];
repositoryDirectory = ParentDirectory[scriptDirectory];
expectedDiffExp2Commit =
  "32695898754538977d397b4aceb50aa52691f8ed";

artifactPaths = <|
  "Boundary" -> {"output", "boundaries", "maximal_four_boundary.wl"},
  "EqualPeriods" -> {"output", "transport", "equal_mass_period_data.wl"},
  "MaximalFour" -> {"output", "transport", "maximal_four_transport.wl"},
  "DirectLoop" -> {"output", "transport", "path_discontinuity_transport.wl"},
  "DirectReturn" -> {"output", "transport", "path_discontinuity_return_refinement.wl"},
  "RegularBasis" -> {"output", "transport", "equal_mass_regular_period_basis.wl"},
  "SequentialLoops" -> {"output", "transport", "sequential_discontinuity_transport.wl"},
  "PSLQ" -> {"output", "verification", "period_constants_pslq.wl"},
  "Coaction" -> {"output", "verification", "period_coaction_epsilon4.wl"},
  "CutRelations" -> {"output", "verification", "discontinuity_cut_relations.wl"},
  "OneLoop" -> {"output", "verification", "one_loop_comparison.wl"},
  "OneLoopPrecision" -> {"output", "verification", "one_loop_precision_audit.wl"},
  "OneLoopDeformation" -> {"output", "verification", "one_loop_deformation.wl"},
  "SectorwiseDeformation" -> {"output", "verification", "sectorwise_deformation.wl"},
  "PolylogSunset" -> {"output", "verification", "polylog_sunset_comparison.wl"},
  "TransportedQuotient" -> {"output", "verification", "transported_discontinuity_quotient.wl"}
|>;

artifactFiles = Map[
  FileNameJoin[Prepend[#, repositoryDirectory]] &,
  artifactPaths
];

assertions = {};
assert[name_String, condition_] := Module[{passed = TrueQ[condition]},
  AppendTo[assertions, <|"Name" -> name, "Passed" -> passed|>];
  Print[If[passed, "PASS ", "FAIL "], name];
  If[!passed, Exit[3]]
];

assert[
  "all required artifacts are present",
  AllTrue[Values[artifactFiles], FileExistsQ]
];

artifacts = Map[
  Quiet @ Check[Get[#], $Failed] &,
  artifactFiles
];
assert[
  "all artifacts are readable Wolfram associations",
  AllTrue[Values[artifacts], AssociationQ]
];

boundary = artifacts["Boundary"];
equalPeriods = artifacts["EqualPeriods"];
maximalFour = artifacts["MaximalFour"];
directLoop = artifacts["DirectLoop"];
directReturn = artifacts["DirectReturn"];
regularBasis = artifacts["RegularBasis"];
sequentialLoops = artifacts["SequentialLoops"];
pslq = artifacts["PSLQ"];
coaction = artifacts["Coaction"];
sectorwise = artifacts["SectorwiseDeformation"];
polylogSunset = artifacts["PolylogSunset"];

assert[
  "maximal-four boundary is independently stable beyond 300 digits",
  boundary["BoundaryEpsilonOrder"] >= 5 &&
    boundary["IndependentConvergence", "CertifiedDecimalDigits"] > 300
];
assert[
  "equal-mass period matrix reaches epsilon^4 with about 100 digits",
  equalPeriods["ReportedEpsilonOrder"] >= 4 &&
    equalPeriods["MinimumMaterialCoefficientPrecision"] > 99 &&
    equalPeriods["LeadingMatrixMaxError"] < 10^-80
];
assert[
  "the transported XXX4 column meets the stated precision",
  maximalFour["ReportedEpsilonOrder"] >= 4 &&
    maximalFour["DiffExp2Commit"] === expectedDiffExp2Commit &&
    maximalFour["BoundaryCertifiedDigits"] > 300 &&
    maximalFour["MinimumNonzeroCoefficientPrecision"] > 120 &&
    maximalFour["MaxError"] < 10^-100
];
assert[
  "direct physical loop has the Cutkosky leading value",
  directLoop["ReportedEpsilonOrder"] >= 4 &&
    directLoop["DiffExp2Commit"] === expectedDiffExp2Commit &&
    directLoop["MaximumLeadingPhysicalResidual"] < 10^-100
];
assert[
  "opposite-rim return is certified beyond 100 digits",
  directReturn["ReportedEpsilonOrder"] >= 4 &&
    directReturn["DiffExp2Commit"] === expectedDiffExp2Commit &&
    directReturn["RequiredCancellationDigits"] >= 100 &&
    directReturn["MaximumLeadingPhysicalResidual"] < 10^-100
];
assert[
  "regular period basis has full rank",
  regularBasis["LeadingRank"] === 7 &&
    regularBasis["Provenance", "DiffExpCommit"] === expectedDiffExp2Commit &&
    regularBasis["LeadingDeterminant"] =!= 0
];
assert[
  "sequential transports reach epsilon^4 with 100 useful digits",
  sequentialLoops["ReportedEpsilonOrder"] >= 4 &&
    sequentialLoops["DiffExp2Commit"] === expectedDiffExp2Commit &&
    sequentialLoops["AchievedSequentialDigits"] >= 100 &&
    sequentialLoops["SequentialCoefficientPrecision", "MinimumComponentPrecision"] > 100
];
assert[
  "all PSLQ reconstructions succeeded with at least 67 certified digits",
  pslq["ReportedEpsilonOrder"] >= 4 &&
    pslq["PSLQFailures"] === {} &&
    pslq["MinimumCertifiedDigits"] >= 67 &&
    pslq["ReconstructionMaxCoefficientError"] < 10^-75
];
assert[
  "coaction duality and contour relations hold through epsilon^4",
  coaction["ReportedEpsilonOrder"] >= 4 &&
    coaction["DualityMaxCoefficientNorm"] < 10^-75 &&
    coaction["ContourRelationMaxCoefficientNorm"] < 10^-75
];
assert[
  "sectorwise artifact is explicitly based on an epsilon^4 source",
  sectorwise["ReportedEpsilonOrder"] === 4 &&
    sectorwise["SourceReportedEpsilonOrder"] >= 4
];
assert[
  "sectorwise saturation premises are archived exactly",
  sectorwise["UnsaturatedSectorMaximalLeadingRank"] === 4 &&
    Flatten[sectorwise["SaturationNumeratorLeadingResidual"]] ===
      ConstantArray[0, 21]
];
assert[
  "generic-epsilon two-mass formula audit is archived",
  Length[polylogSunset[
    "TwoMass", "GenericEpsilonPrintedMinusCorrected"
  ]] === 6
];

allRecordedAssertionsPass[data_Association] := Module[{records},
  records = Lookup[data, "Assertions", Missing["NotFound"]];
  ListQ[records] && records =!= {} && AllTrue[
    records,
    AssociationQ[#] && TrueQ[Lookup[#, "Passed", False]] &
  ]
];

Scan[
  Function[name,
    assert[
      "recorded assertions pass: " <> name,
      allRecordedAssertionsPass[artifacts[name]]
    ]
  ],
  {"CutRelations", "OneLoop", "OneLoopPrecision", "OneLoopDeformation",
    "SectorwiseDeformation", "PolylogSunset", "TransportedQuotient"}
];

Print["PASS archived computational record"];
Exit[0];
