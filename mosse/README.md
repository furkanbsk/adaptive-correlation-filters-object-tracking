# MOSSE Tracker

This folder contains **MOSSE (Minimum Output Sum of Squared Error)** correlation filter based object tracking scripts and sample datasets (Surfer, Traffic).

## What is MOSSE? (Brief)
The MOSSE filter maintains and rapidly updates a correlation filter representing the target appearance in the frequency domain to obtain a strong peak each frame.

Core steps:
1. Extract target patch in the first frame; apply log / normalization / windowing.
2. Initialize frequency-domain statistics Ai (numerator) and Bi (denominator) using a Gaussian desired response.
3. For each frame: correlate (IFFT of conj(H).*F) to obtain response map.
4. Peak location gives target center; PSR (Peak-to-Sidelobe Ratio) can quantify confidence.
5. If accepted, update Ai,Bi via exponential moving average.

Frequency-domain core:
H = Ai ./ Bi   ;   Response = ifft2( conj(H) .* F )

Advantages:
- Very fast (FFT-based)
- Online (updated every frame)
- Partially adapts to appearance changes

Limitations:
- Sensitive to illumination & scale changes (needs extra strategies)
- Can drift in clutter / similar background textures

## Files
- `src/mosse_adaptive_corr.m` : Adaptive / experimental full-frame correlation variant (global search attempts & update logic)
- `src/mosse_traffic_roi.m` : Classic ROI-based MOSSE baseline
- `src/mosse_adaptive_corr2.m`, `src/mosse_deneme.m` : Alternative / experimental variants
- `src/process_img.m` : Shared preprocessing (log, normalize, edge orientation feature)
- `src/window2.m`, `src/gauss.m` : Window and Gaussian label generation



## Confidence Measures
- PSR: (Peak - mean sidelobe) / std sidelobe
- Peak / median ratio (helps reduce drift)
- Motion gate (max jump constraint)

## Videos
Sample outputs:
Rendered inline (GIF); original AVI link provided below:

![ROI-based MOSSE run](../videos/mosse_roi_based_20250910_121555.gif)

Original AVI: [mosse_roi_based_20250910_121555.avi](../videos/mosse_roi_based_20250910_121555.avi)



