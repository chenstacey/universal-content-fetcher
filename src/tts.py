#!/usr/bin/env python3
"""
Text-to-Speech using Edge TTS
Usage: python3 tts.py <text_file> [voice] [output_file]
Voices: en-US-EmmaNeural (default), en-US-AvaNeural, en-US-AriaNeural
"""
import subprocess
import sys
import os

VOICES = {
    "emma": "en-US-EmmaNeural",
    "ava": "en-US-AvaNeural", 
    "aria": "en-US-AriaNeural",
    "natasha": "en-AU-NatashaNeural",
    "sonia": "en-GB-SoniaNeural",
}

EDGE_TTS = "/Users/openclaw/Library/Python/3.9/bin/edge-tts"

def text_to_speech(text_file, voice="en-US-EmmaNeural", output_file=None):
    """Generate speech from text file"""
    if not os.path.exists(text_file):
        print(f"❌ File not found: {text_file}")
        return False
    
    if not output_file:
        base = os.path.splitext(os.path.basename(text_file))[0]
        output_file = f"/tmp/{base}.mp3"
    
    # Resolve voice alias
    voice = VOICES.get(voice.lower(), voice)
    
    cmd = [EDGE_TTS, "-v", voice, "-f", text_file, "--write-media", output_file]
    
    print(f"Generating speech...")
    print(f"Voice: {voice}")
    print(f"Output: {output_file}")
    
    result = subprocess.run(cmd, capture_output=True, text=True)
    
    if result.returncode == 0:
        print(f"✅ Audio generated!")
        return True
    else:
        print(f"❌ Error: {result.stderr}")
        return False

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 tts.py <text_file> [voice] [output_file]")
        print(f"Voices: {', '.join(VOICES.keys())}")
        print("Default: en-US-EmmaNeural")
        sys.exit(1)
    
    text_file = sys.argv[1]
    voice = sys.argv[2] if len(sys.argv) > 2 else "en-US-EmmaNeural"
    output_file = sys.argv[3] if len(sys.argv) > 3 else None
    text_to_speech(text_file, voice, output_file)
