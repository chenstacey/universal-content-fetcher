#!/bin/bash
# ===========================================
# Universal Content Fetcher - Complete Workflow
# ===========================================
# Usage: ./workflow.sh <platform> <url_or_file> [options]
#
# Platforms:
#   youtube    - Download and transcribe YouTube video
#   xhs        - Download and transcribe Xiaohongshu video
#   podcast    - Download and transcribe podcast (via YouTube)
#   tts        - Generate English voiceover
#   merge      - Combine video with new audio
#
# Examples:
#   ./workflow.sh youtube "https://youtube.com/watch?v=xxx"
#   ./workflow.sh xhs "https://xiaohongshu.com/explore/xxx"
#   ./workflow.sh tts /tmp/script.txt --voice emma
# ===========================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1" >&2; }

# Default settings
MODEL="base"
VOICE="en-US-EmmaNeural"
OUTPUT_DIR="/tmp"
VIDEO_URL=""
AUDIO_FILE=""
SCRIPT_FILE=""

usage() {
    echo "Usage: $0 <platform> <url_or_file> [options]"
    echo ""
    echo "Platforms:"
    echo "  youtube    Download and transcribe YouTube video"
    echo "  xhs       Download and transcribe Xiaohongshu video"
    echo "  podcast    Download and transcribe podcast (via YouTube)"
    echo "  tts        Generate English voiceover from text file"
    echo "  merge      Combine video with new audio"
    echo ""
    echo "Options:"
    echo "  --model <model>    Whisper model: tiny, base, small, medium, large (default: base)"
    echo "  --voice <voice>    TTS voice: emma, ava, aria, natasha, sonia (default: emma)"
    echo "  --output <dir>     Output directory (default: /tmp)"
    echo ""
    echo "Examples:"
    echo "  $0 youtube 'https://youtube.com/watch?v=xxx'"
    echo "  $0 xhs 'https://xhslink.com/xxx'"
    echo "  $0 tts /path/to/script.txt --voice ava"
    exit 1
}

# Parse arguments
PLATFORM="$1"
shift || usage

case $PLATFORM in
    youtube|xhs|podcast)
        VIDEO_URL="$1"
        shift || usage
        ;;
    tts)
        SCRIPT_FILE="$1"
        shift || usage
        ;;
    merge)
        VIDEO_URL="$1"
        AUDIO_FILE="$2"
        shift 2 || usage
        ;;
    *)
        error "Unknown platform: $PLATFORM"
        usage
        ;;
esac

# Parse remaining options
while [[ $# -gt 0 ]]; do
    case $1 in
        --model) MODEL="$2"; shift 2 ;;
        --voice) VOICE="$2"; shift 2 ;;
        --output) OUTPUT_DIR="$2"; shift 2 ;;
        *) error "Unknown option: $1"; usage ;;
    esac
done

# Resolve voice
case $VOICE in
    emma) VOICE="en-US-EmmaNeural" ;;
    ava) VOICE="en-US-AvaNeural" ;;
    aria) VOICE="en-US-AriaNeural" ;;
    natasha) VOICE="en-AU-NatashaNeural" ;;
    sonia) VOICE="en-GB-SoniaNeural" ;;
esac

# Workflow functions
youtube_workflow() {
    log "YouTube workflow: $VIDEO_URL"
    
    # Download
    log "Step 1: Downloading video..."
    VIDEO_FILE="$OUTPUT_DIR/video.mp4"
    python3 -m yt_dlp -o "$VIDEO_FILE" "$VIDEO_URL"
    
    # Transcribe
    log "Step 2: Transcribing with Whisper (model: $MODEL)..."
    TRANSCRIPT_DIR="$OUTPUT_DIR/transcript"
    mkdir -p "$TRANSCRIPT_DIR"
    whisper "$VIDEO_FILE" --model "$MODEL" --output_format txt --output_dir "$TRANSCRIPT_DIR"
    
    log "✅ Complete! Files in $OUTPUT_DIR"
}

xhs_workflow() {
    log "Xiaohongshu workflow: $VIDEO_URL"
    
    # Note: For XHS, use browser relay to get video URL first
    # Then use yt-dlp with cookies
    warn "For XHS: Use browser relay to extract video URL first"
    warn "Then run: python3 -m yt_dlp --cookies ~/cookies/xhs.txt <video_url>"
}

podcast_workflow() {
    log "Podcast workflow: $VIDEO_URL"
    
    # Search for YouTube version first
    log "Step 1: Downloading from YouTube..."
    VIDEO_FILE="$OUTPUT_DIR/podcast.mp4"
    python3 -m yt_dlp -o "$VIDEO_FILE" "$VIDEO_URL"
    
    # Transcribe
    log "Step 2: Transcribing with Whisper (model: $MODEL)..."
    TRANSCRIPT_DIR="$OUTPUT_DIR/transcript"
    mkdir -p "$TRANSCRIPT_DIR"
    whisper "$VIDEO_FILE" --model "$MODEL" --output_format txt --output_dir "$TRANSCRIPT_DIR"
    
    log "✅ Complete! Transcript in $TRANSCRIPT_DIR"
}

tts_workflow() {
    log "TTS workflow: $SCRIPT_FILE"
    
    if [ ! -f "$SCRIPT_FILE" ]; then
        error "Script file not found: $SCRIPT_FILE"
        exit 1
    fi
    
    EDGE_TTS="/Users/openclaw/Library/Python/3.9/bin/edge-tts"
    
    log "Step 1: Generating speech with voice: $VOICE..."
    OUTPUT_FILE="$OUTPUT_DIR/audio.mp3"
    $EDGE_TTS -v "$VOICE" -f "$SCRIPT_FILE" --write-media "$OUTPUT_FILE"
    
    log "✅ Complete! Audio saved to $OUTPUT_FILE"
}

merge_workflow() {
    log "Merge workflow: $VIDEO_URL + $AUDIO_FILE"
    
    VIDEO_FILE="/tmp/video_no_audio.mp4"
    
    # Remove audio from video
    log "Step 1: Removing original audio..."
    ffmpeg -y -i "$VIDEO_URL" -an -c:v copy "$VIDEO_FILE"
    
    # Merge new audio
    log "Step 2: Merging new audio..."
    OUTPUT_FILE="/tmp/output.mp4"
    ffmpeg -y -i "$VIDEO_FILE" -i "$AUDIO_FILE" -c:v copy -c:a aac -b:a 128k "$OUTPUT_FILE"
    
    rm -f "$VIDEO_FILE"
    
    log "✅ Complete! Output: $OUTPUT_FILE"
}

# Run workflow
case $PLATFORM in
    youtube) youtube_workflow ;;
    xhs) xhs_workflow ;;
    podcast) podcast_workflow ;;
    tts) tts_workflow ;;
    merge) merge_workflow ;;
esac

echo ""
log "Done!"
