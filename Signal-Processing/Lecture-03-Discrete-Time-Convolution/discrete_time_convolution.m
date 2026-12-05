%% Discrete-Time Signal Operations and Convolution
% Digital Signal Processing

clear;
close all;
clc;

% Reproducible random noise
rng(1);

%% Generate a discrete-time signal

n = 0:100;

clean = sin(0.1*pi*n);

%% Add Gaussian random noise

noiseLevel = 0.4;

noise = noiseLevel * randn(size(n));

measured = clean + noise;

%% Display clean and noisy signals

figOriginal = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 550]);

plot(n, clean, ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 2);

hold on;

plot(n, measured, ...
    'Color', [0.55 0.55 0.55], ...
    'LineWidth', 1);

title('Clean and Noisy Discrete-Time Signals', ...
    'Color', 'black');

xlabel('Sample Index n', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

xlim([0 100]);

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

grid on;

legend('Clean Signal', 'Noisy Signal', ...
    'Location', 'northeast', ...
    'TextColor', 'black', ...
    'Color', 'white');

hold off;

exportgraphics(figOriginal, ...
    'clean_vs_noisy.png', ...
    'Resolution', 300);

close(figOriginal);

%% Initial signal verification

signalPower = mean(clean.^2);
noisePower = mean(noise.^2);

initialSNR = 10*log10(signalPower/noisePower);

fprintf('\n--- Initial Signal Analysis ---\n');
fprintf('Number of samples: %d\n', numel(n));
fprintf('Signal period: %d samples\n', 20);
fprintf('Noise standard deviation: %.2f\n', noiseLevel);
fprintf('Signal power: %.4f\n', signalPower);
fprintf('Noise power: %.4f\n', noisePower);
fprintf('Initial SNR: %.2f dB\n', initialSNR);
fprintf('Signal generation completed successfully.\n');

%% Task 1 - Amplitude scaling

scaleFactor = 2;
scaled = scaleFactor * measured;

figScaling = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 550]);

plot(n, measured, ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 1.5);

hold on;

plot(n, scaled, ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.5);

title('Amplitude Scaling of the Noisy Signal', ...
    'Color', 'black');

xlabel('Sample Index n', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

xlim([0 100]);
grid on;

legend('Original Noisy Signal', 'Scaled Signal (x2)', ...
    'Location', 'northeast', ...
    'TextColor', 'black', ...
    'Color', 'white');

hold off;

exportgraphics(figScaling, ...
    'signal_operations.png', ...
    'Resolution', 300);

close(figScaling);

%% Verify amplitude scaling

fprintf('\n--- Amplitude Scaling ---\n');
fprintf('Scaling factor: %.1f\n', scaleFactor);
fprintf('Original peak amplitude: %.4f\n', ...
    max(abs(measured)));
fprintf('Scaled peak amplitude: %.4f\n', ...
    max(abs(scaled)));

assert(isequal(scaled, 2*measured));

disp('Amplitude scaling verification: PASSED');

%% Task 2 - Signal delay

delay = 5;

% Insert five zeros before the original signal
delayed = [zeros(1, delay), measured];

n_measured = 0:length(measured)-1;
n_delayed = 0:length(delayed)-1;

figDelay = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 550]);

plot(n_measured, measured, ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 1.5);

hold on;

plot(n_delayed, delayed, ...
    '--', ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.5);

title('Discrete-Time Signal Delay of 5 Samples', ...
    'Color', 'black');

xlabel('Sample Index n', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

xlim([0 n_delayed(end)]);
grid on;

legend('Original Noisy Signal', 'Delayed Signal', ...
    'Location', 'northeast', ...
    'TextColor', 'black', ...
    'Color', 'white');

hold off;

exportgraphics(figDelay, ...
    'signal_delay.png', ...
    'Resolution', 300);

close(figDelay);

%% Verify signal delay

fprintf('\n--- Signal Delay ---\n');
fprintf('Delay: %d samples\n', delay);
fprintf('Original signal length: %d\n', ...
    length(measured));
fprintf('Delayed signal length: %d\n', ...
    length(delayed));

assert(all(delayed(1:delay) == 0));
assert(isequal(delayed(delay+1:end), measured));

disp('Signal delay verification: PASSED');

%% Task 3 - Five-point moving-average filter

h5 = ones(1,5)/5;

filtered5 = conv(measured, h5, 'same');

figFilter5 = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 550]);

plot(n, clean, ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 2);

hold on;

plot(n, measured, ...
    'Color', [0.65 0.65 0.65], ...
    'LineWidth', 1);

plot(n, filtered5, ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 2);

title('Noise Reduction Using a 5-Point Moving Average', ...
    'Color', 'black');

xlabel('Sample Index n', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

xlim([0 100]);
grid on;

legend('Clean Signal', ...
    'Noisy Signal', ...
    '5-Point Filter', ...
    'Location', 'northeast', ...
    'TextColor', 'black', ...
    'Color', 'white');

hold off;

exportgraphics(figFilter5, ...
    'noise_filtering.png', ...
    'Resolution', 300);

close(figFilter5);

assert(length(filtered5) == length(measured));

disp('Five-point filter verification: PASSED');

%% Task 4 - Comparison of filter lengths

h15 = ones(1,15)/15;

filtered15 = conv(measured, h15, 'same');

figComparison = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1200 650]);

plot(n, clean, ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 2);

hold on;

plot(n, measured, ...
    'Color', [0.70 0.70 0.70], ...
    'LineWidth', 1);

plot(n, filtered5, ...
    '--', ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 2);

plot(n, filtered15, ...
    '-.', ...
    'Color', [0.15 0.60 0.25], ...
    'LineWidth', 2);

title('Comparison of Moving-Average Filter Lengths', ...
    'Color', 'black');

xlabel('Sample Index n', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

xlim([0 100]);
grid on;

legend('Clean Signal', ...
    'Noisy Signal', ...
    '5-Point Filter', ...
    '15-Point Filter', ...
    'Location', 'northeast', ...
    'TextColor', 'black', ...
    'Color', 'white');

hold off;

exportgraphics(figComparison, ...
    'filter_comparison.png', ...
    'Resolution', 300);

close(figComparison);

assert(length(filtered15) == length(measured));

disp('Fifteen-point filter verification: PASSED');

%% Numerical performance evaluation

% Root mean square error
rmseNoisy = sqrt(mean((measured-clean).^2));
rmse5 = sqrt(mean((filtered5-clean).^2));
rmse15 = sqrt(mean((filtered15-clean).^2));

% Signal-to-noise-and-distortion ratio
snrNoisy = 10*log10( ...
    mean(clean.^2)/mean((measured-clean).^2));

snr5 = 10*log10( ...
    mean(clean.^2)/mean((filtered5-clean).^2));

snr15 = 10*log10( ...
    mean(clean.^2)/mean((filtered15-clean).^2));

% Theoretical amplitude response at signal frequency
omega = 0.1*pi;

gain5 = abs(sum(h5 .* exp(-1i*omega*(0:4))));
gain15 = abs(sum(h15 .* exp(-1i*omega*(0:14))));

fprintf('\n--- Filter Performance Evaluation ---\n');

fprintf('\nOriginal noisy signal:\n');
fprintf('RMSE: %.4f\n', rmseNoisy);
fprintf('SNR: %.2f dB\n', snrNoisy);

fprintf('\n5-point moving-average filter:\n');
fprintf('RMSE: %.4f\n', rmse5);
fprintf('SNR: %.2f dB\n', snr5);
fprintf('Theoretical amplitude gain: %.4f\n', gain5);

fprintf('\n15-point moving-average filter:\n');
fprintf('RMSE: %.4f\n', rmse15);
fprintf('SNR: %.2f dB\n', snr15);
fprintf('Theoretical amplitude gain: %.4f\n', gain15);

fprintf('\nAll experiments completed successfully.\n');
