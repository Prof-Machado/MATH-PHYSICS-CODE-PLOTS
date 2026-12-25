q = 1.602e-19;
m = 1.673e-27;
B = [0; 0; 1e-3];
v0 = [1e5; 0; 2e4];
% Run for 3 cyclotron periods T = 2*pi*m/(q*|B|) (from equating the magnetic
% force to centripetal force, qvB = m*v^2/r with omega=v/r=qB/m).
tEnd = 3 * 2 * pi * m / (q * norm(B));

[t, r] = chargedParticle(q, m, B, v0, tEnd);

plot3(r(:, 1), r(:, 2), r(:, 3), 'LineWidth', 2)
xlabel('x (m)')
ylabel('y (m)')
zlabel('z (m)')
title('Proton in a uniform magnetic field, B = 1 mT')
axis equal
grid on
view(-30, 20)
set(gca, 'FontSize', 14)
exportgraphics(gcf, 'grafico.png', 'Resolution', 150)

function [t, r] = chargedParticle(q, m, B, v0, tEnd)
    % Lorentz force (B field only): m*dv/dt = q*v x B, so dv/dt = (q/m)*(v x B).
    % State y=[x;y;z;vx;vy;vz]. Velocity component along B is unaffected (v x B
    % has no component along B), so motion is uniform along B and circular in
    % the plane perpendicular to it -- a helix.
    rhs = @(t, y) [y(4:6); q / m * cross(y(4:6), B)];
    opts = odeset('RelTol', 1e-10, 'AbsTol', 1e-12);
    [t, y] = ode45(rhs, linspace(0, tEnd, 3000), [0; 0; 0; v0], opts);
    r = y(:, 1:3);
end
