g = 9.81;
descentTime[{x_, y_}, {s_, s0_, s1_}] :=
  NIntegrate[Sqrt[(D[x, s]^2 + D[y, s]^2)/(-2 g y)], {s, s0, s1}]

paths = {{s - Sin[s], Cos[s] - 1}, {s, -2 s/Pi}};
names = {"Cycloid", "Straight line"};
times = descentTime[#, {s, 0, Pi}] & /@ paths;

ParametricPlot[paths, {s, 0, Pi},
  PlotLegends -> MapThread[
    Row[{#1, ": t = ", NumberForm[#2, {3, 2}], " s"}] &, {names, times}],
  Epilog -> {PointSize[0.015], Point[{{0, 0}, {Pi, -2}}]},
  AspectRatio -> Automatic,
  PlotTheme -> "Scientific",
  FrameLabel -> {"x (m)", "y (m)"},
  PlotLabel -> "Brachistochrone: fastest descent under gravity",
  BaseStyle -> {FontSize -> 14},
  ImageSize -> 700
]
