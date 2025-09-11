%% Sinusoidal Signal Correlation and Delay Estimation

clear all;
close all;
clc;


fs = 100;               % Sampling freq
f = 2;                  % Signal freq
t = 0:1/fs:2;          % Time vector 
N = length(t);


x1 = sin(2*pi*f*t); %first signal

% 5 sample delay
delay_samples = 5;
x2 = [zeros(1, delay_samples), x1(1:end-delay_samples)]; %delayed signal
[correlation, lags] = xcorr(x1, x2);
lag_time = lags / fs;
actual_delay_time = delay_samples / fs;



%  results

fprintf('Signal frequency: %.1f Hz\n', f);
fprintf('Sampling frequency: %.1f Hz\n', fs);
fprintf('Delay in samples: %d\n', delay_samples);
fprintf('Actual time delay: %.3f seconds\n', actual_delay_time);

% Plot results

%plot signals
subplot(2,1,1);
plot(t, x1, 'b-', 'LineWidth', 2); hold on;
plot(t, x2, 'r--', 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Amplitude');
title('Unit Sinusoidal Signals');
grid on;
xlim([0 1]);
ylim([-1.2 1.2]);



% plot correlation
subplot(2,1,2);
plot(lag_time, correlation, 'g-', 'LineWidth', 1.5);
xlabel('Lag (s)');
ylabel('Correlation');
title('Correlation');
grid on;










