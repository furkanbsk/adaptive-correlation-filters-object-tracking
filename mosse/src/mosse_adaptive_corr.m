
clear; clc; close all;

% get images from source directory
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

% select target
im = imread(img_files(1,:));
f = figure('Name', 'Select object to track'); imshow(im);
roi = drawrectangle('Label','Target');
wait(roi);
rect = [roi.Position(1) roi.Position(2) roi.Position(3) roi.Position(4)];
close(f); clear f;
center = [rect(2)+rect(4)/2 rect(1)+rect(3)/2];

% plot gaussian
sigma = 2;
gsize = size(im);
[R,C] = ndgrid(1:gsize(1), 1:gsize(2));
g = gauss(R,C, sigma, center);


% Full-image initialization for MOSSE tracking
if (size(im,3) == 3) 
    img_full = rgb2gray(im); 
else
    img_full = im;
end

% Keep original ROI dimensions for template size
roi_patch = imcrop(img_full, rect);
g_roi = imcrop(g, rect);
height = size(g_roi, 1);
width = size(g_roi, 2);

% Full-image initialization
G_full = fft2(g);  
G_roi = fft2(g_roi);  
fi_full = real(process_img(img_full)); 
fi_roi = process_img(imresize(roi_patch, [height width])); 

Ai = (G_full.*conj(fft2(fi_full)));
Bi = (fft2(fi_full).*conj(fft2(fi_full))) + 0.09;



% MOSSE tracking
eta = 0.125;
fig = figure('Name', 'MOSSE');
mkdir(['results_' dataset]);

for i = 1:size(img_files, 1)
    im = imread(img_files(i,:));  
    img = im;
    if (size(img,3) == 3)
        img = rgb2gray(img);
    end
    if (i == 1)
        Ai = eta.*Ai;
        Bi = eta.*Bi;
    else
        
        Hi = Ai./Bi;

        fi_full = real(process_img(img));
        img_h = size(img, 1);
        img_w = size(img, 2);

        gi = real(ifft2(Hi .* fft2(fi_full)));
        gi = mat2gray(gi);

        [maxval, max_idx] = max(gi(:));
        [peak_y, peak_x] = ind2sub(size(gi), max_idx);

        rect = [peak_x - width/2, peak_y - height/2, width, height];
        
        % Boundary check
        rect(1) = max(1, rect(1));
        rect(2) = max(1, rect(2));
        rect(1) = min(img_w - width, rect(1));
        rect(2) = min(img_h - height, rect(2));
        
        % Update filter with full-image consistency
        fi_update = real(process_img(img));
        Ai = eta.*(G_full.*conj(fft2(fi_update))) + (1-eta).*Ai;
        Bi = eta.*(fft2(fi_update).*conj(fft2(fi_update))) + (1-eta).*Bi;
        
    end
    
    % visualization
    text_str = ['Frame: ' num2str(i)];
    box_color = 'green';
    position=[1 1];
    result = insertText(im, position,text_str,'FontSize',15,'BoxColor',...
                     box_color,'BoxOpacity',0.4,'TextColor','white');
    result = insertShape(result, 'Rectangle', rect, 'LineWidth', 3);
    imwrite(result, ['results_' dataset num2str(i, '/%04i.jpg')]);
    imshow(result);
end