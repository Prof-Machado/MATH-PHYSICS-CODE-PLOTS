orbit[r0_, v0_, tmax_] := NDSolveValue[{
    x''[t] == -4 Pi^2 x[t]/(x[t]^2 + y[t]^2)^(3/2),
    y''[t] == -4 Pi^2 y[t]/(x[t]^2 + y[t]^2)^(3/2),
    x[0] == r0, y[0] == 0, x'[0] == 0, y'[0] == v0},
  {x, y}, {t, 0, tmax}]

speeds = {4, 5, 2 Pi, 7.5};
paths = Through[orbit[1, #, 3][t]] & /@ speeds;

ParametricPlot[Evaluate[paths], {t, 0, 3},
  Epilog -> {Black, Disk[{0, 0}, 0.05]},
  PlotLegends -> (Row[{"v0 = ", #, " AU/yr"}] & /@ speeds),
  AspectRatio -> Automatic,
  PlotTheme -> "Scientific",
  FrameLabel -> {"x (AU)", "y (AU)"},
  PlotLabel -> "Planetary orbits around the Sun",
  BaseStyle -> {FontSize -> 14},
  ImageSize -> 700
]
