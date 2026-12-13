import numpy as np
import matplotlib.pyplot as plt

plt.rcParams["font.size"] = 14


def heat_1d(alpha, length, nx, times, u0):
    x = np.linspace(0, length, nx)
    dx = x[1] - x[0]
    dt = 0.4 * dx**2 / alpha
    u = u0(x)
    t = 0.0
    profiles = []
    for target in times:
        while t < target - 1e-12:
            step = min(dt, target - t)
            u[1:-1] += alpha * step / dx**2 * (u[2:] - 2 * u[1:-1] + u[:-2])
            t += step
        profiles.append(u.copy())
    return x, profiles


times = [0, 2, 5, 10, 20]
initial = lambda x: np.sin(np.pi * x) + 0.5 * np.sin(3 * np.pi * x)
x, profiles = heat_1d(alpha=0.01, length=1.0, nx=101, times=times, u0=initial)

for t, u in zip(times, profiles):
    plt.plot(x, u, lw=2, label=f"t = {t} s")

plt.xlabel("Position x (m)")
plt.ylabel("Temperature u")
plt.title("1D heat equation, ends held at u = 0")
plt.grid(alpha=0.3)
plt.legend(loc="center left", bbox_to_anchor=(1, 0.5))
plt.savefig("grafico.png", dpi=150, bbox_inches="tight")
