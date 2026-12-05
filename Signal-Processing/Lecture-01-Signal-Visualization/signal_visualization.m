%%  Signal Visualization with MATLAB
% Task 1: Generate a sine wave

clear;
clc;
close all;

%% Signal parameters

Fs = 1000;       % Sampling frequency (Hz)
A = 1;           % Amplitude
f = 5;           % Signal frequency (Hz)
duration = 1;    % Duration (seconds)

%% Generate sine wave

t = 0:1/Fs:duration;
x = A * sin(2*pi*f*t);

%% Visualize signal

fig = figure('Color', 'w', 'Visible', 'off');

plot(t, x, 'LineWidth', 1.5);

title('5 Hz Sinusoidal Signal');
xlabel('Time (s)');
ylabel('Amplitude');

xlim([0 duration]);
ylim([-1.2 1.2]);
grid on;

%% Export result

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'GridColor', [0.5 0.5 0.5], ...
    'FontSize', 11);

set(get(gca, 'Title'), 'Color', 'black');
set(get(gca, 'XLabel'), 'Color', 'black');
set(get(gca, 'YLabel'), 'Color', 'black');

exportgraphics(fig, 'sine_wave.png', 'Resolution', 300);

close(fig);

fprintf('Frequency: %.1f Hz\n', f);
fprintf('Amplitude: %.1f\n', A);
fprintf('Duration: %.1f seconds\n', duration);
fprintf('Task 1 completed successfully.\n');

%% Task 2 - Frequency comparison

frequencies = [2, 5, 10];

figFrequency = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 900 750]);

for k = 1:length(frequencies)

    frequency = frequencies(k);

    signal = sin(2*pi*frequency*t);

    subplot(3, 1, k);

    plot(t, signal, ...
        'Color', [0.00 0.45 0.74], ...
        'LineWidth', 1.5);

    title(sprintf('Frequency = %d Hz', frequency), ...
        'Color', 'black');

    xlabel('Time (s)', 'Color', 'black');
    ylabel('Amplitude', 'Color', 'black');

    xlim([0 duration]);
    ylim([-1.2 1.2]);

    set(gca, ...
        'Color', 'white', ...
        'XColor', 'black', ...
        'YColor', 'black', ...
        'FontSize', 11);

    grid on;

end

sgtitle('Comparison of Different Frequencies', ...
    'Color', 'black');

exportgraphics(figFrequency, ...
    'frequency_comparison.png', ...
    'Resolution', 300);

close(figFrequency);

disp('Task 2 completed successfully.');

%% Task 3 - Amplitude comparison

amplitudes = [0.5, 1, 2];
fixedFrequency = 5;

figAmplitude = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 900 750]);

for k = 1:length(amplitudes)

    amplitude = amplitudes(k);

    signal = amplitude * sin(2*pi*fixedFrequency*t);

    subplot(3, 1, k);

    plot(t, signal, ...
        'Color', [0.85 0.33 0.10], ...
        'LineWidth', 1.5);

    title(sprintf('Amplitude = %.1f', amplitude), ...
        'Color', 'black');

    xlabel('Time (s)', 'Color', 'black');
    ylabel('Amplitude', 'Color', 'black');

    xlim([0 duration]);
    ylim([-2.2 2.2]);

    set(gca, ...
        'Color', 'white', ...
        'XColor', 'black', ...
        'YColor', 'black', ...
        'FontSize', 11);

    grid on;

end

sgtitle('Comparison of Different Amplitudes', ...
    'Color', 'black');

exportgraphics(figAmplitude, ...
    'amplitude_comparison.png', ...
    'Resolution', 300);

close(figAmplitude);

disp('Task 3 completed successfully.');

%% Task 4 - Noise analysis

% Generate a clean sine wave
cleanSignal = sin(2*pi*5*t);

% Generate reproducible Gaussian noise
rng(42);

noiseLevel = 0.3;
noise = noiseLevel * randn(size(t));

% Combine the clean signal and noise
noisySignal = cleanSignal + noise;

% Use identical axis limits for both signals
axisLimit = max(abs([cleanSignal, noisySignal])) * 1.1;

figNoise = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 900 650]);

signals = {cleanSignal, noisySignal};
titles = {'Clean Signal', 'Signal with Gaussian Noise'};
colors = [0.00 0.45 0.74; 0.85 0.10 0.10];

for k = 1:2

    subplot(2, 1, k);

    plot(t, signals{k}, ...
        'Color', colors(k,:), ...
        'LineWidth', 1.2);

    title(titles{k}, 'Color', 'black');

    xlabel('Time (s)', 'Color', 'black');
    ylabel('Amplitude', 'Color', 'black');

    xlim([0 duration]);
    ylim([-axisLimit axisLimit]);

    set(gca, ...
        'Color', 'white', ...
        'XColor', 'black', ...
        'YColor', 'black', ...
        'FontSize', 11);

    grid on;

end

sgtitle('Effect of Random Noise on a Sine Wave', ...
    'Color', 'black');

exportgraphics(figNoise, ...
    'clean_vs_noisy_signal.png', ...
    'Resolution', 300);

close(figNoise);

%% Numerical verification

signalPower = mean(cleanSignal.^2);
noisePower = mean(noise.^2);

snrValue = 10 * log10(signalPower / noisePower);

fprintf('\n--- Noise Analysis ---\n');
fprintf('Signal power: %.4f\n', signalPower);
fprintf('Noise power: %.4f\n', noisePower);
fprintf('SNR: %.2f dB\n', snrValue);
fprintf('Task 4 completed successfully.\n');
