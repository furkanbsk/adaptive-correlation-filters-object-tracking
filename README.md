# MATLAB Image Processing & Adaptive Correlation Filters (MOSSE) Collection

This repository contains MATLAB scripts for fundamental edge detection, correlation, synthetic signal experiments, and **MOSSE (Minimum Output Sum of Squared Error) based object tracking**. The goal is to showcase both foundational image processing concepts and a practical correlation filter tracker in one place.

## Contents Overview
- `basic_edge_track.m`, `cannyedge2.m`, `cannytest.m`: Edge extraction and edge-based simple tracking trials
- `linearcorrelation.m`, `chirp_correlation.m`, `sinusoidcorr.m`, `xcorr2_test.m`: Correlation and matching examples
- `randdiamondtrack.m`, `diamonddetect1.m`, `diamondtry1.m`: Shape detection and tracking attempts
- `mosse/`: MOSSE correlation filter tracking (Surfer & Traffic datasets)
- `images/`: Sample images (algorithm outputs / demos)
- `videos/`: Generated tracking or detection videos

See `basics/README.md` for fundamental concepts, and `mosse/README.md` for the MOSSE method and experimental details.

## Quick Start
1. Open MATLAB and move into the repository root.
2. Run a MOSSE example script inside `mosse/src` (e.g. `mosse_adaptive_corr.m`).
3. Inspect produced outputs in the `videos/` folder.

## Example Images
Some example processing outputs:
- `images/cannytest.jpg` – Canny-like edge detection result
- `images/chirp_correlation.jpg` – Chirp signal correlation demonstration
- `images/robust_detection.jpg` – Experimental robust detection attempt

## License / Usage
Intended for academic learning and research. Please cite or reference if you reuse components.

---
More fundamentals: `basics/README.md`  |  MOSSE details: `mosse/README.md`
