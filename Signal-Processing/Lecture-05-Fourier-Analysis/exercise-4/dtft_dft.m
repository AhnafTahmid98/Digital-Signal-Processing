%% DTFT and DFT Comparison
% Exercise 4

clear;
clc;
close all;

%% Original discrete-time sequence

x = [1 1 1 1];

n = 0:length(x)-1;

%% Calculate DTFT

w = linspace(-pi, pi, 1000);

X = x * exp(-1j * (n.' * w));

dtftMagnitude = abs(X);

%% Calculate 4-point DFT

N4 = 4;

X4 = fftshift(fft(x, N4));

w4 = (-N4/2:N4/2-1) * (2*pi/N4);

%% Calculate 64-point DFT

N64 = 64;

X64 = fftshift(fft(x, N64));

w64 = (-N64/2:N64/2-1) * (2*pi/N64);

%% Create comparison figure

fig = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 1000]);

%% Plot 1 - DTFT

subplot(3,1,1);

plot(w, dtftMagnitude, ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 2);

title('DTFT Magnitude - 1000 Frequency Values', ...
    'Color', 'black');

xlabel('Angular Frequency (rad/sample)', ...
    'Color', 'black');

ylabel('Magnitude', 'Color', 'black');

%% Plot 2 - 4-point DFT

subplot(3,1,2);

plot(w, dtftMagnitude, '--', ...
    'Color', [0.65 0.65 0.65], ...
    'LineWidth', 1);

hold on;

stem(w4, abs(X4), 'filled', ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.5, ...
    'MarkerSize', 6);

title('4-Point DFT', 'Color', 'black');

xlabel('Angular Frequency (rad/sample)', ...
    'Color', 'black');

ylabel('Magnitude', 'Color', 'black');

legend('DTFT Reference', 'DFT Samples', ...
    'Location', 'northeast', ...
    'Color', 'white', ...
    'TextColor', 'black');

hold off;

%% Plot 3 - 64-point DFT

subplot(3,1,3);

plot(w, dtftMagnitude, '--', ...
    'Color', [0.65 0.65 0.65], ...
    'LineWidth', 1);

hold on;

stem(w64, abs(X64), 'filled', ...
    'Color', [0.15 0.60 0.25], ...
    'LineWidth', 1, ...
    'MarkerSize', 3);

title('64-Point DFT with Zero-Padding', ...
    'Color', 'black');

xlabel('Angular Frequency (rad/sample)', ...
    'Color', 'black');

ylabel('Magnitude', 'Color', 'black');

legend('DTFT Reference', 'DFT Samples', ...
    'Location', 'northeast', ...
    'Color', 'white', ...
    'TextColor', 'black');

hold off;

%% Apply consistent formatting

axesList = findall(fig, 'Type', 'axes');

for k = 1:numel(axesList)

    ax = axesList(k);

    set(ax, ...
        'Color', 'white', ...
        'XColor', 'black', ...
        'YColor', 'black', ...
        'FontSize', 11);

    xlim(ax, [-pi pi]);
    ylim(ax, [0 4.5]);

    xticks(ax, [-pi -pi/2 0 pi/2 pi]);

    xticklabels(ax, ...
        {'-\pi', '-\pi/2', '0', '\pi/2', '\pi'});

    grid(ax, 'on');

end

sgtitle('DTFT and DFT Magnitude Comparison', ...
    'Color', 'black');

%% Export figure

exportgraphics(fig, ...
    'dtft-dft-comparison.png', ...
    'Resolution', 300);

close(fig);

%% Verify theoretical DTFT zeros

zeroFrequencies = [-pi -pi/2 pi/2 pi];

zeroValues = x * exp(-1j * ...
    (n.' * zeroFrequencies));

%% Verify DFT samples against the DTFT

dtftAtW4 = x * exp(-1j * (n.' * w4));

dtftAtW64 = x * exp(-1j * (n.' * w64));

error4 = max(abs(X4-dtftAtW4));

error64 = max(abs(X64-dtftAtW64));

%% Numerical results

fprintf('\n--- DTFT and DFT Analysis ---\n');

fprintf('Original sequence length: %d\n', length(x));

fprintf('DTFT evaluation points: %d\n', length(w));

fprintf('4-point DFT spacing: %.6f rad/sample\n', ...
    2*pi/N4);

fprintf('64-point DFT spacing: %.6f rad/sample\n', ...
    2*pi/N64);

fprintf('Zeros added to 64-point FFT: %d\n', ...
    N64-length(x));

fprintf('\n4-point DFT magnitude:\n');

disp(abs(fft(x,4)));

fprintf('\n--- DTFT Zero Verification ---\n');

for k = 1:numel(zeroFrequencies)

    fprintf('w = %.6f, Magnitude = %.10f\n', ...
        zeroFrequencies(k), abs(zeroValues(k)));

end

fprintf('\nMaximum 4-point DFT error: %.3e\n', error4);

fprintf('Maximum 64-point DFT error: %.3e\n', error64);

%% Automatic validation

assert(max(abs(zeroValues)) < 1e-10);

assert(error4 < 1e-10);
assert(error64 < 1e-10);

disp('DTFT zero verification: PASSED');
disp('DFT comparison verification: PASSED');

disp('Exercise 4 completed successfully.');