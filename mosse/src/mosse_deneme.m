clear; clc; close all;

% Get images from source directory
datadir = '../data/';
dataset = 'Traffic';
path = [datadir dataset];
img_path = [path '/img/'];
D = dir([img_path, '*.jpg']);
seq_len = length(D(not([D.isdir])));

if exist([img_path num2str(1, '%04i.jpg')], 'file')
    img_files = num2str((1:seq_len)', [img_path '%04i.jpg']);
else
    error('No image files found in the directory.');
end

% Select target
im = imread(img_files(1,:));
f = figure('Name', 'Select object to track'); 
imshow(im);
roi = drawrectangle('Label','Target');
wait(roi);
rect = [roi.Position(1) roi.Position(2) roi.Position(3) roi.Position(4)];
close(f); clear f;

% Initialize tracking parameters
center = [rect(1)+rect(3)/2, rect(2)+rect(4)/2];
target_sz = [rect(4), rect(3)]; % [height, width]

% Parameters
eta = 0.125;  % learning rate
sigma = 100;  % gaussian sigma for label
lambda = 0.0001; % regularization parameter

% Convert first frame to grayscale
if size(im, 3) == 3
    im = rgb2gray(im);
end
im = double(im);

% Extract and preprocess initial target patch
[target_patch, rect] = get_subwindow(im, center, target_sz);
target_patch = preprocess(target_patch);

% Create Gaussian label for regression
[rs, cs] = ndgrid((1:size(target_patch,1)) - floor(size(target_patch,1)/2), ...
                   (1:size(target_patch,2)) - floor(size(target_patch,2)/2));
y = exp(-0.5 * (rs.^2 + cs.^2) / sigma);
y = y / max(y(:)); % normalize

% Initialize filter
yf = fft2(y);
xf = fft2(target_patch);
A = yf .* conj(xf);
B = xf .* conj(xf) + lambda;

% Create output directory
mkdir(['results_' dataset]);

% Main tracking loop
fig = figure('Name', 'MOSSE');
for frame = 1:size(img_files, 1)
    % Read image
    im = imread(img_files(frame,:));
    im_color = im; % Keep color for visualization
    
    if size(im, 3) == 3
        im = rgb2gray(im);
    end
    im = double(im);
    
    if frame > 1
        % Apply filter to detect target
        [test_patch, ~] = get_subwindow(im, center, target_sz);
        test_patch = preprocess(test_patch);
        
        % Compute response
        H = A ./ B;
        response = real(ifft2(H .* fft2(test_patch)));
        
        % Find peak
        [max_response, max_idx] = max(response(:));
        [row, col] = ind2sub(size(response), max_idx);
        
        % Calculate translation
        vert_delta = row - floor(size(response,1)/2);
        horiz_delta = col - floor(size(response,2)/2);
        
        % Update position
        center = center + [horiz_delta, vert_delta];
        
        % Ensure center stays within image bounds
        center(1) = max(target_sz(2)/2, min(size(im,2)-target_sz(2)/2, center(1)));
        center(2) = max(target_sz(1)/2, min(size(im,1)-target_sz(1)/2, center(2)));
        
        % Extract new patch for filter update
        [new_patch, ~] = get_subwindow(im, center, target_sz);
        new_patch = preprocess(new_patch);
        
        % Update filter
        xf = fft2(new_patch);
        A = eta * (yf .* conj(xf)) + (1 - eta) * A;
        B = eta * (xf .* conj(xf) + lambda) + (1 - eta) * B;
    end
    
    % Update bounding box for visualization
    rect = [center(1) - target_sz(2)/2, center(2) - target_sz(1)/2, target_sz(2), target_sz(1)];
    
    % Visualization
    text_str = ['Frame: ' num2str(frame)];
    box_color = 'green';
    position = [1 1];
    result = insertText(im_color, position, text_str, 'FontSize', 15, ...
                       'BoxColor', box_color, 'BoxOpacity', 0.4, 'TextColor', 'white');
    result = insertShape(result, 'Rectangle', rect, 'LineWidth', 3);
    
    % Save and display result
    imwrite(result, ['results_' dataset '/' num2str(frame, '%04i.jpg')]);
    imshow(result);
    drawnow;
end

%% Helper Functions

function [patch, rect] = get_subwindow(im, center, target_sz)
    % Extract a subwindow from image at given position and size
    xs = floor(center(1)) + (1:target_sz(2)) - floor(target_sz(2)/2);
    ys = floor(center(2)) + (1:target_sz(1)) - floor(target_sz(1)/2);
    
    % Check bounds
    xs = max(1, min(size(im,2), xs));
    ys = max(1, min(size(im,1), ys));
    
    patch = im(ys, xs);
    
    % Return actual rectangle
    rect = [xs(1), ys(1), length(xs), length(ys)];
end

function out = preprocess(patch)
    % Preprocessing: log transformation and cosine window
    % Log transformation to handle illumination changes
    patch = log(double(patch) + 1);
    
    % Normalize
    patch = (patch - mean(patch(:))) / (std(patch(:)) + eps);
    
    % Apply cosine window to reduce boundary effects
    [h, w] = size(patch);
    cos_window = hann(h) * hann(w)';
    out = patch .* cos_window;
end