(* Maclaurin series of sin(x): only odd powers appear (sin is odd), with
   alternating sign and factorial decay in the denominator, which is why the
   series is entire (converges for every x) yet needs more terms n to stay
   accurate as |x| grows further from the expansion point x=0. *)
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
