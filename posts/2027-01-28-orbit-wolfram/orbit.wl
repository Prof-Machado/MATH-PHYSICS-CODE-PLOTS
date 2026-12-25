(* Newtonian gravity in AU/year units: with G*Msun = 4*pi^2 AU^3/yr^2 (from
   Kepler's third law, since Earth has r0=1 AU and period 1 yr), the
   acceleration -GM*r/|r|^3 becomes -4*pi^2*(x,y)/(x^2+y^2)^(3/2). Starting
   at r0 with purely tangential velocity v0 traces an ellipse (bound orbit)
   if v0 < escape speed, or an unbound hyperbola if v0 is large enough. *)
orbit[r0_, v0_, tmax_] := NDSolveValue[{
    x''[t] == -4 Pi^2 x[t]/(x[t]^2 + y[t]^2)^(3/2),
    y''[t] == -4 Pi^2 y[t]/(x[t]^2 + y[t]^2)^(3/2),
    x[0] == r0, y[0] == 0, x'[0] == 0, y'[0] == v0},
  {x, y}, {t, 0, tmax}]

(* v0 = 2*pi AU/yr at r0 = 1 AU is exactly Earth's circular orbital speed
   sqrt(GM/r0) = sqrt(4*pi^2) = 2*pi, so that case is a perfect circle;
   the others are slower/faster ellipses or hyperbolas for comparison. *)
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
