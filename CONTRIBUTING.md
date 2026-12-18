# Contributing

Thank you for your interest in contributing to Kaleido.

## Before making changes

1. Read the [design specification](docs/superpowers/specs/2026-12-18-audio-visualizer-design.md).
2. Review the [implementation plan](docs/superpowers/plans/2026-12-18-audio-visualizer-core.md).
3. Keep the core product constraint in mind: the application window must not display conventional player controls or track metadata.

## Development setup

Kaleido requires C++17, CMake 3.21+, and Qt 6.8+ with Qt Quick, Qt Multimedia, and Qt Test.

On Arch Linux and CachyOS:

```bash
sudo pacman -S --needed base-devel cmake qt6-base qt6-declarative qt6-multimedia
```

Configure, build, and test:

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```

## Engineering guidelines

- Prefer small, focused changes.
- Keep audio analysis deterministic and testable independently of the UI.
- Validate audio formats and buffer sizes before reading sample data.
- Do not simulate audio reactivity with random or time-based animation.
- Do not add visible controls, playback metadata, or status overlays without first changing the approved product specification.
- Add or update automated tests when behavior changes.
- Do not claim that a platform, audio format, or compositor behavior is supported without testing it.

## Pull requests

Include a concise description of the change, its motivation, and the tests you ran. Clearly identify any checks that remain unverified, especially manual playback tests on Linux desktops.

By contributing, you agree that your contributions are provided under the project's GPL-3.0-only license.
