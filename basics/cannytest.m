
%% cannyedge2 function Testing and Visualization


clear; clc; close all;

img = imread('cameraman.tif');

[edges1, mag1, dir1, complex_edges1] = cannyedge2(img);
[edges2, mag2, dir2, complex_edges2] = cannyedge2(img, 1.0, 20, 60);
[edges3, mag3, dir3, complex_edges3] = cannyedge2(img, 1.5, 80, 200);
[edges4, mag4, dir4, complex_edges4] = cannyedge2(img, 3.0, 50, 150);

figure('Position', [100, 100, 1600, 1200]);

% Row 1: Original and edges
subplot(4, 5, 1); imshow(img); title('Original Image');
subplot(4, 5, 2); imshow(edges1); title('Default Edges');
subplot(4, 5, 3); imshow(edges2); title('High Sensitivity');
subplot(4, 5, 4); imshow(edges3); title('Low Sensitivity');
subplot(4, 5, 5); imshow(edges4); title('High Sigma');

% Row 2: Magnitude maps
subplot(4, 5, 6); imshow(mat2gray(mag1)); title('Default Magnitude'); colorbar;
subplot(4, 5, 7); imshow(mat2gray(mag2)); title('High Sens. Magnitude'); colorbar;
subplot(4, 5, 8); imshow(mat2gray(mag3)); title('Low Sens. Magnitude'); colorbar;
subplot(4, 5, 9); imshow(mat2gray(mag4)); title('High Sigma Magnitude'); colorbar;
subplot(4, 5, 10); histogram(mag1(:), 50); title('Magnitude Histogram'); xlabel('Magnitude'); ylabel('Count');

% Row 3: Direction maps
subplot(4, 5, 11); imshow(mat2gray(dir1)); title('Default Direction'); colorbar;
subplot(4, 5, 12); imshow(mat2gray(dir2)); title('High Sens. Direction'); colorbar;
subplot(4, 5, 13); imshow(mat2gray(dir3)); title('Low Sens. Direction'); colorbar;
subplot(4, 5, 14); imshow(mat2gray(dir4)); title('High Sigma Direction'); colorbar;
subplot(4, 5, 15); histogram(dir1(:), 50); title('Direction Histogram'); xlabel('Direction (rad)'); ylabel('Count');

% Row 4: Complex edges and comparison
subplot(4, 5, 16); imshow(mat2gray(abs(complex_edges1))); title('Complex Edges'); colorbar;
subplot(4, 5, 17); imshow(edge(img, 'canny')); title('MATLAB Canny');
subplot(4, 5, 18); 
edge_counts = [sum(edges1(:)), sum(edges2(:)), sum(edges3(:)), sum(edges4(:))];
bar(edge_counts);
set(gca, 'XTickLabel', {'Default', 'High Sens', 'Low Sens', 'High Sigma'});
title('Edge Counts');
subplot(4, 5, 19);
sigmas = [0.5, 1.0, 1.5, 2.0, 2.5, 3.0];
edge_counts_sigma = zeros(size(sigmas));
for i = 1:length(sigmas)
    [temp_edges, ~, ~, ~] = cannyedge2(img, sigmas(i), 50, 150);
    edge_counts_sigma(i) = sum(temp_edges(:));
end
plot(sigmas, edge_counts_sigma, 'o-');
title('Sigma vs Edges'); xlabel('Sigma'); ylabel('Edge Pixels');
subplot(4, 5, 20);
thresholds = [20, 40, 60, 80, 100, 120];
edge_counts_thresh = zeros(size(thresholds));
for i = 1:length(thresholds)
    [temp_edges, ~, ~, ~] = cannyedge2(img, 1.1, thresholds(i), thresholds(i)*2.5);
    edge_counts_thresh(i) = sum(temp_edges(:));
end
plot(thresholds, edge_counts_thresh, 's-', 'Color', 'red');
title('Threshold vs Edges'); xlabel('Low Threshold'); ylabel('Edge Pixels');

