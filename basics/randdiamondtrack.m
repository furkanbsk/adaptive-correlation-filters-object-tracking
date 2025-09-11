%% Random Diamond Shape Spawn and Detection Animation

clear all;
close all;
clc;

img_size = 256;
num_frames = 100; % Number of frames for animation

% Create figure
figure;

% Create reference template (diamond shape)
ref = zeros(11, 11);
ref_center = 6;

for row = 1:11
    for col = 1:11
        ref_row = row - ref_center;
        rel_col = col - ref_center;
        
        if abs(ref_row) + abs(rel_col) <= floor(11/2)
            ref(row, col) = 1;
        end
    end
end

% Animation
for frame = 1:num_frames
    img = zeros(img_size, img_size);
    center_x = randi([10, img_size-10]);
    center_y = randi([10, img_size-10]);
    
    % Draw diamond at random position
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
    

    correlation = xcorr2(img, ref);
    [max_corr, max_idx] = max(correlation(:));
    [detected_row, detected_col] = ind2sub(size(correlation), max_idx);
    

    detected_center_y = detected_row - size(ref, 1) + ref_center;
    detected_center_x = detected_col - size(ref, 2) + ref_center;

    detection_error = sqrt((center_x - detected_center_x)^2 + (center_y - detected_center_y)^2);
    
    % Display results
    subplot(1,2,1);
    imshow(img, 'InitialMagnification', 'fit');
    title(sprintf('Frame %d: Diamond spawned at (%d,%d)', frame, center_x, center_y));
    
    subplot(1,2,2);
    imshow(img, 'InitialMagnification', 'fit');
    title(sprintf('Detection: Error=%.2f pixels', detection_error));
    hold on;
    plot(center_x, center_y, 'go', 'MarkerSize', 12, 'LineWidth', 2); % Actual position
    plot(detected_center_x, detected_center_y, 'rx', 'MarkerSize', 12, 'LineWidth', 2); % Detected position
    hold off;
    
    % Add legend
    if frame == 1
        legend('Actual', 'Detected', 'Location', 'best');
    end
    
    % Update display
    drawnow;
    pause(0.1); % Pause for visibility
    
    % Print detection info every 10 frames
    if mod(frame, 10) == 0
        fprintf('Frame %d: Spawned=(%d,%d), Detected=(%d,%d), Error=%.2f\n', ...
                frame, center_x, center_y, detected_center_x, detected_center_y, detection_error);
    end
end

fprintf('Random spawn animation completed!\n');