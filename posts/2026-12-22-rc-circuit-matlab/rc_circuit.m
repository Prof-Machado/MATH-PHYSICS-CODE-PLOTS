R = 1e3;
C = 1e-3;
V0 = 5;
tSwitch = 5 * R * C;

[t, V] = rcCircuit(R, C, V0, tSwitch, 2 * tSwitch);

plot(t, V, t, V0 * (t < tSwitch), '--', 'LineWidth', 2)
xlabel('Time (s)')
ylabel('Voltage (V)')
title('RC circuit, \tau = RC = 1 s')
legend('Capacitor', 'Source', 'Location', 'northeast')
ylim([0 6])
grid on
set(gca, 'FontSize', 14)
exportgraphics(gcf, 'grafico.png', 'Resolution', 150)

function [t, V] = rcCircuit(R, C, V0, tSwitch, tEnd)
    source = @(t) V0 * (t < tSwitch);
    rhs = @(t, V) (source(t) - V) / (R * C);
    opts = odeset('RelTol', 1e-9, 'AbsTol', 1e-9, 'MaxStep', 0.01);
    [t, V] = ode45(rhs, [0 tEnd], 0, opts);
end
