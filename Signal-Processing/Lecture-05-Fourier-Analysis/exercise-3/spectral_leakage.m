%% Spectral Leakage and Zero-Padding
% Exercise 3

clear;
clc;
close all;

%% Individual signal parameters

d = 1;

fs = 200;

f1 = 15;
f2 = 13.2 + 0.17*d;

A1 = 0.8;
A2 = 0.4;

%% Prediction
% The second frequency does not align with the DFT grid.
% Spectral leakage is therefore expected.
% A longer recording improves frequency resolution.
% Zero-padding produces a denser spectrum without
% increasing the amount of measured information.

%% Experiment 1 - One-second recording

T1 = 1;

t1 = 0:1/fs:T1-1/fs;

x1 = A1*sin(2*pi*f1*t1) + ...
     A2*sin(2*pi*f2*t1);

N1 = length(x1);

[fShort, PShort] = amplitudeSpectrum(x1, fs, N1);

%% Experiment 2 - Four-second recording

T4 = 4;

t4 = 0:1/fs:T4-1/fs;

x4 = A1*sin(2*pi*f1*t4) + ...
     A2*sin(2*pi*f2*t4);

N4 = length(x4);

[fLong, PLong] = amplitudeSpectrum(x4, fs, N4);

%% Experiment 3 - Zero-padding

Npad = 4*N1;

[fPadded, PPadded] = ...
    amplitudeSpectrum(x1, fs, Npad);

%% Organize experimental results

frequencies = {fShort, fLong, fPadded};

spectra = {PShort, PLong, PPadded};

plotTitles = {
    'One-Second Recording'
    'Four-Second Recording'
    'Zero-Padded One-Second Recording'
};

filenames = {
    'one-second-spectrum.png'
    'four-second-spectrum.png'
    'zero-padded-spectrum.png'
};

colors = [
    0.00 0.45 0.74
    0.15 0.60 0.25
    0.85 0.33 0.10
];

%% Generate individual figures

for k = 1:3

    fig = figure( ...
        'Color', 'white', ...
        'Visible', 'off', ...
        'Position', [100 100 1100 550]);

    drawSpectrum( ...
        frequencies{k}, spectra{k}, ...
        plotTitles{k}, f1, f2, colors(k,:));

    exportgraphics(fig, filenames{k}, ...
        'Resolution', 300);

    close(fig);

end

%% Combined spectrum comparison

figComparison = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1100 1000]);

for k = 1:3

    subplot(3,1,k);

    drawSpectrum( ...
        frequencies{k}, spectra{k}, ...
        plotTitles{k}, f1, f2, colors(k,:));

end

sgtitle('Spectral Leakage and Zero-Padding Comparison', ...
    'Color', 'black');

exportgraphics(figComparison, ...
    'leakage-comparison.png', ...
    'Resolution', 300);

close(figComparison);

%% Numerical verification

fprintf('\n--- Individual Signal Parameters ---\n');

fprintf('Student digit: %d\n', d);
fprintf('First frequency: %.2f Hz\n', f1);
fprintf('Second frequency: %.2f Hz\n', f2);
fprintf('Sampling frequency: %d Hz\n', fs);

fprintf('\n--- One-Second Recording ---\n');
fprintf('Actual samples: %d\n', N1);
fprintf('FFT length: %d\n', N1);
fprintf('Bin spacing: %.4f Hz\n', fs/N1);
fprintf('Cycles of second component: %.2f\n', f2*T1);

fprintf('\n--- Four-Second Recording ---\n');
fprintf('Actual samples: %d\n', N4);
fprintf('FFT length: %d\n', N4);
fprintf('Bin spacing: %.4f Hz\n', fs/N4);
fprintf('Cycles of second component: %.2f\n', f2*T4);

fprintf('\n--- Zero-Padded Recording ---\n');
fprintf('Actual samples: %d\n', N1);
fprintf('FFT length: %d\n', Npad);
fprintf('Added zeros: %d\n', Npad-N1);
fprintf('FFT grid spacing: %.4f Hz\n', fs/Npad);

%% Automatic validation

assert(N1 == 200);
assert(N4 == 800);
assert(Npad == 800);

assert(abs(f2-13.37) < 1e-10);

disp('Sample count verification: PASSED');
disp('Individual frequency verification: PASSED');

disp('Exercise 3 completed successfully.');

%% Local function - Single-sided amplitude spectrum

function [f, P1] = amplitudeSpectrum(x, fs, Nfft)

    N = length(x);

    Y = fft(x, Nfft);

    % Normalize using the number of actual samples
    P2 = abs(Y/N);

    P1 = P2(1:Nfft/2+1);

    P1(2:end-1) = 2*P1(2:end-1);

    f = fs*(0:Nfft/2)/Nfft;

end

%% Local function - Spectrum visualization

function drawSpectrum(f, P, plotTitle, f1, f2, color)

    plot(f, P, ...
        '-o', ...
        'Color', color, ...
        'LineWidth', 1.2, ...
        'MarkerSize', 3);

    hold on;

    xline(f1, '--k', ...
        sprintf('%.2f Hz', f1), ...
        'LineWidth', 1.2);

    xline(f2, '--r', ...
        sprintf('%.2f Hz', f2), ...
        'LineWidth', 1.2);

    title(plotTitle, 'Color', 'black');

    xlabel('Frequency (Hz)', 'Color', 'black');
    ylabel('Amplitude', 'Color', 'black');

    xlim([5 25]);
    ylim([0 1.2]);

    set(gca, ...
        'Color', 'white', ...
        'XColor', 'black', ...
        'YColor', 'black', ...
        'FontSize', 11);

    grid on;

    hold off;

end