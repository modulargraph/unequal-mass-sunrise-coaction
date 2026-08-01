#!/usr/bin/env wolframscript

(* Reconstruct the unequal-mass sunrise differential equations directly
   from IBP identities.  FIRE supplies exact reductions; the output is then
   consumed by DiffExp2. *)

ClearAll["Global`*"];

scriptDirectory = DirectoryName[ExpandFileName[$InputFileName]];
projectRoot = ParentDirectory[scriptDirectory];
diffExpRoot = FileNameJoin[{projectRoot, "vendor", "diffexp_refactored"}];
fireCandidates = DeleteCases[
  {
    Environment["FIRE7_ROOT"],
    FileNameJoin[{
      diffExpRoot, "Dependencies", "fire", "FIRE7", "FIRE7"
    }],
    FileNameJoin[{
      projectRoot, "vendor", "diffexp_refactored",
      "Dependencies", "fire", "FIRE7", "FIRE7"
    }]
  },
  $Failed | ""
];
fireRoot = SelectFirst[fireCandidates, DirectoryQ, Missing["NotFound"]];
If[MissingQ[fireRoot],
  Print[
    "FIRE 7 not found. Set FIRE7_ROOT or install it under a DiffExp2 ",
    "Dependencies/fire/FIRE7/FIRE7 directory."
  ];
  Exit[2]
];
outputDirectory = FileNameJoin[{
  ParentDirectory[scriptDirectory], "output", "fire", "unequal_sunrise"
}];
If[!DirectoryQ[outputDirectory],
  CreateDirectory[outputDirectory, CreateIntermediateDirectories -> True]];

Quiet[
  Get[FileNameJoin[{diffExpRoot, "FeynmanTrick.m"}]],
  {General::shdw, Symbol::shdw}
];

FeynmanTrick`SetFTOption["FIREBackend", "Classical"];
FeynmanTrick`SetFTOption["FIREPath", fireRoot];
FeynmanTrick`SetFTOption["Threads", 4];
FeynmanTrick`SetFTOption["FThreads", 4];
FeynmanTrick`SetFTOption["FIRETimeoutSeconds", 1200];
FeynmanTrick`SetFTOption["Verbosity", 1];

If[FeynmanTrick`FIREInterface`ClearFIREState[] === $Failed, Exit[2]];

topology = FeynmanTrick`FIREInterface`DefineTopology[
  "unequal_sunrise_de",
  {l1, l2},
  {p},
  {
    m1sq - l1^2,
    m2sq - l2^2,
    m3sq - (p - l1 - l2)^2
  },
  {p^2 -> psq}
];

prepared = FeynmanTrick`FIREInterface`SetupFIRE[topology, outputDirectory];
If[!AssociationQ[prepared], Exit[3]];
prepared = FeynmanTrick`FIREInterface`FindBasis[prepared];
If[!AssociationQ[prepared], Exit[4]];

Print["Masters: ", InputForm[prepared["Masters"]]];
Print["Propagators: ", InputForm[prepared["Propagators"]]];
Print["Numerator positions: ", InputForm[prepared["NumeratorPositions"]]];

massVariables = {m1sq, m2sq, m3sq};
massMatrices = AssociationThread[
  massVariables,
  (FeynmanTrick`FIREInterface`ComputeDiffMatrix[
      prepared, #
    ] & /@ massVariables)
];
If[AnyTrue[Values[massMatrices], # === $Failed &], Exit[5]];

(* Construct p^2 d/dp^2 as p.d/dp / 2.  The ordinary polynomial symbols
   used by FIRE encode scalar products, so this contraction differentiates
   both p^2 and p.l_i terms. *)
props = Expand[#] /. prepared["Replacements"] & /@
  prepared["Propagators"];
pDerivatives = Expand[
  (p D[#, p]/(2 psq)) /. p^2 -> psq
] & /@ prepared["Propagators"];
pDerivatives = Expand[# /. prepared["Replacements"]] & /@ pDerivatives;

loopMonomials = DeleteDuplicates[
  Join @@ (Keys[CoefficientRules[#, prepared["LoopMomenta"]]] & /@
    Join[props, pDerivatives])
];
loopMonomials = DeleteCases[
  loopMonomials, ConstantArray[0, Length[prepared["LoopMomenta"]]]
];

coefficientOf[expr_, monomial_] := Replace[
  SelectFirst[
    CoefficientRules[expr, prepared["LoopMomenta"]],
    First[#] === monomial &,
    Missing["NotFound"]
  ],
  {
    Rule[_, value_] :> value,
    _Missing -> 0
  }
];

propagatorMatrix = Table[
  coefficientOf[props[[j]], loopMonomials[[i]]],
  {i, Length[loopMonomials]},
  {j, Length[props]}
];

pCoefficientMatrix = Table[0, {Length[props]}, {Length[props]}];
pConstantVector = Table[0, {Length[props]}];
zeroMonomial = ConstantArray[0, Length[prepared["LoopMomenta"]]];

Do[
  derivativeVector =
    coefficientOf[pDerivatives[[k]], #] & /@ loopMonomials;
  solution = LinearSolve[propagatorMatrix, derivativeVector];
  pCoefficientMatrix[[k]] = Simplify /@ solution;
  pConstantVector[[k]] = Simplify[
    coefficientOf[pDerivatives[[k]], zeroMonomial] -
      solution . (coefficientOf[#, zeroMonomial] & /@ props)
  ],
  {k, Length[props]}
];

pMatrix = FeynmanTrick`FIREInterface`ComputeDiffMatrix[
  prepared,
  psq,
  {pCoefficientMatrix, pConstantVector}
];
If[pMatrix === $Failed, Exit[6]];

result = <|
  "Basis" -> prepared["Masters"],
  "Propagators" -> prepared["Propagators"],
  "NumeratorPositions" -> prepared["NumeratorPositions"],
  "Variables" -> {psq, m1sq, m2sq, m3sq},
  "Matrices" -> Join[<|psq -> pMatrix|>, massMatrices]
|>;

Put[result, FileNameJoin[{outputDirectory, "unequal_sunrise_de.wl"}]];
Print["Wrote ", FileNameJoin[{outputDirectory, "unequal_sunrise_de.wl"}]];
Exit[0];
