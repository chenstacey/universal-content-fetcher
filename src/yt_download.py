#!/usr/bin/env python3
"""
YouTube Video Downloader
Usage: python3 yt-download.py <url> [output_dir]
"""
import subprocess
import sys
import os

def download_video(url, output_dir="/tmp"):
    """Download video using yt-dlp"""
    os.makedirs(output_dir, exist_ok=True)
    output_template = os.path.join(output_dir, "%(title)s.%(ext)s")
    
    cmd = [
        "python3", "-m", "yt_dlp",
        "-o", output_template,
        url
    ]
    
    print(f"Downloading: {url}")
    result = subprocess.run(cmd, capture_output=True, text=True)
    
    if result.returncode == 0:
        print("✅ Download complete!")
        return True
    else:
        print(f"❌ Error: {result.stderr}")
        return False

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 yt-download.py <url> [output_dir]")
        sys.exit(1)
    
    url = sys.argv[1]
    output_dir = sys.argv[2] if len(sys.argv) > 2 else "/tmp"
    download_video(url, output_dir)
