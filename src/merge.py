#!/usr/bin/env python3
"""
Video/Audio Merger using FFmpeg
Usage: python3 merge.py <video_file> <audio_file> [output_file]
Combines video (without audio) with new audio track.
"""
import subprocess
import sys
import os

def merge(video_file, audio_file, output_file=None):
    """Merge video and audio using FFmpeg"""
    if not os.path.exists(video_file):
        print(f"❌ Video not found: {video_file}")
        return False
    if not os.path.exists(audio_file):
        print(f"❌ Audio not found: {audio_file}")
        return False
    
    if not output_file:
        base = os.path.splitext(os.path.basename(video_file))[0]
        output_file = f"/tmp/{base}_with_audio.mp4"
    
    # Step 1: Remove audio from video
    video_no_audio = "/tmp/video_no_audio.mp4"
    cmd1 = [
        "ffmpeg", "-y",
        "-i", video_file,
        "-an", "-c:v", "copy",
        video_no_audio
    ]
    
    print("Removing original audio...")
    result1 = subprocess.run(cmd1, capture_output=True)
    if result1.returncode != 0:
        print(f"❌ Error removing audio: {result1.stderr.decode()}")
        return False
    
    # Step 2: Merge new audio
    cmd2 = [
        "ffmpeg", "-y",
        "-i", video_no_audio,
        "-i", audio_file,
        "-c:v", "copy", "-c:a", "aac", "-b:a", "128k",
        output_file
    ]
    
    print("Merging new audio...")
    result2 = subprocess.run(cmd2, capture_output=True)
    
    # Cleanup
    if os.path.exists(video_no_audio):
        os.remove(video_no_audio)
    
    if result2.returncode == 0:
        print(f"✅ Merged! Output: {output_file}")
        return True
    else:
        print(f"❌ Error merging: {result2.stderr.decode()}")
        return False

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python3 merge.py <video_file> <audio_file> [output_file]")
        sys.exit(1)
    
    video_file = sys.argv[1]
    audio_file = sys.argv[2]
    output_file = sys.argv[3] if len(sys.argv) > 3 else None
    merge(video_file, audio_file, output_file)
