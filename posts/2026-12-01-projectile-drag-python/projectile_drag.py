import numpy as np
import matplotlib.pyplot as plt
from scipy.integrate import solve_ivp

plt.rcParams["font.size"] = 14


def projectile(v0, angle, k, g=9.81):
    # Newton's 2nd law with quadratic air drag: F_drag = -k*m*|v|*v (drag
    # opposes velocity, magnitude grows with v^2). State s = [x, y, vx, vy];
    # dividing by mass gives ax = -k*|v|*vx, ay = -g - k*|v|*vy. k=0 recovers
    # the textbook no-drag parabola, used below as an analytic cross-check.
    theta = np.radians(angle)

    def motion(t, s):
        speed = np.hypot(s[2], s[3])
        return [s[2], s[3], -k * speed * s[2], -g - k * speed * s[3]]

    def ground(t, s):  # root-find y(t) = 0 to stop integration at landing
        return s[1]

    ground.terminal, ground.direction = True, -1
    start = [0, 0, v0 * np.cos(theta), v0 * np.sin(theta)]
    return solve_ivp(motion, [0, 60], start, events=ground, rtol=1e-9, max_step=0.01)


for k, label in [(0, "No drag"), (0.01, "Quadratic drag, k = 0.01 1/m")]:
    path = projectile(50, 45, k)
    reach = path.y_events[0][0][0]
    plt.plot(path.y[0], path.y[1], lw=2, label=f"{label} (range {reach:.1f} m)")

plt.xlabel("Horizontal distance (m)")
plt.ylabel("Height (m)")
plt.title("Projectile motion with air drag (v0 = 50 m/s, 45°)")
plt.ylim(0, 90)
plt.grid(alpha=0.3)
plt.legend(loc="upper center")
plt.savefig("grafico.png", dpi=150, bbox_inches="tight")
