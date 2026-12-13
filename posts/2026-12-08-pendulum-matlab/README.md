# Simple pendulum: nonlinear vs. small-angle

*[LinkedIn](https://www.linkedin.com/in/profmachado/) post · 2026-12-08 · MATLAB*

Simple pendulum code in MATLAB. The function 'pendulum(theta0, L, g, tspan)' solves the nonlinear equation and compares it with the small-angle approximation.

![grafico](grafico.png)

## How to run

```bash
matlab -batch "pendulum_compare"
```

Or open `pendulum_compare.m` in MATLAB and press Run. Base MATLAB only, no toolboxes.

## Code

![code](codigo.png)

Source: [pendulum_compare.m](pendulum_compare.m)
