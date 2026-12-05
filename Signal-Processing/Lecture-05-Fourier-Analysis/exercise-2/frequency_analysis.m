%% FFT - Two-Frequency Signal Analysis
% Exercise 2

clear;
clc;
close all;

%% Prediction
% Expected spectral peaks:
% 15 Hz with amplitude 0.8
% 40 Hz with amplitude 0.4
% Frequency-bin spacing: 1 Hz

%% Signal parameters

fs = 200;
T = 1;

f1 = 15;
f2 = 40;

A1 = 0.8;
A2 = 0.4;

t = 0:1/fs:T-1/fs;

%% Generate the combined signal

x = A1*sin(2*pi*f1*t) + ...
    A2*sin(2*pi*f2*t);

N = length(x);

%% Time-domain visualization

figTime = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 550]);

plot(t, x, ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 1.5);

title('Combined 15 Hz and 40 Hz Signal', ...
    'Color', 'black');

xlabel('Time (s)', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

xlim([0 T]);

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

grid on;

exportgraphics(figTime, ...
    'time-domain-signal.png', ...
    'Resolution', 300);

close(figTime);

%% Calculate the FFT

Y = fft(x);

% Two-sided amplitude spectrum
P2 = abs(Y/N);

% Single-sided amplitude spectrum
P1 = P2(1:N/2+1);

P1(2:end-1) = 2*P1(2:end-1);

% Frequency axis
f = fs*(0:N/2)/N;

binSpacing = fs/N;

%% Identify the two dominant frequencies

[sortedAmplitudes, sortedIndices] = ...
    sort(P1, 'descend');

peakFrequencies = f(sortedIndices(1:2));

peakAmplitudes = sortedAmplitudes(1:2);

%% Frequency-domain visualization

figSpectrum = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 550]);

stem(f, P1, 'filled', ...
    'Color', [0.00 0.45 0.74], ...
    'MarkerSize', 4, ...
    'LineWidth', 1.2);

hold on;

plot(peakFrequencies, peakAmplitudes, ...
    'ro', ...
    'MarkerSize', 8, ...
    'LineWidth', 1.5);

for k = 1:2

    text(peakFrequencies(k)+2, ...
        peakAmplitudes(k), ...
        sprintf('%g Hz, A = %.2f', ...
        peakFrequencies(k), peakAmplitudes(k)), ...
        'Color', 'black', ...
        'FontSize', 11);

end

title('Single-Sided FFT Amplitude Spectrum', ...
    'Color', 'black');

xlabel('Frequency (Hz)', 'Color', 'black');
ylabel('Amplitude', 'Color', 'black');

xlim([0 fs/2]);
ylim([0 1]);

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

grid on;

hold off;

exportgraphics(figSpectrum, ...
    'two-frequency-spectrum.png', ...
    'Resolution', 300);

close(figSpectrum);

%% Numerical verification

fprintf('\n--- FFT Frequency Analysis ---\n');

fprintf('Sampling frequency: %d Hz\n', fs);
fprintf('Number of samples: %d\n', N);
fprintf('Recording duration: %.1f s\n', T);
fprintf('Frequency-bin spacing: %.2f Hz\n', ...
    binSpacing);

fprintf('\n--- Measured Spectral Peaks ---\n');

for k = 1:2

    fprintf('Peak %d: %.2f Hz, Amplitude: %.4f\n', ...
        k, peakFrequencies(k), peakAmplitudes(k));

end

%% Compare measured and expected results

assert(max(abs(peakFrequencies-[15 40])) < 1e-10);

assert(max(abs(peakAmplitudes-[0.8 0.4])) < 1e-10);

disp('Frequency verification: PASSED');
disp('Amplitude verification: PASSED');

disp('Exercise 2 completed successfully.');