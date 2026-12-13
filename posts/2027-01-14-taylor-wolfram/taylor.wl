taylorSin[x_, n_] := Sum[(-1)^k x^(2 k + 1)/(2 k + 1)!, {k, 0, n - 1}]

terms = {1, 2, 4, 8};

Plot[
  Evaluate[Prepend[taylorSin[x, #] & /@ terms, Sin[x]]],
  {x, -2 Pi, 2 Pi},
  PlotRange -> {-2, 2},
  PlotStyle -> {{Black, Thick}, Automatic, Automatic, Automatic, Automatic},
  PlotLegends -> Prepend[Row[{"n = ", #}] & /@ terms, "sin(x)"],
  PlotTheme -> "Scientific",
  FrameLabel -> {"x", "y"},
  PlotLabel -> "Taylor series of sin(x) around x = 0",
  BaseStyle -> {FontSize -> 14},
  ImageSize -> 700
]
