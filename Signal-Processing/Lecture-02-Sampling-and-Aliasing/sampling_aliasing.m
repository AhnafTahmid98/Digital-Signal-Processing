%% Sampling and Aliasing Investigation
% Digital Signal Processing

clear;
clc;
close all;

%% Task 1 - Original signal

signalFrequency = 10;
amplitude = 1;
duration = 1;

% High-resolution time vector
referenceFs = 10000;
t = 0:1/referenceFs:duration;

% Generate the reference sine wave
originalSignal = amplitude * ...
    sin(2*pi*signalFrequency*t);

% Create the figure
figOriginal = figure( ...
    'Color', 'white', ...
    'Visible', 'off', ...
    'Position', [100 100 1000 500]);

plot(t, originalSignal, ...
    'Color', [0.00 0.45 0.74], ...
    'LineWidth', 1.5);

title('Original 10 Hz Sinusoidal Signal', ...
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

legend('Original signal', ...
    'Location', 'northeast', ...
    'TextColor', 'black', ...
    'Color', 'white');

% Export the generated figure
exportgraphics(figOriginal, ...
    'original_signal.png', ...
    'Resolution', 300);

close(figOriginal);

%% Verify signal parameters

fprintf('\n--- Original Signal ---\n');
fprintf('Frequency: %.1f Hz\n', signalFrequency);
fprintf('Amplitude: %.1f\n', amplitude);
fprintf('Duration: %.1f s\n', duration);
fprintf('Signal period: %.3f s\n', 1/signalFrequency);
fprintf('Reference sampling rate: %d Hz\n', referenceFs);
fprintf('Reference samples: %d\n', length(t));
fprintf('Task 1 completed successfully.\n');

%% Task 2 - Sampling investigation

samplingRates = [15, 20, 25, 50, 100];

fprintf('\n--- Sampling Investigation ---\n');

for k = 1:numel(samplingRates)

    Fs = samplingRates(k);
    Ts = 1/Fs;

    % Generate sample times and sampled values
    sampleTimes = (0:round(duration*Fs)) / Fs;

    sampledSignal = amplitude * ...
        sin(2*pi*signalFrequency*sampleTimes);

    % Calculate sampling characteristics
    samplesPerCycle = Fs / signalFrequency;
    nyquistFrequency = Fs / 2;

    aliasFrequency = abs( ...
        mod(signalFrequency + Fs/2, Fs) - Fs/2);

    % Identify sampling condition
    if Fs < 2*signalFrequency
        condition = 'Undersampling - Aliasing';
    elseif Fs == 2*signalFrequency
        condition = 'Critical Nyquist Rate';
    else
        condition = 'Above Nyquist Rate';
    end

    % Create comparison figure
    figSampling = figure( ...
        'Color', 'white', ...
        'Visible', 'off', ...
        'Position', [100 100 1100 550]);

    % Plot the original reference signal
    plot(t, originalSignal, ...
        'Color', [0.00 0.45 0.74], ...
        'LineWidth', 1.5);

    hold on;

    % Overlay discrete samples
    stem(sampleTimes, sampledSignal, ...
        'filled', ...
        'Color', [0.85 0.33 0.10], ...
        'MarkerSize', 4, ...
        'LineWidth', 1);

    title(sprintf('10 Hz Signal Sampled at %d Hz', Fs), ...
        'Color', 'black');

    subtitle(condition, 'Color', 'black');

    xlabel('Time (s)', 'Color', 'black');
    ylabel('Amplitude', 'Color', 'black');

    xlim([0 duration]);
    ylim([-1.3 1.3]);

    set(gca, ...
        'Color', 'white', ...
        'XColor', 'black', ...
        'YColor', 'black', ...
        'FontSize', 11);

    grid on;

    legend('Original signal', 'Sampled points', ...
        'Location', 'northeast', ...
        'TextColor', 'black', ...
        'Color', 'white');

    hold off;

    % Export the figure
    filename = sprintf('sampling_%dHz.png', Fs);

    exportgraphics(figSampling, filename, ...
        'Resolution', 300);

    close(figSampling);

    % Display numerical results
    fprintf('\nSampling frequency: %d Hz\n', Fs);
    fprintf('Sampling period: %.4f s\n', Ts);
    fprintf('Number of samples: %d\n', numel(sampleTimes));
    fprintf('Samples per cycle: %.2f\n', samplesPerCycle);
    fprintf('Nyquist frequency: %.2f Hz\n', nyquistFrequency);
    fprintf('Folded frequency: %.2f Hz\n', aliasFrequency);
    fprintf('Maximum sampled amplitude: %.6f\n', ...
        max(abs(sampledSignal)));
    fprintf('Condition: %s\n', condition);

end

fprintf('\nTask 2 completed successfully.\n');
