import numpy as np
import matplotlib.pyplot as plt

plt.rcParams.update({"font.size": 14, "axes.grid": True, "grid.alpha": 0.3})


def lagrange(nodes, values, x):
    # Lagrange form: p(x) = sum_j y_j * L_j(x), L_j(x) = prod_{k!=j} (x-x_k)/(x_j-x_k).
    # Each L_j is 1 at its own node and 0 at every other node, so p interpolates
    # exactly (y_j) at (x_j) regardless of node spacing.
    total = np.zeros_like(x)
    for j, (xj, yj) in enumerate(zip(nodes, values)):
        others = np.delete(nodes, j)
        total += yj * np.prod((x[:, None] - others) / (xj - others), axis=1)
    return total


# Runge's function: smooth but with poles near the real axis at x=+-i/5,
# which is what makes high-degree interpolation at equispaced nodes diverge
# near the endpoints (Runge's phenomenon). Chebyshev nodes cluster near the
# endpoints and keep the interpolation error bounded as degree grows.
runge = lambda x: 1 / (1 + 25 * x**2)
equispaced = lambda n: np.linspace(-1, 1, n + 1)
chebyshev = lambda n: np.cos((2 * np.arange(n + 1) + 1) * np.pi / (2 * n + 2))
x = np.linspace(-1, 1, 1001)
degrees = np.arange(2, 31, 2)

fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 5.5))
ax1.plot(x, runge(x), "k", lw=2.5, label="f(x) = 1/(1 + 25x²)")
for nodes, name in [(equispaced, "Equispaced"), (chebyshev, "Chebyshev")]:
    fit = lambda n: lagrange(nodes(n), runge(nodes(n)), x)
    ax1.plot(x, fit(10), lw=2, label=f"{name}, n = 10")
    errors = [np.max(np.abs(fit(n) - runge(x))) for n in degrees]
    ax2.semilogy(degrees, errors, "o-", lw=2, label=f"{name} nodes")
ax1.set(xlabel="x", ylabel="y", ylim=(-0.5, 2.1), title="Degree 10, 11 nodes")
ax2.set(xlabel="Polynomial degree n", ylabel="Maximum error")
ax2.set_title("Runge's phenomenon")
ax1.legend(loc="upper center", fontsize=12)
ax2.legend(loc="lower left")
fig.tight_layout()
fig.savefig("grafico.png", dpi=150, bbox_inches="tight")
