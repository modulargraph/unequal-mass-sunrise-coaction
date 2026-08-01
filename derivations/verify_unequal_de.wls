#!/usr/bin/env wolframscript

ClearAll["Global`*"];

scriptDirectory = DirectoryName[ExpandFileName[$InputFileName]];
dataFile = FileNameJoin[{
  ParentDirectory[scriptDirectory],
  "output",
  "fire",
  "unequal_sunrise",
  "unequal_sunrise_de.wl"
}];

If[!FileExistsQ[dataFile],
  Print["Missing differential-equation data: ", dataFile];
  Exit[2]
];

data = Get[dataFile];
$assertionFailures = 0;
assert[label_String, condition_] := Module[{ok = TrueQ[condition]},
  Print[If[ok, "PASS ", "FAIL "], label];
  If[!ok, $assertionFailures++]
];

expectedBasis = {
  {0, 1, 1, 0, 0},
  {1, 0, 1, 0, 0},
  {1, 1, 0, 0, 0},
  {1, 1, 1, 0, 0},
  {1, 1, 2, 0, 0},
  {1, 2, 1, 0, 0},
  {2, 1, 1, 0, 0}
};
assert["FIRE basis is the seven-master sunrise basis",
  data["Basis"] === expectedBasis];

matrices = data["Matrices"];
aP = matrices[psq];
a1 = matrices[m1sq];
a2 = matrices[m2sq];
a3 = matrices[m3sq];
assert["four differential matrices are 7x7",
  And @@ (Dimensions[#] === {7, 7} & /@ {aP, a1, a2, a3})];

(* The first three masters are the three irreducible double-tadpole
   sectors, while the last four belong to the sunrise top sector.  The
   lower sectors are closed under differentiation, so the connection is
   block lower triangular in this ordering. *)
assert[
  "all four connections preserve the 3+4 sector filtration",
  And @@ (
    Together[#1[[1 ;; 3, 4 ;; 7]]] === ConstantArray[0, {3, 4}] & /@
      {aP, a1, a2, a3}
  )
];

(* Homogeneity under simultaneous scaling of all squared invariants. *)
scalingWeights = d - Total[Take[#, 3]] & /@ expectedBasis;
scalingMatrix = Map[Together,
  psq aP + m1sq a1 + m2sq a2 + m3sq a3,
  {2}
];
assert["differential equations obey the exact scaling identity",
  scalingMatrix === DiagonalMatrix[scalingWeights]];

(* The undotted p^2 derivative is simple before any equal-mass limit. *)
expectedUndottedRow = {
  0, 0, 0, (d - 3)/psq, m3sq/psq, m2sq/psq, m1sq/psq
};
assert["undotted p^2 derivative",
  Together[aP[[4]] - expectedUndottedRow] === ConstantArray[0, 7]];

(* Restrict to the equal-mass subspace and compare the known three-master
   pre-canonical equation.  Columns 1..3 become one tadpole and columns
   5..7 become one dotted integral. *)
equalRules = {
  m1sq -> 1, m2sq -> 1, m3sq -> 1,
  psq -> x, d -> 2 - 2 eps
};
equalRow211 = Together /@ (aP[[7]] /. equalRules);
coefficientT = Total[equalRow211[[1 ;; 3]]];
coefficientS = equalRow211[[4]];
coefficientQ = Total[equalRow211[[5 ;; 7]]];
denominator = (x - 9) (x - 1) x;
expectedQ =
  -(x - 3) (x + 3)/denominator -
    eps (x^2 + 10 x - 27)/denominator;
expectedS =
  (1 + 2 eps) (1 + 3 eps) (x - 3)/denominator;
expectedT = -2 eps^2/((x - 9) (x - 1));
assert["equal-mass S211 coefficient",
  Together[coefficientQ - expectedQ] === 0];
assert["equal-mass S111 coefficient",
  Together[coefficientS - expectedS] === 0];
assert["equal-mass tadpole coefficient",
  Together[coefficientT - expectedT] === 0];

(* Flatness at several exact generic points.  Derivatives are taken before
   substituting the point, so this probes the full rational connection rather
   than only matrix commutators. *)
variables = {psq, m1sq, m2sq, m3sq};
connection = {aP, a1, a2, a3};
points = {
  {psq -> -1/2, m1sq -> 1, m2sq -> 2, m3sq -> 3, d -> 3/2},
  {psq -> -2/3, m1sq -> 4/3, m2sq -> 5/2, m3sq -> 7/3,
    d -> 7/4}
};

Do[
  curvature = Map[Together,
    D[connection[[i]], variables[[j]]] -
      D[connection[[j]], variables[[i]]] +
      connection[[i]] . connection[[j]] -
      connection[[j]] . connection[[i]],
    {2}
  ];
  Do[
    assert[
      "flatness (" <> ToString[variables[[i]], InputForm] <> "," <>
        ToString[variables[[j]], InputForm] <> "), point " <>
        ToString[k],
      Together[curvature /. points[[k]]] === ConstantArray[0, {7, 7}]
    ],
    {k, Length[points]}
  ],
  {i, Length[variables]},
  {j, i + 1, Length[variables]}
];

Print["Assertions failed: ", $assertionFailures];
If[$assertionFailures == 0, Exit[0], Exit[1]];
