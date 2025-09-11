%%% Canny Edge Detection with Complex Output

function [edges, magnitude, direction, complex_edges] = cannyedge2(image, sigma, low_thresh, high_thresh)
arguments (Input)
    image
    sigma (1,1) double = 1.1
    low_thresh (1,1) double = 50
    high_thresh (1,1) double = 150
end


%grileştirme
if size(image, 3) == 3
    gray = rgb2gray(image);
else
    gray = image;
end
gray = double(gray);


%blurlaştırma
blurred = imgaussfilt(gray, sigma);

%gradyan calculate
Gx = imfilter(blurred, [-1 0 1; -2 0 2; -1 0 1], 'same');
Gy = imfilter(blurred, [-1 -2 -1; 0 0 0; 1 2 1], 'same');
magnitude = sqrt(Gx.^2 + Gy.^2);
direction = atan2(Gy, Gx);

%Non-max Suppression
[M, N] = size(magnitude);
suppressed = zeros(M, N);

for i = 2:M-1
    for j = 2:N-1
        angle = direction(i, j) * 180 / pi;
        %if angle < 0
        %   angle = angle + 180;
        %end
        
        if (angle >= 0 && angle < 22.5) || (angle >= 157.5 && angle <= 180)
            neighbors = [magnitude(i, j-1), magnitude(i, j+1)];
        elseif angle >= 22.5 && angle < 67.5
            neighbors = [magnitude(i-1, j+1), magnitude(i+1, j-1)];
        elseif angle >= 67.5 && angle < 112.5
            neighbors = [magnitude(i-1, j), magnitude(i+1, j)];
        else
            neighbors = [magnitude(i-1, j-1), magnitude(i+1, j+1)];
        end
        
        if magnitude(i, j) >= max(neighbors)
            suppressed(i, j) = magnitude(i, j);
        end
    end
end

%Double Thresholding
strong_edges = suppressed > high_thresh;
weak_edges = (suppressed >= low_thresh) & (suppressed <= high_thresh);

edges = strong_edges;
[weak_i, weak_j] = find(weak_edges);

for k = 1:length(weak_i)
    i = weak_i(k);
    j = weak_j(k);
    
    %Edge Tracking by Hysteresis
    if any(any(strong_edges(max(1,i-1):min(M,i+1), max(1,j-1):min(N,j+1))))
        edges(i, j) = 1;
    end
end

edges = logical(edges);

% Create complex edge representation: magnitude * (cos(theta) + i*sin(theta))
% Only for pixels that are actual edges
complex_edges = zeros(size(edges), 'like', 1i);
edge_indices = find(edges);
complex_edges(edge_indices) = suppressed(edge_indices) .* (cos(direction(edge_indices)) + 1i * sin(direction(edge_indices)));

% Convert direction to degrees for output
direction = rad2deg(direction);
end