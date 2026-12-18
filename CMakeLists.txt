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

find_package(Qt6 6.8 REQUIRED COMPONENTS Quick Multimedia Test)

qt_add_executable(kaleido-player
    src/main.cpp
    src/audio/AudioSpectrumAnalyzer.cpp
    src/audio/AudioEngine.cpp
)

qt_add_resources(kaleido-player "qml"
    PREFIX "/"
    FILES
        qml/Main.qml
        qml/components/SpectrumVisualizer.qml
)

target_include_directories(kaleido-player PRIVATE src)
target_link_libraries(kaleido-player
    PRIVATE
        Qt6::Quick
        Qt6::Multimedia
)

enable_testing()

qt_add_executable(AudioSpectrumAnalyzerTest
    tests/AudioSpectrumAnalyzerTest.cpp
    src/audio/AudioSpectrumAnalyzer.cpp
)
target_include_directories(AudioSpectrumAnalyzerTest PRIVATE src)
target_link_libraries(AudioSpectrumAnalyzerTest PRIVATE Qt6::Test)
add_test(NAME AudioSpectrumAnalyzerTest COMMAND AudioSpectrumAnalyzerTest)

qt_add_executable(AudioEngineTest
    tests/AudioEngineTest.cpp
    src/audio/AudioEngine.cpp
    src/audio/AudioSpectrumAnalyzer.cpp
)
target_include_directories(AudioEngineTest PRIVATE src)
target_link_libraries(AudioEngineTest PRIVATE Qt6::Test Qt6::Multimedia)
add_test(NAME AudioEngineTest COMMAND AudioEngineTest)

install(TARGETS kaleido-player
    RUNTIME DESTINATION bin
)
