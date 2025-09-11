clear all;
close all;
clc;

fs = 100;               % Sampling freq
t = 0:1/fs:2;          % Time vector 
N = length(t);

% chirip freqs limit
f0 = 1;              
f1 = 10;               

% chirp signal with linearly increasing freq
x1 = chirp(t, f0, max(t), f1);

% 5 sample delay
delay_samples = 5;
x2 = [zeros(1, delay_samples), x1(1:end-delay_samples)];

[correlation, lags] = xcorr(x1, x2);
lag_time = lags / fs;
actual_delay_time = delay_samples / fs;

% Results
fprintf('Starting frequency: %.1f Hz\n', f0);
fprintf('Ending frequency: %.1f Hz\n', f1);
fprintf('Sampling frequency: %.1f Hz\n', fs);
fprintf('Delay in samples: %d\n', delay_samples);
fprintf('Actual time delay: %.3f seconds\n', actual_delay_time);

% Plot results
subplot(2,1,1);
plot(t, x1, 'b-', 'LineWidth', 2); hold on;
plot(t, x2, 'r--', 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Amplitude');
title('Chirp Signals (Linear Frequency Sweep)');
grid on;


subplot(2,1,2);
plot(lag_time, correlation, 'g-', 'LineWidth', 1.5);
xlabel('Lag (s)');
ylabel('Correlation');
title('Cross-Correlation');
grid on;