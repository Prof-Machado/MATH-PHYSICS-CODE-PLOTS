mu = 1;
tEnd = 30;

[t, inside] = vanDerPol(mu, [0.1; 0], tEnd);
[~, outside] = vanDerPol(mu, [3; 0], tEnd);

plot(inside(:, 1), inside(:, 2), outside(:, 1), outside(:, 2), 'LineWidth', 1.5)
xlabel('Position x')
ylabel('Velocity dx/dt')
title('Van der Pol oscillator, \mu = 1')
legend('Start inside', 'Start outside', 'Location', 'southoutside', 'NumColumns', 2)
axis equal
grid on
set(gca, 'FontSize', 14)
exportgraphics(gcf, 'grafico.png', 'Resolution', 150)

function [t, y] = vanDerPol(mu, y0, tEnd)
    % Van der Pol equation x'' - mu*(1-x^2)*x' + x = 0: the damping term
    % mu*(1-x^2)*x' is negative (energy-adding) for |x|<1 and positive
    % (energy-removing) for |x|>1, so trajectories starting inside or outside
    % the unit circle are both pulled onto the same stable limit cycle --
    % shown here by the "start inside" and "start outside" orbits converging.
    rhs = @(t, y) [y(2); mu * (1 - y(1)^2) * y(2) - y(1)];
    opts = odeset('RelTol', 1e-10, 'AbsTol', 1e-10);
    [t, y] = ode45(rhs, linspace(0, tEnd, 3000), y0, opts);
end
