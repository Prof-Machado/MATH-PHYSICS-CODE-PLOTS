r = linspace(2.5, 4, 1500);
x0 = 0.5;
nTransient = 1000;
nKeep = 200;

x = logisticBifurcation(r, x0, nTransient, nKeep);

plot(repmat(r, nKeep, 1), x, 'k.', 'MarkerSize', 1)
xlabel('Growth rate r')
ylabel('Long-term population x')
title('Logistic map, x_{n+1} = r x_n (1 - x_n)')
xlim([2.5 4])
set(gca, 'FontSize', 14)
exportgraphics(gcf, 'grafico.png', 'Resolution', 150)

function x = logisticBifurcation(r, x0, nTransient, nKeep)
    xn = x0 * ones(size(r));
    for k = 1:nTransient
        xn = r .* xn .* (1 - xn);
    end
    x = zeros(nKeep, numel(r));
    for k = 1:nKeep
        xn = r .* xn .* (1 - xn);
        x(k, :) = xn;
    end
end
