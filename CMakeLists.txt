cmake_minimum_required(VERSION 3.21)

project(KaleidoPlayer
    VERSION 0.1.0
    DESCRIPTION "A minimalist, immersive music player"
    LANGUAGES CXX
)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 6.8 REQUIRED COMPONENTS Quick Multimedia Test ShaderTools)
find_package(PkgConfig REQUIRED)
pkg_check_modules(TAGLIB REQUIRED IMPORTED_TARGET taglib)

qt_add_executable(kaleido-player
    src/main.cpp
    src/audio/AudioSpectrumAnalyzer.cpp
    src/audio/AudioEngine.cpp
)

qt_add_resources(kaleido-player "qml"
    PREFIX "/"
    FILES
        qml/Main.qml
        qml/components/ColorUtils.js
        qml/components/SpectrumVisualizer.qml
        qml/components/RadialVisualizer.qml
        qml/components/WaveformVisualizer.qml
        qml/components/OrganicFlowVisualizer.qml
        qml/components/LiquidPulseVisualizer.qml
        qml/components/ParticleRibbonsVisualizer.qml
        qml/components/SettingsWindow.qml
)

qt_add_shaders(kaleido-player "kaleido_shaders"
    PREFIX "/shaders"
    BASE "${CMAKE_CURRENT_SOURCE_DIR}/shaders"
    FILES
        shaders/organicflow.frag
        shaders/liquidpulse.frag
        shaders/particleribbons.frag
)

target_include_directories(kaleido-player PRIVATE src)
target_link_libraries(kaleido-player
    PRIVATE
        Qt6::Quick
        Qt6::Multimedia
        PkgConfig::TAGLIB
)
target_compile_options(kaleido-player PRIVATE
    $<$<CXX_COMPILER_ID:GNU,Clang>:-Wall>
    $<$<CXX_COMPILER_ID:GNU,Clang>:-Wextra>
    $<$<CXX_COMPILER_ID:GNU,Clang>:-Wpedantic>
)

enable_testing()

qt_add_executable(AudioSpectrumAnalyzerTest
    tests/AudioSpectrumAnalyzerTest.cpp
    src/audio/AudioSpectrumAnalyzer.cpp
)
target_include_directories(AudioSpectrumAnalyzerTest PRIVATE src)
target_link_libraries(AudioSpectrumAnalyzerTest PRIVATE Qt6::Test)
target_compile_options(AudioSpectrumAnalyzerTest PRIVATE
    $<$<CXX_COMPILER_ID:GNU,Clang>:-Wall>
    $<$<CXX_COMPILER_ID:GNU,Clang>:-Wextra>
    $<$<CXX_COMPILER_ID:GNU,Clang>:-Wpedantic>
)
add_test(NAME AudioSpectrumAnalyzerTest COMMAND AudioSpectrumAnalyzerTest)

qt_add_executable(AudioEngineTest
    tests/AudioEngineTest.cpp
    src/audio/AudioEngine.cpp
    src/audio/AudioSpectrumAnalyzer.cpp
)
target_include_directories(AudioEngineTest PRIVATE src)
target_link_libraries(AudioEngineTest PRIVATE Qt6::Test Qt6::Multimedia PkgConfig::TAGLIB)
target_compile_options(AudioEngineTest PRIVATE
    $<$<CXX_COMPILER_ID:GNU,Clang>:-Wall>
    $<$<CXX_COMPILER_ID:GNU,Clang>:-Wextra>
    $<$<CXX_COMPILER_ID:GNU,Clang>:-Wpedantic>
)
add_test(NAME AudioEngineTest COMMAND AudioEngineTest)

install(TARGETS kaleido-player
    RUNTIME DESTINATION bin
)