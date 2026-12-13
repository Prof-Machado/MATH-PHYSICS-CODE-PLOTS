sigma = 10;
rho = 28;
beta = 8 / 3;
y0 = [1; 1; 1];

[t, y] = lorenz(sigma, rho, beta, y0, [0 50]);

plot3(y(:, 1), y(:, 2), y(:, 3), 'LineWidth', 0.6)
xlabel('x')
ylabel('y')
zlabel('z')
title('Lorenz attractor, \sigma = 10, \rho = 28, \beta = 8/3')
grid on
view(45, 15)
set(gca, 'FontSize', 14)
exportgraphics(gcf, 'grafico.png', 'Resolution', 150)

function [t, y] = lorenz(sigma, rho, beta, y0, tspan)
    rhs = @(t, y) [sigma * (y(2) - y(1));
                   y(1) * (rho - y(3)) - y(2);
                   y(1) * y(2) - beta * y(3)];
    opts = odeset('RelTol', 1e-10, 'AbsTol', 1e-10);
    [t, y] = ode45(rhs, linspace(tspan(1), tspan(2), 20000), y0, opts);
end
