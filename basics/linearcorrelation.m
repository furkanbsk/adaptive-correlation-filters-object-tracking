%% Linear Correlation between two unit square pulse signals

clear all;
close all;
clc;


fs = 1000; % Sampling freq
t = 0:1/fs:2; % Time vector
N = length(t);


% Define unit step function
u = @(t) double(t>=0);

tstart1 = 0.5;
tdur = 0.3;
x1 = u(t - tstart1) - u(t - (tstart1 + tdur));

tstart2 = 1.0;
x2 = u(t - tstart2) - u(t - (tstart2 + tdur));

[correlation, lags] = xcorr(x1, x2);
lag_time = lags / fs;

% Find the lag with maximum correlation
[max_corr, max_idx] = max(correlation);
detected_lag = lag_time(max_idx);
actual_lag = tstart2 - tstart1;

% Display results
fprintf('Actual lag between signals: %.3f seconds\n', actual_lag);
fprintf('Detected lag from correlation: %.3f seconds\n', detected_lag);
fprintf('Maximum correlation: %.3f\n', max_corr);

% plot results

% plot signals
subplot(2,1,1);
plot(t, x1, 'b-', 'LineWidth', 2); hold on;
plot(t, x2, 'r--', 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Amplitude');
title('Unit Square Pulse Signals');
grid on;
xlim([0 2]);
ylim([-0.1 1.1]);

% plot correlation
subplot(2,1,2);
plot(lag_time, correlation, 'g-', 'LineWidth', 1.5);
xlabel('Lag (s)');
ylabel('Correlation');
title('Cross-Correlation');
grid on;




