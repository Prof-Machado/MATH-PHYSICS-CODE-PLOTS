(* Damped harmonic oscillator x'' + 2*zeta*omega*x' + omega^2*x = 0, written
   with damping ratio zeta and natural frequency omega so the regime is set
   purely by zeta: zeta<1 underdamped (decaying oscillation), zeta=1
   critically damped (fastest non-oscillatory return), zeta>1 overdamped
   (slower non-oscillatory return), each released from rest at x(0)=1. *)
oscillator[ζ_, ω_] := DSolveValue[
  {x''[t] + 2 ζ ω x'[t] + ω^2 x[t] == 0, x[0] == 1, x'[0] == 0},
  x[t], t
]

Plot[
  Evaluate[oscillator[#, 2] & /@ {0.1, 1, 2}],
  {t, 0, 10},
  PlotRange -> All,
  PlotTheme -> "Scientific",
  FrameLabel -> {"t", "x(t)"},
  PlotLegends -> {"Underdamped (ζ = 0.1)", "Critically damped (ζ = 1)", "Overdamped (ζ = 2)"},
  ImageSize -> 700
]
