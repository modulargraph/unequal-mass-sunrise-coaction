<|"KernelVersion" -> "15.0.0 for Mac OS X ARM (64-bit) (May 19, 2026)", 
 "SourceReconstructionFile" -> 
  "output/verification/period_constants_pslq.wl", 
 "ReportedEpsilonOrder" -> 4, "ColumnOrder" -> {"000", "X00", "0X0", "00X", 
   "XX0", "X0X", "0XX", "XXX1", "XXX2", "XXX3", "XXX4"}, 
 "OneLoopRelationsCompared" -> 
  <|"SinglePlusDouble" -> 
    "Sum_i C_i I + Sum_{i<j} C_{ij} I = -epsilon I mod i Pi", 
   "DiscontinuityCut" -> "Disc_C I = -N_C C_C I mod i Pi", 
   "IteratedDiscontinuity" -> "At one loop, successive first-type \
discontinuities are proportional to the cut on the union of the cut sets", 
   "DualContourDeformation" -> "gamma_C = Gamma_C + a_C Sum_{e notin C} \
Gamma_{C union {e}}, with a_C=1/2 for odd |C| and zero otherwise"|>, 
 "SubtopologyNoGo" -> <|"MaximalLeadingProjection" -> 
    {{0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}}, "UncutLeadingProjection" -> 
    {1, 1, 1}, "OneLineLeadingProjection" -> {{1, 0, 1}, {0, 1, 1}, 
     {1, 1, 0}}|>, "TopSectorRelations" -> 
  <|"X00" -> <|"XXX2" -> 1/3, "XXX3" -> -1, "XXX4" -> -1|>, 
   "0X0" -> <|"XXX2" -> 1/3, "XXX3" -> 1, "XXX4" -> -1|>, 
   "00X" -> <|"XXX2" -> -2/3, "XXX4" -> 2|>|>, 
 "TopSectorResiduals" -> 
  <|"X00" -> {{0, 0, 0, 0}, 
     {(-1/4*I)*L + (((3*I)/4)*L + Pi/2 - ((3*I)/2)*Log[3])/3 + 
       (I/4)*(2*Log[3] + Log[5]), -L + (5*I)*Pi + Log[5], -L + (3*I)*Pi, 
      (-1/8*I)*L - (13*Pi)/12 + (((3*I)/8)*L + Pi/2 - ((3*I)/2)*Log[3])/3 + 
       (I/8)*(4*Log[3] + Log[5])}, {(-1/8*I)*L^2 + (I/3)*Pi^2 + 
       (6*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - Pi*Log[3])/3 + 
       (((3*I)/8)*L^2 - L*((-3*Pi)/4 + ((9*I)/4)*Log[3]) - 2*Pi*Log[3] - 
         (I/2)*(Pi^2 - 6*Log[3]^2))/3 + (30*Pi*Log[3] + 13*Pi*Log[5])/12 + 
       (I/24)*(28*Pi^2 - 24*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2) + 
       L*((-13*Pi)/12 + (I/4)*(3*Log[3] + Log[5])), -1/2*L^2 - Pi^2/2 - 
       (4*I)*Pi*Log[5] + L*((4*I)*Pi + Log[5]) + (49*Pi^2 - 3*Log[5]^2)/6, 
      -1/2*L^2 + (2*I)*L*Pi + (5*Pi^2)/3, (-1/16*I)*L^2 - (I/6)*Pi^2 + 
       (-6*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + Pi*Log[3])/6 + 
       (((3*I)/16)*L^2 - L*((-3*Pi)/8 + ((9*I)/8)*Log[3]) - (5*Pi*Log[3])/4 - 
         ((3*I)/8)*(2*Pi^2 - 5*Log[3]^2))/3 + (48*Pi*Log[3] + 13*Pi*Log[5])/
        24 + (I/16)*(28*Pi^2 - 10*Log[3]^2 - 6*Log[3]*Log[5] - Log[5]^2) + 
       L*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5]))}, 
     {(-1/24*I)*L^3 + (I/3)*(6*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] - Pi^2*Log[3]) + 
       (-10*Pi^3 + 864*Im[PolyLog[3, (-I)*Sqrt[3]]] + 81*Pi*Log[3]^2)/270 + 
       (148*Pi^3 - 324*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 39*Pi*Log[5]^2)/
        72 + L^2*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5])) + 
       L*((13*(3*Pi*Log[3] + Pi*Log[5]))/12 + (I/24)*(56*Pi^2 - 27*Log[3]^2 - 
           18*Log[3]*Log[5] - 3*Log[5]^2)) + 
       (I/24)*(-140*Pi^2*Log[3] + 26*Log[3]^3 - 56*Pi^2*Log[5] + 
         27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + Log[5]^3 + 48*Zeta[3]) + 
       ((I/8)*L^3 - L^2*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + 
         (-8*Pi^3 + 39*Pi*Log[3]^2)/12 - L*((9*Pi*Log[3])/4 + 
           (I/8)*(8*Pi^2 - 27*Log[3]^2)) - (I/4)*(-10*Pi^2*Log[3] + 
           13*Log[3]^3 + 24*Zeta[3]))/3, -1/6*L^3 - (I/6)*Pi^3 + 
       L^2*((2*I)*Pi + Log[5]/2) - ((2*I)/3)*(17*Pi^3 - 3*Pi*Log[5]^2) + 
       L*((-4*I)*Pi*Log[5] + (49*Pi^2 - 3*Log[5]^2)/6) - (2*Zeta[3])/3 + 
       (-49*Pi^2*Log[5] + Log[5]^3 + 16*Zeta[3])/6, -1/6*L^3 + I*L^2*Pi + 
       (13*L*Pi^2)/6 - ((11*I)/6)*Pi^3 + 2*Zeta[3], 
      (-1/48*I)*L^3 + (I/6)*(-6*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] + Pi^2*Log[3]) + 
       (10*Pi^3 - 864*Im[PolyLog[3, (-I)*Sqrt[3]]] - 81*Pi*Log[3]^2)/540 + 
       (328*Pi^3 - 378*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 39*Pi*Log[5]^2)/
        144 + L^2*((-13*Pi)/48 + (I/16)*(3*Log[3] + Log[5])) + 
       L*((13*(3*Pi*Log[3] + Pi*Log[5]))/24 + (I/48)*(56*Pi^2 - 27*Log[3]^2 - 
           18*Log[3]*Log[5] - 3*Log[5]^2)) + 
       (I/48)*(-196*Pi^2*Log[3] + 28*Log[3]^3 - 56*Pi^2*Log[5] + 
         27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + Log[5]^3 + 80*Zeta[3]) + 
       ((I/16)*L^3 - L^2*((-3*Pi)/16 + ((9*I)/16)*Log[3]) + 
         (-5*Pi^3 + 21*Pi*Log[3]^2)/12 - L*((9*Pi*Log[3])/8 + 
           (I/16)*(8*Pi^2 - 27*Log[3]^2)) - (I/4)*(-7*Pi^2*Log[3] + 
           7*Log[3]^3 + 20*Zeta[3]))/3}, 
     {(-1/96*I)*L^4 + (I/270)*(20*Pi^4 + 
         864*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]] + 81*Pi^2*Log[3]^2) + 
       L^3*((-13*Pi)/72 + (I/24)*(3*Log[3] + Log[5])) + 
       L^2*((13*(3*Pi*Log[3] + Pi*Log[5]))/24 + 
         (I/48)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) + 
       (-270*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         1728*Im[PolyLog[4, (-I)*Sqrt[3]]] - 
         1134*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         10*Pi^3*Log[3] - 27*Pi*Log[3]^3 - 240*Pi*Zeta[3])/270 + 
       (-624*Pi^3*Log[3] + 342*Pi*Log[3]^3 - 238*Pi^3*Log[5] + 
         351*Pi*Log[3]^2*Log[5] + 117*Pi*Log[3]*Log[5]^2 + 13*Pi*Log[5]^3 + 
         688*Pi*Zeta[3])/72 + (I/288)*(-704*Pi^4 + 2856*Pi^2*Log[3]^2 - 
         240*Log[3]^4 + 2016*Pi^2*Log[3]*Log[5] - 324*Log[3]^3*Log[5] + 
         336*Pi^2*Log[5]^2 - 162*Log[3]^2*Log[5]^2 - 36*Log[3]*Log[5]^3 - 
         3*Log[5]^4 - 2112*Log[3]*Zeta[3] - 768*Log[5]*Zeta[3]) + 
       L*((238*Pi^3 - 351*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
           39*Pi*Log[5]^2)/72 + (I/24)*(-168*Pi^2*Log[3] + 27*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 64*Zeta[3])) + 
       ((I/32)*L^4 - L^3*(-1/8*Pi + ((3*I)/8)*Log[3]) - 
         L^2*((9*Pi*Log[3])/8 + (I/16)*(8*Pi^2 - 27*Log[3]^2)) + 
         (13*Pi^3*Log[3] - 20*Pi*Log[3]^3 - 44*Pi*Zeta[3])/6 - 
         (I/12)*(-4*Pi^4 + 51*Pi^2*Log[3]^2 - 30*Log[3]^4 - 
           264*Log[3]*Zeta[3]) - L*((3*(2*Pi^3 - 9*Pi*Log[3]^2))/8 + 
           (I/8)*(-24*Pi^2*Log[3] + 27*Log[3]^3 + 64*Zeta[3])))/3, 
      -1/24*L^4 + Pi^4/24 + L^3*(((2*I)/3)*Pi + Log[5]/6) + 
       L^2*((-2*I)*Pi*Log[5] + (49*Pi^2 - 3*Log[5]^2)/12) - 
       ((2*I)/3)*Pi*Zeta[3] + ((2*I)/3)*(17*Pi^3*Log[5] - Pi*Log[5]^3 - 
         16*Pi*Zeta[3]) + (-1437*Pi^4 + 490*Pi^2*Log[5]^2 - 5*Log[5]^4 - 
         320*Log[5]*Zeta[3])/120 + L*(((-2*I)/3)*(17*Pi^3 - 3*Pi*Log[5]^2) + 
         (-49*Pi^2*Log[5] + Log[5]^3 + 16*Zeta[3])/6), 
      -1/24*L^4 + (I/3)*L^3*Pi + (13*L^2*Pi^2)/12 - (14*Pi^4)/15 - 
       (6*I)*Pi*Zeta[3] + L*(((-5*I)/3)*Pi^3 + (8*Zeta[3])/3), 
      (-1/192*I)*L^4 + (I/540)*(-20*Pi^4 - 
         864*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]] - 81*Pi^2*Log[3]^2) + 
       L^3*((-13*Pi)/144 + (I/48)*(3*Log[3] + Log[5])) + 
       L^2*((13*(3*Pi*Log[3] + Pi*Log[5]))/48 + 
         (I/96)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) + 
       (270*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         1728*Im[PolyLog[4, (-I)*Sqrt[3]]] + 
         1134*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         10*Pi^3*Log[3] + 27*Pi*Log[3]^3 + 240*Pi*Zeta[3])/540 + 
       (-804*Pi^3*Log[3] + 360*Pi*Log[3]^3 - 238*Pi^3*Log[5] + 
         351*Pi*Log[3]^2*Log[5] + 117*Pi*Log[3]*Log[5]^2 + 13*Pi*Log[5]^3 + 
         976*Pi*Zeta[3])/144 + (I/2880)*(-6472*Pi^4 + 15960*Pi^2*Log[3]^2 - 
         1230*Log[3]^4 + 10080*Pi^2*Log[3]*Log[5] - 1620*Log[3]^3*Log[5] + 
         1680*Pi^2*Log[5]^2 - 810*Log[3]^2*Log[5]^2 - 180*Log[3]*Log[5]^3 - 
         15*Log[5]^4 - 12480*Log[3]*Zeta[3] - 3840*Log[5]*Zeta[3]) + 
       L*((238*Pi^3 - 351*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
           39*Pi*Log[5]^2)/144 + (I/48)*(-168*Pi^2*Log[3] + 27*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 64*Zeta[3])) + 
       ((I/64)*L^4 - L^3*(-1/16*Pi + ((3*I)/16)*Log[3]) - 
         L^2*((9*Pi*Log[3])/16 + (I/32)*(8*Pi^2 - 27*Log[3]^2)) + 
         (28*Pi^3*Log[3] - 41*Pi*Log[3]^3 - 104*Pi*Zeta[3])/24 - 
         (I/480)*(-116*Pi^4 + 1140*Pi^2*Log[3]^2 - 615*Log[3]^4 - 
           6240*Log[3]*Zeta[3]) - L*((3*(2*Pi^3 - 9*Pi*Log[3]^2))/16 + 
           (I/16)*(-24*Pi^2*Log[3] + 27*Log[3]^3 + 64*Zeta[3])))/3}}, 
   "0X0" -> {{0, 0, 0, 0}, 
     {(-1/4*I)*L + (((3*I)/4)*L + Pi/2 - ((3*I)/2)*Log[3])/3 + 
       (I/4)*(2*Log[3] + Log[5]), -L + (5*I)*Pi + Log[5], L - (3*I)*Pi, 
      (-1/8*I)*L - (13*Pi)/12 + (((3*I)/8)*L + Pi/2 - ((3*I)/2)*Log[3])/3 + 
       (I/8)*(4*Log[3] + Log[5])}, {(-1/8*I)*L^2 + (I/3)*Pi^2 + 
       (6*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - Pi*Log[3])/3 + 
       (((3*I)/8)*L^2 - L*((-3*Pi)/4 + ((9*I)/4)*Log[3]) - 2*Pi*Log[3] - 
         (I/2)*(Pi^2 - 6*Log[3]^2))/3 + (30*Pi*Log[3] + 13*Pi*Log[5])/12 + 
       (I/24)*(28*Pi^2 - 24*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2) + 
       L*((-13*Pi)/12 + (I/4)*(3*Log[3] + Log[5])), -1/2*L^2 - Pi^2/2 - 
       (4*I)*Pi*Log[5] + L*((4*I)*Pi + Log[5]) + (49*Pi^2 - 3*Log[5]^2)/6, 
      L^2/2 - (2*I)*L*Pi - (5*Pi^2)/3, (-1/16*I)*L^2 - (I/6)*Pi^2 + 
       (-6*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + Pi*Log[3])/6 + 
       (((3*I)/16)*L^2 - L*((-3*Pi)/8 + ((9*I)/8)*Log[3]) - (5*Pi*Log[3])/4 - 
         ((3*I)/8)*(2*Pi^2 - 5*Log[3]^2))/3 + (48*Pi*Log[3] + 13*Pi*Log[5])/
        24 + (I/16)*(28*Pi^2 - 10*Log[3]^2 - 6*Log[3]*Log[5] - Log[5]^2) + 
       L*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5]))}, 
     {(-1/24*I)*L^3 + (I/3)*(6*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] - Pi^2*Log[3]) + 
       (-10*Pi^3 + 864*Im[PolyLog[3, (-I)*Sqrt[3]]] + 81*Pi*Log[3]^2)/270 + 
       (148*Pi^3 - 324*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 39*Pi*Log[5]^2)/
        72 + L^2*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5])) + 
       L*((13*(3*Pi*Log[3] + Pi*Log[5]))/12 + (I/24)*(56*Pi^2 - 27*Log[3]^2 - 
           18*Log[3]*Log[5] - 3*Log[5]^2)) + 
       (I/24)*(-140*Pi^2*Log[3] + 26*Log[3]^3 - 56*Pi^2*Log[5] + 
         27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + Log[5]^3 + 48*Zeta[3]) + 
       ((I/8)*L^3 - L^2*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + 
         (-8*Pi^3 + 39*Pi*Log[3]^2)/12 - L*((9*Pi*Log[3])/4 + 
           (I/8)*(8*Pi^2 - 27*Log[3]^2)) - (I/4)*(-10*Pi^2*Log[3] + 
           13*Log[3]^3 + 24*Zeta[3]))/3, -1/6*L^3 - (I/6)*Pi^3 + 
       L^2*((2*I)*Pi + Log[5]/2) - ((2*I)/3)*(17*Pi^3 - 3*Pi*Log[5]^2) + 
       L*((-4*I)*Pi*Log[5] + (49*Pi^2 - 3*Log[5]^2)/6) - (2*Zeta[3])/3 + 
       (-49*Pi^2*Log[5] + Log[5]^3 + 16*Zeta[3])/6, L^3/6 - I*L^2*Pi - 
       (13*L*Pi^2)/6 + ((11*I)/6)*Pi^3 - 2*Zeta[3], 
      (-1/48*I)*L^3 + (I/6)*(-6*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] + Pi^2*Log[3]) + 
       (10*Pi^3 - 864*Im[PolyLog[3, (-I)*Sqrt[3]]] - 81*Pi*Log[3]^2)/540 + 
       (328*Pi^3 - 378*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 39*Pi*Log[5]^2)/
        144 + L^2*((-13*Pi)/48 + (I/16)*(3*Log[3] + Log[5])) + 
       L*((13*(3*Pi*Log[3] + Pi*Log[5]))/24 + (I/48)*(56*Pi^2 - 27*Log[3]^2 - 
           18*Log[3]*Log[5] - 3*Log[5]^2)) + 
       (I/48)*(-196*Pi^2*Log[3] + 28*Log[3]^3 - 56*Pi^2*Log[5] + 
         27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + Log[5]^3 + 80*Zeta[3]) + 
       ((I/16)*L^3 - L^2*((-3*Pi)/16 + ((9*I)/16)*Log[3]) + 
         (-5*Pi^3 + 21*Pi*Log[3]^2)/12 - L*((9*Pi*Log[3])/8 + 
           (I/16)*(8*Pi^2 - 27*Log[3]^2)) - (I/4)*(-7*Pi^2*Log[3] + 
           7*Log[3]^3 + 20*Zeta[3]))/3}, 
     {(-1/96*I)*L^4 + (I/270)*(20*Pi^4 + 
         864*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]] + 81*Pi^2*Log[3]^2) + 
       L^3*((-13*Pi)/72 + (I/24)*(3*Log[3] + Log[5])) + 
       L^2*((13*(3*Pi*Log[3] + Pi*Log[5]))/24 + 
         (I/48)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) + 
       (-270*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         1728*Im[PolyLog[4, (-I)*Sqrt[3]]] - 
         1134*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         10*Pi^3*Log[3] - 27*Pi*Log[3]^3 - 240*Pi*Zeta[3])/270 + 
       (-624*Pi^3*Log[3] + 342*Pi*Log[3]^3 - 238*Pi^3*Log[5] + 
         351*Pi*Log[3]^2*Log[5] + 117*Pi*Log[3]*Log[5]^2 + 13*Pi*Log[5]^3 + 
         688*Pi*Zeta[3])/72 + (I/288)*(-704*Pi^4 + 2856*Pi^2*Log[3]^2 - 
         240*Log[3]^4 + 2016*Pi^2*Log[3]*Log[5] - 324*Log[3]^3*Log[5] + 
         336*Pi^2*Log[5]^2 - 162*Log[3]^2*Log[5]^2 - 36*Log[3]*Log[5]^3 - 
         3*Log[5]^4 - 2112*Log[3]*Zeta[3] - 768*Log[5]*Zeta[3]) + 
       L*((238*Pi^3 - 351*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
           39*Pi*Log[5]^2)/72 + (I/24)*(-168*Pi^2*Log[3] + 27*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 64*Zeta[3])) + 
       ((I/32)*L^4 - L^3*(-1/8*Pi + ((3*I)/8)*Log[3]) - 
         L^2*((9*Pi*Log[3])/8 + (I/16)*(8*Pi^2 - 27*Log[3]^2)) + 
         (13*Pi^3*Log[3] - 20*Pi*Log[3]^3 - 44*Pi*Zeta[3])/6 - 
         (I/12)*(-4*Pi^4 + 51*Pi^2*Log[3]^2 - 30*Log[3]^4 - 
           264*Log[3]*Zeta[3]) - L*((3*(2*Pi^3 - 9*Pi*Log[3]^2))/8 + 
           (I/8)*(-24*Pi^2*Log[3] + 27*Log[3]^3 + 64*Zeta[3])))/3, 
      -1/24*L^4 + Pi^4/24 + L^3*(((2*I)/3)*Pi + Log[5]/6) + 
       L^2*((-2*I)*Pi*Log[5] + (49*Pi^2 - 3*Log[5]^2)/12) - 
       ((2*I)/3)*Pi*Zeta[3] + ((2*I)/3)*(17*Pi^3*Log[5] - Pi*Log[5]^3 - 
         16*Pi*Zeta[3]) + (-1437*Pi^4 + 490*Pi^2*Log[5]^2 - 5*Log[5]^4 - 
         320*Log[5]*Zeta[3])/120 + L*(((-2*I)/3)*(17*Pi^3 - 3*Pi*Log[5]^2) + 
         (-49*Pi^2*Log[5] + Log[5]^3 + 16*Zeta[3])/6), 
      L^4/24 - (I/3)*L^3*Pi - (13*L^2*Pi^2)/12 + (14*Pi^4)/15 + 
       (6*I)*Pi*Zeta[3] - L*(((-5*I)/3)*Pi^3 + (8*Zeta[3])/3), 
      (-1/192*I)*L^4 + (I/540)*(-20*Pi^4 - 
         864*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]] - 81*Pi^2*Log[3]^2) + 
       L^3*((-13*Pi)/144 + (I/48)*(3*Log[3] + Log[5])) + 
       L^2*((13*(3*Pi*Log[3] + Pi*Log[5]))/48 + 
         (I/96)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) + 
       (270*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         1728*Im[PolyLog[4, (-I)*Sqrt[3]]] + 
         1134*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         10*Pi^3*Log[3] + 27*Pi*Log[3]^3 + 240*Pi*Zeta[3])/540 + 
       (-804*Pi^3*Log[3] + 360*Pi*Log[3]^3 - 238*Pi^3*Log[5] + 
         351*Pi*Log[3]^2*Log[5] + 117*Pi*Log[3]*Log[5]^2 + 13*Pi*Log[5]^3 + 
         976*Pi*Zeta[3])/144 + (I/2880)*(-6472*Pi^4 + 15960*Pi^2*Log[3]^2 - 
         1230*Log[3]^4 + 10080*Pi^2*Log[3]*Log[5] - 1620*Log[3]^3*Log[5] + 
         1680*Pi^2*Log[5]^2 - 810*Log[3]^2*Log[5]^2 - 180*Log[3]*Log[5]^3 - 
         15*Log[5]^4 - 12480*Log[3]*Zeta[3] - 3840*Log[5]*Zeta[3]) + 
       L*((238*Pi^3 - 351*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
           39*Pi*Log[5]^2)/144 + (I/48)*(-168*Pi^2*Log[3] + 27*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 64*Zeta[3])) + 
       ((I/64)*L^4 - L^3*(-1/16*Pi + ((3*I)/16)*Log[3]) - 
         L^2*((9*Pi*Log[3])/16 + (I/32)*(8*Pi^2 - 27*Log[3]^2)) + 
         (28*Pi^3*Log[3] - 41*Pi*Log[3]^3 - 104*Pi*Zeta[3])/24 - 
         (I/480)*(-116*Pi^4 + 1140*Pi^2*Log[3]^2 - 615*Log[3]^4 - 
           6240*Log[3]*Zeta[3]) - L*((3*(2*Pi^3 - 9*Pi*Log[3]^2))/16 + 
           (I/16)*(-24*Pi^2*Log[3] + 27*Log[3]^3 + 64*Zeta[3])))/3}}, 
   "00X" -> {{0, 0, 0, 0}, 
     {Pi/3 + (2*(((-3*I)/4)*L - Pi/2 + ((3*I)/2)*Log[3]))/3 - 
       2*((-1/4*I)*L - Pi/3 + (I/4)*(2*Log[3] + Log[5])), 
      (-2*I)*Pi - 2*(-L + (4*I)*Pi + Log[5]), 0, 
      -1/6*Pi + (2*(((-3*I)/8)*L - Pi/2 + ((3*I)/2)*Log[3]))/3 - 
       2*((-1/8*I)*L - (11*Pi)/12 + (I/8)*(4*Log[3] + Log[5]))}, 
     {(I/3)*Pi^2 + (6*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         Pi*Log[3])/3 + (2*(((-3*I)/8)*L^2 + 
          L*((-3*Pi)/4 + ((9*I)/4)*Log[3]) + 2*Pi*Log[3] + 
          (I/2)*(Pi^2 - 6*Log[3]^2)))/3 - 
       2*((-1/8*I)*L^2 + (30*Pi*Log[3] + 13*Pi*Log[5])/12 + 
         (I/24)*(28*Pi^2 - 24*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2) + 
         L*((-13*Pi)/12 + (I/4)*(3*Log[3] + Log[5]))), 
      Pi^2 - 2*(-1/2*L^2 - (4*I)*Pi*Log[5] + L*((4*I)*Pi + Log[5]) + 
         (49*Pi^2 - 3*Log[5]^2)/6), 0, (-1/6*I)*Pi^2 + 
       (-6*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + Pi*Log[3])/6 + 
       (2*(((-3*I)/16)*L^2 + L*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + 
          (5*Pi*Log[3])/4 + ((3*I)/8)*(2*Pi^2 - 5*Log[3]^2)))/3 - 
       2*((-1/16*I)*L^2 + (48*Pi*Log[3] + 13*Pi*Log[5])/24 + 
         (I/16)*(28*Pi^2 - 10*Log[3]^2 - 6*Log[3]*Log[5] - Log[5]^2) + 
         L*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5])))}, 
     {(I/3)*(6*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         Pi^2*Log[3]) + (-10*Pi^3 + 864*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         81*Pi*Log[3]^2)/270 + 
       (2*((-1/8*I)*L^3 + L^2*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + 
          (8*Pi^3 - 39*Pi*Log[3]^2)/12 + L*((9*Pi*Log[3])/4 + 
            (I/8)*(8*Pi^2 - 27*Log[3]^2)) + (I/4)*(-10*Pi^2*Log[3] + 
            13*Log[3]^3 + 24*Zeta[3])))/3 - 
       2*((-1/24*I)*L^3 + (148*Pi^3 - 324*Pi*Log[3]^2 - 234*Pi*Log[3]*
            Log[5] - 39*Pi*Log[5]^2)/72 + L^2*((-13*Pi)/24 + 
           (I/8)*(3*Log[3] + Log[5])) + L*((13*(3*Pi*Log[3] + Pi*Log[5]))/
            12 + (I/24)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 
             3*Log[5]^2)) + (I/24)*(-140*Pi^2*Log[3] + 26*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 48*Zeta[3])), (I/3)*Pi^3 + (4*Zeta[3])/3 - 
       2*(-1/6*L^3 + L^2*((2*I)*Pi + Log[5]/2) - ((2*I)/3)*
          (17*Pi^3 - 3*Pi*Log[5]^2) + L*((-4*I)*Pi*Log[5] + 
           (49*Pi^2 - 3*Log[5]^2)/6) + (-49*Pi^2*Log[5] + Log[5]^3 + 
           16*Zeta[3])/6), 0, 
      (I/6)*(-6*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         Pi^2*Log[3]) + (10*Pi^3 - 864*Im[PolyLog[3, (-I)*Sqrt[3]]] - 
         81*Pi*Log[3]^2)/540 + 
       (2*((-1/16*I)*L^3 + L^2*((-3*Pi)/16 + ((9*I)/16)*Log[3]) + 
          (5*Pi^3 - 21*Pi*Log[3]^2)/12 + L*((9*Pi*Log[3])/8 + 
            (I/16)*(8*Pi^2 - 27*Log[3]^2)) + (I/4)*(-7*Pi^2*Log[3] + 
            7*Log[3]^3 + 20*Zeta[3])))/3 - 
       2*((-1/48*I)*L^3 + (328*Pi^3 - 378*Pi*Log[3]^2 - 234*Pi*Log[3]*
            Log[5] - 39*Pi*Log[5]^2)/144 + L^2*((-13*Pi)/48 + 
           (I/16)*(3*Log[3] + Log[5])) + L*((13*(3*Pi*Log[3] + Pi*Log[5]))/
            24 + (I/48)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 
             3*Log[5]^2)) + (I/48)*(-196*Pi^2*Log[3] + 28*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 80*Zeta[3]))}, 
     {(I/270)*(20*Pi^4 + 864*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         81*Pi^2*Log[3]^2) + 
       (-270*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         1728*Im[PolyLog[4, (-I)*Sqrt[3]]] - 
         1134*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         10*Pi^3*Log[3] - 27*Pi*Log[3]^3 - 240*Pi*Zeta[3])/270 + 
       (2*((-1/32*I)*L^4 + L^3*(-1/8*Pi + ((3*I)/8)*Log[3]) + 
          L^2*((9*Pi*Log[3])/8 + (I/16)*(8*Pi^2 - 27*Log[3]^2)) + 
          (-13*Pi^3*Log[3] + 20*Pi*Log[3]^3 + 44*Pi*Zeta[3])/6 + 
          (I/12)*(-4*Pi^4 + 51*Pi^2*Log[3]^2 - 30*Log[3]^4 - 
            264*Log[3]*Zeta[3]) + L*((3*(2*Pi^3 - 9*Pi*Log[3]^2))/8 + 
            (I/8)*(-24*Pi^2*Log[3] + 27*Log[3]^3 + 64*Zeta[3]))))/3 - 
       2*((-1/96*I)*L^4 + L^3*((-13*Pi)/72 + (I/24)*(3*Log[3] + Log[5])) + 
         L^2*((13*(3*Pi*Log[3] + Pi*Log[5]))/24 + 
           (I/48)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) + 
         (-624*Pi^3*Log[3] + 342*Pi*Log[3]^3 - 238*Pi^3*Log[5] + 
           351*Pi*Log[3]^2*Log[5] + 117*Pi*Log[3]*Log[5]^2 + 13*Pi*Log[5]^3 + 
           688*Pi*Zeta[3])/72 + (I/288)*(-704*Pi^4 + 2856*Pi^2*Log[3]^2 - 
           240*Log[3]^4 + 2016*Pi^2*Log[3]*Log[5] - 324*Log[3]^3*Log[5] + 
           336*Pi^2*Log[5]^2 - 162*Log[3]^2*Log[5]^2 - 36*Log[3]*Log[5]^3 - 
           3*Log[5]^4 - 2112*Log[3]*Zeta[3] - 768*Log[5]*Zeta[3]) + 
         L*((238*Pi^3 - 351*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
             39*Pi*Log[5]^2)/72 + (I/24)*(-168*Pi^2*Log[3] + 27*Log[3]^3 - 
             56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
             Log[5]^3 + 64*Zeta[3]))), -1/12*Pi^4 + ((4*I)/3)*Pi*Zeta[3] - 
       2*(-1/24*L^4 + L^3*(((2*I)/3)*Pi + Log[5]/6) + 
         L^2*((-2*I)*Pi*Log[5] + (49*Pi^2 - 3*Log[5]^2)/12) + 
         ((2*I)/3)*(17*Pi^3*Log[5] - Pi*Log[5]^3 - 16*Pi*Zeta[3]) + 
         (-1437*Pi^4 + 490*Pi^2*Log[5]^2 - 5*Log[5]^4 - 320*Log[5]*Zeta[3])/
          120 + L*(((-2*I)/3)*(17*Pi^3 - 3*Pi*Log[5]^2) + 
           (-49*Pi^2*Log[5] + Log[5]^3 + 16*Zeta[3])/6)), 0, 
      (I/540)*(-20*Pi^4 - 864*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]] - 
         81*Pi^2*Log[3]^2) + 
       (270*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         1728*Im[PolyLog[4, (-I)*Sqrt[3]]] + 
         1134*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         10*Pi^3*Log[3] + 27*Pi*Log[3]^3 + 240*Pi*Zeta[3])/540 + 
       (2*((-1/64*I)*L^4 + L^3*(-1/16*Pi + ((3*I)/16)*Log[3]) + 
          L^2*((9*Pi*Log[3])/16 + (I/32)*(8*Pi^2 - 27*Log[3]^2)) + 
          (-28*Pi^3*Log[3] + 41*Pi*Log[3]^3 + 104*Pi*Zeta[3])/24 + 
          (I/480)*(-116*Pi^4 + 1140*Pi^2*Log[3]^2 - 615*Log[3]^4 - 
            6240*Log[3]*Zeta[3]) + L*((3*(2*Pi^3 - 9*Pi*Log[3]^2))/16 + 
            (I/16)*(-24*Pi^2*Log[3] + 27*Log[3]^3 + 64*Zeta[3]))))/3 - 
       2*((-1/192*I)*L^4 + L^3*((-13*Pi)/144 + (I/48)*(3*Log[3] + Log[5])) + 
         L^2*((13*(3*Pi*Log[3] + Pi*Log[5]))/48 + 
           (I/96)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) + 
         (-804*Pi^3*Log[3] + 360*Pi*Log[3]^3 - 238*Pi^3*Log[5] + 
           351*Pi*Log[3]^2*Log[5] + 117*Pi*Log[3]*Log[5]^2 + 13*Pi*Log[5]^3 + 
           976*Pi*Zeta[3])/144 + (I/2880)*(-6472*Pi^4 + 15960*Pi^2*Log[3]^2 - 
           1230*Log[3]^4 + 10080*Pi^2*Log[3]*Log[5] - 1620*Log[3]^3*Log[5] + 
           1680*Pi^2*Log[5]^2 - 810*Log[3]^2*Log[5]^2 - 180*Log[3]*Log[5]^3 - 
           15*Log[5]^4 - 12480*Log[3]*Zeta[3] - 3840*Log[5]*Zeta[3]) + 
         L*((238*Pi^3 - 351*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
             39*Pi*Log[5]^2)/144 + (I/48)*(-168*Pi^2*Log[3] + 27*Log[3]^3 - 
             56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
             Log[5]^3 + 64*Zeta[3])))}}|>, "TopSectorQuotientRemainders" -> 
  <|"X00" -> {{0, 0, 0, 0}, {(I/4)*Log[5], -L + Log[5], -L, (I/8)*Log[5]}, 
     {((9*I)*Log[5]*(2*L - Log[3645]) + 8*Sqrt[3]*(PolyGamma[1, 1/3] - 
          PolyGamma[1, 2/3]))/72, -1/2*(L - Log[5])^2, -1/2*L^2, 
      ((9*I)*Log[5]*(2*L - Log[3645]) + 8*Sqrt[3]*(-PolyGamma[1, 1/3] + 
          PolyGamma[1, 2/3]))/144}, {(16*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 + 
       (I/24)*Log[5]*(27*Log[3]^2 + 9*Log[3]*Log[5] + Log[5]^2 + 
         3*L*(L - Log[3645])), -1/6*(L - Log[5])^3 + 2*Zeta[3], 
      -1/6*L^3 + 2*Zeta[3], (-8*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 + 
       (I/48)*Log[5]*(27*Log[3]^2 + 9*Log[3]*Log[5] + Log[5]^2 + 
         3*L*(L - Log[3645]))}, {(-32*Im[PolyLog[4, (-I)*Sqrt[3]]])/5 + 
       (7*(-PolyGamma[3, 1/3] + PolyGamma[3, 2/3]))/(540*Sqrt[3]) + 
       (I/96)*Log[5]*(4*L*(L^2 + 27*Log[3]^2 + 9*Log[3]*Log[5] + Log[5]^2) - 
         6*(L^2 + 3*Log[3]^2)*Log[3645] - Log[5]*Log[3645]^2 - 256*Zeta[3]), 
      -1/24*(L - Log[5])^4 + (8*(L - Log[5])*Zeta[3])/3, 
      -1/24*(L*(L^3 - 64*Zeta[3])), (3072*Im[PolyLog[4, (-I)*Sqrt[3]]] + 
        (56*(PolyGamma[3, 1/3] - PolyGamma[3, 2/3]))/(9*Sqrt[3]) + 
        (5*I)*Log[5]*(4*L*(L^2 + 27*Log[3]^2 + 9*Log[3]*Log[5] + Log[5]^2) - 
          6*(L^2 + 3*Log[3]^2)*Log[3645] - Log[5]*Log[3645]^2 - 256*Zeta[3]))/
       960}}, "0X0" -> {{0, 0, 0, 0}, {(I/4)*Log[5], -L + Log[5], L, 
      (I/8)*Log[5]}, {((9*I)*Log[5]*(2*L - Log[3645]) + 
        8*Sqrt[3]*(PolyGamma[1, 1/3] - PolyGamma[1, 2/3]))/72, 
      -1/2*(L - Log[5])^2, L^2/2, ((9*I)*Log[5]*(2*L - Log[3645]) + 
        8*Sqrt[3]*(-PolyGamma[1, 1/3] + PolyGamma[1, 2/3]))/144}, 
     {(16*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 + (I/24)*Log[5]*
        (27*Log[3]^2 + 9*Log[3]*Log[5] + Log[5]^2 + 3*L*(L - Log[3645])), 
      -1/6*(L - Log[5])^3 + 2*Zeta[3], L^3/6 - 2*Zeta[3], 
      (-8*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 + (I/48)*Log[5]*
        (27*Log[3]^2 + 9*Log[3]*Log[5] + Log[5]^2 + 3*L*(L - Log[3645]))}, 
     {(-32*Im[PolyLog[4, (-I)*Sqrt[3]]])/5 + 
       (7*(-PolyGamma[3, 1/3] + PolyGamma[3, 2/3]))/(540*Sqrt[3]) + 
       (I/96)*Log[5]*(4*L*(L^2 + 27*Log[3]^2 + 9*Log[3]*Log[5] + Log[5]^2) - 
         6*(L^2 + 3*Log[3]^2)*Log[3645] - Log[5]*Log[3645]^2 - 256*Zeta[3]), 
      -1/24*(L - Log[5])^4 + (8*(L - Log[5])*Zeta[3])/3, 
      (L^4 - 64*L*Zeta[3])/24, (3072*Im[PolyLog[4, (-I)*Sqrt[3]]] + 
        (56*(PolyGamma[3, 1/3] - PolyGamma[3, 2/3]))/(9*Sqrt[3]) + 
        (5*I)*Log[5]*(4*L*(L^2 + 27*Log[3]^2 + 9*Log[3]*Log[5] + Log[5]^2) - 
          6*(L^2 + 3*Log[3]^2)*Log[3645] - Log[5]*Log[3645]^2 - 256*Zeta[3]))/
       960}}, "00X" -> {{0, 0, 0, 0}, {(-1/2*I)*Log[5], 2*(L - Log[5]), 0, 
      (-1/4*I)*Log[5]}, {((-9*I)*Log[5]*(2*L - Log[3645]) + 
        4*Sqrt[3]*(PolyGamma[1, 1/3] - PolyGamma[1, 2/3]))/36, 
      (L - Log[5])^2, 0, ((-9*I)*Log[5]*(2*L - Log[3645]) + 
        4*Sqrt[3]*(-PolyGamma[1, 1/3] + PolyGamma[1, 2/3]))/72}, 
     {(16*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 - (I/12)*Log[5]*
        (27*Log[3]^2 + 9*Log[3]*Log[5] + Log[5]^2 + 3*L*(L - Log[3645])), 
      (L - Log[5])^3/3 - 4*Zeta[3], 0, (-8*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 - 
       (I/24)*Log[5]*(27*Log[3]^2 + 9*Log[3]*Log[5] + Log[5]^2 + 
         3*L*(L - Log[3645]))}, {(-32*Im[PolyLog[4, (-I)*Sqrt[3]]])/5 + 
       (7*(-PolyGamma[3, 1/3] + PolyGamma[3, 2/3]))/(540*Sqrt[3]) - 
       (I/48)*Log[5]*(4*L*(L^2 + 27*Log[3]^2 + 9*Log[3]*Log[5] + Log[5]^2) - 
         6*(L^2 + 3*Log[3]^2)*Log[3645] - Log[5]*Log[3645]^2 - 256*Zeta[3]), 
      ((L - Log[5])^4 + 64*(-L + Log[5])*Zeta[3])/12, 0, 
      (16*Im[PolyLog[4, (-I)*Sqrt[3]]])/5 + 
       (7*(PolyGamma[3, 1/3] - PolyGamma[3, 2/3]))/(1080*Sqrt[3]) + 
       (I/96)*Log[5]*(-4*L*(L^2 + 27*Log[3]^2 + 9*Log[3]*Log[5] + Log[5]^2) + 
         6*(L^2 + 3*Log[3]^2)*Log[3645] + Log[5]*Log[3645]^2 + 
         256*Zeta[3])}}|>, "TopSectorQuotientStatusThroughEpsilonOrder" -> 
  <|"X00" -> False, "0X0" -> False, "00X" -> False|>, 
 "TopSectorQuotientZeroByOrder" -> 
  <|"X00" -> {True, False, False, False, False}, 
   "0X0" -> {True, False, False, False, False}, 
   "00X" -> {True, False, False, False, False}|>, 
 "TopSectorFirstFailureOrder" -> <|"X00" -> 1, "0X0" -> 1, "00X" -> 1|>, 
 "FormalTopSectorDecompositionColumnOrder" -> {"XXX1", "XXX2", "XXX3", 
   "XXX4"}, "FormalTopSectorDecompositionCoefficients" -> 
  <|"X00" -> {{0, 1/3, -1, -1}, {(I/3)*Pi - Log[5]/2, -1/3*L + ((5*I)/9)*Pi, 
      L - (3*I)*Pi, L - (5*I)*Pi - Log[5]}, 
     {(I/3)*L*Pi + Pi^2/9 + (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
           (1 - I*Sqrt[3])]] + (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4, 
      L^2/6 - ((5*I)/9)*L*Pi - Pi^2/9, -1/2*L^2 + (3*I)*L*Pi + (13*Pi^2)/3, 
      -1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - (5*I)*Pi*Log[5] - 
       Log[5]^2/2}, {(-1/6*I)*L^2*Pi - (7*L*Pi^2)/9 + ((19*I)/27)*Pi^3 - 
       4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
       ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
       (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
       ((4*I)/15)*Pi*Log[3]^2 - (L^2*Log[5])/4 + I*L*Pi*Log[5] + 
       (5*Pi^2*Log[5])/6 + (L*Log[5]^2)/4 - (I/2)*Pi*Log[5]^2 - Log[5]^3/12, 
      -1/18*L^3 + ((5*I)/18)*L^2*Pi + (L*Pi^2)/9 + ((8*I)/27)*Pi^3 + 
       (2*Zeta[3])/3, L^3/6 - ((3*I)/2)*L^2*Pi - (13*L*Pi^2)/3 + (4*I)*Pi^3 - 
       2*Zeta[3], L^3/6 - ((5*I)/2)*L^2*Pi - (37*L*Pi^2)/3 + (20*I)*Pi^3 - 
       (L^2*Log[5])/2 + (5*I)*L*Pi*Log[5] + (37*Pi^2*Log[5])/3 + 
       (L*Log[5]^2)/2 - ((5*I)/2)*Pi*Log[5]^2 - Log[5]^3/6 - 2*Zeta[3]}, 
     {(I/18)*L^3*Pi + (7*L^2*Pi^2)/18 - ((5*I)/9)*L*Pi^3 - (2*Pi^4)/9 - 
       ((2*I)/3)*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
       (32*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 - 
       ((64*I)/5)*Im[PolyLog[4, (-I)*Sqrt[3]]] - 
       ((42*I)/5)*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
       4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
       ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]]*Log[3] - 
       (4*Pi^2*Log[3]^2)/15 + (2*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
           (1 - I*Sqrt[3])]]*Log[3]^2 + ((8*I)/45)*Pi*Log[3]^3 + 
       (L^3*Log[5])/12 - (I/2)*L^2*Pi*Log[5] - (5*L*Pi^2*Log[5])/6 + 
       (I/3)*Pi^3*Log[5] - (L^2*Log[5]^2)/8 + (I/2)*L*Pi*Log[5]^2 + 
       (5*Pi^2*Log[5]^2)/12 + (L*Log[5]^3)/12 - (I/6)*Pi*Log[5]^3 - 
       Log[5]^4/48 - ((2*I)/3)*Pi*Zeta[3] - Log[5]*Zeta[3], 
      L^4/72 - ((5*I)/54)*L^3*Pi - (L^2*Pi^2)/18 - ((8*I)/27)*L*Pi^3 + 
       Pi^4/270 - (2*L*Zeta[3])/3 + ((10*I)/9)*Pi*Zeta[3], 
      -1/24*L^4 + (I/2)*L^3*Pi + (13*L^2*Pi^2)/6 - (4*I)*L*Pi^3 - 
       (241*Pi^4)/90 + 2*L*Zeta[3] - (6*I)*Pi*Zeta[3], 
      -1/24*L^4 + ((5*I)/6)*L^3*Pi + (37*L^2*Pi^2)/6 - (20*I)*L*Pi^3 - 
       (2161*Pi^4)/90 + (L^3*Log[5])/6 - ((5*I)/2)*L^2*Pi*Log[5] - 
       (37*L*Pi^2*Log[5])/3 + (20*I)*Pi^3*Log[5] - (L^2*Log[5]^2)/4 + 
       ((5*I)/2)*L*Pi*Log[5]^2 + (37*Pi^2*Log[5]^2)/6 + (L*Log[5]^3)/6 - 
       ((5*I)/6)*Pi*Log[5]^3 - Log[5]^4/24 + 2*L*Zeta[3] - 
       (10*I)*Pi*Zeta[3] - 2*Log[5]*Zeta[3]}}, 
   "0X0" -> {{0, 1/3, 1, -1}, {(I/3)*Pi - Log[5]/2, -1/3*L + ((5*I)/9)*Pi, 
      -L + (3*I)*Pi, L - (5*I)*Pi - Log[5]}, 
     {(I/3)*L*Pi + Pi^2/9 + (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
           (1 - I*Sqrt[3])]] + (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4, 
      L^2/6 - ((5*I)/9)*L*Pi - Pi^2/9, L^2/2 - (3*I)*L*Pi - (13*Pi^2)/3, 
      -1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - (5*I)*Pi*Log[5] - 
       Log[5]^2/2}, {(-1/6*I)*L^2*Pi - (7*L*Pi^2)/9 + ((19*I)/27)*Pi^3 - 
       4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
       ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
       (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
       ((4*I)/15)*Pi*Log[3]^2 - (L^2*Log[5])/4 + I*L*Pi*Log[5] + 
       (5*Pi^2*Log[5])/6 + (L*Log[5]^2)/4 - (I/2)*Pi*Log[5]^2 - Log[5]^3/12, 
      -1/18*L^3 + ((5*I)/18)*L^2*Pi + (L*Pi^2)/9 + ((8*I)/27)*Pi^3 + 
       (2*Zeta[3])/3, -1/6*L^3 + ((3*I)/2)*L^2*Pi + (13*L*Pi^2)/3 - 
       (4*I)*Pi^3 + 2*Zeta[3], L^3/6 - ((5*I)/2)*L^2*Pi - (37*L*Pi^2)/3 + 
       (20*I)*Pi^3 - (L^2*Log[5])/2 + (5*I)*L*Pi*Log[5] + 
       (37*Pi^2*Log[5])/3 + (L*Log[5]^2)/2 - ((5*I)/2)*Pi*Log[5]^2 - 
       Log[5]^3/6 - 2*Zeta[3]}, {(I/18)*L^3*Pi + (7*L^2*Pi^2)/18 - 
       ((5*I)/9)*L*Pi^3 - (2*Pi^4)/9 - ((2*I)/3)*Pi^2*
        Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
       (32*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 - 
       ((64*I)/5)*Im[PolyLog[4, (-I)*Sqrt[3]]] - 
       ((42*I)/5)*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
       4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
       ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]]*Log[3] - 
       (4*Pi^2*Log[3]^2)/15 + (2*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
           (1 - I*Sqrt[3])]]*Log[3]^2 + ((8*I)/45)*Pi*Log[3]^3 + 
       (L^3*Log[5])/12 - (I/2)*L^2*Pi*Log[5] - (5*L*Pi^2*Log[5])/6 + 
       (I/3)*Pi^3*Log[5] - (L^2*Log[5]^2)/8 + (I/2)*L*Pi*Log[5]^2 + 
       (5*Pi^2*Log[5]^2)/12 + (L*Log[5]^3)/12 - (I/6)*Pi*Log[5]^3 - 
       Log[5]^4/48 - ((2*I)/3)*Pi*Zeta[3] - Log[5]*Zeta[3], 
      L^4/72 - ((5*I)/54)*L^3*Pi - (L^2*Pi^2)/18 - ((8*I)/27)*L*Pi^3 + 
       Pi^4/270 - (2*L*Zeta[3])/3 + ((10*I)/9)*Pi*Zeta[3], 
      L^4/24 - (I/2)*L^3*Pi - (13*L^2*Pi^2)/6 + (4*I)*L*Pi^3 + 
       (241*Pi^4)/90 - 2*L*Zeta[3] + (6*I)*Pi*Zeta[3], 
      -1/24*L^4 + ((5*I)/6)*L^3*Pi + (37*L^2*Pi^2)/6 - (20*I)*L*Pi^3 - 
       (2161*Pi^4)/90 + (L^3*Log[5])/6 - ((5*I)/2)*L^2*Pi*Log[5] - 
       (37*L*Pi^2*Log[5])/3 + (20*I)*Pi^3*Log[5] - (L^2*Log[5]^2)/4 + 
       ((5*I)/2)*L*Pi*Log[5]^2 + (37*Pi^2*Log[5]^2)/6 + (L*Log[5]^3)/6 - 
       ((5*I)/6)*Pi*Log[5]^3 - Log[5]^4/24 + 2*L*Zeta[3] - 
       (10*I)*Pi*Zeta[3] - 2*Log[5]*Zeta[3]}}, 
   "00X" -> {{0, -2/3, 0, 2}, {((4*I)/3)*Pi + Log[5], 
      (2*L)/3 - ((10*I)/9)*Pi, 0, -2*L + (10*I)*Pi + 2*Log[5]}, 
     {((-2*I)/3)*L*Pi - (20*Pi^2)/9 + 
       (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - L*Log[5] + 
       (2*I)*Pi*Log[5] + Log[5]^2/2, -1/3*L^2 + ((10*I)/9)*L*Pi + (2*Pi^2)/9, 
      0, L^2 - (10*I)*L*Pi - (74*Pi^2)/3 - 2*L*Log[5] + (10*I)*Pi*Log[5] + 
       Log[5]^2}, {(I/3)*L^2*Pi + (14*L*Pi^2)/9 - ((26*I)/27)*Pi^3 - 
       4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
       ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
       (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
       ((4*I)/15)*Pi*Log[3]^2 + (L^2*Log[5])/2 - (2*I)*L*Pi*Log[5] - 
       (5*Pi^2*Log[5])/3 - (L*Log[5]^2)/2 + I*Pi*Log[5]^2 + Log[5]^3/6, 
      L^3/9 - ((5*I)/9)*L^2*Pi - (2*L*Pi^2)/9 - ((16*I)/27)*Pi^3 - 
       (4*Zeta[3])/3, 0, -1/3*L^3 + (5*I)*L^2*Pi + (74*L*Pi^2)/3 - 
       (40*I)*Pi^3 + L^2*Log[5] - (10*I)*L*Pi*Log[5] - (74*Pi^2*Log[5])/3 - 
       L*Log[5]^2 + (5*I)*Pi*Log[5]^2 + Log[5]^3/3 + 4*Zeta[3]}, 
     {(-1/9*I)*L^3*Pi - (7*L^2*Pi^2)/9 + ((10*I)/9)*L*Pi^3 - (2*Pi^4)/3 - 
       ((2*I)/3)*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
       (32*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 - 
       ((64*I)/5)*Im[PolyLog[4, (-I)*Sqrt[3]]] - 
       ((42*I)/5)*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
       4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
       ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]]*Log[3] - 
       (4*Pi^2*Log[3]^2)/15 + (2*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
           (1 - I*Sqrt[3])]]*Log[3]^2 + ((8*I)/45)*Pi*Log[3]^3 - 
       (L^3*Log[5])/6 + I*L^2*Pi*Log[5] + (5*L*Pi^2*Log[5])/3 - 
       ((2*I)/3)*Pi^3*Log[5] + (L^2*Log[5]^2)/4 - I*L*Pi*Log[5]^2 - 
       (5*Pi^2*Log[5]^2)/6 - (L*Log[5]^3)/6 + (I/3)*Pi*Log[5]^3 + 
       Log[5]^4/24 + ((4*I)/3)*Pi*Zeta[3] + 2*Log[5]*Zeta[3], 
      -1/36*L^4 + ((5*I)/27)*L^3*Pi + (L^2*Pi^2)/9 + ((16*I)/27)*L*Pi^3 - 
       Pi^4/135 + (4*L*Zeta[3])/3 - ((20*I)/9)*Pi*Zeta[3], 0, 
      L^4/12 - ((5*I)/3)*L^3*Pi - (37*L^2*Pi^2)/3 + (40*I)*L*Pi^3 + 
       (2161*Pi^4)/45 - (L^3*Log[5])/3 + (5*I)*L^2*Pi*Log[5] + 
       (74*L*Pi^2*Log[5])/3 - (40*I)*Pi^3*Log[5] + (L^2*Log[5]^2)/2 - 
       (5*I)*L*Pi*Log[5]^2 - (37*Pi^2*Log[5]^2)/3 - (L*Log[5]^3)/3 + 
       ((5*I)/3)*Pi*Log[5]^3 + Log[5]^4/12 - 4*L*Zeta[3] + 
       (20*I)*Pi*Zeta[3] + 4*Log[5]*Zeta[3]}}|>, 
 "FormalTopSectorReconstructionResiduals" -> 
  <|"X00" -> {{0, 0, 0, 0}, 
     {(-1/4*I)*L + (((3*I)/4)*L + Pi/2 - ((3*I)/2)*Log[3])/3 + 
       (I/2)*((I/3)*Pi - Log[5]/2) + (I/4)*(2*Log[3] + Log[5]), 0, 0, 
      (-1/8*I)*L + ((3*I)/4)*(-1/3*L + ((5*I)/9)*Pi) - (13*Pi)/12 + 
       (((3*I)/8)*L + Pi/2 - ((3*I)/2)*Log[3])/3 + 
       (I/4)*(L - (5*I)*Pi - Log[5]) - (I/4)*((I/3)*Pi - Log[5]/2) + 
       (I/8)*(4*Log[3] + Log[5])}, {(-1/8*I)*L^2 + (I/3)*Pi^2 - 
       (-1/3*L + ((5*I)/9)*Pi)*(((-3*I)/4)*L - Pi/2 + ((3*I)/2)*Log[3]) + 
       (6*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - Pi*Log[3])/3 + 
       (((3*I)/8)*L^2 - L*((-3*Pi)/4 + ((9*I)/4)*Log[3]) - 2*Pi*Log[3] - 
         (I/2)*(Pi^2 - 6*Log[3]^2))/3 - (I/2)*Log[3]*((I/3)*Pi - Log[5]/2) + 
       (30*Pi*Log[3] + 13*Pi*Log[5])/12 + (I/24)*(28*Pi^2 - 24*Log[3]^2 - 
         18*Log[3]*Log[5] - 3*Log[5]^2) + (I/2)*((I/3)*L*Pi + Pi^2/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4) - (L - (5*I)*Pi - Log[5])*
        ((-1/4*I)*L - Pi/3 + (I/4)*(2*Log[3] + Log[5])) + 
       L*((-13*Pi)/12 + (I/4)*(3*Log[3] + Log[5])), -L^2 + (5*I)*L*Pi + 
       (71*Pi^2)/6 + L*Log[5] - (9*I)*Pi*Log[5] - Log[5]^2/2 + 
       L*((4*I)*Pi + Log[5]) - (L - (5*I)*Pi - Log[5])*
        (-L + (4*I)*Pi + Log[5]) + (49*Pi^2 - 3*Log[5]^2)/6, 
      -L^2 - (-L + (2*I)*Pi)*(L - (3*I)*Pi) + (5*I)*L*Pi + 6*Pi^2, 
      (-1/16*I)*L^2 - (I/6)*Pi^2 + ((3*I)/4)*(L^2/6 - ((5*I)/9)*L*Pi - 
         Pi^2/9) - (-1/3*L + ((5*I)/9)*Pi)*(((-3*I)/8)*L - Pi/2 + 
         ((3*I)/2)*Log[3]) + 
       (-6*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + Pi*Log[3])/6 + 
       (((3*I)/16)*L^2 - L*((-3*Pi)/8 + ((9*I)/8)*Log[3]) - (5*Pi*Log[3])/4 - 
         ((3*I)/8)*(2*Pi^2 - 5*Log[3]^2))/3 + (I/4)*Log[3]*
        ((I/3)*Pi - Log[5]/2) + (48*Pi*Log[3] + 13*Pi*Log[5])/24 + 
       (I/16)*(28*Pi^2 - 10*Log[3]^2 - 6*Log[3]*Log[5] - Log[5]^2) + 
       (I/4)*(-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - 
         (5*I)*Pi*Log[5] - Log[5]^2/2) - (I/4)*((I/3)*L*Pi + Pi^2/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4) + 
       L*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5])) - (L - (5*I)*Pi - Log[5])*
        ((-1/8*I)*L - (11*Pi)/12 + (I/8)*(4*Log[3] + Log[5]))}, 
     {(-1/24*I)*L^3 - (L^2/6 - ((5*I)/9)*L*Pi - Pi^2/9)*
        (((-3*I)/4)*L - Pi/2 + ((3*I)/2)*Log[3]) + 
       (I/3)*(6*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         Pi^2*Log[3]) + (-10*Pi^3 + 864*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         81*Pi*Log[3]^2)/270 - (-1/3*L + ((5*I)/9)*Pi)*
        (((-3*I)/8)*L^2 + L*((-3*Pi)/4 + ((9*I)/4)*Log[3]) + 2*Pi*Log[3] + 
         (I/2)*(Pi^2 - 6*Log[3]^2)) - (I/12)*(2*Pi^2 - 3*Log[3]^2)*
        ((I/3)*Pi - Log[5]/2) - (I/2)*Log[3]*((I/3)*L*Pi + Pi^2/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4) + 
       (148*Pi^3 - 324*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 39*Pi*Log[5]^2)/
        72 + (I/2)*((-1/6*I)*L^2*Pi - (7*L*Pi^2)/9 + ((19*I)/27)*Pi^3 - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((4*I)/15)*Pi*Log[3]^2 - (L^2*Log[5])/4 + I*L*Pi*Log[5] + 
         (5*Pi^2*Log[5])/6 + (L*Log[5]^2)/4 - (I/2)*Pi*Log[5]^2 - 
         Log[5]^3/12) - (-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - 
         (5*I)*Pi*Log[5] - Log[5]^2/2)*((-1/4*I)*L - Pi/3 + 
         (I/4)*(2*Log[3] + Log[5])) + L^2*((-13*Pi)/24 + 
         (I/8)*(3*Log[3] + Log[5])) + L*((13*(3*Pi*Log[3] + Pi*Log[5]))/12 + 
         (I/24)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) - 
       (L - (5*I)*Pi - Log[5])*((-1/8*I)*L^2 + (30*Pi*Log[3] + 13*Pi*Log[5])/
          12 + (I/24)*(28*Pi^2 - 24*Log[3]^2 - 18*Log[3]*Log[5] - 
           3*Log[5]^2) + L*((-13*Pi)/12 + (I/4)*(3*Log[3] + Log[5]))) + 
       (I/24)*(-140*Pi^2*Log[3] + 26*Log[3]^3 - 56*Pi^2*Log[5] + 
         27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + Log[5]^3 + 48*Zeta[3]) + 
       ((I/8)*L^3 - L^2*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + 
         (-8*Pi^3 + 39*Pi*Log[3]^2)/12 - L*((9*Pi*Log[3])/4 + 
           (I/8)*(8*Pi^2 - 27*Log[3]^2)) - (I/4)*(-10*Pi^2*Log[3] + 
           13*Log[3]^3 + 24*Zeta[3]))/3, ((-5*I)/2)*L^2*Pi - (37*L*Pi^2)/3 + 
       ((119*I)/6)*Pi^3 + L^2*((2*I)*Pi + Log[5]/2) - (L^2*Log[5])/2 + 
       (5*I)*L*Pi*Log[5] + (37*Pi^2*Log[5])/3 + (L*Log[5]^2)/2 - 
       ((5*I)/2)*Pi*Log[5]^2 - Log[5]^3/6 - (-L + (4*I)*Pi + Log[5])*
        (-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - (5*I)*Pi*Log[5] - 
         Log[5]^2/2) - ((2*I)/3)*(17*Pi^3 - 3*Pi*Log[5]^2) + 
       L*((-4*I)*Pi*Log[5] + (49*Pi^2 - 3*Log[5]^2)/6) - 
       (L - (5*I)*Pi - Log[5])*(-1/2*L^2 - (4*I)*Pi*Log[5] + 
         L*((4*I)*Pi + Log[5]) + (49*Pi^2 - 3*Log[5]^2)/6) - (8*Zeta[3])/3 + 
       (-49*Pi^2*Log[5] + Log[5]^3 + 16*Zeta[3])/6, 
      (-1/2*I)*L^2*Pi - (13*L*Pi^2)/6 + ((13*I)/6)*Pi^3 - 
       (L - (3*I)*Pi)*(-1/2*L^2 + (2*I)*L*Pi + (13*Pi^2)/6) - 
       (-L + (2*I)*Pi)*(-1/2*L^2 + (3*I)*L*Pi + (13*Pi^2)/3), 
      (-1/48*I)*L^3 - (L^2/6 - ((5*I)/9)*L*Pi - Pi^2/9)*
        (((-3*I)/8)*L - Pi/2 + ((3*I)/2)*Log[3]) + 
       (I/6)*(-6*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         Pi^2*Log[3]) + (10*Pi^3 - 864*Im[PolyLog[3, (-I)*Sqrt[3]]] - 
         81*Pi*Log[3]^2)/540 - (-1/3*L + ((5*I)/9)*Pi)*
        (((-3*I)/16)*L^2 + L*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + 
         (5*Pi*Log[3])/4 + ((3*I)/8)*(2*Pi^2 - 5*Log[3]^2)) - 
       (I/24)*(-2*Pi^2 + 3*Log[3]^2)*((I/3)*Pi - Log[5]/2) + 
       (I/4)*Log[3]*((I/3)*L*Pi + Pi^2/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4) + 
       (328*Pi^3 - 378*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 39*Pi*Log[5]^2)/
        144 - (I/4)*((-1/6*I)*L^2*Pi - (7*L*Pi^2)/9 + ((19*I)/27)*Pi^3 - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((4*I)/15)*Pi*Log[3]^2 - (L^2*Log[5])/4 + I*L*Pi*Log[5] + 
         (5*Pi^2*Log[5])/6 + (L*Log[5]^2)/4 - (I/2)*Pi*Log[5]^2 - 
         Log[5]^3/12) + L^2*((-13*Pi)/48 + (I/16)*(3*Log[3] + Log[5])) - 
       (-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - (5*I)*Pi*Log[5] - 
         Log[5]^2/2)*((-1/8*I)*L - (11*Pi)/12 + (I/8)*(4*Log[3] + Log[5])) + 
       L*((13*(3*Pi*Log[3] + Pi*Log[5]))/24 + (I/48)*(56*Pi^2 - 27*Log[3]^2 - 
           18*Log[3]*Log[5] - 3*Log[5]^2)) - (L - (5*I)*Pi - Log[5])*
        ((-1/16*I)*L^2 + (48*Pi*Log[3] + 13*Pi*Log[5])/24 + 
         (I/16)*(28*Pi^2 - 10*Log[3]^2 - 6*Log[3]*Log[5] - Log[5]^2) + 
         L*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5]))) + 
       (I/4)*(L^3/6 - ((5*I)/2)*L^2*Pi - (37*L*Pi^2)/3 + (20*I)*Pi^3 - 
         (L^2*Log[5])/2 + (5*I)*L*Pi*Log[5] + (37*Pi^2*Log[5])/3 + 
         (L*Log[5]^2)/2 - ((5*I)/2)*Pi*Log[5]^2 - Log[5]^3/6 - 2*Zeta[3]) + 
       ((3*I)/4)*(-1/18*L^3 + ((5*I)/18)*L^2*Pi + (L*Pi^2)/9 + 
         ((8*I)/27)*Pi^3 + (2*Zeta[3])/3) + (I/48)*(-196*Pi^2*Log[3] + 
         28*Log[3]^3 - 56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 
         9*Log[3]*Log[5]^2 + Log[5]^3 + 80*Zeta[3]) + 
       ((I/16)*L^3 - L^2*((-3*Pi)/16 + ((9*I)/16)*Log[3]) + 
         (-5*Pi^3 + 21*Pi*Log[3]^2)/12 - L*((9*Pi*Log[3])/8 + 
           (I/16)*(8*Pi^2 - 27*Log[3]^2)) - (I/4)*(-7*Pi^2*Log[3] + 
           7*Log[3]^3 + 20*Zeta[3]))/3}, 
     {(-1/96*I)*L^4 + (I/270)*(20*Pi^4 + 
         864*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]] + 81*Pi^2*Log[3]^2) - 
       (L^2/6 - ((5*I)/9)*L*Pi - Pi^2/9)*(((-3*I)/8)*L^2 + 
         L*((-3*Pi)/4 + ((9*I)/4)*Log[3]) + 2*Pi*Log[3] + 
         (I/2)*(Pi^2 - 6*Log[3]^2)) - (I/12)*(2*Pi^2 - 3*Log[3]^2)*
        ((I/3)*L*Pi + Pi^2/9 + (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] + (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4) - 
       (I/2)*Log[3]*((-1/6*I)*L^2*Pi - (7*L*Pi^2)/9 + ((19*I)/27)*Pi^3 - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((4*I)/15)*Pi*Log[3]^2 - (L^2*Log[5])/4 + I*L*Pi*Log[5] + 
         (5*Pi^2*Log[5])/6 + (L*Log[5]^2)/4 - (I/2)*Pi*Log[5]^2 - 
         Log[5]^3/12) + L^3*((-13*Pi)/72 + (I/24)*(3*Log[3] + Log[5])) + 
       L^2*((13*(3*Pi*Log[3] + Pi*Log[5]))/24 + 
         (I/48)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) - 
       (-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - (5*I)*Pi*Log[5] - 
         Log[5]^2/2)*((-1/8*I)*L^2 + (30*Pi*Log[3] + 13*Pi*Log[5])/12 + 
         (I/24)*(28*Pi^2 - 24*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2) + 
         L*((-13*Pi)/12 + (I/4)*(3*Log[3] + Log[5]))) - 
       ((-1/4*I)*L - Pi/3 + (I/4)*(2*Log[3] + Log[5]))*
        (L^3/6 - ((5*I)/2)*L^2*Pi - (37*L*Pi^2)/3 + (20*I)*Pi^3 - 
         (L^2*Log[5])/2 + (5*I)*L*Pi*Log[5] + (37*Pi^2*Log[5])/3 + 
         (L*Log[5]^2)/2 - ((5*I)/2)*Pi*Log[5]^2 - Log[5]^3/6 - 2*Zeta[3]) - 
       (((-3*I)/4)*L - Pi/2 + ((3*I)/2)*Log[3])*(-1/18*L^3 + 
         ((5*I)/18)*L^2*Pi + (L*Pi^2)/9 + ((8*I)/27)*Pi^3 + (2*Zeta[3])/3) - 
       (I/12)*((I/3)*Pi - Log[5]/2)*(-2*Pi^2*Log[3] + Log[3]^3 + 
         16*Zeta[3]) + (-270*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] - 1728*Im[PolyLog[4, (-I)*Sqrt[3]]] - 
         1134*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         10*Pi^3*Log[3] - 27*Pi*Log[3]^3 - 240*Pi*Zeta[3])/270 + 
       (-624*Pi^3*Log[3] + 342*Pi*Log[3]^3 - 238*Pi^3*Log[5] + 
         351*Pi*Log[3]^2*Log[5] + 117*Pi*Log[3]*Log[5]^2 + 13*Pi*Log[5]^3 + 
         688*Pi*Zeta[3])/72 + (I/288)*(-704*Pi^4 + 2856*Pi^2*Log[3]^2 - 
         240*Log[3]^4 + 2016*Pi^2*Log[3]*Log[5] - 324*Log[3]^3*Log[5] + 
         336*Pi^2*Log[5]^2 - 162*Log[3]^2*Log[5]^2 - 36*Log[3]*Log[5]^3 - 
         3*Log[5]^4 - 2112*Log[3]*Zeta[3] - 768*Log[5]*Zeta[3]) + 
       (I/2)*((I/18)*L^3*Pi + (7*L^2*Pi^2)/18 - ((5*I)/9)*L*Pi^3 - 
         (2*Pi^4)/9 - ((2*I)/3)*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] - (32*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 - 
         ((64*I)/5)*Im[PolyLog[4, (-I)*Sqrt[3]]] - ((42*I)/5)*
          Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]]*Log[3] - 
         (4*Pi^2*Log[3]^2)/15 + (2*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]]*Log[3]^2 + ((8*I)/45)*Pi*Log[3]^3 + 
         (L^3*Log[5])/12 - (I/2)*L^2*Pi*Log[5] - (5*L*Pi^2*Log[5])/6 + 
         (I/3)*Pi^3*Log[5] - (L^2*Log[5]^2)/8 + (I/2)*L*Pi*Log[5]^2 + 
         (5*Pi^2*Log[5]^2)/12 + (L*Log[5]^3)/12 - (I/6)*Pi*Log[5]^3 - 
         Log[5]^4/48 - ((2*I)/3)*Pi*Zeta[3] - Log[5]*Zeta[3]) - 
       (-1/3*L + ((5*I)/9)*Pi)*((-1/8*I)*L^3 + 
         L^2*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + (8*Pi^3 - 39*Pi*Log[3]^2)/12 + 
         L*((9*Pi*Log[3])/4 + (I/8)*(8*Pi^2 - 27*Log[3]^2)) + 
         (I/4)*(-10*Pi^2*Log[3] + 13*Log[3]^3 + 24*Zeta[3])) - 
       (L - (5*I)*Pi - Log[5])*((-1/24*I)*L^3 + (148*Pi^3 - 324*Pi*Log[3]^2 - 
           234*Pi*Log[3]*Log[5] - 39*Pi*Log[5]^2)/72 + 
         L^2*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5])) + 
         L*((13*(3*Pi*Log[3] + Pi*Log[5]))/12 + (I/24)*(56*Pi^2 - 
             27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) + 
         (I/24)*(-140*Pi^2*Log[3] + 26*Log[3]^3 - 56*Pi^2*Log[5] + 
           27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + Log[5]^3 + 48*Zeta[3])) + 
       L*((238*Pi^3 - 351*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
           39*Pi*Log[5]^2)/72 + (I/24)*(-168*Pi^2*Log[3] + 27*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 64*Zeta[3])) + 
       ((I/32)*L^4 - L^3*(-1/8*Pi + ((3*I)/8)*Log[3]) - 
         L^2*((9*Pi*Log[3])/8 + (I/16)*(8*Pi^2 - 27*Log[3]^2)) + 
         (13*Pi^3*Log[3] - 20*Pi*Log[3]^3 - 44*Pi*Zeta[3])/6 - 
         (I/12)*(-4*Pi^4 + 51*Pi^2*Log[3]^2 - 30*Log[3]^4 - 
           264*Log[3]*Zeta[3]) - L*((3*(2*Pi^3 - 9*Pi*Log[3]^2))/8 + 
           (I/8)*(-24*Pi^2*Log[3] + 27*Log[3]^3 + 64*Zeta[3])))/3, 
      -1/12*L^4 + ((5*I)/6)*L^3*Pi + (37*L^2*Pi^2)/6 - (20*I)*L*Pi^3 - 
       (8629*Pi^4)/360 + L^3*(((2*I)/3)*Pi + Log[5]/6) + (L^3*Log[5])/6 - 
       ((5*I)/2)*L^2*Pi*Log[5] - (37*L*Pi^2*Log[5])/3 + (20*I)*Pi^3*Log[5] - 
       (L^2*Log[5]^2)/4 + ((5*I)/2)*L*Pi*Log[5]^2 + (37*Pi^2*Log[5]^2)/6 + 
       (L*Log[5]^3)/6 - ((5*I)/6)*Pi*Log[5]^3 - Log[5]^4/24 + 
       L^2*((-2*I)*Pi*Log[5] + (49*Pi^2 - 3*Log[5]^2)/12) - 
       (-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - (5*I)*Pi*Log[5] - 
         Log[5]^2/2)*(-1/2*L^2 - (4*I)*Pi*Log[5] + L*((4*I)*Pi + Log[5]) + 
         (49*Pi^2 - 3*Log[5]^2)/6) - (-L + (4*I)*Pi + Log[5])*
        (L^3/6 - ((5*I)/2)*L^2*Pi - (37*L*Pi^2)/3 + (20*I)*Pi^3 - 
         (L^2*Log[5])/2 + (5*I)*L*Pi*Log[5] + (37*Pi^2*Log[5])/3 + 
         (L*Log[5]^2)/2 - ((5*I)/2)*Pi*Log[5]^2 - Log[5]^3/6 - 2*Zeta[3]) + 
       2*L*Zeta[3] - ((32*I)/3)*Pi*Zeta[3] - 2*Log[5]*Zeta[3] + 
       ((2*I)/3)*(17*Pi^3*Log[5] - Pi*Log[5]^3 - 16*Pi*Zeta[3]) + 
       (-1437*Pi^4 + 490*Pi^2*Log[5]^2 - 5*Log[5]^4 - 320*Log[5]*Zeta[3])/
        120 + L*(((-2*I)/3)*(17*Pi^3 - 3*Pi*Log[5]^2) + 
         (-49*Pi^2*Log[5] + Log[5]^3 + 16*Zeta[3])/6) - 
       (L - (5*I)*Pi - Log[5])*(-1/6*L^3 + L^2*((2*I)*Pi + Log[5]/2) - 
         ((2*I)/3)*(17*Pi^3 - 3*Pi*Log[5]^2) + 
         L*((-4*I)*Pi*Log[5] + (49*Pi^2 - 3*Log[5]^2)/6) + 
         (-49*Pi^2*Log[5] + Log[5]^3 + 16*Zeta[3])/6), 
      -1/12*L^4 + ((5*I)/6)*L^3*Pi + (13*L^2*Pi^2)/4 - (4*I)*L*Pi^3 - 
       (65*Pi^4)/18 - (-1/2*L^2 + (2*I)*L*Pi + (13*Pi^2)/6)*
        (-1/2*L^2 + (3*I)*L*Pi + (13*Pi^2)/3) - (-L + (2*I)*Pi)*
        (L^3/6 - ((3*I)/2)*L^2*Pi - (13*L*Pi^2)/3 + (4*I)*Pi^3 - 2*Zeta[3]) + 
       2*L*Zeta[3] - (12*I)*Pi*Zeta[3] + L*(((-5*I)/3)*Pi^3 + 
         (8*Zeta[3])/3) - (L - (3*I)*Pi)*(-1/6*L^3 + I*L^2*Pi + 
         (13*L*Pi^2)/6 - ((5*I)/3)*Pi^3 + (8*Zeta[3])/3), 
      (-1/192*I)*L^4 + (I/540)*(-20*Pi^4 - 
         864*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]] - 81*Pi^2*Log[3]^2) - 
       (L^2/6 - ((5*I)/9)*L*Pi - Pi^2/9)*(((-3*I)/16)*L^2 + 
         L*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + (5*Pi*Log[3])/4 + 
         ((3*I)/8)*(2*Pi^2 - 5*Log[3]^2)) - (I/24)*(-2*Pi^2 + 3*Log[3]^2)*
        ((I/3)*L*Pi + Pi^2/9 + (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] + (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4) + 
       (I/4)*Log[3]*((-1/6*I)*L^2*Pi - (7*L*Pi^2)/9 + ((19*I)/27)*Pi^3 - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((4*I)/15)*Pi*Log[3]^2 - (L^2*Log[5])/4 + I*L*Pi*Log[5] + 
         (5*Pi^2*Log[5])/6 + (L*Log[5]^2)/4 - (I/2)*Pi*Log[5]^2 - 
         Log[5]^3/12) + L^3*((-13*Pi)/144 + (I/48)*(3*Log[3] + Log[5])) + 
       L^2*((13*(3*Pi*Log[3] + Pi*Log[5]))/48 + 
         (I/96)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) - 
       (-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - (5*I)*Pi*Log[5] - 
         Log[5]^2/2)*((-1/16*I)*L^2 + (48*Pi*Log[3] + 13*Pi*Log[5])/24 + 
         (I/16)*(28*Pi^2 - 10*Log[3]^2 - 6*Log[3]*Log[5] - Log[5]^2) + 
         L*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5]))) - 
       (I/24)*((I/3)*Pi - Log[5]/2)*(2*Pi^2*Log[3] - Log[3]^3 - 16*Zeta[3]) - 
       ((-1/8*I)*L - (11*Pi)/12 + (I/8)*(4*Log[3] + Log[5]))*
        (L^3/6 - ((5*I)/2)*L^2*Pi - (37*L*Pi^2)/3 + (20*I)*Pi^3 - 
         (L^2*Log[5])/2 + (5*I)*L*Pi*Log[5] + (37*Pi^2*Log[5])/3 + 
         (L*Log[5]^2)/2 - ((5*I)/2)*Pi*Log[5]^2 - Log[5]^3/6 - 2*Zeta[3]) - 
       (((-3*I)/8)*L - Pi/2 + ((3*I)/2)*Log[3])*(-1/18*L^3 + 
         ((5*I)/18)*L^2*Pi + (L*Pi^2)/9 + ((8*I)/27)*Pi^3 + (2*Zeta[3])/3) + 
       ((3*I)/4)*(L^4/72 - ((5*I)/54)*L^3*Pi - (L^2*Pi^2)/18 - 
         ((8*I)/27)*L*Pi^3 + Pi^4/270 - (2*L*Zeta[3])/3 + 
         ((10*I)/9)*Pi*Zeta[3]) + 
       (270*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         1728*Im[PolyLog[4, (-I)*Sqrt[3]]] + 
         1134*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         10*Pi^3*Log[3] + 27*Pi*Log[3]^3 + 240*Pi*Zeta[3])/540 + 
       (-804*Pi^3*Log[3] + 360*Pi*Log[3]^3 - 238*Pi^3*Log[5] + 
         351*Pi*Log[3]^2*Log[5] + 117*Pi*Log[3]*Log[5]^2 + 13*Pi*Log[5]^3 + 
         976*Pi*Zeta[3])/144 + (I/2880)*(-6472*Pi^4 + 15960*Pi^2*Log[3]^2 - 
         1230*Log[3]^4 + 10080*Pi^2*Log[3]*Log[5] - 1620*Log[3]^3*Log[5] + 
         1680*Pi^2*Log[5]^2 - 810*Log[3]^2*Log[5]^2 - 180*Log[3]*Log[5]^3 - 
         15*Log[5]^4 - 12480*Log[3]*Zeta[3] - 3840*Log[5]*Zeta[3]) + 
       (I/4)*(-1/24*L^4 + ((5*I)/6)*L^3*Pi + (37*L^2*Pi^2)/6 - 
         (20*I)*L*Pi^3 - (2161*Pi^4)/90 + (L^3*Log[5])/6 - 
         ((5*I)/2)*L^2*Pi*Log[5] - (37*L*Pi^2*Log[5])/3 + 
         (20*I)*Pi^3*Log[5] - (L^2*Log[5]^2)/4 + ((5*I)/2)*L*Pi*Log[5]^2 + 
         (37*Pi^2*Log[5]^2)/6 + (L*Log[5]^3)/6 - ((5*I)/6)*Pi*Log[5]^3 - 
         Log[5]^4/24 + 2*L*Zeta[3] - (10*I)*Pi*Zeta[3] - 2*Log[5]*Zeta[3]) - 
       (I/4)*((I/18)*L^3*Pi + (7*L^2*Pi^2)/18 - ((5*I)/9)*L*Pi^3 - 
         (2*Pi^4)/9 - ((2*I)/3)*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] - (32*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 - 
         ((64*I)/5)*Im[PolyLog[4, (-I)*Sqrt[3]]] - ((42*I)/5)*
          Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]]*Log[3] - 
         (4*Pi^2*Log[3]^2)/15 + (2*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]]*Log[3]^2 + ((8*I)/45)*Pi*Log[3]^3 + 
         (L^3*Log[5])/12 - (I/2)*L^2*Pi*Log[5] - (5*L*Pi^2*Log[5])/6 + 
         (I/3)*Pi^3*Log[5] - (L^2*Log[5]^2)/8 + (I/2)*L*Pi*Log[5]^2 + 
         (5*Pi^2*Log[5]^2)/12 + (L*Log[5]^3)/12 - (I/6)*Pi*Log[5]^3 - 
         Log[5]^4/48 - ((2*I)/3)*Pi*Zeta[3] - Log[5]*Zeta[3]) - 
       (-1/3*L + ((5*I)/9)*Pi)*((-1/16*I)*L^3 + 
         L^2*((-3*Pi)/16 + ((9*I)/16)*Log[3]) + (5*Pi^3 - 21*Pi*Log[3]^2)/
          12 + L*((9*Pi*Log[3])/8 + (I/16)*(8*Pi^2 - 27*Log[3]^2)) + 
         (I/4)*(-7*Pi^2*Log[3] + 7*Log[3]^3 + 20*Zeta[3])) + 
       L*((238*Pi^3 - 351*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
           39*Pi*Log[5]^2)/144 + (I/48)*(-168*Pi^2*Log[3] + 27*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 64*Zeta[3])) - (L - (5*I)*Pi - Log[5])*
        ((-1/48*I)*L^3 + (328*Pi^3 - 378*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
           39*Pi*Log[5]^2)/144 + L^2*((-13*Pi)/48 + 
           (I/16)*(3*Log[3] + Log[5])) + L*((13*(3*Pi*Log[3] + Pi*Log[5]))/
            24 + (I/48)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 
             3*Log[5]^2)) + (I/48)*(-196*Pi^2*Log[3] + 28*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 80*Zeta[3])) + 
       ((I/64)*L^4 - L^3*(-1/16*Pi + ((3*I)/16)*Log[3]) - 
         L^2*((9*Pi*Log[3])/16 + (I/32)*(8*Pi^2 - 27*Log[3]^2)) + 
         (28*Pi^3*Log[3] - 41*Pi*Log[3]^3 - 104*Pi*Zeta[3])/24 - 
         (I/480)*(-116*Pi^4 + 1140*Pi^2*Log[3]^2 - 615*Log[3]^4 - 
           6240*Log[3]*Zeta[3]) - L*((3*(2*Pi^3 - 9*Pi*Log[3]^2))/16 + 
           (I/16)*(-24*Pi^2*Log[3] + 27*Log[3]^3 + 64*Zeta[3])))/3}}, 
   "0X0" -> {{0, 0, 0, 0}, 
     {(-1/4*I)*L + (((3*I)/4)*L + Pi/2 - ((3*I)/2)*Log[3])/3 + 
       (I/2)*((I/3)*Pi - Log[5]/2) + (I/4)*(2*Log[3] + Log[5]), 0, 0, 
      (-1/8*I)*L + ((3*I)/4)*(-1/3*L + ((5*I)/9)*Pi) - (13*Pi)/12 + 
       (((3*I)/8)*L + Pi/2 - ((3*I)/2)*Log[3])/3 + 
       (I/4)*(L - (5*I)*Pi - Log[5]) - (I/4)*((I/3)*Pi - Log[5]/2) + 
       (I/8)*(4*Log[3] + Log[5])}, {(-1/8*I)*L^2 + (I/3)*Pi^2 - 
       (-1/3*L + ((5*I)/9)*Pi)*(((-3*I)/4)*L - Pi/2 + ((3*I)/2)*Log[3]) + 
       (6*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - Pi*Log[3])/3 + 
       (((3*I)/8)*L^2 - L*((-3*Pi)/4 + ((9*I)/4)*Log[3]) - 2*Pi*Log[3] - 
         (I/2)*(Pi^2 - 6*Log[3]^2))/3 - (I/2)*Log[3]*((I/3)*Pi - Log[5]/2) + 
       (30*Pi*Log[3] + 13*Pi*Log[5])/12 + (I/24)*(28*Pi^2 - 24*Log[3]^2 - 
         18*Log[3]*Log[5] - 3*Log[5]^2) + (I/2)*((I/3)*L*Pi + Pi^2/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4) - (L - (5*I)*Pi - Log[5])*
        ((-1/4*I)*L - Pi/3 + (I/4)*(2*Log[3] + Log[5])) + 
       L*((-13*Pi)/12 + (I/4)*(3*Log[3] + Log[5])), -L^2 + (5*I)*L*Pi + 
       (71*Pi^2)/6 + L*Log[5] - (9*I)*Pi*Log[5] - Log[5]^2/2 + 
       L*((4*I)*Pi + Log[5]) - (L - (5*I)*Pi - Log[5])*
        (-L + (4*I)*Pi + Log[5]) + (49*Pi^2 - 3*Log[5]^2)/6, 
      L^2 - (-L + (2*I)*Pi)*(-L + (3*I)*Pi) - (5*I)*L*Pi - 6*Pi^2, 
      (-1/16*I)*L^2 - (I/6)*Pi^2 + ((3*I)/4)*(L^2/6 - ((5*I)/9)*L*Pi - 
         Pi^2/9) - (-1/3*L + ((5*I)/9)*Pi)*(((-3*I)/8)*L - Pi/2 + 
         ((3*I)/2)*Log[3]) + 
       (-6*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + Pi*Log[3])/6 + 
       (((3*I)/16)*L^2 - L*((-3*Pi)/8 + ((9*I)/8)*Log[3]) - (5*Pi*Log[3])/4 - 
         ((3*I)/8)*(2*Pi^2 - 5*Log[3]^2))/3 + (I/4)*Log[3]*
        ((I/3)*Pi - Log[5]/2) + (48*Pi*Log[3] + 13*Pi*Log[5])/24 + 
       (I/16)*(28*Pi^2 - 10*Log[3]^2 - 6*Log[3]*Log[5] - Log[5]^2) + 
       (I/4)*(-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - 
         (5*I)*Pi*Log[5] - Log[5]^2/2) - (I/4)*((I/3)*L*Pi + Pi^2/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4) + 
       L*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5])) - (L - (5*I)*Pi - Log[5])*
        ((-1/8*I)*L - (11*Pi)/12 + (I/8)*(4*Log[3] + Log[5]))}, 
     {(-1/24*I)*L^3 - (L^2/6 - ((5*I)/9)*L*Pi - Pi^2/9)*
        (((-3*I)/4)*L - Pi/2 + ((3*I)/2)*Log[3]) + 
       (I/3)*(6*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         Pi^2*Log[3]) + (-10*Pi^3 + 864*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         81*Pi*Log[3]^2)/270 - (-1/3*L + ((5*I)/9)*Pi)*
        (((-3*I)/8)*L^2 + L*((-3*Pi)/4 + ((9*I)/4)*Log[3]) + 2*Pi*Log[3] + 
         (I/2)*(Pi^2 - 6*Log[3]^2)) - (I/12)*(2*Pi^2 - 3*Log[3]^2)*
        ((I/3)*Pi - Log[5]/2) - (I/2)*Log[3]*((I/3)*L*Pi + Pi^2/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4) + 
       (148*Pi^3 - 324*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 39*Pi*Log[5]^2)/
        72 + (I/2)*((-1/6*I)*L^2*Pi - (7*L*Pi^2)/9 + ((19*I)/27)*Pi^3 - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((4*I)/15)*Pi*Log[3]^2 - (L^2*Log[5])/4 + I*L*Pi*Log[5] + 
         (5*Pi^2*Log[5])/6 + (L*Log[5]^2)/4 - (I/2)*Pi*Log[5]^2 - 
         Log[5]^3/12) - (-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - 
         (5*I)*Pi*Log[5] - Log[5]^2/2)*((-1/4*I)*L - Pi/3 + 
         (I/4)*(2*Log[3] + Log[5])) + L^2*((-13*Pi)/24 + 
         (I/8)*(3*Log[3] + Log[5])) + L*((13*(3*Pi*Log[3] + Pi*Log[5]))/12 + 
         (I/24)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) - 
       (L - (5*I)*Pi - Log[5])*((-1/8*I)*L^2 + (30*Pi*Log[3] + 13*Pi*Log[5])/
          12 + (I/24)*(28*Pi^2 - 24*Log[3]^2 - 18*Log[3]*Log[5] - 
           3*Log[5]^2) + L*((-13*Pi)/12 + (I/4)*(3*Log[3] + Log[5]))) + 
       (I/24)*(-140*Pi^2*Log[3] + 26*Log[3]^3 - 56*Pi^2*Log[5] + 
         27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + Log[5]^3 + 48*Zeta[3]) + 
       ((I/8)*L^3 - L^2*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + 
         (-8*Pi^3 + 39*Pi*Log[3]^2)/12 - L*((9*Pi*Log[3])/4 + 
           (I/8)*(8*Pi^2 - 27*Log[3]^2)) - (I/4)*(-10*Pi^2*Log[3] + 
           13*Log[3]^3 + 24*Zeta[3]))/3, ((-5*I)/2)*L^2*Pi - (37*L*Pi^2)/3 + 
       ((119*I)/6)*Pi^3 + L^2*((2*I)*Pi + Log[5]/2) - (L^2*Log[5])/2 + 
       (5*I)*L*Pi*Log[5] + (37*Pi^2*Log[5])/3 + (L*Log[5]^2)/2 - 
       ((5*I)/2)*Pi*Log[5]^2 - Log[5]^3/6 - (-L + (4*I)*Pi + Log[5])*
        (-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - (5*I)*Pi*Log[5] - 
         Log[5]^2/2) - ((2*I)/3)*(17*Pi^3 - 3*Pi*Log[5]^2) + 
       L*((-4*I)*Pi*Log[5] + (49*Pi^2 - 3*Log[5]^2)/6) - 
       (L - (5*I)*Pi - Log[5])*(-1/2*L^2 - (4*I)*Pi*Log[5] + 
         L*((4*I)*Pi + Log[5]) + (49*Pi^2 - 3*Log[5]^2)/6) - (8*Zeta[3])/3 + 
       (-49*Pi^2*Log[5] + Log[5]^3 + 16*Zeta[3])/6, 
      (I/2)*L^2*Pi + (13*L*Pi^2)/6 - ((13*I)/6)*Pi^3 - 
       (-L + (2*I)*Pi)*(L^2/2 - (3*I)*L*Pi - (13*Pi^2)/3) - 
       (-L + (3*I)*Pi)*(-1/2*L^2 + (2*I)*L*Pi + (13*Pi^2)/6), 
      (-1/48*I)*L^3 - (L^2/6 - ((5*I)/9)*L*Pi - Pi^2/9)*
        (((-3*I)/8)*L - Pi/2 + ((3*I)/2)*Log[3]) + 
       (I/6)*(-6*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         Pi^2*Log[3]) + (10*Pi^3 - 864*Im[PolyLog[3, (-I)*Sqrt[3]]] - 
         81*Pi*Log[3]^2)/540 - (-1/3*L + ((5*I)/9)*Pi)*
        (((-3*I)/16)*L^2 + L*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + 
         (5*Pi*Log[3])/4 + ((3*I)/8)*(2*Pi^2 - 5*Log[3]^2)) - 
       (I/24)*(-2*Pi^2 + 3*Log[3]^2)*((I/3)*Pi - Log[5]/2) + 
       (I/4)*Log[3]*((I/3)*L*Pi + Pi^2/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4) + 
       (328*Pi^3 - 378*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 39*Pi*Log[5]^2)/
        144 - (I/4)*((-1/6*I)*L^2*Pi - (7*L*Pi^2)/9 + ((19*I)/27)*Pi^3 - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((4*I)/15)*Pi*Log[3]^2 - (L^2*Log[5])/4 + I*L*Pi*Log[5] + 
         (5*Pi^2*Log[5])/6 + (L*Log[5]^2)/4 - (I/2)*Pi*Log[5]^2 - 
         Log[5]^3/12) + L^2*((-13*Pi)/48 + (I/16)*(3*Log[3] + Log[5])) - 
       (-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - (5*I)*Pi*Log[5] - 
         Log[5]^2/2)*((-1/8*I)*L - (11*Pi)/12 + (I/8)*(4*Log[3] + Log[5])) + 
       L*((13*(3*Pi*Log[3] + Pi*Log[5]))/24 + (I/48)*(56*Pi^2 - 27*Log[3]^2 - 
           18*Log[3]*Log[5] - 3*Log[5]^2)) - (L - (5*I)*Pi - Log[5])*
        ((-1/16*I)*L^2 + (48*Pi*Log[3] + 13*Pi*Log[5])/24 + 
         (I/16)*(28*Pi^2 - 10*Log[3]^2 - 6*Log[3]*Log[5] - Log[5]^2) + 
         L*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5]))) + 
       (I/4)*(L^3/6 - ((5*I)/2)*L^2*Pi - (37*L*Pi^2)/3 + (20*I)*Pi^3 - 
         (L^2*Log[5])/2 + (5*I)*L*Pi*Log[5] + (37*Pi^2*Log[5])/3 + 
         (L*Log[5]^2)/2 - ((5*I)/2)*Pi*Log[5]^2 - Log[5]^3/6 - 2*Zeta[3]) + 
       ((3*I)/4)*(-1/18*L^3 + ((5*I)/18)*L^2*Pi + (L*Pi^2)/9 + 
         ((8*I)/27)*Pi^3 + (2*Zeta[3])/3) + (I/48)*(-196*Pi^2*Log[3] + 
         28*Log[3]^3 - 56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 
         9*Log[3]*Log[5]^2 + Log[5]^3 + 80*Zeta[3]) + 
       ((I/16)*L^3 - L^2*((-3*Pi)/16 + ((9*I)/16)*Log[3]) + 
         (-5*Pi^3 + 21*Pi*Log[3]^2)/12 - L*((9*Pi*Log[3])/8 + 
           (I/16)*(8*Pi^2 - 27*Log[3]^2)) - (I/4)*(-7*Pi^2*Log[3] + 
           7*Log[3]^3 + 20*Zeta[3]))/3}, 
     {(-1/96*I)*L^4 + (I/270)*(20*Pi^4 + 
         864*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]] + 81*Pi^2*Log[3]^2) - 
       (L^2/6 - ((5*I)/9)*L*Pi - Pi^2/9)*(((-3*I)/8)*L^2 + 
         L*((-3*Pi)/4 + ((9*I)/4)*Log[3]) + 2*Pi*Log[3] + 
         (I/2)*(Pi^2 - 6*Log[3]^2)) - (I/12)*(2*Pi^2 - 3*Log[3]^2)*
        ((I/3)*L*Pi + Pi^2/9 + (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] + (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4) - 
       (I/2)*Log[3]*((-1/6*I)*L^2*Pi - (7*L*Pi^2)/9 + ((19*I)/27)*Pi^3 - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((4*I)/15)*Pi*Log[3]^2 - (L^2*Log[5])/4 + I*L*Pi*Log[5] + 
         (5*Pi^2*Log[5])/6 + (L*Log[5]^2)/4 - (I/2)*Pi*Log[5]^2 - 
         Log[5]^3/12) + L^3*((-13*Pi)/72 + (I/24)*(3*Log[3] + Log[5])) + 
       L^2*((13*(3*Pi*Log[3] + Pi*Log[5]))/24 + 
         (I/48)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) - 
       (-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - (5*I)*Pi*Log[5] - 
         Log[5]^2/2)*((-1/8*I)*L^2 + (30*Pi*Log[3] + 13*Pi*Log[5])/12 + 
         (I/24)*(28*Pi^2 - 24*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2) + 
         L*((-13*Pi)/12 + (I/4)*(3*Log[3] + Log[5]))) - 
       ((-1/4*I)*L - Pi/3 + (I/4)*(2*Log[3] + Log[5]))*
        (L^3/6 - ((5*I)/2)*L^2*Pi - (37*L*Pi^2)/3 + (20*I)*Pi^3 - 
         (L^2*Log[5])/2 + (5*I)*L*Pi*Log[5] + (37*Pi^2*Log[5])/3 + 
         (L*Log[5]^2)/2 - ((5*I)/2)*Pi*Log[5]^2 - Log[5]^3/6 - 2*Zeta[3]) - 
       (((-3*I)/4)*L - Pi/2 + ((3*I)/2)*Log[3])*(-1/18*L^3 + 
         ((5*I)/18)*L^2*Pi + (L*Pi^2)/9 + ((8*I)/27)*Pi^3 + (2*Zeta[3])/3) - 
       (I/12)*((I/3)*Pi - Log[5]/2)*(-2*Pi^2*Log[3] + Log[3]^3 + 
         16*Zeta[3]) + (-270*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] - 1728*Im[PolyLog[4, (-I)*Sqrt[3]]] - 
         1134*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         10*Pi^3*Log[3] - 27*Pi*Log[3]^3 - 240*Pi*Zeta[3])/270 + 
       (-624*Pi^3*Log[3] + 342*Pi*Log[3]^3 - 238*Pi^3*Log[5] + 
         351*Pi*Log[3]^2*Log[5] + 117*Pi*Log[3]*Log[5]^2 + 13*Pi*Log[5]^3 + 
         688*Pi*Zeta[3])/72 + (I/288)*(-704*Pi^4 + 2856*Pi^2*Log[3]^2 - 
         240*Log[3]^4 + 2016*Pi^2*Log[3]*Log[5] - 324*Log[3]^3*Log[5] + 
         336*Pi^2*Log[5]^2 - 162*Log[3]^2*Log[5]^2 - 36*Log[3]*Log[5]^3 - 
         3*Log[5]^4 - 2112*Log[3]*Zeta[3] - 768*Log[5]*Zeta[3]) + 
       (I/2)*((I/18)*L^3*Pi + (7*L^2*Pi^2)/18 - ((5*I)/9)*L*Pi^3 - 
         (2*Pi^4)/9 - ((2*I)/3)*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] - (32*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 - 
         ((64*I)/5)*Im[PolyLog[4, (-I)*Sqrt[3]]] - ((42*I)/5)*
          Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]]*Log[3] - 
         (4*Pi^2*Log[3]^2)/15 + (2*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]]*Log[3]^2 + ((8*I)/45)*Pi*Log[3]^3 + 
         (L^3*Log[5])/12 - (I/2)*L^2*Pi*Log[5] - (5*L*Pi^2*Log[5])/6 + 
         (I/3)*Pi^3*Log[5] - (L^2*Log[5]^2)/8 + (I/2)*L*Pi*Log[5]^2 + 
         (5*Pi^2*Log[5]^2)/12 + (L*Log[5]^3)/12 - (I/6)*Pi*Log[5]^3 - 
         Log[5]^4/48 - ((2*I)/3)*Pi*Zeta[3] - Log[5]*Zeta[3]) - 
       (-1/3*L + ((5*I)/9)*Pi)*((-1/8*I)*L^3 + 
         L^2*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + (8*Pi^3 - 39*Pi*Log[3]^2)/12 + 
         L*((9*Pi*Log[3])/4 + (I/8)*(8*Pi^2 - 27*Log[3]^2)) + 
         (I/4)*(-10*Pi^2*Log[3] + 13*Log[3]^3 + 24*Zeta[3])) - 
       (L - (5*I)*Pi - Log[5])*((-1/24*I)*L^3 + (148*Pi^3 - 324*Pi*Log[3]^2 - 
           234*Pi*Log[3]*Log[5] - 39*Pi*Log[5]^2)/72 + 
         L^2*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5])) + 
         L*((13*(3*Pi*Log[3] + Pi*Log[5]))/12 + (I/24)*(56*Pi^2 - 
             27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) + 
         (I/24)*(-140*Pi^2*Log[3] + 26*Log[3]^3 - 56*Pi^2*Log[5] + 
           27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + Log[5]^3 + 48*Zeta[3])) + 
       L*((238*Pi^3 - 351*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
           39*Pi*Log[5]^2)/72 + (I/24)*(-168*Pi^2*Log[3] + 27*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 64*Zeta[3])) + 
       ((I/32)*L^4 - L^3*(-1/8*Pi + ((3*I)/8)*Log[3]) - 
         L^2*((9*Pi*Log[3])/8 + (I/16)*(8*Pi^2 - 27*Log[3]^2)) + 
         (13*Pi^3*Log[3] - 20*Pi*Log[3]^3 - 44*Pi*Zeta[3])/6 - 
         (I/12)*(-4*Pi^4 + 51*Pi^2*Log[3]^2 - 30*Log[3]^4 - 
           264*Log[3]*Zeta[3]) - L*((3*(2*Pi^3 - 9*Pi*Log[3]^2))/8 + 
           (I/8)*(-24*Pi^2*Log[3] + 27*Log[3]^3 + 64*Zeta[3])))/3, 
      -1/12*L^4 + ((5*I)/6)*L^3*Pi + (37*L^2*Pi^2)/6 - (20*I)*L*Pi^3 - 
       (8629*Pi^4)/360 + L^3*(((2*I)/3)*Pi + Log[5]/6) + (L^3*Log[5])/6 - 
       ((5*I)/2)*L^2*Pi*Log[5] - (37*L*Pi^2*Log[5])/3 + (20*I)*Pi^3*Log[5] - 
       (L^2*Log[5]^2)/4 + ((5*I)/2)*L*Pi*Log[5]^2 + (37*Pi^2*Log[5]^2)/6 + 
       (L*Log[5]^3)/6 - ((5*I)/6)*Pi*Log[5]^3 - Log[5]^4/24 + 
       L^2*((-2*I)*Pi*Log[5] + (49*Pi^2 - 3*Log[5]^2)/12) - 
       (-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - (5*I)*Pi*Log[5] - 
         Log[5]^2/2)*(-1/2*L^2 - (4*I)*Pi*Log[5] + L*((4*I)*Pi + Log[5]) + 
         (49*Pi^2 - 3*Log[5]^2)/6) - (-L + (4*I)*Pi + Log[5])*
        (L^3/6 - ((5*I)/2)*L^2*Pi - (37*L*Pi^2)/3 + (20*I)*Pi^3 - 
         (L^2*Log[5])/2 + (5*I)*L*Pi*Log[5] + (37*Pi^2*Log[5])/3 + 
         (L*Log[5]^2)/2 - ((5*I)/2)*Pi*Log[5]^2 - Log[5]^3/6 - 2*Zeta[3]) + 
       2*L*Zeta[3] - ((32*I)/3)*Pi*Zeta[3] - 2*Log[5]*Zeta[3] + 
       ((2*I)/3)*(17*Pi^3*Log[5] - Pi*Log[5]^3 - 16*Pi*Zeta[3]) + 
       (-1437*Pi^4 + 490*Pi^2*Log[5]^2 - 5*Log[5]^4 - 320*Log[5]*Zeta[3])/
        120 + L*(((-2*I)/3)*(17*Pi^3 - 3*Pi*Log[5]^2) + 
         (-49*Pi^2*Log[5] + Log[5]^3 + 16*Zeta[3])/6) - 
       (L - (5*I)*Pi - Log[5])*(-1/6*L^3 + L^2*((2*I)*Pi + Log[5]/2) - 
         ((2*I)/3)*(17*Pi^3 - 3*Pi*Log[5]^2) + 
         L*((-4*I)*Pi*Log[5] + (49*Pi^2 - 3*Log[5]^2)/6) + 
         (-49*Pi^2*Log[5] + Log[5]^3 + 16*Zeta[3])/6), 
      L^4/12 - ((5*I)/6)*L^3*Pi - (13*L^2*Pi^2)/4 + (4*I)*L*Pi^3 + 
       (65*Pi^4)/18 - (L^2/2 - (3*I)*L*Pi - (13*Pi^2)/3)*
        (-1/2*L^2 + (2*I)*L*Pi + (13*Pi^2)/6) - 2*L*Zeta[3] + 
       (12*I)*Pi*Zeta[3] - (-L + (2*I)*Pi)*(-1/6*L^3 + ((3*I)/2)*L^2*Pi + 
         (13*L*Pi^2)/3 - (4*I)*Pi^3 + 2*Zeta[3]) - 
       L*(((-5*I)/3)*Pi^3 + (8*Zeta[3])/3) - (-L + (3*I)*Pi)*
        (-1/6*L^3 + I*L^2*Pi + (13*L*Pi^2)/6 - ((5*I)/3)*Pi^3 + 
         (8*Zeta[3])/3), (-1/192*I)*L^4 + 
       (I/540)*(-20*Pi^4 - 864*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]] - 
         81*Pi^2*Log[3]^2) - (L^2/6 - ((5*I)/9)*L*Pi - Pi^2/9)*
        (((-3*I)/16)*L^2 + L*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + 
         (5*Pi*Log[3])/4 + ((3*I)/8)*(2*Pi^2 - 5*Log[3]^2)) - 
       (I/24)*(-2*Pi^2 + 3*Log[3]^2)*((I/3)*L*Pi + Pi^2/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         (L*Log[5])/2 - I*Pi*Log[5] - Log[5]^2/4) + 
       (I/4)*Log[3]*((-1/6*I)*L^2*Pi - (7*L*Pi^2)/9 + ((19*I)/27)*Pi^3 - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((4*I)/15)*Pi*Log[3]^2 - (L^2*Log[5])/4 + I*L*Pi*Log[5] + 
         (5*Pi^2*Log[5])/6 + (L*Log[5]^2)/4 - (I/2)*Pi*Log[5]^2 - 
         Log[5]^3/12) + L^3*((-13*Pi)/144 + (I/48)*(3*Log[3] + Log[5])) + 
       L^2*((13*(3*Pi*Log[3] + Pi*Log[5]))/48 + 
         (I/96)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) - 
       (-1/2*L^2 + (5*I)*L*Pi + (37*Pi^2)/3 + L*Log[5] - (5*I)*Pi*Log[5] - 
         Log[5]^2/2)*((-1/16*I)*L^2 + (48*Pi*Log[3] + 13*Pi*Log[5])/24 + 
         (I/16)*(28*Pi^2 - 10*Log[3]^2 - 6*Log[3]*Log[5] - Log[5]^2) + 
         L*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5]))) - 
       (I/24)*((I/3)*Pi - Log[5]/2)*(2*Pi^2*Log[3] - Log[3]^3 - 16*Zeta[3]) - 
       ((-1/8*I)*L - (11*Pi)/12 + (I/8)*(4*Log[3] + Log[5]))*
        (L^3/6 - ((5*I)/2)*L^2*Pi - (37*L*Pi^2)/3 + (20*I)*Pi^3 - 
         (L^2*Log[5])/2 + (5*I)*L*Pi*Log[5] + (37*Pi^2*Log[5])/3 + 
         (L*Log[5]^2)/2 - ((5*I)/2)*Pi*Log[5]^2 - Log[5]^3/6 - 2*Zeta[3]) - 
       (((-3*I)/8)*L - Pi/2 + ((3*I)/2)*Log[3])*(-1/18*L^3 + 
         ((5*I)/18)*L^2*Pi + (L*Pi^2)/9 + ((8*I)/27)*Pi^3 + (2*Zeta[3])/3) + 
       ((3*I)/4)*(L^4/72 - ((5*I)/54)*L^3*Pi - (L^2*Pi^2)/18 - 
         ((8*I)/27)*L*Pi^3 + Pi^4/270 - (2*L*Zeta[3])/3 + 
         ((10*I)/9)*Pi*Zeta[3]) + 
       (270*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         1728*Im[PolyLog[4, (-I)*Sqrt[3]]] + 
         1134*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         10*Pi^3*Log[3] + 27*Pi*Log[3]^3 + 240*Pi*Zeta[3])/540 + 
       (-804*Pi^3*Log[3] + 360*Pi*Log[3]^3 - 238*Pi^3*Log[5] + 
         351*Pi*Log[3]^2*Log[5] + 117*Pi*Log[3]*Log[5]^2 + 13*Pi*Log[5]^3 + 
         976*Pi*Zeta[3])/144 + (I/2880)*(-6472*Pi^4 + 15960*Pi^2*Log[3]^2 - 
         1230*Log[3]^4 + 10080*Pi^2*Log[3]*Log[5] - 1620*Log[3]^3*Log[5] + 
         1680*Pi^2*Log[5]^2 - 810*Log[3]^2*Log[5]^2 - 180*Log[3]*Log[5]^3 - 
         15*Log[5]^4 - 12480*Log[3]*Zeta[3] - 3840*Log[5]*Zeta[3]) + 
       (I/4)*(-1/24*L^4 + ((5*I)/6)*L^3*Pi + (37*L^2*Pi^2)/6 - 
         (20*I)*L*Pi^3 - (2161*Pi^4)/90 + (L^3*Log[5])/6 - 
         ((5*I)/2)*L^2*Pi*Log[5] - (37*L*Pi^2*Log[5])/3 + 
         (20*I)*Pi^3*Log[5] - (L^2*Log[5]^2)/4 + ((5*I)/2)*L*Pi*Log[5]^2 + 
         (37*Pi^2*Log[5]^2)/6 + (L*Log[5]^3)/6 - ((5*I)/6)*Pi*Log[5]^3 - 
         Log[5]^4/24 + 2*L*Zeta[3] - (10*I)*Pi*Zeta[3] - 2*Log[5]*Zeta[3]) - 
       (I/4)*((I/18)*L^3*Pi + (7*L^2*Pi^2)/18 - ((5*I)/9)*L*Pi^3 - 
         (2*Pi^4)/9 - ((2*I)/3)*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] - (32*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 - 
         ((64*I)/5)*Im[PolyLog[4, (-I)*Sqrt[3]]] - ((42*I)/5)*
          Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]]*Log[3] - 
         (4*Pi^2*Log[3]^2)/15 + (2*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]]*Log[3]^2 + ((8*I)/45)*Pi*Log[3]^3 + 
         (L^3*Log[5])/12 - (I/2)*L^2*Pi*Log[5] - (5*L*Pi^2*Log[5])/6 + 
         (I/3)*Pi^3*Log[5] - (L^2*Log[5]^2)/8 + (I/2)*L*Pi*Log[5]^2 + 
         (5*Pi^2*Log[5]^2)/12 + (L*Log[5]^3)/12 - (I/6)*Pi*Log[5]^3 - 
         Log[5]^4/48 - ((2*I)/3)*Pi*Zeta[3] - Log[5]*Zeta[3]) - 
       (-1/3*L + ((5*I)/9)*Pi)*((-1/16*I)*L^3 + 
         L^2*((-3*Pi)/16 + ((9*I)/16)*Log[3]) + (5*Pi^3 - 21*Pi*Log[3]^2)/
          12 + L*((9*Pi*Log[3])/8 + (I/16)*(8*Pi^2 - 27*Log[3]^2)) + 
         (I/4)*(-7*Pi^2*Log[3] + 7*Log[3]^3 + 20*Zeta[3])) + 
       L*((238*Pi^3 - 351*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
           39*Pi*Log[5]^2)/144 + (I/48)*(-168*Pi^2*Log[3] + 27*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 64*Zeta[3])) - (L - (5*I)*Pi - Log[5])*
        ((-1/48*I)*L^3 + (328*Pi^3 - 378*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
           39*Pi*Log[5]^2)/144 + L^2*((-13*Pi)/48 + 
           (I/16)*(3*Log[3] + Log[5])) + L*((13*(3*Pi*Log[3] + Pi*Log[5]))/
            24 + (I/48)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 
             3*Log[5]^2)) + (I/48)*(-196*Pi^2*Log[3] + 28*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 80*Zeta[3])) + 
       ((I/64)*L^4 - L^3*(-1/16*Pi + ((3*I)/16)*Log[3]) - 
         L^2*((9*Pi*Log[3])/16 + (I/32)*(8*Pi^2 - 27*Log[3]^2)) + 
         (28*Pi^3*Log[3] - 41*Pi*Log[3]^3 - 104*Pi*Zeta[3])/24 - 
         (I/480)*(-116*Pi^4 + 1140*Pi^2*Log[3]^2 - 615*Log[3]^4 - 
           6240*Log[3]*Zeta[3]) - L*((3*(2*Pi^3 - 9*Pi*Log[3]^2))/16 + 
           (I/16)*(-24*Pi^2*Log[3] + 27*Log[3]^3 + 64*Zeta[3])))/3}}, 
   "00X" -> {{0, 0, 0, 0}, 
     {Pi/3 + (2*(((-3*I)/4)*L - Pi/2 + ((3*I)/2)*Log[3]))/3 + 
       (I/2)*(((4*I)/3)*Pi + Log[5]) - 2*((-1/4*I)*L - Pi/3 + 
         (I/4)*(2*Log[3] + Log[5])), -2*L + (8*I)*Pi + 2*Log[5] - 
       2*(-L + (4*I)*Pi + Log[5]), 0, ((3*I)/4)*((2*L)/3 - ((10*I)/9)*Pi) - 
       Pi/6 + (2*(((-3*I)/8)*L - Pi/2 + ((3*I)/2)*Log[3]))/3 - 
       (I/4)*(((4*I)/3)*Pi + Log[5]) + (I/4)*(-2*L + (10*I)*Pi + 2*Log[5]) - 
       2*((-1/8*I)*L - (11*Pi)/12 + (I/8)*(4*Log[3] + Log[5]))}, 
     {(I/3)*Pi^2 - ((2*L)/3 - ((10*I)/9)*Pi)*(((-3*I)/4)*L - Pi/2 + 
         ((3*I)/2)*Log[3]) + 
       (6*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - Pi*Log[3])/3 + 
       (2*(((-3*I)/8)*L^2 + L*((-3*Pi)/4 + ((9*I)/4)*Log[3]) + 2*Pi*Log[3] + 
          (I/2)*(Pi^2 - 6*Log[3]^2)))/3 - (I/2)*Log[3]*
        (((4*I)/3)*Pi + Log[5]) + (I/2)*(((-2*I)/3)*L*Pi - (20*Pi^2)/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - L*Log[5] + 
         (2*I)*Pi*Log[5] + Log[5]^2/2) - (-2*L + (10*I)*Pi + 2*Log[5])*
        ((-1/4*I)*L - Pi/3 + (I/4)*(2*Log[3] + Log[5])) - 
       2*((-1/8*I)*L^2 + (30*Pi*Log[3] + 13*Pi*Log[5])/12 + 
         (I/24)*(28*Pi^2 - 24*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2) + 
         L*((-13*Pi)/12 + (I/4)*(3*Log[3] + Log[5]))), 
      L^2 - (10*I)*L*Pi - (71*Pi^2)/3 - 2*L*Log[5] + (10*I)*Pi*Log[5] + 
       Log[5]^2 - (-L + (4*I)*Pi + Log[5])*(-2*L + (10*I)*Pi + 2*Log[5]) - 
       2*(-1/2*L^2 - (4*I)*Pi*Log[5] + L*((4*I)*Pi + Log[5]) + 
         (49*Pi^2 - 3*Log[5]^2)/6), 0, (-1/6*I)*Pi^2 + 
       ((3*I)/4)*(-1/3*L^2 + ((10*I)/9)*L*Pi + (2*Pi^2)/9) - 
       ((2*L)/3 - ((10*I)/9)*Pi)*(((-3*I)/8)*L - Pi/2 + ((3*I)/2)*Log[3]) + 
       (-6*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + Pi*Log[3])/6 + 
       (2*(((-3*I)/16)*L^2 + L*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + 
          (5*Pi*Log[3])/4 + ((3*I)/8)*(2*Pi^2 - 5*Log[3]^2)))/3 + 
       (I/4)*Log[3]*(((4*I)/3)*Pi + Log[5]) - 
       (I/4)*(((-2*I)/3)*L*Pi - (20*Pi^2)/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - L*Log[5] + 
         (2*I)*Pi*Log[5] + Log[5]^2/2) + (I/4)*(L^2 - (10*I)*L*Pi - 
         (74*Pi^2)/3 - 2*L*Log[5] + (10*I)*Pi*Log[5] + Log[5]^2) - 
       (-2*L + (10*I)*Pi + 2*Log[5])*((-1/8*I)*L - (11*Pi)/12 + 
         (I/8)*(4*Log[3] + Log[5])) - 2*((-1/16*I)*L^2 + 
         (48*Pi*Log[3] + 13*Pi*Log[5])/24 + (I/16)*(28*Pi^2 - 10*Log[3]^2 - 
           6*Log[3]*Log[5] - Log[5]^2) + L*((-13*Pi)/24 + 
           (I/8)*(3*Log[3] + Log[5])))}, 
     {-((-1/3*L^2 + ((10*I)/9)*L*Pi + (2*Pi^2)/9)*(((-3*I)/4)*L - Pi/2 + 
          ((3*I)/2)*Log[3])) + 
       (I/3)*(6*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         Pi^2*Log[3]) + (-10*Pi^3 + 864*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         81*Pi*Log[3]^2)/270 - ((2*L)/3 - ((10*I)/9)*Pi)*
        (((-3*I)/8)*L^2 + L*((-3*Pi)/4 + ((9*I)/4)*Log[3]) + 2*Pi*Log[3] + 
         (I/2)*(Pi^2 - 6*Log[3]^2)) - (I/12)*(2*Pi^2 - 3*Log[3]^2)*
        (((4*I)/3)*Pi + Log[5]) - (I/2)*Log[3]*(((-2*I)/3)*L*Pi - 
         (20*Pi^2)/9 + (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] - L*Log[5] + (2*I)*Pi*Log[5] + Log[5]^2/2) + 
       (I/2)*((I/3)*L^2*Pi + (14*L*Pi^2)/9 - ((26*I)/27)*Pi^3 - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((4*I)/15)*Pi*Log[3]^2 + (L^2*Log[5])/2 - (2*I)*L*Pi*Log[5] - 
         (5*Pi^2*Log[5])/3 - (L*Log[5]^2)/2 + I*Pi*Log[5]^2 + Log[5]^3/6) - 
       (L^2 - (10*I)*L*Pi - (74*Pi^2)/3 - 2*L*Log[5] + (10*I)*Pi*Log[5] + 
         Log[5]^2)*((-1/4*I)*L - Pi/3 + (I/4)*(2*Log[3] + Log[5])) - 
       (-2*L + (10*I)*Pi + 2*Log[5])*((-1/8*I)*L^2 + 
         (30*Pi*Log[3] + 13*Pi*Log[5])/12 + (I/24)*(28*Pi^2 - 24*Log[3]^2 - 
           18*Log[3]*Log[5] - 3*Log[5]^2) + 
         L*((-13*Pi)/12 + (I/4)*(3*Log[3] + Log[5]))) + 
       (2*((-1/8*I)*L^3 + L^2*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + 
          (8*Pi^3 - 39*Pi*Log[3]^2)/12 + L*((9*Pi*Log[3])/4 + 
            (I/8)*(8*Pi^2 - 27*Log[3]^2)) + (I/4)*(-10*Pi^2*Log[3] + 
            13*Log[3]^3 + 24*Zeta[3])))/3 - 
       2*((-1/24*I)*L^3 + (148*Pi^3 - 324*Pi*Log[3]^2 - 234*Pi*Log[3]*
            Log[5] - 39*Pi*Log[5]^2)/72 + L^2*((-13*Pi)/24 + 
           (I/8)*(3*Log[3] + Log[5])) + L*((13*(3*Pi*Log[3] + Pi*Log[5]))/
            12 + (I/24)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 
             3*Log[5]^2)) + (I/24)*(-140*Pi^2*Log[3] + 26*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 48*Zeta[3])), -1/3*L^3 + (5*I)*L^2*Pi + (74*L*Pi^2)/3 - 
       ((119*I)/3)*Pi^3 + L^2*Log[5] - (10*I)*L*Pi*Log[5] - 
       (74*Pi^2*Log[5])/3 - L*Log[5]^2 + (5*I)*Pi*Log[5]^2 + Log[5]^3/3 - 
       (-L + (4*I)*Pi + Log[5])*(L^2 - (10*I)*L*Pi - (74*Pi^2)/3 - 
         2*L*Log[5] + (10*I)*Pi*Log[5] + Log[5]^2) - 
       (-2*L + (10*I)*Pi + 2*Log[5])*(-1/2*L^2 - (4*I)*Pi*Log[5] + 
         L*((4*I)*Pi + Log[5]) + (49*Pi^2 - 3*Log[5]^2)/6) + (16*Zeta[3])/3 - 
       2*(-1/6*L^3 + L^2*((2*I)*Pi + Log[5]/2) - ((2*I)/3)*
          (17*Pi^3 - 3*Pi*Log[5]^2) + L*((-4*I)*Pi*Log[5] + 
           (49*Pi^2 - 3*Log[5]^2)/6) + (-49*Pi^2*Log[5] + Log[5]^3 + 
           16*Zeta[3])/6), 0, -((-1/3*L^2 + ((10*I)/9)*L*Pi + (2*Pi^2)/9)*
         (((-3*I)/8)*L - Pi/2 + ((3*I)/2)*Log[3])) + 
       (I/6)*(-6*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         Pi^2*Log[3]) + (10*Pi^3 - 864*Im[PolyLog[3, (-I)*Sqrt[3]]] - 
         81*Pi*Log[3]^2)/540 - ((2*L)/3 - ((10*I)/9)*Pi)*
        (((-3*I)/16)*L^2 + L*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + 
         (5*Pi*Log[3])/4 + ((3*I)/8)*(2*Pi^2 - 5*Log[3]^2)) - 
       (I/24)*(-2*Pi^2 + 3*Log[3]^2)*(((4*I)/3)*Pi + Log[5]) + 
       (I/4)*Log[3]*(((-2*I)/3)*L*Pi - (20*Pi^2)/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - L*Log[5] + 
         (2*I)*Pi*Log[5] + Log[5]^2/2) - (I/4)*((I/3)*L^2*Pi + 
         (14*L*Pi^2)/9 - ((26*I)/27)*Pi^3 - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((4*I)/15)*Pi*Log[3]^2 + (L^2*Log[5])/2 - (2*I)*L*Pi*Log[5] - 
         (5*Pi^2*Log[5])/3 - (L*Log[5]^2)/2 + I*Pi*Log[5]^2 + Log[5]^3/6) - 
       (L^2 - (10*I)*L*Pi - (74*Pi^2)/3 - 2*L*Log[5] + (10*I)*Pi*Log[5] + 
         Log[5]^2)*((-1/8*I)*L - (11*Pi)/12 + (I/8)*(4*Log[3] + Log[5])) - 
       (-2*L + (10*I)*Pi + 2*Log[5])*((-1/16*I)*L^2 + 
         (48*Pi*Log[3] + 13*Pi*Log[5])/24 + (I/16)*(28*Pi^2 - 10*Log[3]^2 - 
           6*Log[3]*Log[5] - Log[5]^2) + L*((-13*Pi)/24 + 
           (I/8)*(3*Log[3] + Log[5]))) + ((3*I)/4)*
        (L^3/9 - ((5*I)/9)*L^2*Pi - (2*L*Pi^2)/9 - ((16*I)/27)*Pi^3 - 
         (4*Zeta[3])/3) + (I/4)*(-1/3*L^3 + (5*I)*L^2*Pi + (74*L*Pi^2)/3 - 
         (40*I)*Pi^3 + L^2*Log[5] - (10*I)*L*Pi*Log[5] - (74*Pi^2*Log[5])/3 - 
         L*Log[5]^2 + (5*I)*Pi*Log[5]^2 + Log[5]^3/3 + 4*Zeta[3]) + 
       (2*((-1/16*I)*L^3 + L^2*((-3*Pi)/16 + ((9*I)/16)*Log[3]) + 
          (5*Pi^3 - 21*Pi*Log[3]^2)/12 + L*((9*Pi*Log[3])/8 + 
            (I/16)*(8*Pi^2 - 27*Log[3]^2)) + (I/4)*(-7*Pi^2*Log[3] + 
            7*Log[3]^3 + 20*Zeta[3])))/3 - 
       2*((-1/48*I)*L^3 + (328*Pi^3 - 378*Pi*Log[3]^2 - 234*Pi*Log[3]*
            Log[5] - 39*Pi*Log[5]^2)/144 + L^2*((-13*Pi)/48 + 
           (I/16)*(3*Log[3] + Log[5])) + L*((13*(3*Pi*Log[3] + Pi*Log[5]))/
            24 + (I/48)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 
             3*Log[5]^2)) + (I/48)*(-196*Pi^2*Log[3] + 28*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 80*Zeta[3]))}, 
     {(I/270)*(20*Pi^4 + 864*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         81*Pi^2*Log[3]^2) - (-1/3*L^2 + ((10*I)/9)*L*Pi + (2*Pi^2)/9)*
        (((-3*I)/8)*L^2 + L*((-3*Pi)/4 + ((9*I)/4)*Log[3]) + 2*Pi*Log[3] + 
         (I/2)*(Pi^2 - 6*Log[3]^2)) - (I/12)*(2*Pi^2 - 3*Log[3]^2)*
        (((-2*I)/3)*L*Pi - (20*Pi^2)/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - L*Log[5] + 
         (2*I)*Pi*Log[5] + Log[5]^2/2) - (I/2)*Log[3]*
        ((I/3)*L^2*Pi + (14*L*Pi^2)/9 - ((26*I)/27)*Pi^3 - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((4*I)/15)*Pi*Log[3]^2 + (L^2*Log[5])/2 - (2*I)*L*Pi*Log[5] - 
         (5*Pi^2*Log[5])/3 - (L*Log[5]^2)/2 + I*Pi*Log[5]^2 + Log[5]^3/6) - 
       (L^2 - (10*I)*L*Pi - (74*Pi^2)/3 - 2*L*Log[5] + (10*I)*Pi*Log[5] + 
         Log[5]^2)*((-1/8*I)*L^2 + (30*Pi*Log[3] + 13*Pi*Log[5])/12 + 
         (I/24)*(28*Pi^2 - 24*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2) + 
         L*((-13*Pi)/12 + (I/4)*(3*Log[3] + Log[5]))) - 
       (((-3*I)/4)*L - Pi/2 + ((3*I)/2)*Log[3])*(L^3/9 - ((5*I)/9)*L^2*Pi - 
         (2*L*Pi^2)/9 - ((16*I)/27)*Pi^3 - (4*Zeta[3])/3) - 
       ((-1/4*I)*L - Pi/3 + (I/4)*(2*Log[3] + Log[5]))*
        (-1/3*L^3 + (5*I)*L^2*Pi + (74*L*Pi^2)/3 - (40*I)*Pi^3 + L^2*Log[5] - 
         (10*I)*L*Pi*Log[5] - (74*Pi^2*Log[5])/3 - L*Log[5]^2 + 
         (5*I)*Pi*Log[5]^2 + Log[5]^3/3 + 4*Zeta[3]) - 
       (I/12)*(((4*I)/3)*Pi + Log[5])*(-2*Pi^2*Log[3] + Log[3]^3 + 
         16*Zeta[3]) + (-270*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] - 1728*Im[PolyLog[4, (-I)*Sqrt[3]]] - 
         1134*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         10*Pi^3*Log[3] - 27*Pi*Log[3]^3 - 240*Pi*Zeta[3])/270 + 
       (I/2)*((-1/9*I)*L^3*Pi - (7*L^2*Pi^2)/9 + ((10*I)/9)*L*Pi^3 - 
         (2*Pi^4)/3 - ((2*I)/3)*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] - (32*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 - 
         ((64*I)/5)*Im[PolyLog[4, (-I)*Sqrt[3]]] - ((42*I)/5)*
          Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]]*Log[3] - 
         (4*Pi^2*Log[3]^2)/15 + (2*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]]*Log[3]^2 + ((8*I)/45)*Pi*Log[3]^3 - 
         (L^3*Log[5])/6 + I*L^2*Pi*Log[5] + (5*L*Pi^2*Log[5])/3 - 
         ((2*I)/3)*Pi^3*Log[5] + (L^2*Log[5]^2)/4 - I*L*Pi*Log[5]^2 - 
         (5*Pi^2*Log[5]^2)/6 - (L*Log[5]^3)/6 + (I/3)*Pi*Log[5]^3 + 
         Log[5]^4/24 + ((4*I)/3)*Pi*Zeta[3] + 2*Log[5]*Zeta[3]) - 
       ((2*L)/3 - ((10*I)/9)*Pi)*((-1/8*I)*L^3 + 
         L^2*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + (8*Pi^3 - 39*Pi*Log[3]^2)/12 + 
         L*((9*Pi*Log[3])/4 + (I/8)*(8*Pi^2 - 27*Log[3]^2)) + 
         (I/4)*(-10*Pi^2*Log[3] + 13*Log[3]^3 + 24*Zeta[3])) - 
       (-2*L + (10*I)*Pi + 2*Log[5])*((-1/24*I)*L^3 + 
         (148*Pi^3 - 324*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 39*Pi*Log[5]^2)/
          72 + L^2*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5])) + 
         L*((13*(3*Pi*Log[3] + Pi*Log[5]))/12 + (I/24)*(56*Pi^2 - 
             27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) + 
         (I/24)*(-140*Pi^2*Log[3] + 26*Log[3]^3 - 56*Pi^2*Log[5] + 
           27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + Log[5]^3 + 48*Zeta[3])) + 
       (2*((-1/32*I)*L^4 + L^3*(-1/8*Pi + ((3*I)/8)*Log[3]) + 
          L^2*((9*Pi*Log[3])/8 + (I/16)*(8*Pi^2 - 27*Log[3]^2)) + 
          (-13*Pi^3*Log[3] + 20*Pi*Log[3]^3 + 44*Pi*Zeta[3])/6 + 
          (I/12)*(-4*Pi^4 + 51*Pi^2*Log[3]^2 - 30*Log[3]^4 - 
            264*Log[3]*Zeta[3]) + L*((3*(2*Pi^3 - 9*Pi*Log[3]^2))/8 + 
            (I/8)*(-24*Pi^2*Log[3] + 27*Log[3]^3 + 64*Zeta[3]))))/3 - 
       2*((-1/96*I)*L^4 + L^3*((-13*Pi)/72 + (I/24)*(3*Log[3] + Log[5])) + 
         L^2*((13*(3*Pi*Log[3] + Pi*Log[5]))/24 + 
           (I/48)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) + 
         (-624*Pi^3*Log[3] + 342*Pi*Log[3]^3 - 238*Pi^3*Log[5] + 
           351*Pi*Log[3]^2*Log[5] + 117*Pi*Log[3]*Log[5]^2 + 13*Pi*Log[5]^3 + 
           688*Pi*Zeta[3])/72 + (I/288)*(-704*Pi^4 + 2856*Pi^2*Log[3]^2 - 
           240*Log[3]^4 + 2016*Pi^2*Log[3]*Log[5] - 324*Log[3]^3*Log[5] + 
           336*Pi^2*Log[5]^2 - 162*Log[3]^2*Log[5]^2 - 36*Log[3]*Log[5]^3 - 
           3*Log[5]^4 - 2112*Log[3]*Zeta[3] - 768*Log[5]*Zeta[3]) + 
         L*((238*Pi^3 - 351*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
             39*Pi*Log[5]^2)/72 + (I/24)*(-168*Pi^2*Log[3] + 27*Log[3]^3 - 
             56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
             Log[5]^3 + 64*Zeta[3]))), L^4/12 - ((5*I)/3)*L^3*Pi - 
       (37*L^2*Pi^2)/3 + (40*I)*L*Pi^3 + (8629*Pi^4)/180 - (L^3*Log[5])/3 + 
       (5*I)*L^2*Pi*Log[5] + (74*L*Pi^2*Log[5])/3 - (40*I)*Pi^3*Log[5] + 
       (L^2*Log[5]^2)/2 - (5*I)*L*Pi*Log[5]^2 - (37*Pi^2*Log[5]^2)/3 - 
       (L*Log[5]^3)/3 + ((5*I)/3)*Pi*Log[5]^3 + Log[5]^4/12 - 
       (L^2 - (10*I)*L*Pi - (74*Pi^2)/3 - 2*L*Log[5] + (10*I)*Pi*Log[5] + 
         Log[5]^2)*(-1/2*L^2 - (4*I)*Pi*Log[5] + L*((4*I)*Pi + Log[5]) + 
         (49*Pi^2 - 3*Log[5]^2)/6) - 4*L*Zeta[3] + ((64*I)/3)*Pi*Zeta[3] + 
       4*Log[5]*Zeta[3] - (-L + (4*I)*Pi + Log[5])*(-1/3*L^3 + (5*I)*L^2*Pi + 
         (74*L*Pi^2)/3 - (40*I)*Pi^3 + L^2*Log[5] - (10*I)*L*Pi*Log[5] - 
         (74*Pi^2*Log[5])/3 - L*Log[5]^2 + (5*I)*Pi*Log[5]^2 + Log[5]^3/3 + 
         4*Zeta[3]) - (-2*L + (10*I)*Pi + 2*Log[5])*
        (-1/6*L^3 + L^2*((2*I)*Pi + Log[5]/2) - ((2*I)/3)*
          (17*Pi^3 - 3*Pi*Log[5]^2) + L*((-4*I)*Pi*Log[5] + 
           (49*Pi^2 - 3*Log[5]^2)/6) + (-49*Pi^2*Log[5] + Log[5]^3 + 
           16*Zeta[3])/6) - 2*(-1/24*L^4 + L^3*(((2*I)/3)*Pi + Log[5]/6) + 
         L^2*((-2*I)*Pi*Log[5] + (49*Pi^2 - 3*Log[5]^2)/12) + 
         ((2*I)/3)*(17*Pi^3*Log[5] - Pi*Log[5]^3 - 16*Pi*Zeta[3]) + 
         (-1437*Pi^4 + 490*Pi^2*Log[5]^2 - 5*Log[5]^4 - 320*Log[5]*Zeta[3])/
          120 + L*(((-2*I)/3)*(17*Pi^3 - 3*Pi*Log[5]^2) + 
           (-49*Pi^2*Log[5] + Log[5]^3 + 16*Zeta[3])/6)), 0, 
      (I/540)*(-20*Pi^4 - 864*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]] - 
         81*Pi^2*Log[3]^2) - (-1/3*L^2 + ((10*I)/9)*L*Pi + (2*Pi^2)/9)*
        (((-3*I)/16)*L^2 + L*((-3*Pi)/8 + ((9*I)/8)*Log[3]) + 
         (5*Pi*Log[3])/4 + ((3*I)/8)*(2*Pi^2 - 5*Log[3]^2)) - 
       (I/24)*(-2*Pi^2 + 3*Log[3]^2)*(((-2*I)/3)*L*Pi - (20*Pi^2)/9 + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - L*Log[5] + 
         (2*I)*Pi*Log[5] + Log[5]^2/2) + (I/4)*Log[3]*
        ((I/3)*L^2*Pi + (14*L*Pi^2)/9 - ((26*I)/27)*Pi^3 - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]] + 
         (4*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((4*I)/15)*Pi*Log[3]^2 + (L^2*Log[5])/2 - (2*I)*L*Pi*Log[5] - 
         (5*Pi^2*Log[5])/3 - (L*Log[5]^2)/2 + I*Pi*Log[5]^2 + Log[5]^3/6) - 
       (L^2 - (10*I)*L*Pi - (74*Pi^2)/3 - 2*L*Log[5] + (10*I)*Pi*Log[5] + 
         Log[5]^2)*((-1/16*I)*L^2 + (48*Pi*Log[3] + 13*Pi*Log[5])/24 + 
         (I/16)*(28*Pi^2 - 10*Log[3]^2 - 6*Log[3]*Log[5] - Log[5]^2) + 
         L*((-13*Pi)/24 + (I/8)*(3*Log[3] + Log[5]))) - 
       (I/24)*(((4*I)/3)*Pi + Log[5])*(2*Pi^2*Log[3] - Log[3]^3 - 
         16*Zeta[3]) - (((-3*I)/8)*L - Pi/2 + ((3*I)/2)*Log[3])*
        (L^3/9 - ((5*I)/9)*L^2*Pi - (2*L*Pi^2)/9 - ((16*I)/27)*Pi^3 - 
         (4*Zeta[3])/3) - ((-1/8*I)*L - (11*Pi)/12 + 
         (I/8)*(4*Log[3] + Log[5]))*(-1/3*L^3 + (5*I)*L^2*Pi + 
         (74*L*Pi^2)/3 - (40*I)*Pi^3 + L^2*Log[5] - (10*I)*L*Pi*Log[5] - 
         (74*Pi^2*Log[5])/3 - L*Log[5]^2 + (5*I)*Pi*Log[5]^2 + Log[5]^3/3 + 
         4*Zeta[3]) + ((3*I)/4)*(-1/36*L^4 + ((5*I)/27)*L^3*Pi + 
         (L^2*Pi^2)/9 + ((16*I)/27)*L*Pi^3 - Pi^4/135 + (4*L*Zeta[3])/3 - 
         ((20*I)/9)*Pi*Zeta[3]) + 
       (270*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] + 
         1728*Im[PolyLog[4, (-I)*Sqrt[3]]] + 
         1134*Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         10*Pi^3*Log[3] + 27*Pi*Log[3]^3 + 240*Pi*Zeta[3])/540 - 
       (I/4)*((-1/9*I)*L^3*Pi - (7*L^2*Pi^2)/9 + ((10*I)/9)*L*Pi^3 - 
         (2*Pi^4)/3 - ((2*I)/3)*Pi^2*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]] - (32*Pi*Im[PolyLog[3, (-I)*Sqrt[3]]])/5 - 
         ((64*I)/5)*Im[PolyLog[4, (-I)*Sqrt[3]]] - ((42*I)/5)*
          Im[PolyLog[4, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]] - 
         4*Pi*Im[PolyLog[2, (1 + I*Sqrt[3])/(1 - I*Sqrt[3])]]*Log[3] + 
         ((32*I)/5)*Im[PolyLog[3, (-I)*Sqrt[3]]]*Log[3] - 
         (4*Pi^2*Log[3]^2)/15 + (2*I)*Im[PolyLog[2, (1 + I*Sqrt[3])/
             (1 - I*Sqrt[3])]]*Log[3]^2 + ((8*I)/45)*Pi*Log[3]^3 - 
         (L^3*Log[5])/6 + I*L^2*Pi*Log[5] + (5*L*Pi^2*Log[5])/3 - 
         ((2*I)/3)*Pi^3*Log[5] + (L^2*Log[5]^2)/4 - I*L*Pi*Log[5]^2 - 
         (5*Pi^2*Log[5]^2)/6 - (L*Log[5]^3)/6 + (I/3)*Pi*Log[5]^3 + 
         Log[5]^4/24 + ((4*I)/3)*Pi*Zeta[3] + 2*Log[5]*Zeta[3]) + 
       (I/4)*(L^4/12 - ((5*I)/3)*L^3*Pi - (37*L^2*Pi^2)/3 + (40*I)*L*Pi^3 + 
         (2161*Pi^4)/45 - (L^3*Log[5])/3 + (5*I)*L^2*Pi*Log[5] + 
         (74*L*Pi^2*Log[5])/3 - (40*I)*Pi^3*Log[5] + (L^2*Log[5]^2)/2 - 
         (5*I)*L*Pi*Log[5]^2 - (37*Pi^2*Log[5]^2)/3 - (L*Log[5]^3)/3 + 
         ((5*I)/3)*Pi*Log[5]^3 + Log[5]^4/12 - 4*L*Zeta[3] + 
         (20*I)*Pi*Zeta[3] + 4*Log[5]*Zeta[3]) - ((2*L)/3 - ((10*I)/9)*Pi)*
        ((-1/16*I)*L^3 + L^2*((-3*Pi)/16 + ((9*I)/16)*Log[3]) + 
         (5*Pi^3 - 21*Pi*Log[3]^2)/12 + L*((9*Pi*Log[3])/8 + 
           (I/16)*(8*Pi^2 - 27*Log[3]^2)) + (I/4)*(-7*Pi^2*Log[3] + 
           7*Log[3]^3 + 20*Zeta[3])) - (-2*L + (10*I)*Pi + 2*Log[5])*
        ((-1/48*I)*L^3 + (328*Pi^3 - 378*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
           39*Pi*Log[5]^2)/144 + L^2*((-13*Pi)/48 + 
           (I/16)*(3*Log[3] + Log[5])) + L*((13*(3*Pi*Log[3] + Pi*Log[5]))/
            24 + (I/48)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 
             3*Log[5]^2)) + (I/48)*(-196*Pi^2*Log[3] + 28*Log[3]^3 - 
           56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
           Log[5]^3 + 80*Zeta[3])) + 
       (2*((-1/64*I)*L^4 + L^3*(-1/16*Pi + ((3*I)/16)*Log[3]) + 
          L^2*((9*Pi*Log[3])/16 + (I/32)*(8*Pi^2 - 27*Log[3]^2)) + 
          (-28*Pi^3*Log[3] + 41*Pi*Log[3]^3 + 104*Pi*Zeta[3])/24 + 
          (I/480)*(-116*Pi^4 + 1140*Pi^2*Log[3]^2 - 615*Log[3]^4 - 
            6240*Log[3]*Zeta[3]) + L*((3*(2*Pi^3 - 9*Pi*Log[3]^2))/16 + 
            (I/16)*(-24*Pi^2*Log[3] + 27*Log[3]^3 + 64*Zeta[3]))))/3 - 
       2*((-1/192*I)*L^4 + L^3*((-13*Pi)/144 + (I/48)*(3*Log[3] + Log[5])) + 
         L^2*((13*(3*Pi*Log[3] + Pi*Log[5]))/48 + 
           (I/96)*(56*Pi^2 - 27*Log[3]^2 - 18*Log[3]*Log[5] - 3*Log[5]^2)) + 
         (-804*Pi^3*Log[3] + 360*Pi*Log[3]^3 - 238*Pi^3*Log[5] + 
           351*Pi*Log[3]^2*Log[5] + 117*Pi*Log[3]*Log[5]^2 + 13*Pi*Log[5]^3 + 
           976*Pi*Zeta[3])/144 + (I/2880)*(-6472*Pi^4 + 15960*Pi^2*Log[3]^2 - 
           1230*Log[3]^4 + 10080*Pi^2*Log[3]*Log[5] - 1620*Log[3]^3*Log[5] + 
           1680*Pi^2*Log[5]^2 - 810*Log[3]^2*Log[5]^2 - 180*Log[3]*Log[5]^3 - 
           15*Log[5]^4 - 12480*Log[3]*Zeta[3] - 3840*Log[5]*Zeta[3]) + 
         L*((238*Pi^3 - 351*Pi*Log[3]^2 - 234*Pi*Log[3]*Log[5] - 
             39*Pi*Log[5]^2)/144 + (I/48)*(-168*Pi^2*Log[3] + 27*Log[3]^3 - 
             56*Pi^2*Log[5] + 27*Log[3]^2*Log[5] + 9*Log[3]*Log[5]^2 + 
             Log[5]^3 + 64*Zeta[3])))}}|>, 
 "FormalTopSectorReconstructionMaximumResidual" -> 0``94.76603125952283, 
 "Assertions" -> 
  {<|"Name" -> "all maximal cuts vanish on the leading subtopology \
projection", "Passed" -> True|>, 
   <|"Name" -> 
     "the uncut cycle has a nonzero leading subtopology projection", 
    "Passed" -> True|>, 
   <|"Name" -> 
     "the one-line cycles have nonzero leading subtopology projections", 
    "Passed" -> True|>, <|"Name" -> "the three one-line cuts have the stated \
leading top-sector decompositions", "Passed" -> True|>, 
   <|"Name" -> "the fixed leading top-sector decompositions fail at epsilon^1 \
in the full i Pi quotient", "Passed" -> True|>, 
   <|"Name" -> "epsilon-dependent maximal-cut coefficients reconstruct every \
one-line top-sector projection through epsilon^4", "Passed" -> True|>}|>
