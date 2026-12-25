import numpy as np
import matplotlib.pyplot as plt

plt.rcParams["font.size"] = 14


def heat_1d(alpha, length, nx, times, u0):
    # FTCS (forward-time, central-space) explicit scheme for u_t = alpha*u_xx:
    # u_i^{n+1} = u_i^n + alpha*dt/dx^2 * (u_{i+1} - 2u_i + u_{i-1}).
    # Ends (i=0, i=-1) are never updated, so they stay fixed at u0's boundary
    # values -> Dirichlet BC u(0,t) = u(L,t) = 0 for this u0. The explicit
    # scheme is only stable for alpha*dt/dx^2 <= 1/2; dt below uses a 0.4
    # safety factor.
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
# Sum of two sine (Fourier) modes that each satisfy u=0 at x=0,1: the exact
# solution is sin(pi x)*exp(-alpha*pi^2*t) + 0.5*sin(3 pi x)*exp(-alpha*9 pi^2*t),
# so the n=3 mode decays 9x faster than the n=1 mode (used below to verify FTCS).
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
