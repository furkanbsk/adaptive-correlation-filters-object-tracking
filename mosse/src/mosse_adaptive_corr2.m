% get images from source directory
datadir = '../data/';
dataset = 'Traffic';
path = [datadir dataset];
img_path = [path '/img/'];
D = dir([img_path, '*.jpg']);
seq_len = length(D(not([D.isdir])));

% Limit to 50 frames for video recording
max_frames = min(150, seq_len);
fprintf('Processing %d frames\n', max_frames);

if exist([img_path num2str(1, '%04i.jpg')], 'file')
    img_files = num2str((1:seq_len)', [img_path '%04i.jpg']);
else
    error('No image files found in the directory.');
end

% Create videos directory if it doesn't exist
if ~exist('../../videos', 'dir')
    mkdir('../../videos');
end

% select target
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
N = 128;
for i = 1:N
    fi = process_img(rand_proc(img));
    Ai = Ai + (G.*conj(fft2(fi)));
    Bi = Bi + (fft2(fi).*conj(fft2(fi)));
end

% MOSSE 
eta = 0.125;

% Initialize video writer
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
video_filename = sprintf('../../videos/mosse_clean_v2_%s.avi', timestamp);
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
        
        % MINIMAL CHANGE: Add simple search expansion to working deneme3 logic
        % Calculate confidence to decide search expansion
        if exist('gi_prev', 'var')
            % STABLE confidence calculation with moving average
            curr_confidence = max(double(gi_prev(:))) / mean(double(gi_prev(:)));
            
            % Initialize or update moving average
            if ~exist('confidence_history', 'var')
                confidence_history = curr_confidence;
                confidence_smooth = curr_confidence;
            else
                % Exponential moving average for stability
                alpha = 0.3;  % Smoothing factor
                confidence_smooth = alpha * curr_confidence + (1 - alpha) * confidence_smooth;
                confidence_history = [confidence_history, curr_confidence];
                if length(confidence_history) > 5
                    confidence_history = confidence_history(end-4:end);  % Keep last 5
                end
            end
            
            % DEBUG: Always show confidence values to understand the range
            fprintf('Frame %d: smooth_conf=%.1f, raw_conf=%.1f', i, confidence_smooth, curr_confidence);
            
            % Adjusted thresholds based on typical confidence ranges
            if confidence_smooth < 4.0  % Raised threshold 
                search_factor = 2.0;  
                fprintf(' -> AGGRESSIVE (2.0x)\n');
            elseif confidence_smooth < 6.0  % Raised threshold
                search_factor = 1.5;  
                fprintf(' -> MODERATE (1.5x)\n');
            else
                search_factor = 1.0;  
                fprintf(' -> NORMAL (1.0x)\n');
            end
        else
            search_factor = 1.0;  % First frame uses normal ROI
            confidence_smooth = 5.0;  % Initialize with good confidence
        end
        
        if search_factor > 1.0
            % Expanded search region
            expand_w = round(width * search_factor);
            expand_h = round(height * search_factor);
            expand_rect = [rect(1) - (expand_w - width)/2, rect(2) - (expand_h - height)/2, expand_w, expand_h];
            
            % ROBUST boundary check
            [img_h, img_w] = size(img);
            expand_rect(1) = max(1, expand_rect(1));
            expand_rect(2) = max(1, expand_rect(2));
            expand_rect(3) = min(img_w - expand_rect(1) + 1, expand_rect(3));
            expand_rect(4) = min(img_h - expand_rect(2) + 1, expand_rect(4));
            
            % Ensure minimum size
            if expand_rect(3) < 10 || expand_rect(4) < 10
                fprintf('  WARNING: Expanded region too small, using full image\n');
                fi = img;  % Use full image as fallback
            else
                fi = imcrop(img, expand_rect);
            end
        else
            % Normal ROI with boundary check
            [img_h, img_w] = size(img);
            rect_safe = rect;
            rect_safe(1) = max(1, min(img_w - width + 1, rect_safe(1)));
            rect_safe(2) = max(1, min(img_h - height + 1, rect_safe(2)));
            rect_safe(3) = min(width, img_w - rect_safe(1) + 1);
            rect_safe(4) = min(height, img_h - rect_safe(2) + 1);
            
            if rect_safe(3) < 10 || rect_safe(4) < 10
                fprintf('  WARNING: ROI too small, using full image\n');
                fi = img;  % Use full image as fallback
            else
                fi = imcrop(img, rect_safe);
            end
        end
        
        fi = process_img(imresize(fi, [height width]));
        gi = uint8(255*mat2gray(real(ifft2(Hi.*fft2(fi)))));
        maxval = max(gi(:));
        [P, Q] = find(gi == maxval);
        dx = mean(P)-height/2;
        dy = mean(Q)-width/2;
        
        % Update rect with scaling if search was expanded
        if search_factor > 1.0
            dx = dx * search_factor;
            dy = dy * search_factor;
        end
        
        rect = [rect(1)+dy rect(2)+dx width height];  % Exactly like deneme3
        gi_prev = gi;  % Store for confidence calculation
        
        % Final update with boundary check
        [img_h, img_w] = size(img);
        rect_final = rect;
        rect_final(1) = max(1, min(img_w - width + 1, rect_final(1)));
        rect_final(2) = max(1, min(img_h - height + 1, rect_final(2)));
        rect_final(3) = min(width, img_w - rect_final(1) + 1);
        rect_final(4) = min(height, img_h - rect_final(2) + 1);
        
        if rect_final(3) >= 10 && rect_final(4) >= 10
            fi = imcrop(img, rect_final);
            fi = process_img(imresize(fi, [height width]));
        else
            fprintf('  WARNING: Final ROI invalid, skipping filter update\n');
            fi = process_img(imresize(img, [height width]));  % Use full image
        end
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
    result = insertShape(result, 'Rectangle', rect, 'LineWidth', 3, 'Color', 'green');
    
    % Show search region when expanded
    if exist('search_rect', 'var') && exist('search_factor', 'var') && search_factor > 1.0
        result = insertShape(result, 'Rectangle', search_rect, 'LineWidth', 2, 'Color', 'blue');
    end
    
    imshow(result);
    if exist('search_factor', 'var')
        title(sprintf('MOSSE Tracking - Frame %d/%d (%.1fx search)', i, max_frames, search_factor), ...
              'FontSize', 14, 'FontWeight', 'bold');
    else
        title(sprintf('MOSSE Tracking - Frame %d/%d', i, max_frames), 'FontSize', 14, 'FontWeight', 'bold');
    end
    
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
        if exist('search_factor', 'var')
            title(sprintf('Response (%.1fx search)', search_factor), 'FontSize', 10);
        else
            title('Output Response', 'FontSize', 10);
        end
        
        % Add peak location indicator
        if exist('P', 'var') && exist('Q', 'var')
            hold on;
            plot(mean(Q), mean(P), 'r+', 'MarkerSize', 10, 'LineWidth', 2);
            hold off;
        end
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