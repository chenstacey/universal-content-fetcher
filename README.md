# 🌐 Universal Content Fetcher

A unified toolkit for fetching, transcribing, and processing content from any platform.

---

## 📋 Supported Platforms & Methods

### Platform Quick Reference

| Platform | Method 1 | Method 2 | Method 3 |
|----------|----------|----------|----------|
| **小红书** | `yt-dlp --cookies` + browser fetch | Browser relay | - |
| **YouTube** | `yt-dlp` (直接) | - | - |
| **X/Twitter** | Browser relay | - | - |
| **GitHub** | `curl` / `web_fetch` | - | - |
| **微信公众号** | `r.jina.ai` | - | - |
| **Spotify Podcasts** | Browser relay → YouTube | Official transcript site | RSS feed |
| **普通网页** | `web_fetch` | Browser relay | - |

---

## 🛠️ Core Tools

### 1. yt-dlp (Video Downloader)

```bash
# YouTube
python3 -m yt_dlp "https://youtube.com/watch?v=xxx"

# 小红书 (需要 cookies)
python3 -m yt_dlp --cookies ~/cookies/xhs.txt "https://xiaohongshu.com/explore/xxx"

# 获取视频 URL
python3 -m yt_dlp --get-url "https://youtube.com/watch?v=xxx"
```

**Cookies 位置:** `~/cookies/xhs.txt`  
**导出 cookies:** `bash ~/bin/export-xhs-cookies.sh`

---

### 2. Whisper (Speech-to-Text)

```bash
# 转录视频
whisper "/path/to/video.mp4" --model base --output_format txt --output_dir /tmp/transcript

# 模型选项: tiny, base, small, medium, large
```

---

### 3. Edge TTS (Text-to-Speech)

```bash
# 英文配音 (Emma Neural - 推荐女声)
edge-tts -v en-US-EmmaNeural -f script.txt --write-media output.mp3

# 其他声音:
# en-US-AvaNeural (温暖)
# en-US-AriaNeural (叙事)
# en-AU-NatashaNeural (澳式)
# en-GB-SoniaNeural (英式)
```

---

### 4. FFmpeg (Video Editing)

```bash
# 去掉原音频
ffmpeg -i video.mp4 -an -c:v copy video_no_audio.mp4

# 合并音频
ffmpeg -i video_no_audio.mp4 -i english_audio.mp3 -c:v copy -c:a aac output.mp4

# 添加字幕 (burned-in)
ffmpeg -i video.mp4 -vf "subtitles=subs.srt" output.mp4
```

---

### 5. Browser Relay

通过 OpenClaw 浏览器控制服务访问需要 JS 渲染的页面。

```javascript
// 打开页面
browser action=open url="https://example.com"

// 提取内容
browser action=act targetId=xxx kind=evaluate fn="() => document.body.innerText"

// 执行 JS
browser action=act targetId=xxx kind=evaluate fn="() => { return fetch(window.location.href).then(r => r.text()).then(text => { const m = text.match(/\"(https?:\\/\\/[^"]*\\.mp4[^"]*)\"/); return m ? m[1] : 'no mp4'; }); }"
```

---

### 6. web-fetch (Static Content)

```bash
# 基本用法
web_fetch "https://example.com/article"

# 带参数
web_fetch "https://example.com" --max-chars 5000

# r.jina.ai (国内网站优化)
curl "https://r.jina.ai/https://mp.weixin.qq.com/s/xxx"
```

---

## 📖 Platform-Specific Workflows

### 小红书 (Xiaohongshu)

#### 视频下载
```bash
# 方法1: yt-dlp + cookies
python3 -m yt_dlp --cookies ~/cookies/xhs.txt "https://xiaohongshu.com/explore/xxx"

# 方法2: 浏览器获取 URL
# 1. browser open xhslink.com/xxx
# 2. 执行 JS 获取视频 URL
fetch(window.location.href).then(r => r.text()).then(text => { 
  const match = text.match(/"(https?:\/\/[^"]*\.mp4[^"]*)"/); 
  return match ? match[1] : 'no mp4'; 
})
# 3. curl 下载
curl -L -o video.mp4 "<video_url>"
```

#### 图文内容
```bash
# 1. 浏览器打开
# 2. page.evaluate() 提取
const paragraphs = document.querySelectorAll('p, span');
let text = '';
paragraphs.forEach(p => {
  const t = p.textContent?.trim();
  if (t && t.length > 10 && t.length < 500) text += t + '\n';
});
```

---

### YouTube

```bash
# 下载视频
python3 -m yt_dlp "https://youtube.com/watch?v=xxx"

# 下载音频 (用于转录)
python3 -m yt_dlp -x "https://youtube.com/watch?v=xxx"

# 只获取字幕
python3 -m yt_dlp --write-auto-subs "https://youtube.com/watch?v=xxx"
```

---

### X/Twitter

```bash
# 浏览器 relay
browser open "https://x.com/user/status/xxx"
browser act targetId=xxx kind=evaluate fn="() => document.querySelector('[data-testid=\"tweetText\"]')?.textContent"
```

---

### Spotify Podcasts

```bash
# 方法1: 浏览器 relay → 获取页面内容
browser open "https://open.spotify.com/episode/xxx"
# 等待加载, 然后提取 innerText

# 方法2: 搜索 YouTube 版本
# 很多播客也发布在 YouTube
browser open "https://www.youtube.com/results?search_query=Dwarkesh+Patel+Dylan+Patel"

# 方法3: 检查官方转录网站
# Dwarkesh Patel → dwarkeshpatel.com
# Lex Fridman → lexfridman.com

# 下载 YouTube 版本后 Whisper 转录
python3 -m yt_dlp -o "/tmp/podcast.mp4" "<YouTube_URL>"
whisper "/tmp/podcast.mp4" --model base --output_format txt --output_dir /tmp/transcript
```

---

### GitHub

```bash
# README 直接获取
curl "https://raw.githubusercontent.com/user/repo/main/README.md"

# API 获取
curl "https://api.github.com/repos/user/repo"
```

---

### 微信公众号

```bash
# jina reader
curl "https://r.jina.ai/https://mp.weixin.qq.com/s/xxx"
```

---

## 🔄 Complete Workflow Examples

### 小红书视频 → 英文配音版本

```bash
#!/bin/bash
# 1. 获取视频 URL (via browser relay)
VIDEO_URL="<extracted_video_url>"

# 2. 下载
curl -L -o /tmp/video.mp4 "$VIDEO_URL"

# 3. Whisper 转录
whisper /tmp/video.mp4 --model base --output_format txt --output_dir /tmp/transcript

# 4. Edge TTS 配音
edge-tts -v en-US-EmmaNeural -f /tmp/transcript/video.txt --write-media /tmp/audio.mp3

# 5. 合并
ffmpeg -i /tmp/video.mp4 -an -c:v copy /tmp/video_no_audio.mp4
ffmpeg -i /tmp/video_no_audio.mp4 -i /tmp/audio.mp3 -c:v copy -c:a aac /tmp/output.mp4
```

---

### YouTube 视频 → 带字幕版本

```bash
#!/bin/bash
# 1. 下载视频 + 字幕
python3 -m yt_dlp --write-auto-subs --embed-subs "https://youtube.com/watch?v=xxx"

# 2. 转录 (如果需要)
whisper "/path/to/video.mp4" --model base --output_format txt --output_dir /tmp/transcript

# 3. 生成英文字幕
# (使用 Whisper 输出 或手动创建 .srt)
```

---

### 播客 → 完整转录总结

```bash
#!/bin/bash
# 1. 搜索 YouTube 版本
# (大多数播客也在 YouTube 发布)

# 2. 下载
python3 -m yt_dlp -o "/tmp/podcast.mp4" "<YouTube_URL>"

# 3. 转录
whisper "/tmp/podcast.mp4" --model large --output_format txt --output_dir /tmp/transcript

# 4. 保存转录
cp /tmp/transcript/podcast.mp4.txt ./podcast_transcript.md
```

---

## 📁 File Structure

```
universal-content-fetcher/
├── README.md                    # This file
├── scripts/
│   └── workflow.sh             # Complete workflow automation
├── src/
│   ├── yt_download.py          # YouTube video downloader
│   ├── transcribe.py          # Whisper transcription
│   ├── tts.py                 # Edge TTS voice generation
│   └── merge.py               # FFmpeg video/audio merge
├── requirements.txt           # Python dependencies
├── docs/
│   ├── platform-guides/        # Platform-specific guides
│   └── troubleshooting/        # Troubleshooting
└── examples/                   # Example outputs
```

## 🚀 Quick Start

### Installation
```bash
git clone https://github.com/chenstacey/universal-content-fetcher.git
cd universal-content-fetcher
pip install -r requirements.txt
```

### Complete Workflow
```bash
# YouTube video → transcription
./scripts/workflow.sh youtube "https://youtube.com/watch?v=xxx"

# Xiaohongshu video → transcription  
# (requires cookies - see setup below)
python3 src/yt_download.py "https://xiaohongshu.com/explore/xxx" --cookies ~/cookies/xhs.txt

# Text → English voiceover
./scripts/workflow.sh tts /path/to/script.txt --voice emma

# Video + Audio → Merged output
python3 src/merge.py video.mp4 audio.mp3 output.mp4
```

### Individual Tools
```bash
# Download YouTube video
python3 src/yt_download.py "https://youtube.com/watch?v=xxx"

# Output: /tmp/video.mp4

# Transcribe video
python3 src/transcribe.py /tmp/video.mp4 --model base
# Output: /tmp/transcribe/video.mp4.txt

# Generate English voiceover
python3 src/tts.py /tmp/script.txt --voice emma
# Output: /tmp/script.mp3

# Merge video + new audio
python3 src/merge.py /tmp/video.mp4 /tmp/audio.mp3 /tmp/output.mp4
```
```

---

## ⚙️ Setup

### Dependencies

```bash
# Core tools
pip install yt-dlp whisper edge-tts
brew install ffmpeg

# Node tools (optional)
npm install -g youtube-mcp yt-studio-mcp
```

### Cookies Setup (for 小红书)

```bash
# 导出 Chrome cookies
bash scripts/export-cookies.sh

# 位置: ~/cookies/xhs.txt
```

---

## 🐛 Troubleshooting

| Problem | Solution |
|---------|----------|
| 小红书下载失败 | cookies过期,重新导出 `bash ~/bin/export-xhs-cookies.sh` |
| 视频URL获取失败 | 页面需要JS, 用浏览器 relay |
| Whisper 转录慢 | 用 base 模型, 或降低 quality |
| Edge TTS 无声音 | 检查音频格式, 用 ffmpeg 转换 |
| 浏览器超时 | 重启 gateway: `openclaw gateway restart` |

---

## 🤝 Contributing

欢迎提交 PR 和 Issue！

---

## 📄 License

MIT

---

*Created: 2026-04-05*
