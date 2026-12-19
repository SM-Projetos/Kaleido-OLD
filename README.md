# Kaleido

Kaleido is a minimalist, audio-reactive visualizer for creating music videos from local audio files. It is designed to be captured by external recording software, with album artwork and scrolling synchronized lyrics alongside the spectrum visualization.

> **Development status:** early development. Automated Linux CI builds the project, smoke-tests QML startup, and runs unit tests. The initial desktop test on CachyOS confirmed the minimalist presentation, spectrum animation, and keyboard shortcuts. Artwork and lyrics layout/sync are under implementation and require desktop validation.

## Features

- Play a local audio file by dragging it into the application window.
- Drop another audio file to replace the current track.
- Automatically display embedded album art when Qt Multimedia's backend exposes it.
- Read embedded unsynchronized lyrics from supported audio metadata through TagLib.
- Drag a separate cover image or lyric file into the window to override embedded content.
- Accept common audio formats, cover image formats, plain text lyrics, and timestamped LRC lyrics.
- LRC timestamps synchronize the active line with playback; the lyric list scrolls to keep the current line near the center.
- Render 48 logarithmically spaced frequency bands in Qt Quick.
- Switch between vertical bars, circular spectrum, a full-screen waveform, and the new Organic Flow visualizer with audio-reactive flowing ribbons.
- Choose solid color presets (blue, red, white, green, yellow, violet, cyan) shared by the current visualizers.
- Use a separate non-modal settings window; changes are reflected immediately while audio plays. RGB cycling, custom gradients, simultaneous multicolor palettes, Liquid Pulse, and Particle Ribbons are approved next stages, not yet implemented.
- Open a separate, non-modal settings window to select a style, enable full-screen visualization, and adjust intensity; changes update the main window immediately.
- Frameless window, initially sized to Full HD 1920×1080 (16:9).
- Invisible keyboard shortcuts:
  - **Space** — toggle playback and pause.
  - **Right Arrow** — seek forward 5 seconds.
  - **Left Arrow** — seek backward 5 seconds.
  - **V** — cycle to the next visualizer.
  - **Shift + V** — cycle to the previous visualizer.
  - **C** — open or close the separate settings window.
  - **Esc** — close the settings window.

The visual composition excludes conventional playback controls, track metadata, progress bars, volume controls, and status text.

## Technology

- C++17
- Qt 6.8 or newer (Qt Quick / QML / Multimedia)
- TagLib for embedded audio tags
- CMake 3.21 or newer
- Qt Test

Audio analysis uses `QMediaPlayer`, `QAudioOutput`, and `QAudioBufferOutput`. Qt's `QAudioBufferOutput` requires Qt 6.8+ and the FFmpeg multimedia backend. File support and embedded cover extraction depend on Qt Multimedia's configured backend and codecs. TagLib reads common audio tag containers; lyric tags vary by file format and tagging software.

## Build on Arch Linux / CachyOS

Install dependencies:

```bash
sudo pacman -S --needed base-devel cmake qt6-base qt6-declarative qt6-multimedia taglib
```

Clone and build:

```bash
git clone https://github.com/SM-Projetos/Kaleido.git
cd Kaleido
cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug
cmake --build build --parallel
ctest --test-dir build --output-on-failure
./build/kaleido-player
```

## Drag-and-drop input

- Audio: MP3, FLAC, WAV, OGG, Opus, M4A, AAC, WMA, AIFF.
- Artwork: JPG/JPEG, PNG, WebP, BMP.
- Lyrics: LRC or TXT.

You can drop multiple assets in one action. Each recognized file updates its corresponding part of the display; dropping an audio track loads its embedded artwork/lyrics first, and separately dropped art or lyrics overrides those values. For best matching, drop the audio first and then the companion cover/LRC files.

## Known limitations

- The current lyric synchronizer uses timestamps in LRC-style text. Untimed embedded lyrics and TXT files are displayed as text without active-line timing.
- Embedded cover extraction depends on Qt Multimedia's metadata backend; a separate image file is a reliable manual override.
- The window opens at 1920×1080 (16:9), but the desktop window manager can resize or maximize it.
- Backend codec support and actual capture workflow need validation on the target desktop.
- Video recording is performed by external capture software; built-in recording is not in scope.

## Project documentation

- [Approved design specification](docs/superpowers/specs/2026-12-18-audio-visualizer-design.md)
- [Implementation plan (core)](docs/superpowers/plans/2026-12-18-audio-visualizer-core.md)
- [New visualizers, color modes, and independent settings window plan](docs/superpowers/plans/2026-12-19-organic-visualizers-colors-settings.md)
- [Contributing guide](CONTRIBUTING.md)
- [Security policy](SECURITY.md)

## License

Kaleido is distributed under the **GNU General Public License v3.0 only**. See [LICENSE](LICENSE).

Copyright (C) 2026 SM-Projetos.
