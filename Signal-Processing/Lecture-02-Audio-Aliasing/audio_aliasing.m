%% Audio Sampling and Aliasing
% Based on the official assignment starter code

clear;
close all;
clc;

%% Original signal

fs_original = 48000;
signal_frequency = 7000;
duration = 2;
amplitude = 0.20;

t = 0:1/fs_original:duration-1/fs_original;

x = amplitude * sin(2*pi*signal_frequency*t);

%% Listen to the original signal

disp('Original signal: 7 kHz');

sound(x, fs_original);
pause(duration + 1);

%% Select a new sampling frequency

% Change only this value for each experiment
fs_low = 8000;

M = fs_original / fs_low;

if mod(M,1) ~= 0
    error('Choose a sampling frequency that divides 48000.');
end

%% Downsample without anti-aliasing filter

x_alias = x(1:M:end);

nyquist_frequency = fs_low / 2;

fprintf('\n--- Audio Sampling Analysis ---\n');
fprintf('Original frequency: %.0f Hz\n', signal_frequency);
fprintf('Original sampling rate: %.0f Hz\n', fs_original);
fprintf('New sampling rate: %.0f Hz\n', fs_low);
fprintf('Nyquist frequency: %.0f Hz\n', nyquist_frequency);
fprintf('Downsampling factor: %d\n', M);

%% Listen to the downsampled signal

disp('Downsampled signal');

sound(x_alias, fs_low);
pause(duration + 1);

%% Calculate frequency spectra

[P_original, F_original] = ...
    periodogram(x, [], [], fs_original);

[P_sampled, F_sampled] = ...
    periodogram(x_alias, [], [], fs_low);

% Detect dominant spectral peak

[~, peakIndex] = max(P_sampled);
observedPeak = F_sampled(peakIndex);

fprintf('Observed peak: %.2f Hz\n', observedPeak);

if signal_frequency > nyquist_frequency
    fprintf('Aliasing: Yes\n');
else
    fprintf('Aliasing: No\n');
end

%% Compare frequency spectra

fig = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 750]);

% Original signal spectrum

subplot(2,1,1);

plot(F_original/1000, ...
    10*log10(P_original + eps), ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 1.2);

xline(7, '--r', 'Original: 7 kHz', ...
    'LineWidth', 1.5);

title('Original Signal: 7 kHz', ...
    'Color', 'black');

xlabel('Frequency (kHz)', 'Color', 'black');
ylabel('PSD (dB/Hz)', 'Color', 'black');

xlim([0 10]);

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

grid on;

% Downsampled signal spectrum

subplot(2,1,2);

plot(F_sampled/1000, ...
    10*log10(P_sampled + eps), ...
    'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.2);

xline(observedPeak/1000, '--r', ...
    sprintf('Peak: %.2f kHz', observedPeak/1000), ...
    'LineWidth', 1.5);

title(sprintf('After Downsampling: Fs = %g kHz', ...
    fs_low/1000), 'Color', 'black');

xlabel('Frequency (kHz)', 'Color', 'black');
ylabel('PSD (dB/Hz)', 'Color', 'black');

xlim([0 fs_low/2000]);

set(gca, ...
    'Color', 'white', ...
    'XColor', 'black', ...
    'YColor', 'black', ...
    'FontSize', 11);

grid on;

sgtitle('Audio Sampling and Aliasing Investigation', ...
    'Color', 'black');

%% Export figure

filename = sprintf('sampling_%gkHz.png', ...
    fs_low/1000);

exportgraphics(fig, filename, ...
    'Resolution', 300);

close(fig);

fprintf('Figure saved: %s\n', filename);
fprintf('Experiment completed successfully.\n');
