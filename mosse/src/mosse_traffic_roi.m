%% MOSSE ROI-BASED TRACKING
clear; clc; close all;

% get images from source directory
datadir = '../data/';
dataset = 'Traffic';
path = [datadir dataset];
img_path = [path '/img/'];
D = dir([img_path, '*.jpg']);
seq_len = length(D(not([D.isdir])));

% Limit to 40 frames for video recording
max_frames = min(40, seq_len);
fprintf('Processing %d frames (limited to 40 for video recording)\n', max_frames);

if exist([img_path num2str(1, '%04i.jpg')], 'file')
    img_files = num2str((1:seq_len)', [img_path '%04i.jpg']);
else
    error('No image files found in the directory.');
end

% Create videos directory if it doesn't exist
if ~exist('../../videos', 'dir')
    mkdir('../../videos');
end

% select targe
im = imread(img_files(1,:));
f = figure('Name', 'Select object to track'); imshow(im);
rect = getrect;
close(f); clear f;
center = [rect(2)+rect(4)/2 rect(1)+rect(3)/2];

% plot gaussian
sigma = 2;
gsize = size(im);
[R,C] = ndgrid(1:gsize(1), 1:gsize(2));
g = gauss(R,C, sigma, center);
g = mat2gray(g);

%train set
if (size(im,3) == 3) 
    img = rgb2gray(im); 
end
img = imcrop(img, rect);
g = imcrop(g, rect);
G = fft2(g);
height = size(g,1);
width = size(g,2);
fi = process_img(imresize(img, [height width]));
Ai = (G.*conj(fft2(fi)));
Bi = (fft2(fi).*conj(fft2(fi)));
%N = 128;
%for i = 1:N
%    fi = process_img(rand_proc(img));
%    Ai = Ai + (G.*conj(fft2(fi)));
%    Bi = Bi + (fft2(fi).*conj(fft2(fi)));
%end

% MOSSE 
eta = 0.125;

% Initialize video writer
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
video_filename = sprintf('../../videos/mosse_roi_based_%s.avi', timestamp);
video_writer = VideoWriter(video_filename);
video_writer.FrameRate = 8;
open(video_writer);


fig = figure('Position', [50, 50, 1400, 700], 'Name', 'MOSSE ROI-Based Tracking');
mkdir(['results_' dataset]);

fprintf('Recording video: %s\n', video_filename);

for i = 1:max_frames
    img = imread(img_files(i,:));
    im = img;
    if (size(img,3) == 3)
        img = rgb2gray(img);
    end
    if (i == 1)
        Ai = eta.*Ai;
        Bi = eta.*Bi;
    else
        Hi = Ai./Bi;
        fi = imcrop(img, rect); 
        fi = process_img(imresize(fi, [height width]));
        gi = uint8(255*mat2gray(real(ifft2(Hi.*fft2(fi)))));
        maxval = max(gi(:));
        [P, Q] = find(gi == maxval);
        dx = mean(P)-height/2;
        dy = mean(Q)-width/2;
        
        rect = [rect(1)+dy rect(2)+dx width height];
        fi = imcrop(img, rect); 
        fi = process_img(imresize(fi, [height width]));
        Ai = eta.*(G.*conj(fft2(fi))) + (1-eta).*Ai;
        Bi = eta.*(fft2(fi).*conj(fft2(fi))) + (1-eta).*Bi;
    end
    

    
    % Main tracking display
    subplot('Position', [0.05, 0.1, 0.6, 0.8]);
    text_str = ['Frame: ' num2str(i)];
    box_color = 'green';
    position=[1 1];
    result = insertText(im, position,text_str,'FontSize',15,'BoxColor',...
                     box_color,'BoxOpacity',0.4,'TextColor','white');
    result = insertShape(result, 'Rectangle', rect, 'LineWidth', 3);
    imshow(result);
    title(sprintf('MOSSE Tracking - Frame %d/%d', i, max_frames), 'FontSize', 14, 'FontWeight', 'bold');
    
    % Input - on top right
    subplot('Position', [0.7, 0.55, 0.25, 0.35]);
    if exist('fi', 'var')
        imshow(imcrop(img, rect), []);
        title('Input', 'FontSize', 10);
    else
        imshow(zeros(height, width));
        title('Input', 'FontSize', 10);
    end
    
    % Output Response - on bottom right
    subplot('Position', [0.7, 0.1, 0.25, 0.35]);
    if i > 1 && exist('gi', 'var')
        imshow(gi, []);
        title('Output Response', 'FontSize', 10);
    else
        imshow(zeros(height, width));
        title('Output Response', 'FontSize', 10);
    end
    
    
    drawnow;
    frame_data = getframe(fig);
    writeVideo(video_writer, frame_data);
    
    imwrite(result, ['results_' dataset num2str(i, '/%04i.jpg')]);
    
    pause(0.05); 
end

close(video_writer);

fprintf('\n=== MOSSE ROI-BASED TRACKING COMPLETED ===\n');
fprintf('Frames processed: %d\n', max_frames);
fprintf('Video saved: %s\n', video_filename);

% Display video file info
video_info = dir(video_filename);
if ~isempty(video_info)
    video_size_mb = video_info.bytes / (1024 * 1024);
    fprintf('Video size: %.2f MB\n', video_size_mb);
    fprintf('Duration: %.1f seconds at %d FPS\n', max_frames / video_writer.FrameRate, video_writer.FrameRate);
end