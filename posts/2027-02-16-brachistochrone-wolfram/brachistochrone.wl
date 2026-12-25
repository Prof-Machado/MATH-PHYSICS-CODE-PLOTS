g = 9.81;
(* Descent time along a path (x(s), y(s)) released from rest, from energy
   conservation (1/2)v^2 = -g*y (y<=0 measured down from the start) giving
   speed v = sqrt(-2 g y). Time = integral of ds/v = integral of
   sqrt(dx^2+dy^2)/sqrt(-2 g y), i.e. arc length element over local speed. *)
descentTime[{x_, y_}, {s_, s0_, s1_}] :=
  NIntegrate[Sqrt[(D[x, s]^2 + D[y, s]^2)/(-2 g y)], {s, s0, s1}]

(* The cycloid x=s-Sin[s], y=Cos[s]-1 is the brachistochrone -- the curve of
   least descent time between the two points -- even though the straight
   line is the shortest path in distance; comparing their computed times
   below shows the cycloid winning despite not being the shortest route. *)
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
