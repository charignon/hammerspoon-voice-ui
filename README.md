# Hammerspoon Voice UI

A beautiful voice recording overlay for Hammerspoon with real-time waveform visualization and silence detection.

![Voice UI Demo](https://blog.laurentcharignon.com/images/princess-memory/voice-ui-demo.mp4)

## Features

- **Real-time waveform** - Visualizes audio levels as you speak
- **Silence detection** - Progress bar shows when recording will auto-stop
- **Two modes**: Mini (compact with waveform) or Dot (just a pulsing indicator)
- **Clean design** - Dark theme with customizable colors via panel-base.lua

## Installation

1. Copy `voice-ui.lua` and `panel-base.lua` to `~/.hammerspoon/`
2. In your `init.lua`:

```lua
local voiceUI = require("voice-ui")

-- Show mini UI (waveform + silence bar)
voiceUI.showMini()

-- Or show dot UI (just pulsing indicator)
voiceUI.showDot()

-- Hide when done
voiceUI.hideMini()
voiceUI.hideDot()

-- Switch to transcribing state (changes color)
voiceUI.setMiniTranscribing()
voiceUI.setDotTranscribing()
```

## Communication Protocol

The UI reads from status files in `~/.recordings/`:

| File | Description | Format |
|------|-------------|--------|
| `level` | Current audio level | Float 0.0-1.0 |
| `silence` | Silence progress | Float 0.0-1.0 (1.0 = will stop) |
| `partial` | Partial transcription | Text |
| `status` | Recording status | "recording" / "transcribing" / "done" |

Your recording script should write to these files. Example Python snippet:

```python
import os

RECORDINGS_DIR = os.path.expanduser("~/.recordings")
os.makedirs(RECORDINGS_DIR, exist_ok=True)

def write_level(level: float):
    with open(f"{RECORDINGS_DIR}/level", "w") as f:
        f.write(str(level))

def write_silence(progress: float):
    with open(f"{RECORDINGS_DIR}/silence", "w") as f:
        f.write(str(progress))
```

## Using with Whisper

The UI is backend-agnostic. You can use any speech-to-text:

### Local Whisper (MLX)
```bash
# Install mlx-whisper
pip install mlx-whisper

# In your recording script
mlx_whisper audio.wav --model large-v3
```

### Ollama (if it adds speech support)
```python
# Future: when Ollama supports audio
import ollama
result = ollama.transcribe(audio_file)
```

### OpenAI API
```python
from openai import OpenAI
client = OpenAI()
with open("audio.wav", "rb") as f:
    result = client.audio.transcriptions.create(model="whisper-1", file=f)
```

## Customization

Edit `panel-base.lua` to change colors, fonts, and styling:

```lua
M.colors = {
    recording = {red = 1, green = 0.15, blue = 0.15, alpha = 1},  -- Red dot
    transcribing = {red = 1, green = 0.7, blue = 0.1, alpha = 1}, -- Orange
    -- ... more colors
}

M.fonts = {
    body = {name = "Atkinson Hyperlegible Mono", size = 14},
    -- ... more fonts
}
```

## License

MIT License - Use freely, attribution appreciated.

## Credits

Built by [Laurent Charignon](https://blog.laurentcharignon.com) for vibe coding from the couch.
