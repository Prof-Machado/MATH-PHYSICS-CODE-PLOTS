(* Newton's method: x_{n+1} = x_n - f(x_n)/f'(x_n) follows the tangent line
   at (x_n, f(x_n)) down to the x-axis, which is a quadratic-convergence
   approximation to the root near a point where f' is well-behaved. *)
newton[f_, x0_, n_] := NestList[# - f[#]/f'[#] &, x0, n]

f[x_] := x^3 - 2 x - 5
steps = newton[f, 3., 4];
(* Each tangent segment runs from the current point on the curve to where
   that tangent line crosses y=0 -- i.e. to the next iterate. *)
tangents = Line[{{#, f[#]}, {# - f[#]/f'[#], 0}}] & /@ Most[steps];

Plot[f[x], {x, 1.8, 3.2},
  PlotStyle -> Thick,
  Epilog -> {Red, Dashed, tangents, PointSize[0.015], Point[{#, f[#]} & /@ steps]},
  PlotTheme -> "Scientific",
  FrameLabel -> {"x", "f(x)"},
  PlotLabel -> "Newton's method: x³ − 2x − 5 = 0",
  BaseStyle -> {FontSize -> 14},
  ImageSize -> 700
]
