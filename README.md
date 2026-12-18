# Kaleido

Kaleido is a minimalist, audio-reactive visualizer for creating music videos from local audio files. It is designed to be captured by external recording software: the application window shows the visualization only, without conventional media-player controls or track metadata.

> **Development status:** early development. The automated Linux CI builds the project, smoke-tests QML startup, and runs unit tests. The initial desktop test on CachyOS confirmed the minimalist presentation, spectrum animation, and keyboard shortcuts. Further desktop/backend, codec, and capture-workflow validation remains ongoing.

## Features

- Play a local audio file by dragging it into the application window.
- Drop another file to replace the current track.
- Analyze decoded audio samples using a radix-2 FFT and Hann window.
- Render 48 logarithmically spaced frequency bands in Qt Quick.
- Frameless application window with a centered 16:9 visual canvas; unused space around it remains black.
- Invisible keyboard shortcuts:
  - **Space** — toggle playback and pause.
  - **Right Arrow** — seek forward 5 seconds.
  - **Left Arrow** — seek backward 5 seconds.

The visual composition intentionally excludes buttons, track names, metadata, playback position, duration, progress bars, volume controls, and status text.

## Technology

- C++17
- Qt 6.8 or newer
- Qt Quick / QML
- Qt Multimedia
- CMake 3.21 or newer
- Qt Test

The audio analysis uses `QMediaPlayer`, `QAudioOutput`, and `QAudioBufferOutput`. Qt's `QAudioBufferOutput` requires Qt 6.8 or newer and the FFmpeg multimedia backend. Actual file-format support depends on the Qt backend and codecs available at runtime.

## Build on Arch Linux / CachyOS

Install the build dependencies:

```bash
sudo pacman -S --needed base-devel cmake qt6-base qt6-declarative qt6-multimedia
```

Clone and build:

```bash
git clone https://github.com/SM-Projetos/Kaleido.git
cd Kaleido
cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```

Run:

```bash
./build/kaleido-player
```

To start playback, drag a supported local audio file onto the application window.

## Build on other Linux distributions

Install a C++17 compiler, CMake 3.21+, and Qt 6.8+ development packages including Qt Quick, Qt Multimedia, and Qt Test. Then run the same CMake commands shown above.

The GitHub Actions workflow provides an Ubuntu-based build and test environment. A successful CI run does not replace testing with the multimedia backend and codecs installed on the target desktop.

## Design constraints and known limitations

- The application is intended to display only the audio visualization.
- The visual composition is kept at 16:9 inside the window. On ultrawide displays, black side bars preserve the composition without stretching it; on other aspect ratios, unused space may appear on the sides or top and bottom.
- Audio playback and decoding depend on Qt Multimedia's configured backend and available codecs.
- Initial desktop testing has been performed on CachyOS; broader KDE Plasma Wayland/X11 behavior and other Linux environments still require validation.
- Video recording is expected to be performed by external capture software; built-in recording is not part of the current scope.

## Project documentation

- [Approved design specification](docs/superpowers/specs/2026-12-18-audio-visualizer-design.md)
- [Implementation plan](docs/superpowers/plans/2026-12-18-audio-visualizer-core.md)
- [Contributing guide](CONTRIBUTING.md)
- [Security policy](SECURITY.md)

## License

Kaleido is distributed under the **GNU General Public License v3.0 only**. See [LICENSE](LICENSE).

Copyright (C) 2026 SM-Projetos.
