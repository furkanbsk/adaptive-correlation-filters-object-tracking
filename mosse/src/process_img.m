function img = process_img(img)
[r,c] = size(img);

[edges, magnitude, direction, complex_edges] = cannyedge2(img);


direction_rad = deg2rad(direction);

img2 = double(edges) .* (magnitude .* (cos(direction_rad) + 1j * sin(direction_rad)));

% Apply windowing
win = window2(r,c,@hann);
eps = 1e-5;

% Apply log transformation and normalization to img2
img2 = log(abs(img2)+1) .* exp(1j * angle(img2));
img2 = (img2-mean(img2(:)))/(std(img2(:))+eps);
img2 = img2.*win;

% Return img2 as output
img = img2;

end

