%% Diamond Shape Detection using 2D Cross-Correlation

clear all;
close all;
clc;


img_size = 256;
figure;

img = zeros(img_size, img_size); %256x256

%shape center
center_x = randi([50, img_size-50]);
center_y = randi([50, img_size-50]);



% shape boundaries
start_row = center_y - floor(11/2);
end_row = center_y + floor(11/2);
start_col = center_x - floor(11/2);
end_col = center_x + floor(11/2);

% Check boundaries
if start_row >= 1 && end_row <= img_size && start_col >= 1 && end_col <= img_size
    % Create 45-degree rotated square (diamond shape)
    for row = start_row:end_row
        for col = start_col:end_col
            % Calculate relative position from center
            rel_row = row - center_y;
            rel_col = col - center_x;
            
            % Check if point is inside the rotated square (diamond)
            % Diamond condition: |x| + |y| <= radius
            if abs(rel_row) + abs(rel_col) <= 4
                img(row, col) = 1;
            end
        end
    end
end

% Display the image
imshow(img, 'InitialMagnification', 'fit');
title(sprintf('Diamond at (%d,%d)', center_x, center_y));