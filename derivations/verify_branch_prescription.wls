#!/usr/bin/env wolframscript

ClearAll["Global`*"];

scriptDirectory = DirectoryName[ExpandFileName[$InputFileName]];
paperDirectory = ParentDirectory[scriptDirectory];
projectDirectory = paperDirectory;
diffExpDirectory = FileNameJoin[{
  projectDirectory, "vendor", "diffexp_refactored"
}];

Get[FileNameJoin[{diffExpDirectory, "DiffExp2.m"}]];
{x, eps} = {Global`x, Global`eps};
epsilonOrder = 5;

transportRim[prescription_Integer] := Module[
  {
    system, initialExpression, boundary, result, transported, expected,
    coefficientErrors
  },
  DiffExp2`LoadConfiguration[
    "RecurrenceBackend" -> "Cpp",
    "WorkingPrecision" -> 90,
    "ExpansionOrder" -> 280,
    "EpsilonOrder" -> epsilonOrder,
    "DivisionOrder" -> 2,
    "DeltaPrescriptions" -> {{x - 1/2, prescription}},
    "UsePade" -> False,
    "Verbosity" -> 0
  ];

  (* For f=(x-1/2)^eps, the left endpoint carries the phase selected by
     the rim, while the right endpoint is positive on both sheets. *)
  system = DiffExp2`LoadSystem[
    <|"Matrix" -> {{eps/(x - 1/2)}}, "Variable" -> x|>
  ];
  initialExpression = Normal @ Series[
    Exp[prescription I Pi eps] (1/4)^eps,
    {eps, 0, epsilonOrder}
  ];
  boundary = DiffExp2`PrepareBoundary[
    {initialExpression},
    "EpsilonOrder" -> epsilonOrder
  ];
  result = Catch[
    DiffExp2`TransportEndpoint[system, boundary, 1/4, 3/4],
    "DiffExp2Error"
  ];
  If[FailureQ[result],
    Print[
      "Branch-prescription transport failed for rim ",
      prescription, ": ", InputForm[result]
    ];
    Return[Infinity]
  ];
  transported = First @ DiffExp2`EpsilonExpression[result, eps];
  expected = Normal @ Series[(1/4)^eps, {eps, 0, epsilonOrder}];
  coefficientErrors = Table[
    Abs @ N[
      Coefficient[transported - expected, eps, k],
      75
    ],
    {k, 0, epsilonOrder}
  ];
  Max[coefficientErrors]
];

upperError = transportRim[1];
lowerError = transportRim[-1];
Print[
  "UPPER-RIM (+1) BRANCH MAX COEFFICIENT ERROR = ",
  InputForm[upperError]
];
Print[
  "LOWER-RIM (-1) BRANCH MAX COEFFICIENT ERROR = ",
  InputForm[lowerError]
];
If[Max[upperError, lowerError] < 10^-65, Exit[0], Exit[1]];
