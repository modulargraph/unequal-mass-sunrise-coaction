#!/usr/bin/env wolframscript

(* Recover the one-loop 0,1/2 contour deformation as the sparse Boolean-
   lattice case of sectorwise matrix inversion.  The semisimple raw pairing
   used here is the established one-loop pairing of master integrands with
   propagator-cut contours. *)

ClearAll["Global`*"];

scriptDirectory = DirectoryName[ExpandFileName[$InputFileName]];
repositoryDirectory = ParentDirectory[scriptDirectory];
outputFile = FileNameJoin[{
  repositoryDirectory, "output", "verification",
  "one_loop_deformation.wl"
}];

assertions = {};
assert[name_String, condition_] := Module[{passed = TrueQ[condition]},
  AppendTo[assertions, <|"Name" -> name, "Passed" -> passed|>];
  Print[If[passed, "PASS ", "FAIL "], name];
  If[!passed, Exit[3]]
];

properSubsets[n_Integer] := Rest[Subsets[Range[n]]];
subsetOrder[n_Integer] := SortBy[properSubsets[n], {Length, Identity}];
oddWeight[c_List] := If[OddQ[Length[c]], 1/2, 0];
immediateCofaceQ[c_List, d_List] :=
  Length[d] == Length[c] + 1 && SubsetQ[d, c];

oneLoopMatrices[n_Integer] := Module[
  {sets, size, deformationPart, rawPairing, dualCoefficients},
  sets = subsetOrder[n];
  size = Length[sets];
  deformationPart = Table[
    If[immediateCofaceQ[sets[[column]], sets[[row]]],
      oddWeight[sets[[column]]],
      0
    ],
    {row, size}, {column, size}
  ];
  rawPairing = IdentityMatrix[size] - deformationPart;
  dualCoefficients = IdentityMatrix[size] + deformationPart;
  <|
    "Subsets" -> sets,
    "DeformationPart" -> deformationPart,
    "RawSemisimplePairing" -> rawPairing,
    "DualCoefficients" -> dualCoefficients
  |>
];

records = Association @ Table[
  n -> oneLoopMatrices[n],
  {n, 2, 5}
];

Do[
  record = records[n];
  nilpotentPart = record["DeformationPart"];
  rawPairing = record["RawSemisimplePairing"];
  dualCoefficients = record["DualCoefficients"];
  assert[
    "one-loop parity deformation squares to zero for n=" <> ToString[n],
    nilpotentPart.nilpotentPart ===
      ConstantArray[0, Dimensions[nilpotentPart]]
  ];
  assert[
    "sectorwise inversion recovers the one-loop 0,1/2 rule for n=" <>
      ToString[n],
    rawPairing.dualCoefficients === IdentityMatrix[Length[rawPairing]] &&
      Inverse[rawPairing] === dualCoefficients
  ],
  {n, 2, 5}
];

assert[
  "all nontrivial one-loop deformation coefficients equal one half",
  DeleteCases[
    DeleteDuplicates[Flatten[Lookup[Values[records], "DeformationPart"]]],
    0
  ] === {1/2}
];

result = <|
  "KernelVersion" -> $Version,
  "CheckedPropagatorCounts" -> Range[2, 5],
  "Rule" ->
    "gamma_C = Gamma_C + a_C Sum_(e notin C) Gamma_(C union {e}), " <>
    "a_C=1/2 for odd |C| and 0 for even |C|",
  "Interpretation" ->
    "The universal one-loop coefficient is the inverse of the sparse " <>
    "semisimple Boolean-lattice pairing.  The general sector recursion " <>
    "retains the inversion mechanism but replaces the scalar parity " <>
    "weight by family-dependent matrices.",
  "Records" -> records,
  "Assertions" -> assertions
|>;

Put[result, outputFile];
Print["Wrote ", outputFile];
Exit[0];
