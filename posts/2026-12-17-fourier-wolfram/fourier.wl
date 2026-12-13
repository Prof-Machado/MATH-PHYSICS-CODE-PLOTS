squareWaveSeries[x_, n_] := 4/Pi Sum[Sin[(2 k - 1) x]/(2 k - 1), {k, 1, n}]

terms = {1, 3, 10};

Plot[
  Evaluate[Prepend[squareWaveSeries[x, #] & /@ terms, SquareWave[x/(2 Pi)]]],
  {x, -Pi, Pi},
  PlotStyle -> {{Black, Thick}, Automatic, Automatic, Automatic},
  PlotLegends -> Prepend[Row[{"n = ", #}] & /@ terms, "Square wave"],
  PlotTheme -> "Scientific",
  FrameLabel -> {"x", "f(x)"},
  PlotLabel -> "Fourier series of a square wave",
  BaseStyle -> {FontSize -> 14},
  ImageSize -> 700
]
