%% Diamond Shape Detection using 2D Cross-Correlation


clear all;
close all;
clc;


img_size = 256;
figure;

img = zeros(img_size, img_size); %256x256

%shape center
center_x = randi([6, img_size-6]);
center_y = randi([6, img_size-6]);



% shape boundaries
start_row = center_y - floor(11/2); 
end_row = center_y + floor(11/2);
start_col = center_x - floor(11/2);
end_col = center_x + floor(11/2);


if start_row >= 1 && end_row <= img_size && start_col >= 1 && end_col <= img_size
    for row = start_row:end_row
        for col = start_col:end_col
            ref_row = row - center_y;
            rel_col = col - center_x;
            
            if abs(ref_row) + abs(rel_col) <= floor(11/2)
                img(row, col) = 1;
            end
        end
    end
end


ref = zeros(11, 11);
ref_center = 6; % Center of 11x11 template

for row = 1:11
    for col = 1:11
        ref_row = row - ref_center;
        rel_col = col - ref_center;

        if abs(ref_row) + abs(rel_col) <= floor(11/2)
            ref(row, col) = 1;
        end
    end
end


correlation = xcorr2(img, ref);


[max_corr, max_idx] = max(correlation(:));
[detected_row, detected_col] = ind2sub(size(correlation), max_idx);

detected_center_y = detected_row - size(ref, 1) + 1;
detected_center_x = detected_col - size(ref, 2) + 1;

%results
fprintf('Actual diamond center: (%d, %d)\n', center_x, center_y);
fprintf('Detected diamond center: (%d, %d)\n', detected_center_x, detected_center_y);
fprintf('Detection error: %.2f pixels\n', sqrt((center_x - detected_center_x)^2 + (center_y - detected_center_y)^2));
fprintf('Maximum correlation: %.3f\n', max_corr);

% plots
subplot(2,1,1);
imshow(img, 'InitialMagnification', 'fit');
title(sprintf('Original Image\nDiamond at (%d,%d)', center_x, center_y));



subplot(2,1,2);
imshow(img, 'InitialMagnification', 'fit');
title(sprintf('Detection Result\nDetected at (%d,%d)', detected_center_x, detected_center_y));
hold on;
plot(center_x, center_y, 'go', 'MarkerSize', 15, 'LineWidth', 3); % Actual position
plot(detected_center_x, detected_center_y, 'rx', 'MarkerSize', 15, 'LineWidth', 3); % Detected position
legend('Actual', 'Detected')