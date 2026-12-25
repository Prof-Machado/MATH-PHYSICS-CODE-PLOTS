import numpy as np
import matplotlib.pyplot as plt

plt.rcParams["font.size"] = 14


def monte_carlo_pi(n, seed=0):
    # Points land uniformly in the unit square [0,1]x[0,1]; the quarter-disc
    # x^2+y^2<=1 has area pi/4, so P(inside) = pi/4 -> pi ~= 4*(hits/n).
    # cumsum/arange gives the running estimate after each draw, whose error
    # shrinks as 1/sqrt(N) (classic Monte Carlo rate, visible in the log-x plot).
    rng = np.random.default_rng(seed)
    x, y = rng.random((2, n))
    inside = x**2 + y**2 <= 1
    estimates = 4 * np.cumsum(inside) / np.arange(1, n + 1)
    return x, y, inside, estimates


x, y, inside, estimates = monte_carlo_pi(n=100_000, seed=42)
n = np.arange(1, estimates.size + 1)
colors = np.where(inside, "tab:blue", "tab:red")

fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 6))
ax1.scatter(x[:3000], y[:3000], s=4, c=colors[:3000])
ax1.set(xlabel="x", ylabel="y", aspect="equal")
ax1.set_title("Inside (blue) and outside (red)")
ax2.semilogx(n, estimates, lw=1.5, label=f"Estimate ({estimates[-1]:.4f})")
ax2.axhline(np.pi, color="black", ls="--", label="π = 3.1416")
ax2.set(xlabel="Number of points N", ylabel="Estimate of π", ylim=(2.6, 3.6))
ax2.set_title("Convergence of the estimate")
ax2.legend(loc="lower right")
ax2.grid(alpha=0.3)
fig.tight_layout()
fig.savefig("grafico.png", dpi=150, bbox_inches="tight")
