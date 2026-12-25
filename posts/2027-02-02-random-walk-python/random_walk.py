import numpy as np
import matplotlib.pyplot as plt

plt.rcParams["font.size"] = 14


def random_walk(walkers, steps, seed=0):
    # Symmetric +-1 steps are the discrete analogue of 1D diffusion: each
    # jump has mean 0 and variance 1, so after n independent steps
    # Var(x) = E[x^2] = n (since <x>=0). Comparing to the diffusion relation
    # MSD = 2*D*n identifies D = 1/2 for this unit-step walk (checked below
    # with a linear fit of the simulated MSD vs n).
    rng = np.random.default_rng(seed)
    jumps = rng.choice([-1, 1], size=(walkers, steps))
    positions = np.hstack([np.zeros((walkers, 1)), np.cumsum(jumps, axis=1)])
    return positions, np.mean(positions**2, axis=0)


positions, msd = random_walk(walkers=5000, steps=1000, seed=7)
n = np.arange(msd.size)
diffusion = np.polyfit(n, msd, 1)[0] / 2

fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 5))
ax1.plot(n, positions[:20].T, lw=1)
ax1.set(xlabel="Step n", ylabel="Position x", title="20 of 5000 walkers")
ax2.plot(n, msd, lw=2, label=f"Simulation (D = {diffusion:.3f})")
ax2.plot(n, n, "k--", label="Theory: MSD = 2Dn, D = 0.5")
ax2.set(xlabel="Step n", ylabel="Mean squared displacement")
ax2.set_title("Diffusion: MSD grows linearly")
ax2.legend(loc="upper left")
for ax in (ax1, ax2):
    ax.grid(alpha=0.3)
fig.tight_layout()
fig.savefig("grafico.png", dpi=150, bbox_inches="tight")
