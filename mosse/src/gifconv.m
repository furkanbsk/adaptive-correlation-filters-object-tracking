% Convert result images to animated GIF
dataset = 'Traffic';
result_dir = ['results_' dataset '/'];
output_gif = [dataset '_tracking.gif'];

% Get all image files from results directory
img_files = dir([result_dir '*.jpg']);
img_files = {img_files.name};
img_files = sort(img_files);

% Parameters for GIF
delay_time = 0.1; % seconds between frames

% Create animated GIF
for i = 1:length(img_files)
%for i = 1:300
    img_path = [result_dir img_files{i}];
    img = imread(img_path);
    
    % Convert to indexed image
    [indexed_img, colormap] = rgb2ind(img, 256);
    
    if i == 1
        % Write first frame
        imwrite(indexed_img, colormap, output_gif, 'gif', ...
                'Loopcount', inf, 'DelayTime', delay_time);
    else
        % Append subsequent frames
        imwrite(indexed_img, colormap, output_gif, 'gif', ...
                'WriteMode', 'append', 'DelayTime', delay_time);
    end
end

fprintf('GIF saved as: %s\n', output_gif);