#!/usr/bin/env wolframscript

ClearAll["Global`*"];
$MaxExtraPrecision = 10000;

scriptDirectory = DirectoryName[ExpandFileName[$InputFileName]];
paperDirectory = ParentDirectory[scriptDirectory];
equalData = Get[FileNameJoin[{
  paperDirectory, "output", "transport", "equal_mass_period_data.wl"
}]];
maximalFourData = Get[FileNameJoin[{
  paperDirectory, "output", "transport", "maximal_four_transport.wl"
}]];
outputFile = FileNameJoin[{
  paperDirectory, "output", "verification",
  "period_constants_pslq.wl"
}];

reportedEpsilonOrder = Min[
  equalData["ReportedEpsilonOrder"],
  maximalFourData["ReportedEpsilonOrder"],
  4
];
boundaryLog = equalData["BoundaryLogVariable"];
columnOrder = Append[equalData["ColumnOrder"], "XXX4"];
workingDigits = 130;
acceptanceTolerance = 10^-75;
xxxFourAcceptanceDigits = 100;
zeroTolerance = 10^-70;
coefficientBound = 10^6;
unequalMassRelationInputGuardDigits = 2;
certificationGuardDigits = 8;
unequalMassIntegerRelationDigits = 108;
stabilityOffsets = {4, 2, 0};
equalMassIntegerRelationDigits = 80;
equalMassRelationInputGuardDigits = 8;

periodCoefficients = Table[
  Transpose @ Append[
    equalData["Results"][#]["Coefficients"][[n + 1]] & /@
      equalData["ColumnOrder"],
    maximalFourData["Coefficients"][[n + 1]]
  ],
  {n, 0, reportedEpsilonOrder}
];

zetaSixth = (1 + I Sqrt[3])/(1 - I Sqrt[3]);
equalMassRawWeightBases = <|
  0 -> {1, I},
  1 -> {Log[2], Log[3], Log[5], Log[7], I Pi},
  2 -> {
    Pi^2, PolyLog[2, zetaSixth], Pi Log[3], Log[3]^2
  },
  3 -> {
    Zeta[3], Pi^3, Pi Log[3]^2,
    PolyLog[3, -I Sqrt[3]], PolyLog[3, I Sqrt[3]],
    Pi^2 Log[3], Pi PolyLog[2, zetaSixth], Log[3]^3
  },
  4 -> {
    Pi^4, Pi^3 Log[3], Pi Log[3]^3,
    Pi^2 PolyLog[2, zetaSixth],
    PolyLog[4, -I Sqrt[3]], PolyLog[4, I Sqrt[3]],
    PolyLog[4, zetaSixth], Pi Zeta[3], Pi^2 Log[3]^2,
    Pi PolyLog[3, -I Sqrt[3]],
    Pi PolyLog[3, I Sqrt[3]],
    Log[3]^4, Log[3] Zeta[3]
  }
|>;

(* The unequal-mass XXX4 boundary introduces no new primitive beyond Log[5],
   but it requires a product-closed basis distinct from the equal-mass
   ansatz. *)
xxxFourGenerators = {Pi, Log[3], Log[5]};
homogeneousProducts[generators_List, weight_Integer] :=
  DeleteDuplicates[Times @@@ Tuples[generators, {weight}]];
xxxFourRawWeightBases = <|
  0 -> {1},
  1 -> xxxFourGenerators,
  2 -> homogeneousProducts[xxxFourGenerators, 2],
  3 -> Join[
    homogeneousProducts[xxxFourGenerators, 3],
    {Zeta[3]}
  ],
  4 -> Join[
    homogeneousProducts[xxxFourGenerators, 4],
    Zeta[3] xxxFourGenerators
  ]
|>;
rawWeightBasesByFamily = <|
  "EqualMass" -> equalMassRawWeightBases,
  "UnequalMassXXX4" -> xxxFourRawWeightBases
|>;

(* PSLQ is run separately on real and imaginary parts.  This treats i as an
   algebraic coefficient of weight zero and, unlike a single complex PSLQ
   call, can reconstruct terms such as i Log[3]. *)
realCandidateBasis[raw_List] := DeleteDuplicates @ DeleteCases[
  Flatten[
    Function[constant, {ComplexExpand[Re[constant]],
      ComplexExpand[Im[constant]]}] /@ raw
  ],
  0
];

numericValues[values_List, digits_: workingDigits] := N[#, digits] & /@ values;

relationTolerance[basisFamily_String, digits_Integer] := If[
  basisFamily === "UnequalMassXXX4",
  10^-Min[xxxFourAcceptanceDigits, Max[20, digits - 5]],
  10^-Min[75, digits]
];

normalizeIntegerRelation[relation_List] := Module[
  {primitive, firstNonzero},
  primitive = relation/Apply[GCD, Abs[relation]];
  firstNonzero = First @ Select[primitive, # != 0 &];
  If[firstNonzero < 0, -primitive, primitive]
];

smallIntegerRelation[
  values_List,
  tolerance_: acceptanceTolerance,
  digits_: unequalMassIntegerRelationDigits
] := Module[
  {numbers, relation, residual},
  numbers = numericValues[values, digits];
  relation = Quiet @ Check[
    FindIntegerNullVector[numbers],
    $Failed
  ];
  If[relation === $Failed || !VectorQ[relation, IntegerQ] ||
      relation === ConstantArray[0, Length[values]],
    Return[$Failed]
  ];
  relation = normalizeIntegerRelation[relation];
  (* Evaluate the entries separately before taking their scalar product.
     Asking N to evaluate an exact vanishing polylogarithmic combination can
     otherwise exhaust $MaxExtraPrecision while chasing digits of zero. *)
  residual = Abs[relation . numbers];
  If[
    First@MaximalBy[Abs[relation], Identity] <= coefficientBound &&
      (PossibleZeroQ[residual] || residual < tolerance),
    relation,
    $Failed
  ]
];

(* Remove exact low-height dependencies internal to an ansatz.  Deleting any
   entry with a nonzero relation coefficient preserves its real span. *)
reduceRealBasis[candidates_List] := Module[
  {basis = candidates, relation, removable},
  While[Length[basis] > 1,
    relation = smallIntegerRelation[basis, acceptanceTolerance, 90];
    If[relation === $Failed, Break[]];
    removable = Last @ Flatten @ Position[relation, _?(# != 0 &)];
    basis = Delete[basis, removable]
  ];
  basis
];

realWeightBasesByFamily = <|
  "EqualMass" -> Association @ KeyValueMap[
    #1 -> reduceRealBasis[realCandidateBasis[#2]] &,
    equalMassRawWeightBases
  ],
  (* These are already a real, product-graded basis.  A numerical
     dependency search inside the 18-dimensional weight-four space can
     itself generate a spurious relation and must not prune it. *)
  "UnequalMassXXX4" -> Association @ KeyValueMap[
    #1 -> realCandidateBasis[#2] &,
    xxxFourRawWeightBases
  ]
|>;

pslqRecords = {};
pslqFailures = {};

reconstructReal[value_, weight_Integer, location_, basisFamily_String] :=
 Module[
  {
    basis, numbers, valuePrecision, relation, exact, exactNumerical,
    residual, localDigits, localTolerance, relationHeight, certifiedDigits,
    stabilityDigits, stabilityRelations, record
  },
  If[
    PossibleZeroQ[value] ||
      TrueQ[Abs[N[value, workingDigits]] < zeroTolerance],
    Return[0]
  ];
  If[
    weight < 0 ||
      !KeyExistsQ[realWeightBasesByFamily[basisFamily], weight],
    AppendTo[
      pslqFailures,
      <|"Location" -> location, "Weight" -> weight,
        "Value" -> value, "Reason" -> "unsupported weight"|>
    ];
    Return[value]
  ];
  basis = realWeightBasesByFamily[basisFamily][weight];
  valuePrecision = Min[workingDigits, Replace[Precision[value], Infinity ->
    workingDigits]];
  localDigits = If[
    basisFamily === "UnequalMassXXX4",
    Min[
      unequalMassIntegerRelationDigits,
      Max[12, Floor[valuePrecision - unequalMassRelationInputGuardDigits]]
    ],
    Min[
      equalMassIntegerRelationDigits,
      Max[12, Floor[valuePrecision - equalMassRelationInputGuardDigits]]
    ]
  ];
  localTolerance = relationTolerance[basisFamily, localDigits];
  numbers = numericValues[basis];
  stabilityDigits = If[
    basisFamily === "UnequalMassXXX4",
    DeleteDuplicates[Select[localDigits - stabilityOffsets, # >= 30 &]],
    {localDigits}
  ];
  stabilityRelations = Map[
    Function[digits,
      smallIntegerRelation[
        Prepend[basis, value],
        relationTolerance[basisFamily, digits],
        digits
      ]
    ],
    stabilityDigits
  ];
  If[
    MemberQ[stabilityRelations, $Failed] ||
      Length[DeleteDuplicates[stabilityRelations]] != 1,
    AppendTo[
      pslqFailures,
      <|"Location" -> location, "Weight" -> weight,
        "Value" -> value, "BasisFamily" -> basisFamily,
        "Basis" -> basis, "StabilityDigits" -> stabilityDigits,
        "StabilityRelations" -> stabilityRelations,
        "Reason" -> "PSLQ relation is absent or precision-unstable"|>
    ];
    Return[value]
  ];
  relation = Last[stabilityRelations];
  If[First[relation] == 0,
    AppendTo[
      pslqFailures,
      <|"Location" -> location, "Weight" -> weight,
        "Value" -> value, "BasisFamily" -> basisFamily,
        "Basis" -> basis, "StabilityDigits" -> stabilityDigits,
        "StabilityRelations" -> stabilityRelations,
        "Reason" -> "PSLQ relation does not solve for the coefficient"|>
    ];
    Return[value]
  ];
  exact = Together[-Rest[relation] . basis/First[relation]];
  exactNumerical = -Rest[relation] . numbers/First[relation];
  residual = Abs[N[value, workingDigits] - exactNumerical];
  relationHeight = Max[Abs[relation]];
  certifiedDigits = Max[
    0,
    Floor[
      Min[valuePrecision, localDigits] - certificationGuardDigits -
        Log[10, Max[1, relationHeight]]
    ]
  ];
  record = <|
    "Location" -> location,
    "Weight" -> weight,
    "BasisFamily" -> basisFamily,
    "NumericalValue" -> value,
    "ExactValue" -> exact,
    "IntegerRelation" -> relation,
    "Residual" -> residual,
    "InputPrecision" -> valuePrecision,
    "LocalTolerance" -> localTolerance,
    "StabilityDigits" -> stabilityDigits,
    "StableRelationQ" -> True,
    "RelationHeight" -> relationHeight,
    "CertifiedDigits" -> certifiedDigits
  |>;
  AppendTo[pslqRecords, record];
  If[!PossibleZeroQ[residual] && residual >= localTolerance,
    AppendTo[
      pslqFailures,
      Append[record, "Reason" -> "residual exceeds tolerance"]
    ]
  ];
  exact
];

reconstructComplex[value_, weight_Integer, location_, basisFamily_String] :=
  reconstructReal[
    Re[value], weight, Append[location, "Re"], basisFamily
  ] +
    I reconstructReal[
      Im[value], weight, Append[location, "Im"], basisFamily
    ];

reconstructedCoefficients = Table[
  MapIndexed[
    Function[{entry, index},
      Module[{columnIndex, degree, basisFamily},
        columnIndex = Last[index];
        basisFamily = If[
          columnIndex == Length[columnOrder],
          "UnequalMassXXX4",
          "EqualMass"
        ];
        degree = Max[0, Exponent[entry, boundaryLog]];
        Sum[
          reconstructComplex[
            Coefficient[entry, boundaryLog, ell],
            n - ell,
            {n, First[index], columnIndex, ell},
            basisFamily
          ] boundaryLog^ell,
          {ell, 0, degree}
        ]
      ]
    ],
    periodCoefficients[[n + 1]],
    {2}
  ],
  {n, 0, reportedEpsilonOrder}
];

(* Every real and imaginary coefficient is tested when it is reconstructed.
   Reusing those separately evaluated residuals avoids a second evaluation of
   exact zero combinations of polylogarithms. *)
reconstructionResiduals = Lookup[pslqRecords, "Residual", {}];
reconstructionMaxError = If[
  reconstructionResiduals === {},
  0,
  Max[reconstructionResiduals]
];
minimumCertifiedDigits = If[
  pslqRecords === {},
  Infinity,
  Min[Lookup[pslqRecords, "CertifiedDigits"]]
];
certifiedDigitsByWeight = Association @ KeyValueMap[
  #1 -> Min[Lookup[#2, "CertifiedDigits"]] &,
  GroupBy[pslqRecords, #["Weight"] &]
];
recordCountsByFamily = Counts[Lookup[pslqRecords, "BasisFamily"]];
certifiedDigitsByFamilyAndWeight = Association @ KeyValueMap[
  Function[{family, records},
    family -> Association @ KeyValueMap[
      #1 -> Min[Lookup[#2, "CertifiedDigits"]] &,
      GroupBy[records, #["Weight"] &]
    ]
  ],
  GroupBy[pslqRecords, #["BasisFamily"] &]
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
    "ReportedEpsilonOrder" -> reportedEpsilonOrder,
    "WorkingDigits" -> workingDigits,
    "AcceptanceTolerance" -> acceptanceTolerance,
    "XXX4AcceptanceDigits" -> xxxFourAcceptanceDigits,
    "BoundaryLogVariable" -> boundaryLog,
    "ColumnOrder" -> columnOrder,
    "PSLQColumnOrder" -> columnOrder,
    "UnequalMassIntegerRelationDigits" -> unequalMassIntegerRelationDigits,
    "UnequalMassRelationInputGuardDigits" ->
      unequalMassRelationInputGuardDigits,
    "EqualMassIntegerRelationDigits" -> equalMassIntegerRelationDigits,
    "EqualMassRelationInputGuardDigits" ->
      equalMassRelationInputGuardDigits,
    "CertificationGuardDigits" -> certificationGuardDigits,
    "RequiredStabilityOffsets" -> stabilityOffsets,
    "RawWeightBasesByFamily" -> rawWeightBasesByFamily,
    "ReducedRealWeightBasesByFamily" -> realWeightBasesByFamily,
    "NumericalPeriodMatrixCoefficients" -> periodCoefficients,
    "ReconstructedPeriodMatrixCoefficients" ->
      reconstructedCoefficients,
    "PSLQRecords" -> pslqRecords,
    "PSLQFailures" -> pslqFailures,
    "ReconstructionResiduals" -> reconstructionResiduals,
    "ReconstructionMaxCoefficientError" -> reconstructionMaxError,
    "MinimumCertifiedDigits" -> minimumCertifiedDigits,
    "CertifiedDigitsByWeight" -> certifiedDigitsByWeight,
    "RecordCountsByFamily" -> recordCountsByFamily,
    "CertifiedDigitsByFamilyAndWeight" ->
      certifiedDigitsByFamilyAndWeight
  |>,
  outputFile
];

Print[
  "PSLQ reconstructed ", Length[pslqRecords],
  " nonzero real coefficients."
];
Print[
  "PSLQ scope = ", InputForm[columnOrder],
  "; basis families = ", InputForm[recordCountsByFamily]
];
Print["PSLQ failures = ", Length[pslqFailures]];
Print[
  "PSLQ maximum coefficient residual = ",
  InputForm[reconstructionMaxError]
];
Print[
  "PSLQ certified digits by weight = ",
  InputForm[certifiedDigitsByWeight]
];
If[pslqFailures =!= {},
  Print[
    "PSLQ FIRST FAILURE DETAILS = ",
    InputForm[Take[pslqFailures, UpTo[20]]]
  ]
];

If[
  pslqFailures === {} && minimumCertifiedDigits >= 60,
  Exit[0],
  Exit[1]
];
