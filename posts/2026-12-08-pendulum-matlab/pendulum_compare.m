g = 9.81;
L = 1;
theta0 = deg2rad(60);

[t, theta] = pendulum(theta0, L, g, [0 10]);
% Small-angle (linearized) pendulum: sin(theta)~=theta gives theta''=-(g/L)theta,
% a simple harmonic oscillator with omega = sqrt(g/L) and the same initial
% conditions theta(0)=theta0, theta'(0)=0, solved analytically here for comparison.
thetaLinear = theta0 * cos(sqrt(g / L) * t);

plot(t, rad2deg(theta), t, rad2deg(thetaLinear), '--', 'LineWidth', 2)
xlabel('Time (s)')
ylabel('Angle (deg)')
title('Simple pendulum, \theta_0 = 60°')
legend('Nonlinear', 'Small-angle', 'Location', 'southoutside', 'Orientation', 'horizontal')
grid on
set(gca, 'FontSize', 14)
exportgraphics(gcf, 'grafico.png', 'Resolution', 150)

function [t, theta] = pendulum(theta0, L, g, tspan)
    % Exact (nonlinear) pendulum equation of motion: theta'' = -(g/L)*sin(theta),
    % written as a first-order system y=[theta; theta'] for ode45.
    rhs = @(t, y) [y(2); -g / L * sin(y(1))];
    opts = odeset('RelTol', 1e-10, 'AbsTol', 1e-10);
    [t, y] = ode45(rhs, linspace(tspan(1), tspan(2), 2000), [theta0; 0], opts);
    theta = y(:, 1);
end
