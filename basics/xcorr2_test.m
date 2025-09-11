%% xcorr2 test

clear all;
close all;
clc;


N = 1000;




x1 = zeros(1, N);
tstart1 = 10;
plen= 5;
x1(tstart1:tstart1+plen-1) = 1;


x2 = zeros(1, N);
tstart2 = 20;
x2(tstart2:tstart2+plen-1) = 1;
[a, lags] = xcorr(x1, x2);

% Find the lag with maximum correlation
[max_corr, max_idx] = max(a);
detected_lag = lags(max_idx);
actual_lag = tstart2 - tstart1;

% Display results
fprintf('Actual lag between signals: %d samples\n', actual_lag);
fprintf('Detected lag from correlation: %d samples\n', detected_lag);
fprintf('Maximum correlation value: %.3f\n', max_corr);

% plot results

% plot signals
subplot(2,1,1);
stem(x1); hold on;
stem(x2);
ylabel('Amplitude');
title('Unit Square Pulse Signals');
grid on;
xlim([0 2]);
ylim([-0.1 1.1]);

% plot correlation
subplot(2,1,2);
stem(lags, a); hold on;
stem(detected_lag, max_corr, 'r', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
xlabel('Lag (samples)');
ylabel('Correlation');
title('Cross-Correlation');
legend('Correlation', 'Maximum', 'Location', 'best');
grid on;







