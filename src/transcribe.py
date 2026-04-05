#!/usr/bin/env python3
"""
Audio/Video Transcription using Whisper
Usage: python3 transcribe.py <video_file> [model]
Models: tiny, base, small, medium, large (default: base)
"""
import subprocess
import sys
import os

def transcribe(video_file, model="base", output_dir="/tmp"):
    """Transcribe video/audio using Whisper"""
    if not os.path.exists(video_file):
        print(f"❌ File not found: {video_file}")
        return False
    
    os.makedirs(output_dir, exist_ok=True)
    
    cmd = [
        "whisper", video_file,
        "--model", model,
        "--output_format", "txt",
        "--output_dir", output_dir
    ]
    
    print(f"Transcribing: {video_file}")
    print(f"Model: {model}")
    result = subprocess.run(cmd, capture_output=True, text=True)
    
    if result.returncode == 0:
        output_file = os.path.join(output_dir, os.path.basename(video_file) + ".txt")
        print(f"✅ Transcribed! Saved to: {output_file}")
        return True
    else:
        print(f"❌ Error: {result.stderr}")
        return False

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 transcribe.py <video_file> [model]")
        print("Models: tiny, base, small, medium, large")
        sys.exit(1)
    
    video_file = sys.argv[1]
    model = sys.argv[2] if len(sys.argv) > 2 else "base"
    transcribe(video_file, model)
