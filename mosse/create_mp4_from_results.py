#!/usr/bin/env python3
"""
MOSSE Tracking Results to MP4 Converter
Converts tracked frames to MP4 video based on dataset name
"""

import os
import sys
import argparse
import subprocess
from pathlib import Path

def create_mp4_from_results(dataset_name, fps=30, quality=18):
    """
    Create MP4 video from MOSSE tracking results
    
    Args:
        dataset_name: Name of dataset (e.g., 'Traffic', 'Surfer') 
        fps: Output video frame rate (default: 30)
        quality: CRF quality value (lower = better quality, default: 18)
    """
    
    # Define paths
    mosse_src = Path("/home/furkanbsk/Desktop/sagestaj/mosse/src")
    results_dir = mosse_src / f"results_{dataset_name}"
    output_video = mosse_src / f"{dataset_name}_tracking_result.mp4"
    
    # Check if results directory exists
    if not results_dir.exists():
        print(f"Error: Results directory not found: {results_dir}")
        print(f"Available result directories:")
        for d in mosse_src.glob("results_*"):
            print(f"  - {d.name}")
        return False
    
    # Count available frames
    frame_files = sorted(results_dir.glob("*.jpg"))
    if not frame_files:
        print(f"Error: No JPG files found in {results_dir}")
        return False
    
    print(f"Found {len(frame_files)} frames in {results_dir}")
    print(f"Creating MP4 video: {output_video}")
    
    # Remove existing output file
    if output_video.exists():
        output_video.unlink()
        print(f"Removed existing file: {output_video}")
    
    # Build FFmpeg command
    cmd = [
        "ffmpeg",
        "-framerate", str(fps),
        "-i", str(results_dir / "%04d.jpg"),
        "-c:v", "libx264",
        "-crf", str(quality),
        "-pix_fmt", "yuv420p",
        "-movflags", "+faststart",
        str(output_video)
    ]
    
    print(f"Running command: {' '.join(cmd)}")
    
    try:
        # Run FFmpeg
        result = subprocess.run(cmd, capture_output=True, text=True, cwd=str(mosse_src))
        
        if result.returncode == 0:
            print(f"✅ Successfully created: {output_video}")
            
            # Get file size
            size_mb = output_video.stat().st_size / (1024 * 1024)
            print(f"📁 Video size: {size_mb:.1f} MB")
            
            # Show video info
            print(f"🎬 Video info:")
            print(f"   - Frames: {len(frame_files)}")
            print(f"   - FPS: {fps}")
            print(f"   - Duration: {len(frame_files)/fps:.1f} seconds")
            print(f"   - Quality (CRF): {quality}")
            
            return True
        else:
            print(f"❌ FFmpeg error (code {result.returncode}):")
            print(f"STDERR: {result.stderr}")
            return False
            
    except FileNotFoundError:
        print("❌ Error: FFmpeg not found. Please install FFmpeg first.")
        return False
    except Exception as e:
        print(f"❌ Error: {e}")
        return False

def main():
    parser = argparse.ArgumentParser(
        description="Convert MOSSE tracking results to MP4 video",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  python create_mp4_from_results.py Traffic
  python create_mp4_from_results.py Surfer --fps 25 --quality 20
  
Available datasets are automatically detected from results_* directories.
        """
    )
    
    parser.add_argument("dataset", help="Dataset name (e.g., Traffic, Surfer)")
    parser.add_argument("--fps", type=int, default=30, help="Output video FPS (default: 30)")
    parser.add_argument("--quality", type=int, default=18, 
                       help="Video quality CRF value, lower=better (default: 18)")
    
    args = parser.parse_args()
    
    # Validate quality parameter
    if not (0 <= args.quality <= 51):
        print("Error: Quality (CRF) must be between 0-51")
        return 1
    
    # Create MP4
    success = create_mp4_from_results(args.dataset, args.fps, args.quality)
    
    return 0 if success else 1

if __name__ == "__main__":
    sys.exit(main())