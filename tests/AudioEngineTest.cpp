#include "audio/AudioEngine.h"

#include <QtTest/QtTest>
#include <QAudioFormat>
#include <QMetaObject>
#include <QSignalSpy>
#include <cmath>
#include <cstring>
#include <limits>

class AudioEngineTest : public QObject
{
    Q_OBJECT

private slots:
    void seekForwardAddsFiveSeconds()
    {
        QCOMPARE(AudioEngine::clampPosition(1000, 5000, 20000), 6000);
    }

    void seekBackwardAddsNegativeOffset()
    {
        QCOMPARE(AudioEngine::clampPosition(6000, -5000, 20000), 1000);
    }

    void seekCannotPassDurationOrGoBelowZero()
    {
        QCOMPARE(AudioEngine::clampPosition(19000, 5000, 20000), 20000);
        QCOMPARE(AudioEngine::clampPosition(1000, -5000, 20000), 0);
        QCOMPARE(AudioEngine::clampPosition(1000, 5000, 0), 0);
    }

    void seekHandlesExtremeOffsetsWithoutOverflow()
    {
        QCOMPARE(AudioEngine::clampPosition(1000, std::numeric_limits<qint64>::max(), 20000), 20000);
        QCOMPARE(AudioEngine::clampPosition(1000, std::numeric_limits<qint64>::min(), 20000), 0);
    }

    void decodedFloatBufferUpdatesSpectrum()
    {
        constexpr int sampleRate = 48000;
        constexpr int frameCount = AudioSpectrumAnalyzer::FftSize;
        constexpr double frequency = 1000.0;
        constexpr double pi = 3.14159265358979323846;

        QAudioFormat format;
        format.setSampleRate(sampleRate);
        format.setChannelCount(1);
        format.setSampleFormat(QAudioFormat::Float);

        QByteArray data(frameCount * static_cast<qsizetype>(sizeof(float)), Qt::Uninitialized);
        for (int frame = 0; frame < frameCount; ++frame) {
            const float sample = static_cast<float>(std::sin(2.0 * pi * frequency * frame / sampleRate));
            std::memcpy(data.data() + frame * static_cast<qsizetype>(sizeof(float)), &sample, sizeof(sample));
        }

        const QAudioBuffer buffer(data, format);
        QVERIFY(buffer.isValid());

        AudioEngine engine;
        QSignalSpy spectrumSpy(&engine, &AudioEngine::spectrumChanged);
        QVERIFY(spectrumSpy.isValid());
        qRegisterMetaType<QAudioBuffer>();
        QVERIFY(QMetaObject::invokeMethod(&engine, "processBuffer", Qt::DirectConnection,
                                          Q_ARG(QAudioBuffer, buffer)));

        QCOMPARE(spectrumSpy.count(), 1);
        const QVariantList spectrum = engine.spectrum();
        QCOMPARE(spectrum.size(), AudioSpectrumAnalyzer::BandCount);

        const int band = AudioSpectrumAnalyzer::bandForFrequency(frequency, sampleRate);
        QVERIFY(band >= 0);
        QVERIFY(spectrum[band].toFloat() > 0.0f);
    }
};

QTEST_GUILESS_MAIN(AudioEngineTest)
#include "AudioEngineTest.moc"
