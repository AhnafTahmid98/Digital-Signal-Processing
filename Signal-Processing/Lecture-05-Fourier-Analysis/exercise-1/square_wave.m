%% Fourier Series - Square Wave Approximation
% Exercise 1

clear;
clc;
close all;

%% Prediction
% Adding more odd harmonics should improve the square
% wave approximation and sharpen its transitions.
% Overshoot is expected near discontinuities.

%% Signal parameters

t = linspace(-1, 1, 4000);

harmonicLimits = [1 3 9 25];

fundamentalFrequency = 1;

%% Create ideal square wave reference

idealSignal = sign(sin(2*pi*fundamentalFrequency*t));

%% Create comparison figure

fig = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1200 850]);

fprintf('\n--- Fourier Series Analysis ---\n');

%% Calculate Fourier approximations

for i = 1:numel(harmonicLimits)

    H = harmonicLimits(i);

    x = zeros(size(t));

    % Sum the odd harmonic components
    for k = 1:2:H

        x = x + (4/pi) * ...
            sin(2*pi*k*fundamentalFrequency*t)/k;

    end

    %% Plot the result

    subplot(2, 2, i);

    plot(t, idealSignal, ...
        '--', ...
        'Color', [0.55 0.55 0.55], ...
        'LineWidth', 1);

    hold on;

    plot(t, x, ...
        'Color', [0.00 0.45 0.74], ...
        'LineWidth', 1.5);

    title(sprintf('Highest Harmonic H = %d', H), ...
        'Color', 'black');

    xlabel('Time (s)', 'Color', 'black');
    ylabel('Amplitude', 'Color', 'black');

    xlim([-1 1]);
    ylim([-1.5 1.5]);

    set(gca, ...
        'Color', 'white', ...
        'XColor', 'black', ...
        'YColor', 'black', ...
        'FontSize', 11);

    grid on;

    legend('Ideal Square Wave', ...
        'Fourier Approximation', ...
        'Location', 'southeast', ...
        'TextColor', 'black', ...
        'Color', 'white');

    hold off;

    %% Numerical evaluation

    componentCount = numel(1:2:H);

    rmse = sqrt(mean((idealSignal-x).^2));

    peakAmplitude = max(abs(x));

    fprintf('\nHighest harmonic: %d\n', H);
    fprintf('Number of components: %d\n', ...
        componentCount);
    fprintf('RMSE: %.4f\n', rmse);
    fprintf('Maximum absolute amplitude: %.4f\n', ...
        peakAmplitude);

end

sgtitle('Square Wave Approximation Using Fourier Series', ...
    'Color', 'black');

%% Export the figure

exportgraphics(fig, ...
    'square-wave-comparison.png', ...
    'Resolution', 300);

close(fig);

fprintf('\nExercise 1 completed successfully.\n');