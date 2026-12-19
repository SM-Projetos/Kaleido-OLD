# Performance optimization — first pass

**Branch:** `performance/qt-canvas-threading-and-lazy-visualizers`  
**Base:** `feature/color-system-fullhd`  
**Status:** implementation pushed; automated validation pending; desktop performance validation required.

## Findings addressed

- Qt 6 Canvas supports only `Canvas.Image` as a render target; `Canvas.FramebufferObject` is ignored since Qt 6.0. The default rendering strategy is `Canvas.Immediate`, which executes graphics commands on the UI thread.
- The five Canvas-based visualizers now explicitly use `Canvas.Image` with `Canvas.Threaded`, allowing Canvas drawing commands to be deferred to a private rendering thread where supported.
- The main window now instantiates only the selected visualizer through a `Loader`. Previously, all six visualizer trees were instantiated simultaneously and received audio/property updates.
- Canvas repaint requests caused by audio updates are ignored when the corresponding visualizer is not visible.
- Audio spectrum and waveform property notifications are rate-limited to at most approximately 30 Hz. Audio sample accumulation and FFT smoothing continue between notifications.
- The Hann window coefficients and frequency-bin-to-band mapping are cached, avoiding repeated trigonometric window generation and repeated logarithmic band lookup for every FFT window.

## Deliberately preserved

- Full HD fixed window dimensions.
- All six visualizer modes and their existing visual design.
- Settings window, color modes, palettes, strength and RGB speed controls.
- Album artwork, embedded lyrics and lyric synchronization.
- Existing keyboard shortcuts and audio playback behavior.

## Validation

- Existing C++ audio-engine test now also checks the first waveform notification.
- Linux CI builds the application, starts the QML application in offscreen mode and runs C++ unit tests.
- CI branch filters include `performance/**`.
- Manual testing on CachyOS/KDE is still required for actual frame rate, CPU/GPU load, audio continuity and lyric scrolling.

## Next engineering step

If the first pass does not achieve stable frame pacing on the target desktop, replace the most expensive Canvas-based effects with Qt Quick Scene Graph rendering (custom `QQuickItem`/scene-graph nodes or GPU shaders). Canvas threading is an intermediate improvement, not a claim that the effects are now GPU-native.
