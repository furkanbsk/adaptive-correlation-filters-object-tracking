# Basics

This folder and top-level MATLAB scripts provide examples to understand fundamentals of image processing and correlation. Below is a concise concept summary.

## Edge Detection
- `cannyedge2.m`: Canny‑like edge extraction (gradient + non‑max suppression + approximate double threshold logic)
- `cannytest.m`: Test on example image (`images/cannytest.jpg`)
- `basic_edge_track.m`: Simple motion/object region tracking using edge information

## Correlation & Matching
- `linearcorrelation.m`: Linear correlation principle
- `chirp_correlation.m`: Matching a chirp (swept frequency) signal; output image `images/chirp_correlation.jpg`
- `sinusoidcorr.m`: Sinusoidal pattern correlation
- `xcorr2_test.m`: 2D correlation test scenario

## Shape / Pattern Detection
- `diamonddetect1.m`, `diamondtry1.m`, `randdiamondtrack.m`: Generate, detect and track diamond-like shapes

## Support Functions (in `mosse/src`)
- `process_img.m`: Normalization + log + Hann window + edge-orientation based complex feature
- `window2.m`: 2D window utility
- `gauss.m`: 2D Gaussian label / target distribution

## Example Images
Representative examples (click to view full size):

![Edge detection result](../images/cannytest.jpg)

![Chirp signal correlation](../images/chirp_correlation.jpg)

![Experimental robust detection](../images/robust_detection.jpg)

## How to Use
1. Add repo root to MATLAB path: `addpath(genpath(pwd))`
2. Run a script (e.g. `cannytest` or `chirp_correlation`)
3. Inspect generated figures and any saved results.

## Notes
- Some scripts use randomness (`randdiamondtrack`); set `rng(seed)` for reproducibility.
- Performance and figure sizes may vary by MATLAB version and hardware.

For advanced tracking see `../mosse/README.md`.

## Videos
Example videos related to basic scripts (clickable thumbnails):

![Vehicle tracking (edge-based)](../videos/vehicle_tracking_basic_edgebased.gif)

![Random diamond tracking](../videos/randdiamondtrack.gif)

![Robust detection](../videos/robust_detection_20250909_155422.gif)

Original AVIs: [vehicle_tracking_basic_edgebased.avi](../videos/vehicle_tracking_basic_edgebased.avi), [randdiamondtrack.avi](../videos/randdiamondtrack.avi), [robust_detection_20250909_155422.avi](../videos/robust_detection_20250909_155422.avi)
