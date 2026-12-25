import numpy as np
import matplotlib.pyplot as plt
from scipy.integrate import solve_ivp

plt.rcParams["font.size"] = 14


def lotka_volterra(alpha, beta, delta, gamma, x0, y0, t_end):
    # dx/dt = alpha*x - beta*x*y: prey grow exponentially (rate alpha) absent
    # predators, and are eaten at a rate proportional to encounters x*y.
    # dy/dt = delta*x*y - gamma*y: predators need prey to reproduce (delta*x*y)
    # and otherwise die off at rate gamma. This conservative system has no
    # fixed equilibrium point reached in finite time -> trajectories are closed
    # orbits in the (x,y) phase plane (right panel), never spiraling in or out.
    def rates(t, s):
        x, y = s
        return [alpha * x - beta * x * y, delta * x * y - gamma * y]

    t = np.linspace(0, t_end, 2000)
    return solve_ivp(rates, [0, t_end], [x0, y0], t_eval=t, rtol=1e-10, atol=1e-10)


sol = lotka_volterra(alpha=1.0, beta=0.1, delta=0.075, gamma=1.5,
                     x0=10, y0=5, t_end=30)

fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 5))
ax1.plot(sol.t, sol.y[0], lw=2, label="Prey x")
ax1.plot(sol.t, sol.y[1], lw=2, label="Predators y")
ax1.set(xlabel="Time", ylabel="Population", title="Populations over time")
ax1.set_ylim(0, 52)
ax1.legend(loc="upper center", ncol=2)
ax2.plot(sol.y[0], sol.y[1], lw=2, color="tab:green")
ax2.set(xlabel="Prey x", ylabel="Predators y", title="Phase plane (closed orbit)")
for ax in (ax1, ax2):
    ax.grid(alpha=0.3)
fig.tight_layout()
fig.savefig("grafico.png", dpi=150, bbox_inches="tight")
