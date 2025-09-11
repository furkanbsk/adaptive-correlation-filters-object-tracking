%% Basic Vehicle Tracking with Edge Detection and Template Matching

clear all;
close all;
clc;

% Create videos directory if it doesn't exist
if ~exist('videos', 'dir')
    mkdir('videos');
end

video_path = '/home/furkanbsk/Desktop/sagestaj/traffic_video.mp4';


videoReader = VideoReader(video_path);

    
 

fps = videoReader.FrameRate;
num_frames = videoReader.NumFrames;
duration = videoReader.Duration;


select_temp_frame = 5;



figure;
set(gcf, 'Name', '4K Road Traffic Video Player');

%get template from frame 5
for i = 1:select_temp_frame
    frame = readFrame(videoReader);
    frame_gray = rgb2gray(frame);
    [frame_edge, ~, ~] = cannyedge2(frame_gray, 1.0, 30, 100);
    if i == select_temp_frame
        imshow(frame);
        title(sprintf('Frame %d - Select car template', select_temp_frame));
        h = imrect;
        template_pos = wait(h);
        template = imcrop(frame_edge, template_pos);
        close(gcf);
        template_orig = imcrop(frame, template_pos);

        figure;
        subplot(1,2,1);
        imshow(template_orig);
        title('Car Template');
        subplot(1,2,2);
        imshow(template);
        title('Template Edges (cannyedge2)');
        break;
    end
end

% Reset video
videoReader = VideoReader(video_path);

% Initialize video writer
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
video_filename = sprintf('videos/vehicle_tracking_%s.avi', timestamp);
video_writer = VideoWriter(video_filename);
video_writer.FrameRate = 8;
open(video_writer);

% Enhanced tracking display with edge maps - main video large, edge maps small
figure('Position', [50, 50, 1400, 700]);
frame_count = 0;
while hasFrame(videoReader) && frame_count < 40
    frame = readFrame(videoReader);
    frame_count = frame_count + 1;
    frame_gray = rgb2gray(frame);
    [frame_edge, ~, ~] = cannyedge2(frame_gray, 1.4, 50, 150);

    % template matching
    correlation = xcorr2(frame_edge, template);
    [~, max_idx] = max(correlation(:));
    [detected_row, detected_col] = ind2sub(size(correlation), max_idx);
    
    % convert correlation result
    detected_x = detected_col - size(template, 2);
    detected_y = detected_row - size(template, 1);
    
    % Display results: Large main video on left, small edge maps on right
    % Main tracking video - large on the left (takes 70% width)
    subplot('Position', [0.05, 0.1, 0.6, 0.8]);
    imshow(frame);
    hold on;
    rectangle('Position', [detected_x, detected_y, size(template, 2), size(template, 1)], ...
              'EdgeColor', 'r', 'LineWidth', 3);
    hold off;
    title(sprintf('Frame %d - Vehicle Tracking', frame_count), 'FontSize', 14, 'FontWeight', 'bold');
    
    % Full frame edge map - small on top right
    subplot('Position', [0.7, 0.55, 0.25, 0.35]);
    imshow(frame_edge);
    hold on;
    rectangle('Position', [detected_x, detected_y, size(template, 2), size(template, 1)], ...
              'EdgeColor', 'g', 'LineWidth', 2);
    hold off;
    title('Full Frame Edge Map', 'FontSize', 10);
    
    % Template edge map - small on bottom right
    subplot('Position', [0.7, 0.1, 0.25, 0.35]);
    imshow(template);
    title(sprintf('Template Edges\n%dx%d', size(template, 1), size(template, 2)), 'FontSize', 10);

    % Update template using cannyedge2
    template_width = size(template,2);
    template_height = size(template,1);
    template_region = imcrop(frame_gray, [detected_x, detected_y, template_width, template_height]);
    [template, ~, ~] = cannyedge2(template_region, 1.4, 50, 150);
    
    % Update display and capture frame for video
    drawnow;
    frame_data = getframe(gcf);
    writeVideo(video_writer, frame_data);
    
    pause(0.1); % Small pause for visualization
end

% Close video writer and display completion info
close(video_writer);
close(gcf);

fprintf('\n=== VEHICLE TRACKING COMPLETED ===\n');
fprintf('Frames processed: %d\n', frame_count);
fprintf('Video saved: %s\n', video_filename);

% Display video file info
video_info = dir(video_filename);
if ~isempty(video_info)
    video_size_mb = video_info.bytes / (1024 * 1024);
    fprintf('Video size: %.2f MB\n', video_size_mb);
    fprintf('Duration: %.1f seconds at %d FPS\n', frame_count / video_writer.FrameRate, video_writer.FrameRate);
end